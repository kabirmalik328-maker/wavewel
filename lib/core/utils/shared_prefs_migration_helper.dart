import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefsMigrationHelper {
  // Increase this when you need to force a one-time migration on app updates.
  static const int _currentSchemaVersion = 4;
  static const String _schemaVersionKey = 'prefs_schema_version';

  static Future<void> runMigrationsOnStartup() async {
    final prefs = await SharedPreferences.getInstance();
    final savedVersion = prefs.getInt(_schemaVersionKey) ?? 0;

    if (savedVersion >= _currentSchemaVersion) {
      return;
    }

    if (kDebugMode) {
      debugPrint(
        'Running SharedPreferences migration: $savedVersion -> $_currentSchemaVersion',
      );
    }

    if (savedVersion < 1) {
      await _migrateToV1(prefs);
    }

    if (savedVersion < 2) {
      await _migrateToV2(prefs);
    }

    if (savedVersion < 3) {
      await _migrateToV3(prefs);
    }

    if (savedVersion < 4) {
      await _migrateToV4(prefs);
    }

    await prefs.setInt(_schemaVersionKey, _currentSchemaVersion);
  }

  static Future<void> _migrateToV1(SharedPreferences prefs) async {
    const keysToRemove = <String>{
      'last_app_route',
      'last_auth_route',
      'return_after_loading',
      'sahha_permission_dialog_shown',
      'notification_permission_prompted',
      'seen_notification_ids',
      'seen_notification_event_keys',
      'android_health_permission_granted',
    };

    for (final key in keysToRemove) {
      await prefs.remove(key);
    }

    await _removeByPrefixes(
      prefs,
      const <String>[
        'pending_relatives_',
        'wearable_setup_complete_',
        'sahha_prompt_shown_',
      ],
    );
  }

  static Future<void> _migrateToV2(SharedPreferences prefs) async {
    const keysToRemove = <String>{
      'biometric_device_id',
      'wearable_device_id',
      'wearable_device_ids',
      'connected_device_id',
    };

    for (final key in keysToRemove) {
      await prefs.remove(key);
    }

    await _removeByPrefixes(
      prefs,
      const <String>[
        'wearable_device_id_',
        'wearable_device_ids_',
        'connected_device_id_',
      ],
    );
  }

  static Future<void> _migrateToV3(SharedPreferences prefs) async {
    const keysToRemove = <String>{
      'sahha_permission_dialog_shown',
      'wearable_device_id',
      'wearable_device_ids',
      'connected_device_id',
    };

    for (final key in keysToRemove) {
      await prefs.remove(key);
    }

    await _removeByPrefixes(
      prefs,
      const <String>[
        'wearable_device_id_',
        'wearable_device_ids_',
        'connected_device_id_',
      ],
    );
  }

  static Future<void> _migrateToV4(SharedPreferences prefs) async {
    const keysToRemove = <String>{
      'connected_device_id',
      'connected_device_name',
      'connected_device_type',
      'last_connected_device_id',
      'last_connected_bluetooth_device_id',
      'paired_bluetooth_devices',
      'wearable_device_cache',
      'wearable_device_id',
      'wearable_device_ids',
    };

    for (final key in keysToRemove) {
      await prefs.remove(key);
    }

    await _removeByPrefixes(
      prefs,
      const <String>[
        'connected_device_id_',
        'connected_device_',
        'last_connected_device_',
        'paired_device_',
        'paired_bluetooth_',
        'bluetooth_device_cache_',
        'wearable_device_id_',
        'wearable_device_ids_',
      ],
    );
  }

  static Future<void> _removeByPrefixes(
    SharedPreferences prefs,
    List<String> prefixes,
  ) async {
    final keys = prefs.getKeys();
    for (final key in keys) {
      for (final prefix in prefixes) {
        if (key.startsWith(prefix)) {
          await prefs.remove(key);
          break;
        }
      }
    }
  }
}
