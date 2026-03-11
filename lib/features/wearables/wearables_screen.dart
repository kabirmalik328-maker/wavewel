import 'dart:async';

import 'package:afiawellness/features/menu/view/menu_drawer_screen.dart';
import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:afiawellness/core/services/health_data_service.dart';
import 'package:afiawellness/features/profile/view/widgets/delete_confirm_dialog.dart';
import 'package:afiawellness/features/wearables/widgets/animated_wearable_list.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'widgets/link_wearable_button.dart';

import 'widgets/wearables_app_bar.dart';
import '../home/view/widgets/home_bottom_nav_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:afiawellness/core/config/app_routes.dart';
import '../home/viewmodel/home_provider.dart';
import 'package:provider/provider.dart';

class WearablesScreen extends StatelessWidget {
  const WearablesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _WearablesScreenContent();
  }
}

class _WearablesScreenContent extends StatelessWidget {
  const _WearablesScreenContent();

  @override
  Widget build(BuildContext context) {
    return const _WearablesScreenBody();
  }
}

class _WearablesScreenBody extends StatefulWidget {
  const _WearablesScreenBody();

  @override
  State<_WearablesScreenBody> createState() => _WearablesScreenBodyState();
}

class _WearablesScreenBodyState extends State<_WearablesScreenBody> {
  final List<Map<String, dynamic>> _devices = [];
  bool _isLoading = false;
  final Map<String, Timer> _simulationTimers = {};

  @override
  void initState() {
    super.initState();
    _loadSavedDevices();
  }

  @override
  void dispose() {
    for (final timer in _simulationTimers.values) {
      timer.cancel();
    }
    super.dispose();
  }

  Future<void> _loadSavedDevices() async {
    final user = SupabaseService.currentUser;
    if (user == null) return;

    try {
      final rows = await SupabaseService.client
          .from('asu_watch_devices')
          .select(
            'id, bluetooth_device_id, device_name, device_type, vendor, battery_percent, rssi, last_sync, meta',
          )
          .eq('user_id', user.id)
          .order('last_sync', ascending: false)
          .limit(20);

      if (!mounted) return;

      setState(() {
        _devices
          ..clear()
          ..addAll(
            List<Map<String, dynamic>>.from(rows).map((row) {
              final meta = row['meta'] is Map
                ? Map<String, dynamic>.from(row['meta'] as Map)
                  : <String, dynamic>{};
              final battery = row['battery_percent'] is int
                ? row['battery_percent'] as int
                : int.tryParse('${row['battery_percent']}') ??
                  (meta['battery'] is int
                    ? meta['battery'] as int
                    : int.tryParse('${meta['battery']}') ?? 100);
              return <String, dynamic>{
                'dbId': row['id']?.toString(),
              'deviceId': row['bluetooth_device_id']?.toString(),
                'deviceName':
                row['device_name']?.toString() ?? meta['device_name']?.toString() ?? 'ASU Watch',
              'deviceType':
                row['device_type']?.toString() ?? meta['device_type']?.toString() ?? 'ASU Watch',
                'connected': true,
                'battery': battery,
                'lastSync': AppStrings.justNow.tr(),
              };
            }),
          );
      });

      if (kDebugMode) {
        debugPrint('WEARABLE_SIM: loaded ${_devices.length} saved devices');
      }
      
      for (final device in _devices) {
        _startSimulatedDataStream(device);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('WEARABLE_SIM: failed to load saved devices -> $e');
      }
    }
  }

  void _onDeviceConnected(Map<String, dynamic> device) async {
    setState(() {
      _isLoading = true;
    });

final authorized = await HealthDataService().requestPermissions();
    if (!authorized && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Health permissions are strictly needed to fetch genuine watch data.')),
      );
    }

    final user = SupabaseService.currentUser;
    if (user != null) {
      try {
        final deviceId = device['deviceId']?.toString() ?? 'unknown_${DateTime.now().millisecondsSinceEpoch}';
        final deviceName = device['deviceName']?.toString() ?? 'ASU Watch';
        final deviceType = device['deviceType']?.toString() ?? 'ASU Watch';

        final resp = await SupabaseService.client
            .from('asu_watch_devices')
            .upsert({
              'user_id': user.id,
              'bluetooth_device_id': deviceId,
              'device_name': deviceName,
              'device_type': deviceType,
              'battery_percent': 100,
              'rssi': -50,
              'last_sync': DateTime.now().toIso8601String(),
              'meta': {'source': 'simulation'},
            }, onConflict: 'user_id, bluetooth_device_id')
            .select('id')
            .single();

        device['dbId'] = resp['id']?.toString();
      } catch (e) {
        debugPrint('Failed to save device: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to save to database. Have you run the SQL migration?')),
          );
        }
      }
    }

    if (!mounted) return;

    setState(() {
      final incomingId = device['deviceId']?.toString();
      if (incomingId != null && incomingId.isNotEmpty) {
        _devices.removeWhere((d) => d['deviceId']?.toString() == incomingId);
      }
      _devices.insert(0, device);
      _isLoading = false;
    });

    _startSimulatedDataStream(device);
  }

  void _startSimulatedDataStream(Map<String, dynamic> device) {
    
    final dbId = device['dbId']?.toString();
    if (dbId == null) return;
    final user = SupabaseService.currentUser;
    if (user == null) return;

    _simulationTimers[dbId]?.cancel();

_simulationTimers[dbId] = Timer.periodic(const Duration(seconds: 10), (timer) async {
      try {
        final realData = await HealthDataService().fetchLatestData();
        if (realData == null) {
          debugPrint('Health Permissions missing or failed to fetch valid Apple/Google Health Data.');
          return;
        }

        final heartRate = realData['heart_rate'] as double? ?? 0.0;
        final steps = realData['steps'] as int? ?? 0;
        final calories = realData['calories'] as double? ?? 0.0;
        final spo2 = realData['spo2'] as double? ?? 0.0;
        final sleepHours = realData['sleep_hours'] as double? ?? 0.0;

final battery = 100;
        
        final data = {
          'user_id': user.id,
          'device_id': dbId,
          'sampled_at': DateTime.now().toIso8601String(),
          'steps': steps,
          'heart_rate': heartRate,
          'sleep_hours': sleepHours,
          'calories': calories,
          'spo2': spo2,
          'stress_score': 0.0, 
          'battery_percent': battery,
          'payload': {'source': 'os_health_api', 'tick': timer.tick},
        };
        
        debugPrint('\n--- ⌚ REAL-TIME DATA FETCH FROM OS HEALTH ---');
        debugPrint('Device: ${device['deviceName']} (${device['deviceId']})');
        debugPrint('❤️ Heart Rate: $heartRate bpm');
        debugPrint('🏃 Steps: $steps');
        debugPrint('🔥 Calories: ${calories.toStringAsFixed(1)} kcal');
        debugPrint('🩸 SpO2: $spo2%');
        debugPrint('-------------------------------------------\n');

        await SupabaseService.client.from('asu_watch_health_data').insert(data);

if (mounted) {
          setState(() {
            final idx = _devices.indexWhere((d) => d['dbId'] == dbId);
            if (idx != -1) {
              _devices[idx]['lastSync'] = AppStrings.justNow.tr();
              _devices[idx]['connected'] = true;
            }
          });
        }
      } catch (e) {
        debugPrint('Real-time data insert failed: $e');
        if (mounted) {
          setState(() {
            final idx = _devices.indexWhere((d) => d['dbId'] == dbId);
            if (idx != -1) {
              _devices[idx]['connected'] = false;
            }
          });
        }
      }
    });
  }

  void _deleteDevice(int index) async {
    if (index < 0 || index >= _devices.length) return;
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (ctx) => DeleteConfirmDialog(
        title: AppStrings.deleteDevice.tr(),
        message: AppStrings.deleteDeviceConfirm.tr(),
        onDelete: () async {
          
          await Future<void>.delayed(const Duration(milliseconds: 900));
        },
        onCancel: () => Navigator.of(ctx).pop(false),
      ),
    );
    if (shouldDelete != true) return;

    final dbId = _devices[index]['dbId']?.toString();
    if (dbId != null && dbId.isNotEmpty) {
      _simulationTimers[dbId]?.cancel();
      _simulationTimers.remove(dbId);
      try {
        await SupabaseService.client
        .from('asu_watch_devices')
            .delete()
            .eq('id', dbId);
      } catch (e) {
        if (kDebugMode) {
          debugPrint('WEARABLE_SIM: failed to delete DB row -> $e');
        }
      }
    }

    setState(() {
      _devices.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<HomeProvider>(context);
    return SafeArea(
      child: Scaffold(
        appBar: const WearablesAppBar(),
        drawer: const MenuDrawer(),
        backgroundColor: AppColors.backgroundColor,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Center(
              child: LinkWearableButton(onDeviceConnected: _onDeviceConnected, onConnecting: (v) {
                setState(() {
                  _isLoading = v;
                });
              }),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Text(
                AppStrings.yourDevices.tr(),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                  color: AppColors.black,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: AnimatedWearableList(
                devices: _devices,
                onDelete: _deleteDevice,
                isLoading: _isLoading,
              ),
            ),
          ],
        ),
        bottomNavigationBar: HomeBottomNavBar(
          provider: provider,
          onIndexChanged: (index) {
            
            if (index == 0) {
              GoRouter.of(context).push(AppRoutes.profile);
            } else if (index == 1) {
              GoRouter.of(context).push(AppRoutes.home);
            } else if (index == 2) {
              GoRouter.of(context).push(AppRoutes.exercise);
            }
          },
        ),
      ),
    );
  }
}
