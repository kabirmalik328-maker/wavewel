import 'package:afiawellness/shared/services/supabase_service.dart';
import 'package:flutter/foundation.dart';

class WearablesRepository {
  Future<void> removeDuplicateDevices(String userId) async {
    try {
      final rows = await SupabaseService.client
          .from('asu_watch_devices')
          .select('id, bluetooth_device_id, last_sync')
          .eq('user_id', userId)
          .order('last_sync', ascending: false);

      final seenIds = <String>{};
      final duplicateRowIds = <String>[];

      for (final raw in List<Map<String, dynamic>>.from(rows)) {
        final rowId = raw['id']?.toString();
        if (rowId == null || rowId.trim().isEmpty) {
          continue;
        }

        final bluetoothId =
            raw['bluetooth_device_id']?.toString().trim().toLowerCase() ?? '';
        if (bluetoothId.isEmpty) {
          continue;
        }

        if (!seenIds.add(bluetoothId)) {
          duplicateRowIds.add(rowId);
        }
      }

      for (final id in duplicateRowIds) {
        await SupabaseService.client
            .from('asu_watch_devices')
            .delete()
            .eq('id', id)
            .eq('user_id', userId);
      }

      if (kDebugMode && duplicateRowIds.isNotEmpty) {
        debugPrint(
          '[wearables] removed duplicate device rows: ${duplicateRowIds.length}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error removing duplicate wearable devices: $e');
      }
    }
  }

  Future<List<Map<String, dynamic>>> fetchDevices(String userId) async {
    try {
      final rows = await SupabaseService.client
          .from('asu_watch_devices')
          .select(
            'id, bluetooth_device_id, device_name, device_type, vendor, battery_percent, rssi, last_sync, meta',
          )
          .eq('user_id', userId)
          .order('last_sync', ascending: false);
      return List<Map<String, dynamic>>.from(rows);
    } catch (e) {
      if (kDebugMode) debugPrint('Error fetching devices: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>?> upsertDevice(Map<String, dynamic> data) async {
    try {
      final resp = await SupabaseService.client
          .from('asu_watch_devices')
          .upsert(data, onConflict: 'user_id, bluetooth_device_id')
          .select(
            'id, user_id, bluetooth_device_id, device_name, device_type, vendor, battery_percent, rssi, last_sync, meta',
          )
          .single();

      final row = Map<String, dynamic>.from(resp);
      if (kDebugMode) {
        debugPrint('[wearables] repository upsert response: $row');
      }
      return row;
    } catch (e) {
      if (kDebugMode) debugPrint('Error upserting device: $e');
      return null;
    }
  }

  Future<bool> deleteDevice(String dbId) async {
    try {
      await SupabaseService.client
          .from('asu_watch_devices')
          .delete()
          .eq('id', dbId);
      return true;
    } catch (e) {
      if (kDebugMode) debugPrint('Error deleting device: $e');
      return false;
    }
  }

  Future<void> saveHealthData(Map<String, dynamic> data) async {
    try {
      await SupabaseService.client.from('asu_watch_health_data').insert(data);
    } catch (e) {
      if (kDebugMode) debugPrint('Error saving health data: $e');
    }
  }
}
