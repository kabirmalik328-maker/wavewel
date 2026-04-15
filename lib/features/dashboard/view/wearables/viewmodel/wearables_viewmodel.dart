import 'dart:async';

import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/features/dashboard/view/wearables/repository/wearables_repository.dart';
import 'package:afiawellness/shared/services/health_data_service.dart';
import 'package:afiawellness/shared/services/supabase_service.dart';
import 'package:afiawellness/shared/services/wearable_bluetooth_service.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class WearablesViewModel with ChangeNotifier {
  final WearablesRepository repository;
  final WearableBluetoothService _bluetoothService =
      WearableBluetoothService.instance;

  WearablesViewModel({required this.repository}) {
    unawaited(_syncBluetoothAdapterState(notify: false));
  }

  final List<Map<String, dynamic>> _devices = [];
  bool _isLoading = false;
  final Map<String, Timer> _simulationTimers = {};
  Timer? _statusRefreshTimer;
  Timer? _presenceScanTimer;
  StreamSubscription<BluetoothAdapterState>? _bluetoothAdapterSub;
  StreamSubscription<List<ScanResult>>? _presenceScanResultsSub;
  bool _isBluetoothAdapterOn = false;
  bool _presenceScanInFlight = false;
  final Set<String> _liveConnectedDeviceIds = <String>{};
  final Map<String, int> _liveBatteryByDeviceId = <String, int>{};
  final Map<String, DateTime> _lastBatteryReadAt = <String, DateTime>{};
  final Map<String, DateTime> _lastSeenByDeviceId = <String, DateTime>{};
  final Map<String, StreamSubscription<BluetoothConnectionState>>
  _connectionStateSubscriptions =
      <String, StreamSubscription<BluetoothConnectionState>>{};
  final Map<String, StreamSubscription<int?>> _batterySubscriptions =
      <String, StreamSubscription<int?>>{};

  static const MethodChannel _bluetoothChannel = MethodChannel(
    'afiawellness/bluetooth',
  );
  static const Duration _statusRefreshInterval = Duration(seconds: 3);
  static const Duration _presenceScanInterval = Duration(seconds: 6);
  static const Duration _presenceScanTimeout = Duration(seconds: 4);
  static const Duration _presenceSeenWindow = Duration(seconds: 14);
  static const Duration _liveBatteryRefreshInterval = Duration(seconds: 6);
  static const Duration _recentSyncWindow = Duration(minutes: 8);

  String _normalizedDeviceId(String? raw) {
    if (raw == null) return '';
    return raw.trim().toLowerCase();
  }

  Map<String, dynamic>? _deviceByNormalizedId(String normalizedId) {
    for (final device in _devices) {
      if (_normalizedDeviceId(device['deviceId']?.toString()) == normalizedId) {
        return device;
      }
    }
    return null;
  }

  bool _applyConnectionState(String normalizedDeviceId, bool connected) {
    var changed = false;

    final target = _deviceByNormalizedId(normalizedDeviceId);
    final wasConnected = target != null && target['connected'] == true;

    if (connected) {
      if (_liveConnectedDeviceIds.add(normalizedDeviceId)) {
        changed = true;
      }
    } else if (_liveConnectedDeviceIds.remove(normalizedDeviceId)) {
      changed = true;
    }

    if (target != null && target['connected'] != connected) {
      target['connected'] = connected;
      changed = true;
    }

    if (connected && !wasConnected) {
      final t = _deviceByNormalizedId(normalizedDeviceId);
      if (t != null) {
        final nowIso = DateTime.now().toIso8601String();
        t['lastSyncIso'] = nowIso;
        t['lastSync'] = _formatLastSync(nowIso);
        changed = true;
      }
    }

    if (changed) {
      _recomputeDynamicStatuses(notify: false);
    }

    return changed;
  }

  bool _applyBatteryState(String normalizedDeviceId, int battery) {
    var changed = false;

    if (_liveBatteryByDeviceId[normalizedDeviceId] != battery) {
      _liveBatteryByDeviceId[normalizedDeviceId] = battery;
      changed = true;
    }
    _lastBatteryReadAt[normalizedDeviceId] = DateTime.now();

    final target = _deviceByNormalizedId(normalizedDeviceId);
    if (target != null) {
      final nowIso = DateTime.now().toIso8601String();
      target['lastSyncIso'] = nowIso;
      target['lastSync'] = _formatLastSync(nowIso);

      if (target['batteryRaw'] != battery) {
        target['batteryRaw'] = battery;
        changed = true;
      }

      // Live GATT read: show actual level (no RSSI decay heuristics).
      if (target['battery'] != battery) {
        target['battery'] = battery;
        changed = true;
      }
      changed = true;
    }

    return changed;
  }

  void _watchLiveBluetoothStateForDevice(String rawDeviceId) {
    final normalizedDeviceId = _normalizedDeviceId(rawDeviceId);
    if (normalizedDeviceId.isEmpty) {
      return;
    }

    _bluetoothService.beginMonitoring(rawDeviceId);

    _connectionStateSubscriptions.putIfAbsent(normalizedDeviceId, () {
      return _bluetoothService.connectionStream(rawDeviceId).listen((state) {
        final changed = _applyConnectionState(
          normalizedDeviceId,
          state == BluetoothConnectionState.connected,
        );
        if (changed) {
          notifyListeners();
        }
      });
    });

    _batterySubscriptions.putIfAbsent(normalizedDeviceId, () {
      return _bluetoothService.batteryStream(rawDeviceId).listen((battery) {
        if (battery == null) {
          return;
        }

        final changed = _applyBatteryState(normalizedDeviceId, battery);
        if (changed) {
          notifyListeners();
        }
      });
    });

    final initialConnection = _bluetoothService.lastConnectionState(
      rawDeviceId,
    );
    if (initialConnection != null) {
      final changed = _applyConnectionState(
        normalizedDeviceId,
        initialConnection == BluetoothConnectionState.connected,
      );
      if (changed) {
        notifyListeners();
      }
    }

    final initialBattery = _bluetoothService.lastBatteryPercent(rawDeviceId);
    if (initialBattery != null) {
      final changed = _applyBatteryState(normalizedDeviceId, initialBattery);
      if (changed) {
        notifyListeners();
      }
    }
  }

  void _watchLiveBluetoothStateForKnownDevices() {
    for (final device in _devices) {
      final rawId = device['deviceId']?.toString() ?? '';
      if (rawId.trim().isEmpty) {
        continue;
      }
      _watchLiveBluetoothStateForDevice(rawId);
    }
  }

  void _unwatchLiveBluetoothStateForDevice(
    String normalizedDeviceId, {
    bool stopMonitoring = true,
  }) {
    final normalized = _normalizedDeviceId(normalizedDeviceId);
    if (normalized.isEmpty) {
      return;
    }

    _connectionStateSubscriptions.remove(normalized)?.cancel();
    _batterySubscriptions.remove(normalized)?.cancel();

    if (stopMonitoring) {
      unawaited(_bluetoothService.stopMonitoring(normalized));
    }
  }

  void _disposeLiveBluetoothWatchers() {
    for (final key in _connectionStateSubscriptions.keys.toList()) {
      _unwatchLiveBluetoothStateForDevice(key);
    }

    for (final key in _batterySubscriptions.keys.toList()) {
      _batterySubscriptions.remove(key)?.cancel();
    }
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
      if (diff.inMinutes < 1) return AppStrings.justNow.tr();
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

  /// Keeps the newer of local (e.g. live BLE) vs remote (DB) last-sync timestamps.
  String? _newerLastSyncIso(String? local, String? remote) {
    final l = DateTime.tryParse(local ?? '');
    final r = DateTime.tryParse(remote ?? '');
    if (l != null && r != null) {
      return l.isAfter(r) ? local : remote;
    }
    return local ?? remote;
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

  int? _extractBatteryPercent(List<int> value) {
    if (value.isEmpty) return null;
    final raw = value.first;
    if (raw < 0) return null;
    if (raw > 100) return 100;
    return raw;
  }

  bool _shouldRefreshLiveBattery(String normalizedDeviceId) {
    final lastRead = _lastBatteryReadAt[normalizedDeviceId];
    if (lastRead == null) {
      return true;
    }

    final diff = DateTime.now().difference(lastRead);
    return diff >= _liveBatteryRefreshInterval;
  }

  Future<int?> _readBatteryPercent(BluetoothDevice bluetoothDevice) async {
    try {
      final services = await bluetoothDevice.discoverServices().timeout(
        const Duration(seconds: 2),
        onTimeout: () => <BluetoothService>[],
      );

      for (final service in services) {
        final serviceUuid = service.uuid.str.toLowerCase();
        if (!serviceUuid.contains('180f')) {
          continue;
        }

        for (final characteristic in service.characteristics) {
          final characteristicUuid = characteristic.uuid.str.toLowerCase();
          if (!characteristicUuid.contains('2a19')) {
            continue;
          }

          final value = await characteristic.read().timeout(
            const Duration(seconds: 2),
            onTimeout: () => <int>[],
          );
          return _extractBatteryPercent(value);
        }
      }
    } catch (_) {
      // Keep previously known battery if the device blocks battery reads.
    }

    return null;
  }

  Future<bool> _refreshLiveBluetoothSnapshot() async {
    var changed = false;

    await _bluetoothService.rememberConnectedAndSystemDevices();

    if (!_isBluetoothAdapterOn) {
      if (_liveConnectedDeviceIds.isNotEmpty ||
          _liveBatteryByDeviceId.isNotEmpty ||
          _lastBatteryReadAt.isNotEmpty ||
          _lastSeenByDeviceId.isNotEmpty) {
        _liveConnectedDeviceIds.clear();
        _liveBatteryByDeviceId.clear();
        _lastBatteryReadAt.clear();
        _lastSeenByDeviceId.clear();
        changed = true;
      }

      return changed;
    }

    final connectedById = <String, BluetoothDevice>{};

    try {
      for (final device in FlutterBluePlus.connectedDevices) {
        _bluetoothService.rememberDevice(device);
        final id = _normalizedDeviceId(device.remoteId.str);
        if (id.isNotEmpty) {
          connectedById[id] = device;
        }
      }
    } catch (_) {
      // Ignore transient platform errors and continue with best effort data.
    }

    try {
      final systemDevices = await FlutterBluePlus.systemDevices(<Guid>[
        Guid('180d'), // Heart Rate
        Guid('180f'), // Battery
        Guid('180a'), // Device Information
        Guid('1805'), // Current Time
        Guid('fee0'), // Mi Band
        Guid('fee7'), // Tencent (Xiaomi)
      ]);
      for (final device in systemDevices) {
        _bluetoothService.rememberDevice(device);
        final id = _normalizedDeviceId(device.remoteId.str);
        if (id.isNotEmpty) {
          connectedById.putIfAbsent(id, () => device);
        }
      }
    } catch (_) {
      // Ignore transient platform errors and continue with best effort data.
    }

    final nextConnectedIds = connectedById.keys.toSet();
    if (!setEquals(_liveConnectedDeviceIds, nextConnectedIds)) {
      _liveConnectedDeviceIds
        ..clear()
        ..addAll(nextConnectedIds);
      changed = true;
    }

    final staleBatteryIds = _liveBatteryByDeviceId.keys
        .where((id) => !nextConnectedIds.contains(id))
        .toList();
    if (staleBatteryIds.isNotEmpty) {
      for (final id in staleBatteryIds) {
        _liveBatteryByDeviceId.remove(id);
        _lastBatteryReadAt.remove(id);
      }
      changed = true;
    }

    for (final entry in connectedById.entries) {
      final id = entry.key;
      final device = entry.value;

      if (!_shouldRefreshLiveBattery(id)) {
        continue;
      }

      final battery = await _readBatteryPercent(device);
      _lastBatteryReadAt[id] = DateTime.now();
      if (battery != null && _liveBatteryByDeviceId[id] != battery) {
        _liveBatteryByDeviceId[id] = battery;
        changed = true;
      }
    }

    if (_pruneSeenDevices()) {
      changed = true;
    }

    return changed;
  }

  Set<String> _knownNormalizedDeviceIds() {
    return _devices
        .map((device) => _normalizedDeviceId(device['deviceId']?.toString()))
        .where((id) => id.isNotEmpty)
        .toSet();
  }

  bool _isRecentlySeen(String normalizedDeviceId) {
    final seenAt = _lastSeenByDeviceId[normalizedDeviceId];
    if (seenAt == null) {
      return false;
    }

    return DateTime.now().difference(seenAt) <= _presenceSeenWindow;
  }

  bool _pruneSeenDevices() {
    if (_lastSeenByDeviceId.isEmpty) {
      return false;
    }

    var changed = false;
    final now = DateTime.now();
    final knownIds = _knownNormalizedDeviceIds();
    final staleIds = _lastSeenByDeviceId.entries
        .where((entry) {
          if (!knownIds.contains(entry.key)) {
            return true;
          }

          final age = now.difference(entry.value);
          return age > const Duration(seconds: 60);
        })
        .map((entry) => entry.key)
        .toList();

    for (final id in staleIds) {
      _lastSeenByDeviceId.remove(id);
      changed = true;
    }

    return changed;
  }

  bool _clearRssiForUnseenDevices(Set<String> seenIds) {
    var changed = false;
    for (final device in _devices) {
      final normalizedId = _normalizedDeviceId(device['deviceId']?.toString());
      if (normalizedId.isEmpty) {
        continue;
      }
      if (seenIds.contains(normalizedId)) {
        continue;
      }
      if (_liveConnectedDeviceIds.contains(normalizedId)) {
        continue;
      }
      if (device['rssi'] != null) {
        device['rssi'] = null;
        changed = true;
      }
    }
    return changed;
  }

  Future<void> _triggerPresenceScanIfNeeded() async {
    if (_presenceScanInFlight || !_isBluetoothAdapterOn) {
      return;
    }

    if (_knownNormalizedDeviceIds().isEmpty) {
      return;
    }

    _presenceScanInFlight = true;
    try {
      await FlutterBluePlus.startScan(
        timeout: _presenceScanTimeout,
        removeIfGone: _presenceScanTimeout,
        androidUsesFineLocation: false,
      );
    } catch (_) {
      // Ignore scan collisions (for example with the pairing dialog scan).
    } finally {
      _presenceScanInFlight = false;
    }
  }

  void _ensurePresenceScanning() {
    _presenceScanResultsSub ??= FlutterBluePlus.scanResults.listen((results) {
      if (!_isBluetoothAdapterOn || _devices.isEmpty) {
        return;
      }

      final knownIds = _knownNormalizedDeviceIds();
      if (knownIds.isEmpty) {
        return;
      }

      var seenChanged = false;
      final now = DateTime.now();
      final seenIds = <String>{};

      for (final result in results) {
        final normalizedId = _normalizedDeviceId(result.device.remoteId.str);
        if (!knownIds.contains(normalizedId)) {
          continue;
        }

        if (result.rssi == 0 || result.rssi <= -95) {
          continue;
        }

        _lastSeenByDeviceId[normalizedId] = now;
        seenIds.add(normalizedId);
        seenChanged = true;
      }

      if (_pruneSeenDevices()) {
        seenChanged = true;
      }

      if (_clearRssiForUnseenDevices(seenIds)) {
        seenChanged = true;
      }

      if (seenChanged) {
        _recomputeDynamicStatuses();
      }
    });

    _presenceScanTimer ??= Timer.periodic(_presenceScanInterval, (_) {
      unawaited(_triggerPresenceScanIfNeeded());
    });

    unawaited(_triggerPresenceScanIfNeeded());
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
    String? normalizedDeviceId,
  }) {
    if (!_isBluetoothAdapterOn) return false;
    if ((normalizedDeviceId ?? '').isNotEmpty) {
      return _liveConnectedDeviceIds.contains(normalizedDeviceId) ||
          _isRecentlySeen(normalizedDeviceId!);
    }
    if (_hasLiveSignal(rawRssi)) return true;
    return false;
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
      final normalizedDeviceId = _normalizedDeviceId(
        device['deviceId']?.toString(),
      );
      final lastSyncIso = _normalizedIso(device['lastSyncIso']);
      final rawRssi = device['rssi'];
      final liveBattery = normalizedDeviceId.isEmpty
          ? null
          : _liveBatteryByDeviceId[normalizedDeviceId];

      if (liveBattery != null && device['batteryRaw'] != liveBattery) {
        device['batteryRaw'] = liveBattery;
        changed = true;
      }

      final isLiveConn = normalizedDeviceId.isNotEmpty &&
          _liveConnectedDeviceIds.contains(normalizedDeviceId);

      final int battery;
      if (liveBattery != null) {
        battery = liveBattery;
      } else if (isLiveConn) {
        final parsed = _parseBatteryPercent(
          device['batteryRaw'],
          device['battery'],
        );
        final rawStored = device['battery'];
        final int? stored = rawStored is int
            ? rawStored
            : rawStored is num
            ? rawStored.round()
            : int.tryParse(rawStored?.toString() ?? '');
        battery = parsed ??
            _parseBatteryPercent(device['battery'], null) ??
            stored ??
            0;
      } else {
        final baseBattery = _resolveBatteryPercent(
          primary: device['batteryRaw'],
          fallback: device['battery'],
          rawRssi: rawRssi,
        );
        battery =
            _applyBatteryDecay(baseBattery, lastSyncIso) ?? baseBattery;
      }
      final connected = _computeConnectedState(
        rawRssi: rawRssi,
        lastSyncIso: lastSyncIso,
        normalizedDeviceId: normalizedDeviceId.isEmpty
            ? null
            : normalizedDeviceId,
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
        onTimeout: () => _isBluetoothAdapterOn
            ? BluetoothAdapterState.on
            : BluetoothAdapterState.off,
      );

      final nextIsOn = state == BluetoothAdapterState.on;
      if (_isBluetoothAdapterOn == nextIsOn) {
        return;
      }

      _isBluetoothAdapterOn = nextIsOn;
      var liveStateChanged = false;
      if (!nextIsOn) {
        liveStateChanged =
            _liveConnectedDeviceIds.isNotEmpty ||
            _liveBatteryByDeviceId.isNotEmpty ||
            _lastBatteryReadAt.isNotEmpty ||
            _lastSeenByDeviceId.isNotEmpty;
        _liveConnectedDeviceIds.clear();
        _liveBatteryByDeviceId.clear();
        _lastBatteryReadAt.clear();
        _lastSeenByDeviceId.clear();
      }

      final changed = _recomputeDynamicStatuses(notify: false);
      if (changed || liveStateChanged || notify) {
        notifyListeners();
      }
    } catch (_) {
      // Keep previous adapter state when the platform call is unavailable.
    }
  }

  void _ensureDynamicStatusTracking() {
    _ensurePresenceScanning();
    _watchLiveBluetoothStateForKnownDevices();
    unawaited(_refreshDeviceStatusesSilently());

    _statusRefreshTimer ??= Timer.periodic(_statusRefreshInterval, (_) {
      unawaited(_refreshDeviceStatusesSilently());
    });

    _bluetoothAdapterSub ??= FlutterBluePlus.adapterState.listen((_) {
      unawaited(_refreshDeviceStatusesSilently());
    });
  }

  /// Pull-to-refresh / manual sync: BLE snapshot + DB without clearing devices.
  Future<void> refreshWearableStatuses() => _refreshDeviceStatusesSilently();

  Future<void> _refreshDeviceStatusesSilently() async {
    _watchLiveBluetoothStateForKnownDevices();
    await _syncBluetoothAdapterState();
    final liveChanged = await _refreshLiveBluetoothSnapshot();

    final user = SupabaseService.currentUser;
    if (_devices.isEmpty) {
      if (liveChanged) {
        notifyListeners();
      }
      return;
    }

    if (user == null) {
      final changed = _recomputeDynamicStatuses(notify: false);
      if (changed || liveChanged) {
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

        final normalizedDeviceId = _normalizedDeviceId(
          device['deviceId']?.toString(),
        );
        final liveBattery = normalizedDeviceId.isEmpty
            ? null
            : _liveBatteryByDeviceId[normalizedDeviceId];

        final rawBattery =
            liveBattery ?? row['battery_percent'] ?? meta['battery'];
        final rawRssi = row['rssi'] ?? meta['rssi'];
        final rawLastSync =
            _normalizedIso(row['last_sync']) ??
            _normalizedIso(meta['last_sync']) ??
            _normalizedIso(device['lastSyncIso']);

        final isLiveConn = normalizedDeviceId.isNotEmpty &&
            _liveConnectedDeviceIds.contains(normalizedDeviceId);
        final int batteryRaw;
        if (liveBattery != null) {
          batteryRaw = liveBattery;
        } else if (isLiveConn) {
          batteryRaw = _parseBatteryPercent(rawBattery, device['batteryRaw']) ??
              _parseBatteryPercent(device['batteryRaw'], device['battery']) ??
              0;
        } else {
          batteryRaw = _resolveBatteryPercent(
            primary: rawBattery,
            fallback: device['batteryRaw'] ?? device['battery'],
            rawRssi: rawRssi,
          );
        }

        if (device['batteryRaw'] != batteryRaw) {
          device['batteryRaw'] = batteryRaw;
          modelChanged = true;
        }

        if (device['rssi'] != rawRssi) {
          device['rssi'] = rawRssi;
          modelChanged = true;
        }

        final mergedLastSync = _newerLastSyncIso(
          device['lastSyncIso']?.toString(),
          rawLastSync,
        );
        if (device['lastSyncIso'] != mergedLastSync) {
          device['lastSyncIso'] = mergedLastSync;
          modelChanged = true;
        }
      }

      final statusChanged = _recomputeDynamicStatuses(notify: false);
      if (modelChanged || statusChanged || liveChanged) {
        notifyListeners();
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[wearables] silent status refresh failed: $e');
      }

      final changed = _recomputeDynamicStatuses(notify: false);
      if (changed || liveChanged) {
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
      final sent = await _bluetoothChannel
          .invokeMethod<bool>('notifyConnectedWearable', <String, dynamic>{
            'deviceId': trimmedId,
            'deviceName': trimmedName,
            'title': AppStrings.deviceConnected.tr(),
            'message': '${AppStrings.deviceConnected.tr()}: $label',
          });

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

      await _syncBluetoothAdapterState();
      await _refreshLiveBluetoothSnapshot();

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
            _normalizedIso(row['last_sync']) ??
            _normalizedIso(meta['last_sync']);
        final rawRssi = row['rssi'] ?? meta['rssi'];
        final liveBattery = normalizedId.isEmpty
            ? null
            : _liveBatteryByDeviceId[normalizedId];
        final isLiveConn = normalizedId.isNotEmpty &&
            _liveConnectedDeviceIds.contains(normalizedId);
        final int batteryRaw;
        final int battery;
        if (liveBattery != null) {
          batteryRaw = liveBattery;
          battery = liveBattery;
        } else if (isLiveConn) {
          batteryRaw = _parseBatteryPercent(
                row['battery_percent'],
                meta['battery'],
              ) ??
              _parseBatteryPercent(meta['battery'], null) ??
              0;
          battery = batteryRaw;
        } else {
          batteryRaw = _resolveBatteryPercent(
            primary: liveBattery ?? row['battery_percent'],
            fallback: meta['battery'],
            rawRssi: rawRssi,
          );
          battery =
              _applyBatteryDecay(batteryRaw, lastSyncIso) ?? batteryRaw;
        }
        final connected = _computeConnectedState(
          rawRssi: rawRssi,
          lastSyncIso: lastSyncIso,
          normalizedDeviceId: normalizedId.isEmpty ? null : normalizedId,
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
      _watchLiveBluetoothStateForKnownDevices();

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
          final normalizedDeviceId = _normalizedDeviceId(
            _devices[idx]['deviceId']?.toString(),
          );
          final currentBattery = _resolveBatteryPercent(
            primary: _devices[idx]['batteryRaw'],
            fallback: _devices[idx]['battery'],
            rawRssi: _devices[idx]['rssi'],
          );
          final nextBatteryRaw = (currentBattery > 0 ? currentBattery - 1 : 0);

          _devices[idx]['batteryRaw'] = nextBatteryRaw;
          _devices[idx]['lastSyncIso'] = nowIso;
          _devices[idx]['lastSync'] = _formatLastSync(nowIso);
          _devices[idx]['connected'] = _computeConnectedState(
            rawRssi: _devices[idx]['rssi'],
            lastSyncIso: nowIso,
            normalizedDeviceId: normalizedDeviceId.isEmpty
                ? null
                : normalizedDeviceId,
          );
          _devices[idx]['battery'] = _applyBatteryDecay(nextBatteryRaw, nowIso);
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

    await _syncBluetoothAdapterState();
    await _refreshLiveBluetoothSnapshot();

    final normalizedDevice = Map<String, dynamic>.from(device);
    final incomingId = _normalizedDeviceId(device['deviceId']?.toString());
    final nowIso = DateTime.now().toIso8601String();
    final lastSyncIso =
        _normalizedIso(normalizedDevice['lastSyncIso']) ?? nowIso;
    final liveBattery = incomingId.isEmpty
        ? null
        : _liveBatteryByDeviceId[incomingId];
    final batteryRaw = _resolveBatteryPercent(
      primary: liveBattery ?? normalizedDevice['batteryRaw'],
      fallback: normalizedDevice['battery'],
      rawRssi: normalizedDevice['rssi'],
    );

    normalizedDevice['batteryRaw'] = batteryRaw;
    normalizedDevice['lastSyncIso'] = lastSyncIso;
    normalizedDevice['lastSync'] = _formatLastSync(lastSyncIso);
    normalizedDevice['connected'] = _computeConnectedState(
      rawRssi: normalizedDevice['rssi'],
      lastSyncIso: lastSyncIso,
      normalizedDeviceId: incomingId.isEmpty ? null : incomingId,
    );
    normalizedDevice['battery'] =
        liveBattery ?? _applyBatteryDecay(batteryRaw, lastSyncIso);

    if (incomingId.isNotEmpty) {
      _devices.removeWhere(
        (d) => _normalizedDeviceId(d['deviceId']?.toString()) == incomingId,
      );
      _watchLiveBluetoothStateForDevice(incomingId);
    }

    _devices.insert(0, normalizedDevice);
    _ensureDynamicStatusTracking();
    _recomputeDynamicStatuses(notify: false);
    notifyListeners();

    await startSimulatedDataStream(normalizedDevice);
  }

  Future<bool> deleteDevice(int index) async {
    if (index < 0 || index >= _devices.length) return false;
    final normalizedDeviceId = _normalizedDeviceId(
      _devices[index]['deviceId']?.toString(),
    );
    final dbId = _devices[index]['dbId']?.toString();
    if (dbId != null) {
      _simulationTimers[dbId]?.cancel();
      _simulationTimers.remove(dbId);
      final ok = await repository.deleteDevice(dbId);
      if (ok) {
        if (normalizedDeviceId.isNotEmpty) {
          _unwatchLiveBluetoothStateForDevice(normalizedDeviceId);
          _liveConnectedDeviceIds.remove(normalizedDeviceId);
          _liveBatteryByDeviceId.remove(normalizedDeviceId);
          _lastBatteryReadAt.remove(normalizedDeviceId);
          _lastSeenByDeviceId.remove(normalizedDeviceId);
        }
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
    _presenceScanTimer?.cancel();
    _bluetoothAdapterSub?.cancel();
    _presenceScanResultsSub?.cancel();
    _disposeLiveBluetoothWatchers();
    super.dispose();
  }
}
