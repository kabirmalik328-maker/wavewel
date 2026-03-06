import 'dart:io' show Platform;

import 'package:sahha_flutter/sahha_flutter.dart';

class SahhaSensorsService {
  // Temporary mitigation: Sleep sensor is excluded because some devices throw
  // NoSuchMethodError inside SleepDataWorker (Health Connect API mismatch).
  // Steps/heart_rate/exercise continue working normally.
  static const List<SahhaSensor> trackedSensors = <SahhaSensor>[
    SahhaSensor.steps,
    SahhaSensor.heart_rate,
    SahhaSensor.exercise,
  ];

  /// Get sensor status for the requested sensors.
  /// Example: await SahhaSensorsService.getSensorStatus([SahhaSensor.steps, SahhaSensor.sleep]);
  static Future<SahhaSensorStatus> getSensorStatus(List<SahhaSensor> sensors) async {
    final status = await SahhaFlutter.getSensorStatus(sensors);
    return status;
  }

  /// Request the platform to enable sensors (always call from a user-initiated button).
  static Future<SahhaSensorStatus> enableSensors(List<SahhaSensor> sensors) async {
    final status = await SahhaFlutter.enableSensors(sensors);
    return status;
  }

  /// Returns per-sensor status map so callers can see exactly which sensor is blocked.
  static Future<Map<SahhaSensor, SahhaSensorStatus>> getIndividualStatuses(
    List<SahhaSensor> sensors,
  ) async {
    final map = <SahhaSensor, SahhaSensorStatus>{};
    for (final sensor in sensors) {
      try {
        final status = await getSensorStatus(<SahhaSensor>[sensor]);
        map[sensor] = status;
      } catch (_) {
        map[sensor] = SahhaSensorStatus.unavailable;
      }
    }
    return map;
  }

  static bool hasAnyEnabled(Map<SahhaSensor, SahhaSensorStatus> statusMap) {
    return statusMap.values.any((s) => s == SahhaSensorStatus.enabled);
  }

  static SahhaSensorStatus aggregateStatuses(
    Map<SahhaSensor, SahhaSensorStatus> statusMap,
  ) {
    if (statusMap.isEmpty) return SahhaSensorStatus.unavailable;

    final statuses = statusMap.values.toList();
    if (statuses.any((s) => s == SahhaSensorStatus.enabled)) {
      return SahhaSensorStatus.enabled;
    }
    if (statuses.any((s) => s == SahhaSensorStatus.pending)) {
      return SahhaSensorStatus.pending;
    }
    if (statuses.every((s) => s == SahhaSensorStatus.unavailable)) {
      return SahhaSensorStatus.unavailable;
    }
    return SahhaSensorStatus.disabled;
  }

  static String sensorName(SahhaSensor sensor) {
    switch (sensor) {
      case SahhaSensor.sleep:
        return 'sleep';
      case SahhaSensor.steps:
        return 'steps';
      case SahhaSensor.heart_rate:
        return 'heart_rate';
      case SahhaSensor.exercise:
        return 'exercise';
      case SahhaSensor.gender:
        return 'gender';
      case SahhaSensor.date_of_birth:
        return 'date_of_birth';
      case SahhaSensor.device_lock:
        return 'device_lock';
      default:
        return sensor.name;
    }
  }

  static String statusesForLog(Map<SahhaSensor, SahhaSensorStatus> statusMap) {
    return statusMap.entries
        .map((e) => '${sensorName(e.key)}=${e.value.name}')
        .join(', ');
  }

  /// Open the application settings page.
  static Future<void> openAppSettings() async {
    SahhaFlutter.openAppSettings();
  }

  /// Check current status for requested sensors and return it.
  /// This uses per-sensor status so one blocked sensor does not incorrectly
  /// mark the whole group as disabled when another tracked sensor is enabled.
  static Future<SahhaSensorStatus> checkSensorStatus(List<SahhaSensor> sensors) async {
    try {
      final perSensor = await getIndividualStatuses(sensors);
      return aggregateStatuses(perSensor);
    } catch (_) {
      return SahhaSensorStatus.unavailable;
    }
  }

  /// On Android, Health Connect may be required. This helper returns true when sensors
  /// are present but permission/setup is likely required (status == pending) or when
  /// the platform is Android and status is disabled.
  static Future<bool> needsHealthConnectSetup(List<SahhaSensor> sensors) async {
    try {
      final status = await checkSensorStatus(sensors);
      if (Platform.isAndroid) {
        return status == SahhaSensorStatus.pending || status == SahhaSensorStatus.disabled;
      }
      // On iOS, pending means the app hasn't requested permission yet — treat as needing setup
      return status == SahhaSensorStatus.pending;
    } catch (_) {
      return false;
    }
  }

  /// Attempts to open Health Connect settings where the user can enable permissions.
  /// Uses the SDK `openAppSettings()` as a fallback if a platform-specific method is not available.
  static Future<void> openHealthConnectSettings() async {
    try {
      // Sahha SDK provides a generic openAppSettings; use it as fallback.
      SahhaFlutter.openAppSettings();
    } catch (_) {
      // Best-effort: nothing else we can do here in pure Dart without platform channels.
    }
  }
}
