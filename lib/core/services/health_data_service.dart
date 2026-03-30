import 'package:flutter/foundation.dart';
import 'package:health/health.dart';
import 'package:permission_handler/permission_handler.dart';

class HealthDataService {
  static final HealthDataService _instance = HealthDataService._internal();

  factory HealthDataService() {
    return _instance;
  }

  HealthDataService._internal();

  final Health _health = Health();
  bool _isConfigured = false;

  static final types = [
    // Exclude STEPS from combined read path because some Health Connect platform versions
    // may crash with NoSuchMethodError for StepsRecord.getStartZoneOffset().
    // We will get step count via a safer method if available, else fallback.
    HealthDataType.HEART_RATE,
    HealthDataType.SLEEP_ASLEEP,
    HealthDataType.SLEEP_AWAKE,
    HealthDataType.ACTIVE_ENERGY_BURNED,
    HealthDataType.BLOOD_OXYGEN,
  ];

  static final permissions = types.map((e) => HealthDataAccess.READ).toList();

  Future<void> _configure() async {
    if (_isConfigured) return;
    _health.configure();
    _isConfigured = true;
  }

  Future<bool> requestPermissions() async {
    await _configure();

    if (defaultTargetPlatform == TargetPlatform.android) {
      final status = await Permission.activityRecognition.request();
      if (status.isPermanentlyDenied) {
        debugPrint('Activity Recognition permanently denied');
      }
    }

    try {
      final hasPermissions =
          await _health.hasPermissions(types, permissions: permissions) ??
          false;
      if (!hasPermissions) {
        final granted = await _health.requestAuthorization(
          types,
          permissions: permissions,
        );
        return granted;
      }
      return true;
    } catch (e) {
      debugPrint('Error requesting health permissions: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>?> fetchLatestData() async {
    await _configure();
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(hours: 24));
    final midnight = DateTime(now.year, now.month, now.day);

    try {
      final hasPermissions =
          await _health.hasPermissions(types, permissions: permissions) ??
          false;
      if (!hasPermissions) {
        final authorized = await _health.requestAuthorization(
          types,
          permissions: permissions,
        );
        if (!authorized) return null;
      }

      final List<HealthDataPoint> healthData = await _health
          .getHealthDataFromTypes(
            types: types,
            startTime: yesterday,
            endTime: now,
          );

      int totalStepsToday = 0;
      try {
        totalStepsToday =
            await _health.getTotalStepsInInterval(midnight, now) ?? 0;
      } catch (e) {
        debugPrint(
          'Health: failed to get total steps due to platform compatibility issue: $e',
        );
        totalStepsToday = 0;
      }

      healthData.sort((a, b) => b.dateTo.compareTo(a.dateTo));

      double? latestHeartRate;
      double? latestCalories;
      double? latestSpO2;
      double sleepHours = 0.0;

      for (var point in healthData) {
        if (point.type == HealthDataType.HEART_RATE &&
            latestHeartRate == null) {
          latestHeartRate = double.tryParse(point.value.toString());
        } else if (point.type == HealthDataType.ACTIVE_ENERGY_BURNED &&
            latestCalories == null) {
          latestCalories = double.tryParse(point.value.toString());
        } else if (point.type == HealthDataType.BLOOD_OXYGEN &&
            latestSpO2 == null) {
          latestSpO2 = double.tryParse(point.value.toString());
        } else if (point.type == HealthDataType.SLEEP_ASLEEP) {
          sleepHours +=
              point.dateTo.difference(point.dateFrom).inMinutes / 60.0;
        }
      }

      return {
        'steps': totalStepsToday,
        'heart_rate': latestHeartRate,
        'calories': latestCalories,
        'spo2': latestSpO2 != null ? (latestSpO2 * 100).roundToDouble() : null,
        'sleep_hours': sleepHours > 0 ? sleepHours : null,
      };
    } catch (e) {
      debugPrint('Error fetching health data: $e');
      return null;
    }
  }
}
