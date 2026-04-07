import 'dart:async';
import 'package:afiawellness/shared/services/health_data_service.dart';
import 'package:afiawellness/shared/services/supabase_service.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/features/dashboard/view/wearables/repository/wearables_repository.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';

class WearablesViewModel with ChangeNotifier {
  final WearablesRepository repository;

  WearablesViewModel({required this.repository});

  final List<Map<String, dynamic>> _devices = [];
  bool _isLoading = false;
  final Map<String, Timer> _simulationTimers = {};

  String _normalizedDeviceId(String? raw) {
    if (raw == null) return '';
    return raw.trim().toLowerCase();
  }

  List<Map<String, dynamic>> get devices => _devices;
  bool get isLoading => _isLoading;

  String _formatLastSync(String? isoTimestamp) {
    if (isoTimestamp == null || isoTimestamp.trim().isEmpty) {
      return AppStrings.justNow.tr();
    }

    final parsed = DateTime.tryParse(isoTimestamp);
    if (parsed == null) {
      return AppStrings.justNow.tr();
    }

    final diff = DateTime.now().difference(parsed.toLocal());
    if (diff.inMinutes < 1) {
      return AppStrings.justNow.tr();
    }
    if (diff.inMinutes < 60) {
      return AppStrings.minutesAgo.tr(args: [diff.inMinutes.toString()]);
    }
    if (diff.inHours < 24) {
      return AppStrings.hoursAgoShort.tr(args: [diff.inHours.toString()]);
    }
    return AppStrings.daysAgoShort.tr(args: [diff.inDays.toString()]);
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  Future<void> loadDevices() async {
    final user = SupabaseService.currentUser;
    if (user == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      await repository.removeDuplicateDevices(user.id);
      final rows = await repository.fetchDevices(user.id);
      final seenDeviceIds = <String>{};

      _devices.clear();
      for (final row in rows) {
        final meta = row['meta'] is Map
            ? Map<String, dynamic>.from(row['meta'] as Map)
            : <String, dynamic>{};
        final bluetoothId =
            row['bluetooth_device_id']?.toString() ??
            meta['bluetooth_device_id']?.toString() ??
            '';
        final normalizedId = _normalizedDeviceId(bluetoothId);
        if (normalizedId.isNotEmpty && seenDeviceIds.contains(normalizedId)) {
          continue;
        }
        if (normalizedId.isNotEmpty) {
          seenDeviceIds.add(normalizedId);
        }
        final battery = row['battery_percent'] is int
            ? row['battery_percent'] as int
            : int.tryParse('${row['battery_percent']}') ??
                  (meta['battery'] is int ? meta['battery'] as int : 100);

        final resolvedName =
            row['device_name']?.toString() ??
            meta['device_name']?.toString() ??
            (bluetoothId.isNotEmpty ? bluetoothId : 'Device');

        final resolvedType =
            row['device_type']?.toString() ??
            meta['device_type']?.toString() ??
            '';

        _devices.add({
          'dbId': row['id']?.toString(),
          'deviceId': bluetoothId,
          'deviceName': resolvedName,
          'deviceType': resolvedType,
          'connected': true,
          'battery': battery,
          'lastSync': _formatLastSync(row['last_sync']?.toString()),
        });
      }

      for (final device in _devices) {
        await startSimulatedDataStream(device);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> startSimulatedDataStream(Map<String, dynamic> device) async {
    final dbId = device['dbId']?.toString();
    if (dbId == null) return;
    final user = SupabaseService.currentUser;
    if (user == null) return;

    // Temporary Android safety guard: avoid native Health Connect read path
    // that can crash with "Binding to service failed" on some devices.
    if (defaultTargetPlatform == TargetPlatform.android) {
      if (kDebugMode) {
        debugPrint(
          '⏭ [wearables] Android health polling disabled for stability (device $dbId)',
        );
      }
      return;
    }

    final canReadHealth = await HealthDataService().canReadHealthData();
    if (!canReadHealth) {
      if (kDebugMode) {
        debugPrint(
          '⏭ [wearables] skipping health stream for device $dbId: permissions/Health Connect unavailable',
        );
      }
      return;
    }

    _simulationTimers[dbId]?.cancel();

    _simulationTimers[dbId] = Timer.periodic(const Duration(seconds: 10), (
      timer,
    ) async {
      try {
        debugPrint(
          'â± [wearables] fetching health data (device $dbId) tick=${timer.tick}',
        );

        final realData = await HealthDataService().fetchLatestData();

        if (realData == null) {
          debugPrint(
            'âŒ [wearables] no health data received for device $dbId',
          );
          return;
        }

        debugPrint(
          'âœ… [wearables] got health data for device $dbId: $realData',
        );

        final data = {
          'user_id': user.id,
          'device_id': dbId,
          'sampled_at': DateTime.now().toIso8601String(),
          'steps': realData['steps'] as int? ?? 0,
          'heart_rate': realData['heart_rate'] as double? ?? 0.0,
          'sleep_hours': realData['sleep_hours'] as double? ?? 0.0,
          'calories': realData['calories'] as double? ?? 0.0,
          'spo2': realData['spo2'] as double? ?? 0.0,
          'stress_score': 0.0,
          'battery_percent': 100,
          'payload': {'source': 'os_health_api', 'tick': timer.tick},
        };

        debugPrint(
          'ðŸ“¦ [wearables] processed payload for device $dbId: $data',
        );

        await repository.saveHealthData(data);

        final idx = _devices.indexWhere((d) => d['dbId'] == dbId);
        if (idx != -1) {
          _devices[idx]['lastSync'] = AppStrings.justNow.tr();
          _devices[idx]['connected'] = true;
          notifyListeners();
        }
      } catch (e, st) {
        debugPrint(
          'âŒ [wearables] error while fetching/saving data for device $dbId: $e',
        );
        debugPrintStack(stackTrace: st);

        final idx = _devices.indexWhere((d) => d['dbId'] == dbId);
        if (idx != -1) {
          _devices[idx]['connected'] = false;
          notifyListeners();
        }
      }
    });
  }

  Future<void> addDevice(Map<String, dynamic> device) async {
    final user = SupabaseService.currentUser;
    if (user == null) return;

    final dbId = device['dbId']?.toString();
    if (dbId == null) return;

    final incomingId = _normalizedDeviceId(device['deviceId']?.toString());
    if (incomingId.isNotEmpty) {
      _devices.removeWhere(
        (d) => _normalizedDeviceId(d['deviceId']?.toString()) == incomingId,
      );
    }
    _devices.insert(0, device);
    notifyListeners();

    await startSimulatedDataStream(device);
  }

  Future<bool> deleteDevice(int index) async {
    if (index < 0 || index >= _devices.length) return false;
    final dbId = _devices[index]['dbId']?.toString();
    if (dbId != null) {
      _simulationTimers[dbId]?.cancel();
      _simulationTimers.remove(dbId);
      final ok = await repository.deleteDevice(dbId);
      if (ok) {
        _devices.removeAt(index);
        notifyListeners();
        return true;
      }
    }
    return false;
  }

  @override
  void dispose() {
    for (final timer in _simulationTimers.values) {
      timer.cancel();
    }
    super.dispose();
  }
}
