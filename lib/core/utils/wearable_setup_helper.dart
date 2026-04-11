import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../shared/services/health_data_service.dart';
import '../../shared/services/supabase_service.dart';
import '../../shared/services/wearable_bluetooth_service.dart';
import '../../shared/services/sahha_service.dart';

class WearableSetupHelper {
  static String _key(String userId) => 'wearable_setup_complete_$userId';

  static Future<bool> _hasLinkedDeviceInDatabase(String userId) async {
    final rows = await SupabaseService.client
        .from('asu_watch_devices')
        .select('id')
        .eq('user_id', userId)
        .limit(1);

    return rows.isNotEmpty;
  }

  static Future<bool> isSetupComplete(
    String userId, {
    bool allowNativePermissionCheck = true,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_key(userId)) == true) {
      return true;
    }

    try {
      final hasLinkedDevice = await _hasLinkedDeviceInDatabase(userId);
      if (!hasLinkedDevice) {
        return false;
      }

      final healthService = HealthDataService();
      final hasPermissions =
          !allowNativePermissionCheck &&
              defaultTargetPlatform == TargetPlatform.android
          ? await healthService.hasCachedAndroidPermissionGrant()
          : await healthService.hasPermissions();

      if (hasPermissions) {
        final scanEnvironment = await WearableBluetoothService.instance
            .ensureScanEnvironment(
              requestPermissions: false,
              attemptTurnOn: false,
            );
        if (kDebugMode && !scanEnvironment.isReady) {
          debugPrint(
            '[wearables-setup] setup complete with non-blocking bluetooth issue: ${scanEnvironment.issue}',
          );
        }

        await markSetupComplete(userId);
        return true;
      }
    } catch (_) {}

    return false;
  }

  static Future<void> markSetupComplete(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key(userId), true);
  }

  static Future<Map<String, dynamic>> setupDiagnostics(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final savedFlag = prefs.getBool(_key(userId)) == true;

    bool hasLinkedDevice = false;
    bool hasHealthPermissions = false;
    WearableScanIssue scanIssue = WearableScanIssue.none;

    try {
      hasLinkedDevice = await _hasLinkedDeviceInDatabase(userId);
    } catch (_) {}

    try {
      hasHealthPermissions = await HealthDataService().hasPermissions();
    } catch (_) {}

    try {
      final environment = await WearableBluetoothService.instance
          .ensureScanEnvironment(
            requestPermissions: false,
            attemptTurnOn: false,
          );
      scanIssue = environment.issue;
    } catch (_) {}

    bool isSahhaAuthenticated = false;
    try {
      isSahhaAuthenticated = await SahhaDataService.isAuthenticated();
    } catch (_) {}

    return <String, dynamic>{
      'savedSetupFlag': savedFlag,
      'hasLinkedDevice': hasLinkedDevice,
      'hasHealthPermissions': hasHealthPermissions,
      'isSahhaAuthenticated': isSahhaAuthenticated,
      'scanIssue': scanIssue.name,
    };
  }
}
