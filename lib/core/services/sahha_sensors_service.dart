import 'dart:io' show Platform;

import 'package:sahha_flutter/sahha_flutter.dart';

class SahhaSensorsService {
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

  /// Open the application settings page.
  static Future<void> openAppSettings() async {
    SahhaFlutter.openAppSettings();
  }

  /// Check current status for requested sensors and return it.
  /// This wraps `getSensorStatus` but catches errors and returns `SahhaSensorStatus.unavailable` on failure.
  static Future<SahhaSensorStatus> checkSensorStatus(List<SahhaSensor> sensors) async {
    try {
      return await getSensorStatus(sensors);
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
