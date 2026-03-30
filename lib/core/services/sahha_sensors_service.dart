import 'dart:io' show Platform;

import 'package:sahha_flutter/sahha_flutter.dart';

class SahhaSensorsService {
  static const List<SahhaSensor> trackedSensors = <SahhaSensor>[
    SahhaSensor.steps,
    SahhaSensor.heart_rate,
    SahhaSensor.exercise,
  ];

  static Future<SahhaSensorStatus> getSensorStatus(
    List<SahhaSensor> sensors,
  ) async {
    final status = await SahhaFlutter.getSensorStatus(sensors);
    return status;
  }

  static Future<SahhaSensorStatus> enableSensors(
    List<SahhaSensor> sensors,
  ) async {
    final status = await SahhaFlutter.enableSensors(sensors);
    return status;
  }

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

  static Future<void> openAppSettings() async {
    SahhaFlutter.openAppSettings();
  }

  static Future<SahhaSensorStatus> checkSensorStatus(
    List<SahhaSensor> sensors,
  ) async {
    try {
      final perSensor = await getIndividualStatuses(sensors);
      return aggregateStatuses(perSensor);
    } catch (_) {
      return SahhaSensorStatus.unavailable;
    }
  }

  static Future<bool> needsHealthConnectSetup(List<SahhaSensor> sensors) async {
    try {
      final status = await checkSensorStatus(sensors);
      if (Platform.isAndroid) {
        return status == SahhaSensorStatus.pending ||
            status == SahhaSensorStatus.disabled;
      }

      return status == SahhaSensorStatus.pending;
    } catch (_) {
      return false;
    }
  }

  static Future<void> openHealthConnectSettings() async {
    try {
      SahhaFlutter.openAppSettings();
    } catch (_) {}
  }
}
