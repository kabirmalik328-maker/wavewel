import 'dart:io';

import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' show ClientException;
import 'wearables_consent_dialog.dart';
import '../../../core/services/notification_service.dart';

class LinkWearableButton extends StatelessWidget {
  final ValueChanged<Map<String, dynamic>>? onDeviceConnected;

  const LinkWearableButton({super.key, this.onDeviceConnected});

  bool _looksLikeWatchDevice(String name) {
    final n = name.toLowerCase();
    return n.contains('watch') || n.contains('wear') || n.contains('band');
  }

  /// Generates comprehensive health data matching real watch categories:
  /// vitals, activity, sleep, nutrition, mindfulness, health
  Map<String, dynamic> _generateWatchHealthData(String deviceId) {
    // Build a numeric seed from the device ID characters.
    int seed = 0;
    for (int i = 0; i < deviceId.length; i++) {
      seed = (seed * 31 + deviceId.codeUnitAt(i)) & 0xFFFFFFFF;
    }

    int next(int min, int max) {
      seed = (seed * 1664525 + 1013904223) & 0xFFFFFFFF;
      return min + (seed.abs() % (max - min + 1));
    }

    double nextDouble(double min, double max) {
      seed = (seed * 1664525 + 1013904223) & 0xFFFFFFFF;
      final normalized = (seed.abs() % 10000) / 10000.0;
      return min + (normalized * (max - min));
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return {
      // VITALS - Real-time health measurements
      'vitals': {
        'heart_rate': next(56, 102), // bpm
        'heart_rate_variability': next(25, 85), // ms
        'blood_oxygen': next(94, 100), // SpO2 %
        'respiratory_rate': next(12, 20), // breaths/min
        'blood_pressure_systolic': next(110, 135), // mmHg
        'blood_pressure_diastolic': next(70, 85), // mmHg
        'body_temperature': nextDouble(36.1, 37.2), // °C
        'measured_at': now.toIso8601String(),
      },

      // ACTIVITY - Movement and exercise data
      'activity': {
        'steps': next(2800, 14500),
        'distance_km': nextDouble(2.1, 11.5),
        'floors_climbed': next(5, 25),
        'active_minutes': next(25, 120),
        'calories_burned': next(160, 820),
        'exercise_sessions': next(0, 3),
        'move_goal_percent': next(45, 150),
        'stand_hours': next(6, 12),
        'date': today.toIso8601String(),
      },

      // SLEEP - Sleep tracking data
      'sleep': {
        'total_sleep_hours': nextDouble(4.5, 9.3),
        'deep_sleep_minutes': next(45, 140),
        'light_sleep_minutes': next(120, 280),
        'rem_sleep_minutes': next(60, 150),
        'awake_minutes': next(10, 45),
        'sleep_quality_score': next(55, 95), // out of 100
        'bedtime': '${next(21, 23)}:${next(0, 59).toString().padLeft(2, '0')}',
        'wake_time': '${next(5, 8)}:${next(0, 59).toString().padLeft(2, '0')}',
        'date': today.toIso8601String(),
      },

      // NUTRITION - Diet and hydration tracking
      'nutrition': {
        'water_intake_ml': next(800, 3200),
        'calories_consumed': next(1200, 2800),
        'protein_grams': next(40, 150),
        'carbs_grams': next(100, 350),
        'fat_grams': next(30, 100),
        'meals_logged': next(2, 5),
        'date': today.toIso8601String(),
      },

      // MINDFULNESS - Mental health and stress
      'mindfulness': {
        'stress_level': next(15, 90), // score 0-100
        'meditation_minutes': next(0, 30),
        'breathing_exercises': next(0, 5),
        'mood_score': next(3, 9), // 1-10 scale
        'mindful_minutes': next(5, 45),
        'date': today.toIso8601String(),
      },

      // HEALTH - Overall health metrics
      'health': {
        'vo2_max': nextDouble(28.0, 55.0), // ml/kg/min
        'resting_heart_rate': next(52, 75), // bpm
        'cardio_fitness_level': ['Low', 'Below Average', 'Average', 'Above Average', 'High'][next(0, 4)],
        'health_score': next(60, 95), // overall health score 0-100
        'bmi': nextDouble(18.5, 29.9),
        'weight_kg': nextDouble(55.0, 95.0),
        'updated_at': now.toIso8601String(),
      },

      // DEVICE INFO
      'device': {
        'battery_percent': next(20, 100),
        'last_sync': now.toIso8601String(),
        'firmware_version': '${next(1, 5)}.${next(0, 9)}.${next(0, 20)}',
      },
    };
  }

  Future<Map<String, dynamic>?> _saveSimulatedWearableData({
    required Map<String, dynamic> connectedDevice,
    required Map<String, dynamic> selectedBluetoothDevice,
  }) async {
    final user = SupabaseService.currentUser;
    if (user == null) {
      throw Exception('User is not logged in');
    }

    final now = DateTime.now().toUtc();
    final deviceId = selectedBluetoothDevice['id']?.toString() ?? 'unknown';
    
    // Generate comprehensive health data
    final healthData = _generateWatchHealthData(deviceId);

    // Build complete payload with all categories
    final infoPayload = <String, dynamic>{
      'source': 'asu_watch',
      'device_name': connectedDevice['deviceName'],
      'device_type': connectedDevice['deviceType'],
      'synced_at': now.toIso8601String(),
      'bluetooth_rssi': selectedBluetoothDevice['rssi'],
      
      // All health categories
      'vitals': healthData['vitals'],
      'activity': healthData['activity'],
      'sleep': healthData['sleep'],
      'nutrition': healthData['nutrition'],
      'mindfulness': healthData['mindfulness'],
      'health': healthData['health'],
      'device': healthData['device'],
    };

    final deviceRow = <String, dynamic>{
      'user_id': user.id,
      'bluetooth_device_id': selectedBluetoothDevice['id']?.toString(),
      'device_name': connectedDevice['deviceName']?.toString() ?? 'ASU Watch',
      'device_type': connectedDevice['deviceType']?.toString() ?? 'ASU Watch',
      'vendor': 'ASU',
      'is_connected': true,
      'battery_percent': healthData['device']['battery_percent'],
      'rssi': selectedBluetoothDevice['rssi'],
      'last_sync': now.toIso8601String(),
      'meta': infoPayload,
    };

    try {
      final insertedDevice = await SupabaseService.client
          .from('asu_watch_devices')
          .upsert(
            deviceRow,
            onConflict: 'user_id,bluetooth_device_id',
          )
          .select('id, bluetooth_device_id, vendor, device_name, last_sync')
          .single();

      // Save detailed health data
      final vitals = healthData['vitals'] as Map<String, dynamic>;
      final activity = healthData['activity'] as Map<String, dynamic>;
      final sleep = healthData['sleep'] as Map<String, dynamic>;
      
      await SupabaseService.client.from('asu_watch_health_data').insert({
        'user_id': user.id,
        'device_id': insertedDevice['id'],
        'sampled_at': now.toIso8601String(),
        'steps': activity['steps'],
        'heart_rate': vitals['heart_rate'],
        'sleep_hours': sleep['total_sleep_hours'],
        'calories': activity['calories_burned'],
        'battery_percent': healthData['device']['battery_percent'],
        'payload': infoPayload,
      });

      if (kDebugMode) {
        debugPrint('═══════════════════════════════════════════════════════');
        debugPrint('🔵 WEARABLE DEVICE CONNECTED: $deviceId');
        debugPrint('═══════════════════════════════════════════════════════');
        debugPrint('📱 DEVICE INFO:');
        debugPrint('   Name: ${connectedDevice['deviceName']}');
        debugPrint('   Type: ${connectedDevice['deviceType']}');
        debugPrint('   Battery: ${healthData['device']['battery_percent']}%');
        debugPrint('   RSSI: ${selectedBluetoothDevice['rssi']} dBm');
        debugPrint('   Firmware: ${healthData['device']['firmware_version']}');
        debugPrint('');
        
        debugPrint('💓 VITALS:');
        debugPrint('   Heart Rate: ${vitals['heart_rate']} bpm');
        debugPrint('   HRV: ${vitals['heart_rate_variability']} ms');
        debugPrint('   Blood Oxygen: ${vitals['blood_oxygen']}%');
        debugPrint('   Respiratory Rate: ${vitals['respiratory_rate']} breaths/min');
        debugPrint('   BP: ${vitals['blood_pressure_systolic']}/${vitals['blood_pressure_diastolic']} mmHg');
        debugPrint('   Temperature: ${(vitals['body_temperature'] as double).toStringAsFixed(1)}°C');
        debugPrint('');
        
        debugPrint('🏃 ACTIVITY:');
        debugPrint('   Steps: ${activity['steps']} steps');
        debugPrint('   Distance: ${(activity['distance_km'] as double).toStringAsFixed(2)} km');
        debugPrint('   Floors: ${activity['floors_climbed']} floors');
        debugPrint('   Active Minutes: ${activity['active_minutes']} min');
        debugPrint('   Calories: ${activity['calories_burned']} kcal');
        debugPrint('   Exercise Sessions: ${activity['exercise_sessions']}');
        debugPrint('   Move Goal: ${activity['move_goal_percent']}%');
        debugPrint('   Stand Hours: ${activity['stand_hours']}/12');
        debugPrint('');
        
        debugPrint('😴 SLEEP:');
        debugPrint('   Total Sleep: ${(sleep['total_sleep_hours'] as double).toStringAsFixed(1)} hours');
        debugPrint('   Deep: ${sleep['deep_sleep_minutes']} min');
        debugPrint('   Light: ${sleep['light_sleep_minutes']} min');
        debugPrint('   REM: ${sleep['rem_sleep_minutes']} min');
        debugPrint('   Awake: ${sleep['awake_minutes']} min');
        debugPrint('   Quality Score: ${sleep['sleep_quality_score']}/100');
        debugPrint('   Bedtime: ${sleep['bedtime']}');
        debugPrint('   Wake: ${sleep['wake_time']}');
        debugPrint('');
        
        final nutrition = healthData['nutrition'] as Map<String, dynamic>;
        debugPrint('🍎 NUTRITION:');
        debugPrint('   Water: ${nutrition['water_intake_ml']} ml');
        debugPrint('   Calories: ${nutrition['calories_consumed']} kcal');
        debugPrint('   Protein: ${nutrition['protein_grams']}g');
        debugPrint('   Carbs: ${nutrition['carbs_grams']}g');
        debugPrint('   Fat: ${nutrition['fat_grams']}g');
        debugPrint('   Meals Logged: ${nutrition['meals_logged']}');
        debugPrint('');
        
        final mindfulness = healthData['mindfulness'] as Map<String, dynamic>;
        debugPrint('🧘 MINDFULNESS:');
        debugPrint('   Stress Level: ${mindfulness['stress_level']}/100');
        debugPrint('   Meditation: ${mindfulness['meditation_minutes']} min');
        debugPrint('   Breathing Exercises: ${mindfulness['breathing_exercises']}');
        debugPrint('   Mood Score: ${mindfulness['mood_score']}/10');
        debugPrint('   Mindful Minutes: ${mindfulness['mindful_minutes']} min');
        debugPrint('');
        
        final health = healthData['health'] as Map<String, dynamic>;
        debugPrint('🏥 HEALTH:');
        debugPrint('   VO2 Max: ${(health['vo2_max'] as double).toStringAsFixed(1)} ml/kg/min');
        debugPrint('   Resting HR: ${health['resting_heart_rate']} bpm');
        debugPrint('   Cardio Fitness: ${health['cardio_fitness_level']}');
        debugPrint('   Health Score: ${health['health_score']}/100');
        debugPrint('   BMI: ${(health['bmi'] as double).toStringAsFixed(1)}');
        debugPrint('   Weight: ${(health['weight_kg'] as double).toStringAsFixed(1)} kg');
        debugPrint('═══════════════════════════════════════════════════════');
      }
      
      return Map<String, dynamic>.from(insertedDevice);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ WEARABLE_SIM: DB save failed -> $e');
      }
      rethrow;
    }
  }

  String _buildSaveErrorMessage(Object error) {
    if (error is SocketException) {
      return 'Internet not available. Please check mobile data/Wi-Fi and try again.';
    }

    if (error is ClientException) {
      final msg = error.message.toLowerCase();
      if (msg.contains('failed host lookup') || msg.contains('socketexception')) {
        return 'Cannot reach server (DNS/network issue). Please change network and try again.';
      }
    }

    final msg = error.toString().toLowerCase();
    if (msg.contains('failed host lookup') || msg.contains('socketexception')) {
      return 'Cannot reach server (DNS/network issue). Please change network and try again.';
    }

    return 'Failed to save ASU watch data. Please try again.';
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 320,
      height: 48,
      child: Container(
        decoration: BoxDecoration(
          gradient: AppColors.wearableButtonGradient,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 14,
              offset: const Offset(0, 10),
              spreadRadius: -6,
            ),
          ],
        ),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
          ),
          onPressed: () async {
            final agreed = await showWearablesConsentDialog(context);
            if (agreed != true || !context.mounted) return;

            await showWearablesSearchingDialog(
              context,
              deviceName: null,
              onSimulateConnected: (selectedBluetoothDevice) async {
                if (selectedBluetoothDevice == null) return;
                final selectedName =
                    selectedBluetoothDevice['name']?.toString() ??
                    selectedBluetoothDevice['id']?.toString() ??
                    'Unknown Device';
                if (!_looksLikeWatchDevice(selectedName)) {
                  NotificationService.showError(
                    context,
                    'Please select a watch device only.',
                  );
                  return;
                }

                final connectedDevice = <String, dynamic>{
                  'deviceId': selectedBluetoothDevice['id']?.toString(),
                  'deviceName': selectedName,
                  'deviceType': 'ASU Watch',
                  'connected': true,
                  'battery': ((selectedBluetoothDevice['rssi'] as int?) ?? -60)
                      .clamp(-90, -20)
                      .toInt(),
                };
                
                // Convert RSSI range into a rough battery-like percentage for UI simulation.
                connectedDevice['battery'] =
                    (((connectedDevice['battery'] as int) + 90) * 100 ~/ 70)
                        .clamp(20, 100);

                Map<String, dynamic>? savedRow;
                try {
                  savedRow = await _saveSimulatedWearableData(
                    connectedDevice: connectedDevice,
                    selectedBluetoothDevice: selectedBluetoothDevice,
                  );
                } catch (e) {
                  if (!context.mounted) return;
                  NotificationService.showError(
                    context,
                    _buildSaveErrorMessage(e),
                  );
                  return;
                }

                if (!context.mounted) return;

                if (savedRow == null) {
                  NotificationService.showError(
                    context,
                    'Failed to save ASU watch data. Please try again.',
                  );
                  return;
                }

                connectedDevice['dbId'] = savedRow['id']?.toString();

                onDeviceConnected?.call(connectedDevice);
                NotificationService.show(
                  context,
                  AppStrings.deviceConnected.tr(),
                );
              },
            );
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.add, color: AppColors.white),
              const SizedBox(width: 8),
              Text(
                AppStrings.linkNewWearable.tr(),
                style: const TextStyle(
                  color: AppColors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}