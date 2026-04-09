import 'dart:async';

import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/features/dashboard/view/wearables/repository/wearables_repository.dart';
import 'package:afiawellness/shared/services/health_data_service.dart';
import 'package:afiawellness/shared/services/supabase_service.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class WearablesViewModel with ChangeNotifier {
  final WearablesRepository repository;

  WearablesViewModel({required this.repository});

  final List<Map<String, dynamic>> _devices = [];
  bool _isLoading = false;
  final Map<String, Timer> _simulationTimers = {};
  Timer? _statusRefreshTimer;
  StreamSubscription<BluetoothAdapterState>? _bluetoothAdapterSub;
  bool _isBluetoothAdapterOn = true;

  static const MethodChannel _bluetoothChannel = MethodChannel(
    'afiawellness/bluetooth',
  );
  static const Duration _statusRefreshInterval = Duration(seconds: 30);
  static const Duration _recentSyncWindow = Duration(minutes: 8);

  String _normalizedDeviceId(String? raw) {
    if (raw == null) return '';
    return raw.trim().toLowerCase();
  }

  List<Map<String, dynamic>> get devices => _devices;
  bool get isLoading => _isLoading;

  String _formatLastSync(String? isoTimestamp) {
    if (isoTimestamp == null || isoTimestamp.trim().isEmpty) {
      return AppStrings.unknown.tr();
    }

    final parsed = DateTime.tryParse(isoTimestamp);
    if (parsed == null) {
      return AppStrings.unknown.tr();
    }

    final diff = DateTime.now().difference(parsed.toLocal());
    if (diff.isNegative || diff.inMinutes < 1) {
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

  String? _normalizedIso(dynamic raw) {
    final value = raw?.toString().trim();
    if (value == null || value.isEmpty) {
      return null;
    }
    return value;
  }

  int? _parseBatteryPercent(dynamic primary, [dynamic fallback]) {
    int? parse(dynamic value) {
      if (value == null) return null;
      if (value is int) return value;
      if (value is num) return value.round();
      return int.tryParse(value.toString());
    }

    final parsed = parse(primary) ?? parse(fallback);
    if (parsed == null) return null;
    if (parsed < 0) return 0;
    if (parsed > 100) return 100;
    return parsed;
  }

  int _estimateBatteryPercent(dynamic rawRssi) {
    final parsed = int.tryParse(rawRssi?.toString() ?? '');
    if (parsed == null) return 85;
    if (parsed >= -55) return 96;
    if (parsed >= -65) return 90;
    if (parsed >= -75) return 82;
    if (parsed >= -85) return 72;
    return 60;
  }

  int _resolveBatteryPercent({
    dynamic primary,
    dynamic fallback,
    dynamic rawRssi,
  }) {
    return _parseBatteryPercent(primary, fallback) ??
        _estimateBatteryPercent(rawRssi);
  }

  bool _hasLiveSignal(dynamic rawRssi) {
    if (rawRssi == null) return false;
    final parsed = int.tryParse(rawRssi.toString());
    if (parsed == null) return false;
    if (parsed == 0) return false;
    if (parsed <= -95) return false;
    return true;
  }

  int? _applyBatteryDecay(int? baseBattery, String? isoTimestamp) {
    if (baseBattery == null) return null;
    if (isoTimestamp == null || isoTimestamp.isEmpty) return baseBattery;
    final parsed = DateTime.tryParse(isoTimestamp);
    if (parsed == null) return baseBattery;

    final diff = DateTime.now().difference(parsed.toLocal());
    if (diff.isNegative) return baseBattery;

    final decay = diff.inMinutes ~/ 20;
    final adjusted = baseBattery - decay;
    if (adjusted < 0) return 0;
    if (adjusted > 100) return 100;
    return adjusted;
  }

  bool _isRecentlySynced(String? isoTimestamp) {
    if (isoTimestamp == null || isoTimestamp.isEmpty) {
      return false;
    }

    final parsed = DateTime.tryParse(isoTimestamp);
    if (parsed == null) {
      return false;
    }

    final diff = DateTime.now().difference(parsed.toLocal());
    if (diff.isNegative) {
      return true;
    }

    return diff <= _recentSyncWindow;
  }

  bool _computeConnectedState({
    required dynamic rawRssi,
    required String? lastSyncIso,
  }) {
    if (!_isBluetoothAdapterOn) return false;
    if (_hasLiveSignal(rawRssi)) return true;
    return _isRecentlySynced(lastSyncIso);
  }

  Map<String, dynamic>? _resolveDeviceRow({
    required Map<String, dynamic> device,
    required Map<String, Map<String, dynamic>> rowsByDbId,
    required Map<String, Map<String, dynamic>> rowsByNormalizedDeviceId,
  }) {
    final dbId = device['dbId']?.toString();
    if (dbId != null && dbId.isNotEmpty && rowsByDbId.containsKey(dbId)) {
      return rowsByDbId[dbId];
    }

    final normalizedId = _normalizedDeviceId(device['deviceId']?.toString());
    if (normalizedId.isNotEmpty &&
        rowsByNormalizedDeviceId.containsKey(normalizedId)) {
      return rowsByNormalizedDeviceId[normalizedId];
    }

    return null;
  }

  bool _recomputeDynamicStatuses({bool notify = true}) {
    var changed = false;

    for (final device in _devices) {
      final lastSyncIso = _normalizedIso(device['lastSyncIso']);
      final rawRssi = device['rssi'];
      final baseBattery = _resolveBatteryPercent(
        primary: device['batteryRaw'],
        fallback: device['battery'],
        rawRssi: rawRssi,
      );

      final battery = _applyBatteryDecay(baseBattery, lastSyncIso);
      final connected = _computeConnectedState(
        rawRssi: rawRssi,
        lastSyncIso: lastSyncIso,
      );
      final lastSyncLabel = _formatLastSync(lastSyncIso);

      if (device['battery'] != battery) {
        device['battery'] = battery;
        changed = true;
      }

      if (device['connected'] != connected) {
        device['connected'] = connected;
        changed = true;
      }

      if (device['lastSync'] != lastSyncLabel) {
        device['lastSync'] = lastSyncLabel;
        changed = true;
      }
    }

    if (changed && notify) {
      notifyListeners();
    }

    return changed;
  }

  Future<void> _syncBluetoothAdapterState({bool notify = false}) async {
    try {
      final state = await FlutterBluePlus.adapterState.first.timeout(
        const Duration(seconds: 2),
        onTimeout: () =>
            _isBluetoothAdapterOn
            ? BluetoothAdapterState.on
            : BluetoothAdapterState.off,
      );

      final nextIsOn = state == BluetoothAdapterState.on;
      if (_isBluetoothAdapterOn == nextIsOn) {
        return;
      }

      _isBluetoothAdapterOn = nextIsOn;
      final changed = _recomputeDynamicStatuses(notify: false);
      if (changed || notify) {
        notifyListeners();
      }
    } catch (_) {
      // Keep previous adapter state when the platform call is unavailable.
    }
  }

  void _ensureDynamicStatusTracking() {
    unawaited(_syncBluetoothAdapterState());

    _statusRefreshTimer ??= Timer.periodic(_statusRefreshInterval, (_) {
      unawaited(_refreshDeviceStatusesSilently());
    });

    _bluetoothAdapterSub ??= FlutterBluePlus.adapterState.listen((state) {
      final nextIsOn = state == BluetoothAdapterState.on;
      if (_isBluetoothAdapterOn == nextIsOn) return;

      _isBluetoothAdapterOn = nextIsOn;
      _recomputeDynamicStatuses();
    });
  }

  Future<void> _refreshDeviceStatusesSilently() async {
    await _syncBluetoothAdapterState();

    final user = SupabaseService.currentUser;
    if (_devices.isEmpty) {
      return;
    }

    if (user == null) {
      final changed = _recomputeDynamicStatuses(notify: false);
      if (changed) {
        notifyListeners();
      }
      return;
    }

    try {
      final rows = await repository.fetchDevices(user.id);
      final rowsByDbId = <String, Map<String, dynamic>>{};
      final rowsByNormalizedDeviceId = <String, Map<String, dynamic>>{};

      for (final row in rows) {
        final dbId = row['id']?.toString();
        if (dbId != null && dbId.isNotEmpty) {
          rowsByDbId[dbId] = row;
        }

        final meta = row['meta'] is Map
            ? Map<String, dynamic>.from(row['meta'] as Map)
            : <String, dynamic>{};
        final rawDeviceId =
            row['bluetooth_device_id']?.toString() ??
            meta['bluetooth_device_id']?.toString();
        final normalizedId = _normalizedDeviceId(rawDeviceId);
        if (normalizedId.isNotEmpty) {
          rowsByNormalizedDeviceId[normalizedId] = row;
        }
      }

      var modelChanged = false;

      for (final device in _devices) {
        final row = _resolveDeviceRow(
          device: device,
          rowsByDbId: rowsByDbId,
          rowsByNormalizedDeviceId: rowsByNormalizedDeviceId,
        );
        if (row == null) continue;

        final meta = row['meta'] is Map
            ? Map<String, dynamic>.from(row['meta'] as Map)
            : <String, dynamic>{};

        final rawBattery = row['battery_percent'] ?? meta['battery'];
        final rawRssi = row['rssi'] ?? meta['rssi'];
        final rawLastSync = _normalizedIso(row['last_sync']) ??
            _normalizedIso(meta['last_sync']) ??
            _normalizedIso(device['lastSyncIso']);

        final batteryRaw = _resolveBatteryPercent(
          primary: rawBattery,
          fallback: device['batteryRaw'] ?? device['battery'],
          rawRssi: rawRssi,
        );

        if (device['batteryRaw'] != batteryRaw) {
          device['batteryRaw'] = batteryRaw;
          modelChanged = true;
        }

        if (device['rssi'] != rawRssi) {
          device['rssi'] = rawRssi;
          modelChanged = true;
        }

        if (device['lastSyncIso'] != rawLastSync) {
          device['lastSyncIso'] = rawLastSync;
          modelChanged = true;
        }
      }

      final statusChanged = _recomputeDynamicStatuses(notify: false);
      if (modelChanged || statusChanged) {
        notifyListeners();
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[wearables] silent status refresh failed: $e');
      }

      final changed = _recomputeDynamicStatuses(notify: false);
      if (changed) {
        notifyListeners();
      }
    }
  }

  Future<bool> sendConnectedWearableMessage({
    required String deviceId,
    required String deviceName,
  }) async {
    if (defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }

    final trimmedId = deviceId.trim();
    final trimmedName = deviceName.trim();
    final label = trimmedName.isNotEmpty
        ? trimmedName
        : (trimmedId.isNotEmpty ? trimmedId : AppStrings.devices.tr());

    try {
      final sent = await _bluetoothChannel.invokeMethod<bool>(
        'notifyConnectedWearable',
        <String, dynamic>{
          'deviceId': trimmedId,
          'deviceName': trimmedName,
          'title': AppStrings.deviceConnected.tr(),
          'message': '${AppStrings.deviceConnected.tr()}: $label',
        },
      );

      return sent == true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to dispatch wearable message: $e');
      }
      return false;
    }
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
        final lastSyncIso =
            _normalizedIso(row['last_sync']) ?? _normalizedIso(meta['last_sync']);
        final rawRssi = row['rssi'] ?? meta['rssi'];
        final batteryRaw = _resolveBatteryPercent(
          primary: row['battery_percent'],
          fallback: meta['battery'],
          rawRssi: rawRssi,
        );
        final battery = _applyBatteryDecay(batteryRaw, lastSyncIso);
        final connected = _computeConnectedState(
          rawRssi: rawRssi,
          lastSyncIso: lastSyncIso,
        );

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
          'connected': connected,
          'batteryRaw': batteryRaw,
          'battery': battery,
          'rssi': rawRssi,
          'lastSyncIso': lastSyncIso,
          'lastSync': _formatLastSync(lastSyncIso),
        });
      }

      _ensureDynamicStatusTracking();
      _recomputeDynamicStatuses(notify: false);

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
          'battery_percent': _resolveBatteryPercent(
            primary: device['batteryRaw'],
            fallback: device['battery'],
            rawRssi: device['rssi'],
          ),
          'payload': {'source': 'os_health_api', 'tick': timer.tick},
        };

        debugPrint(
          'ðŸ“¦ [wearables] processed payload for device $dbId: $data',
        );

        await repository.saveHealthData(data);

        final idx = _devices.indexWhere((d) => d['dbId'] == dbId);
        if (idx != -1) {
          final nowIso = DateTime.now().toIso8601String();
          final currentBattery = _resolveBatteryPercent(
            primary: _devices[idx]['batteryRaw'],
            fallback: _devices[idx]['battery'],
            rawRssi: _devices[idx]['rssi'],
          );
          final int? nextBatteryRaw = currentBattery == null
              ? null
              : (currentBattery > 0 ? currentBattery - 1 : 0);

          _devices[idx]['batteryRaw'] = nextBatteryRaw;
          _devices[idx]['lastSyncIso'] = nowIso;
          _devices[idx]['lastSync'] = _formatLastSync(nowIso);
          _devices[idx]['connected'] = _computeConnectedState(
            rawRssi: _devices[idx]['rssi'],
            lastSyncIso: nowIso,
          );
          _devices[idx]['battery'] = _applyBatteryDecay(
            nextBatteryRaw,
            nowIso,
          );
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

    final normalizedDevice = Map<String, dynamic>.from(device);
    final nowIso = DateTime.now().toIso8601String();
    final lastSyncIso = _normalizedIso(normalizedDevice['lastSyncIso']) ?? nowIso;
    final batteryRaw = _resolveBatteryPercent(
      primary: normalizedDevice['batteryRaw'],
      fallback: normalizedDevice['battery'],
      rawRssi: normalizedDevice['rssi'],
    );

    normalizedDevice['batteryRaw'] = batteryRaw;
    normalizedDevice['lastSyncIso'] = lastSyncIso;
    normalizedDevice['lastSync'] = _formatLastSync(lastSyncIso);
    normalizedDevice['connected'] = _computeConnectedState(
      rawRssi: normalizedDevice['rssi'],
      lastSyncIso: lastSyncIso,
    );
    normalizedDevice['battery'] = _applyBatteryDecay(batteryRaw, lastSyncIso);

    final incomingId = _normalizedDeviceId(device['deviceId']?.toString());
    if (incomingId.isNotEmpty) {
      _devices.removeWhere(
        (d) => _normalizedDeviceId(d['deviceId']?.toString()) == incomingId,
      );
    }

    _devices.insert(0, normalizedDevice);
    _ensureDynamicStatusTracking();
    _recomputeDynamicStatuses(notify: false);
    notifyListeners();

    await startSimulatedDataStream(normalizedDevice);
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
    _statusRefreshTimer?.cancel();
    _bluetoothAdapterSub?.cancel();
    super.dispose();
  }
}
