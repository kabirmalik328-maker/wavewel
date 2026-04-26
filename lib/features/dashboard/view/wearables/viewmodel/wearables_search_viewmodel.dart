import 'dart:async';

import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/shared/services/wearable_bluetooth_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

// ─────────────────────────────────────────────────────────────────────────────
// MODEL
// ─────────────────────────────────────────────────────────────────────────────

class ScannedBluetoothDevice {
  final String id;
  final String name;
  final int rssi;
  final DateTime lastSeenAt;
  final BluetoothDevice? bluetoothDevice;
  final bool hasMeasuredSignal;
  final bool isBondedDevice;
  final bool isCurrentlyConnected;
  final Set<int> manufacturerIds;
  final int? appearance;
  final int? batteryPercent;
  final bool isLiveStreaming;

  const ScannedBluetoothDevice({
    required this.id,
    required this.name,
    required this.rssi,
    required this.lastSeenAt,
    this.bluetoothDevice,
    this.hasMeasuredSignal = true,
    this.isBondedDevice = false,
    this.isCurrentlyConnected = false,
    this.manufacturerIds = const {},
    this.appearance,
    this.batteryPercent,
    this.isLiveStreaming = false,
  });

  ScannedBluetoothDevice copyWith({
    String? id,
    String? name,
    int? rssi,
    DateTime? lastSeenAt,
    BluetoothDevice? bluetoothDevice,
    bool? hasMeasuredSignal,
    bool? isBondedDevice,
    bool? isCurrentlyConnected,
    Set<int>? manufacturerIds,
    int? appearance,
    int? batteryPercent,
    bool? isLiveStreaming,
    bool clearBattery = false,
  }) {
    return ScannedBluetoothDevice(
      id: id ?? this.id,
      name: name ?? this.name,
      rssi: rssi ?? this.rssi,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      bluetoothDevice: bluetoothDevice ?? this.bluetoothDevice,
      hasMeasuredSignal: hasMeasuredSignal ?? this.hasMeasuredSignal,
      isBondedDevice: isBondedDevice ?? this.isBondedDevice,
      isCurrentlyConnected: isCurrentlyConnected ?? this.isCurrentlyConnected,
      manufacturerIds: manufacturerIds ?? this.manufacturerIds,
      appearance: appearance ?? this.appearance,
      batteryPercent:
          clearBattery ? null : (batteryPercent ?? this.batteryPercent),
      isLiveStreaming: isLiveStreaming ?? this.isLiveStreaming,
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PROVIDER
// ─────────────────────────────────────────────────────────────────────────────

class WearablesSearchProvider with ChangeNotifier {
  final WearableBluetoothService _bluetoothService =
      WearableBluetoothService.instance;

  // Subscriptions
  StreamSubscription<List<ScanResult>>? _scanSubscription;
  StreamSubscription<BluetoothAdapterState>? _adapterStateSubscription;
  final Map<String, StreamSubscription<BluetoothConnectionState>>
      _connectionStateSubscriptions = {};
  final Map<String, StreamSubscription<List<int>>>
      _batteryStreamSubscriptions = {};
  final Map<String, StreamSubscription<List<int>>>
      _heartRateStreamSubscriptions = {};

  // Timers
  Timer? _scanRetryTimer;
  Timer? _batteryPollTimer;

  // State
  bool _isScanning = false;
  bool _isConnecting = false;
  String? _error;
  String? _selectedDeviceId;
  bool _isDisposed = false;
  bool _isBluetoothAdapterOn = true;

  // ── Track which device is already connected ──
  // Only ONE watch can be connected at a time.
  String? _connectedDeviceId;

  // Scan tracking
  int _activeScanSessionId = 0;
  int _transientScanFailureCount = 0;
  bool _hasRequestedScan = false;
  String? _lastRequestedDeviceName;
  String? _lastRequestedDeviceType;

  // Device maps
  final Set<String> _pairedDeviceIds = {};
  final Map<String, ScannedBluetoothDevice> _deviceMap = {};
  final Map<String, BluetoothDevice> _bluetoothDeviceMap = {};

  // Live data per device
  final Map<String, int> _batteryByDeviceId = {};
  final Map<String, int> _heartRateByDeviceId = {};
  final Map<String, List<int>> _heartRateHistoryByDeviceId = {};

  // Constants
  static const Duration _activeSignalWindow = Duration(seconds: 60);
  static const Duration _selectedDeviceGraceWindow = Duration(seconds: 60);
  static const Duration _removeGoneFromScanAfter = Duration(seconds: 35);
  static const Duration _scanRetryDelay = Duration(seconds: 10);
  static const Duration _batteryPollInterval = Duration(minutes: 5);
  static const int _maxTransientScanRetries = 5;
  static const int _minRssiThreshold = -100;

  // ── Watch manufacturer IDs ──
  static const Set<int> _watchManufacturerIds = {
    0x004c, 0x0075, 0x0087, 0x006b, 0x0157,
    0x00e0, 0x00d0, 0x00a3, 0x0113, 0x003f,
    0x0196, 0x012d, 0x0171, 0x0198, 0x02e6,
    0xfd9c, 0xfd9d, 0xfdd0, 0xfdd1,
    0xfe35, 0xfe36, 0xfe86,
    0xfdab, 0xfdac, 0xfdaa,
  };

  static const int _appearanceWatchMin = 192;
  static const int _appearanceWatchMax = 199;

  static const Set<String> _watchServiceUuids = {
    '180d', '180f', '180a', '1805', '1816',
    '181c', '181d', 'fee0', 'fee1', 'fee7',
    '6e400001-b5a3-f393-e0a9-e50e24dcca9e',
  };

  // ─────────────────────────────────────────────
  // CONSTRUCTOR
  // ─────────────────────────────────────────────

  WearablesSearchProvider() {
    _adapterStateSubscription =
        _bluetoothService.adapterStateStream.listen((state) {
      if (_isDisposed) return;
      unawaited(_handleAdapterStateChange(state));
    });
  }

  // ─────────────────────────────────────────────
  // PUBLIC GETTERS
  // ─────────────────────────────────────────────

  bool get isScanning => _isScanning;
  bool get isConnecting => _isConnecting;
  String? get error => _error;
  String? get selectedDeviceId => _selectedDeviceId;

  /// The device ID that is currently connected.
  /// Null if nothing is connected.
  String? get connectedDeviceId => _connectedDeviceId;

  /// True if ANY device is already connected.
  bool get hasConnectedDevice => _connectedDeviceId != null;

  int? heartRateFor(String deviceId) => _heartRateByDeviceId[deviceId];
  List<int> heartRateHistoryFor(String deviceId) =>
      List.unmodifiable(_heartRateHistoryByDeviceId[deviceId] ?? []);
  int? batteryFor(String deviceId) => _batteryByDeviceId[deviceId];

  // ─────────────────────────────────────────────
  // HELPERS
  // ─────────────────────────────────────────────

  void _safeNotifyListeners() {
    if (_isDisposed) return;
    notifyListeners();
  }

  String _normalizeId(String? raw) => (raw ?? '').trim().toLowerCase();

  String _resolveFilterKey({
    String? deviceName,
    String? selectedDeviceType,
  }) {
    final t = (selectedDeviceType ?? '').trim().toLowerCase();
    if (t.isNotEmpty) return t;
    return (deviceName ?? '').trim().toLowerCase();
  }

  Set<int> _mfgIds(AdvertisementData adv) =>
      adv.manufacturerData.keys.toSet();

  // ─────────────────────────────────────────────
  // DEVICE TYPE DETECTION
  // ─────────────────────────────────────────────

  bool _isRing(String name) {
    final n = name.toLowerCase().trim();
    if (n.isEmpty) return false;
    if (RegExp(r'\bring\b').hasMatch(n)) return true;
    return n.contains('oura') ||
        n.contains('ringconn') ||
        n.contains('ultrahuman') ||
        n.contains('circular') ||
        n.contains('evoring') ||
        n.contains('movano');
  }

  bool _isWatch(String name) {
    final n = name.toLowerCase().trim();
    if (n.isEmpty) return false;
    if (_isRing(name)) return false;

    const watchKeywords = [
      'watch', 'galaxy', 'garmin', 'fitbit', 'amazfit', 'zepp',
      'polar', 'coros', 'suunto', 'ticwatch', 'wear os', 'gts', 'gtr',
      'huawei', 'honor', 'fossil', 'skagen', 'michael kors', 'diesel',
      'casio', 'citizen', 'withings', 'mi band', 'miband', 'redmi',
      'oneplus watch', 'oppo watch', 'vivo watch',
    ];

    for (final kw in watchKeywords) {
      if (n.contains(kw)) return true;
    }

    if (RegExp(r'\bband\b').hasMatch(n)) return true;

    if (RegExp(
      r'\b(hw\d+|t800|t900|y68|dtno|dt\d+|w\d+|x\d+|'
      r'sm-r|sm-v|sm-l|sense|versa|charge|inspire|luxe|ace|'
      r'fenix|forerunner|vivoactive|vivosmart|instinct|epix|'
      r'gt\s*\d|gt2|gt3|gt4|runner|health|ble\s*watch|smart\s*watch|fitness)\b',
      caseSensitive: false,
    ).hasMatch(n)) {
      return true;
    }

    return false;
  }

  bool _hasWatchAppearance(int? appearance) {
    if (appearance == null) return false;
    return appearance >= _appearanceWatchMin &&
        appearance <= _appearanceWatchMax;
  }

  bool _hasWatchManufacturer(Set<int> ids) =>
      ids.any((id) => _watchManufacturerIds.contains(id));

  bool _hasWatchService(List<String> uuids) =>
      uuids.any((u) => _watchServiceUuids.contains(u.toLowerCase()));

  bool _isWantedWearable(ScannedBluetoothDevice d, String filterKey) {
    final wantWatch = filterKey.contains('watch') || filterKey.isEmpty;
    final wantRing = filterKey.contains('ring') || filterKey.isEmpty;

    if (wantRing && _isRing(d.name)) return true;
    if (wantWatch) {
      if (_isWatch(d.name)) return true;
      if (_hasWatchManufacturer(d.manufacturerIds)) return true;
      if (_hasWatchAppearance(d.appearance)) return true;
    }
    return false;
  }

  bool _isWantedWearableFromScan(
    String displayName,
    Set<int> mfgIds,
    int? appearance,
    List<String> serviceUuids,
    String filterKey,
  ) {
    final dummy = ScannedBluetoothDevice(
      id: '',
      name: displayName,
      rssi: 0,
      lastSeenAt: DateTime.now(),
      manufacturerIds: mfgIds,
      appearance: appearance,
    );
    if (_isWantedWearable(dummy, filterKey)) return true;
    if (_hasWatchService(serviceUuids)) return true;
    return false;
  }

  // ─────────────────────────────────────────────
  // AVAILABILITY
  // ─────────────────────────────────────────────

  bool _isAvailable(ScannedBluetoothDevice d) {
    if (d.isCurrentlyConnected) return true;
    if (d.id == _selectedDeviceId) {
      final age = DateTime.now().difference(d.lastSeenAt);
      if (age <= _selectedDeviceGraceWindow) {
        return true;
      }
    }
    if (!d.hasMeasuredSignal) return false;

    final age = DateTime.now().difference(d.lastSeenAt);
    if (age > _activeSignalWindow) return false;

    return d.rssi > _minRssiThreshold;
  }

  // ─────────────────────────────────────────────
  // PRUNING
  // ─────────────────────────────────────────────

  void _pruneInactiveDevices() {
    if (!_isBluetoothAdapterOn) return;
    final now = DateTime.now();
    final stale = _deviceMap.entries.where((e) {
      final d = e.value;
      if (d.isCurrentlyConnected) return false;
      if (d.id == _selectedDeviceId) {
        final age = now.difference(d.lastSeenAt);
        if (age <= _selectedDeviceGraceWindow) return false;
      }
      final age = now.difference(d.lastSeenAt);
      if (age <= _activeSignalWindow) return false;
      if (d.hasMeasuredSignal && age <= const Duration(seconds: 45)) {
        return false;
      }
      return true;
    }).map((e) => e.key).toList();

    for (final id in stale) {
      _stopLiveStreams(id);
      _connectionStateSubscriptions.remove(_normalizeId(id))?.cancel();
      _deviceMap.remove(id);
      _bluetoothDeviceMap.remove(id);
      _batteryByDeviceId.remove(id);
      _heartRateByDeviceId.remove(id);
      _heartRateHistoryByDeviceId.remove(id);
      if (_selectedDeviceId == id) _selectedDeviceId = null;
      // Clear connected ID if this device was connected
      if (_connectedDeviceId == id) _connectedDeviceId = null;
    }
  }

  // ─────────────────────────────────────────────
  // SORTING
  // ─────────────────────────────────────────────

  int _sortDevices(ScannedBluetoothDevice a, ScannedBluetoothDevice b) {
    if (a.isCurrentlyConnected != b.isCurrentlyConnected) {
      return a.isCurrentlyConnected ? -1 : 1;
    }
    if (a.isBondedDevice != b.isBondedDevice) {
      return a.isBondedDevice ? -1 : 1;
    }
    if (a.hasMeasuredSignal != b.hasMeasuredSignal) {
      return a.hasMeasuredSignal ? -1 : 1;
    }
    final sig = b.rssi.compareTo(a.rssi);
    if (sig != 0) return sig;
    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  }

  // ─────────────────────────────────────────────
  // CONNECTION STATE LISTENER
  // ─────────────────────────────────────────────

  void _attachConnectionStateListener(String deviceId) {
    final nid = _normalizeId(deviceId);
    if (nid.isEmpty || _connectionStateSubscriptions.containsKey(nid)) return;

    _connectionStateSubscriptions[nid] =
        _bluetoothService.connectionStream(deviceId).listen((state) {
      if (_isDisposed) return;

      final isConnected = state == BluetoothConnectionState.connected;
      final isDisconnected = state == BluetoothConnectionState.disconnected;

      final entry = _deviceMap.entries.firstWhere(
        (e) => _normalizeId(e.key) == nid,
        orElse: () => MapEntry(
          '',
          ScannedBluetoothDevice(
            id: '',
            name: '',
            rssi: 0,
            lastSeenAt: DateTime.fromMillisecondsSinceEpoch(0),
          ),
        ),
      );
      if (entry.key.isEmpty) return;

      final existing = entry.value;

      if (isConnected) {
        _connectedDeviceId = deviceId;
        _deviceMap[entry.key] = existing.copyWith(
          isCurrentlyConnected: true,
          lastSeenAt: DateTime.now(),
        );
        _safeNotifyListeners();
        unawaited(_startLiveStreamsForDevice(deviceId));
      } else if (isDisconnected) {
        // Clear connected ID only if this was the connected device
        if (_connectedDeviceId == deviceId ||
            _normalizeId(_connectedDeviceId) == nid) {
          _connectedDeviceId = null;
        }

        _stopLiveStreams(deviceId);
        _deviceMap[entry.key] = existing.copyWith(
          isCurrentlyConnected: false,
          isLiveStreaming: false,
          lastSeenAt: DateTime.now(),
        );

        if (kDebugMode) {
          debugPrint(
            '[wearables] ⚠ disconnected: "${existing.name}" ($deviceId)',
          );
        }
        _safeNotifyListeners();
      }
    });
  }

  void _clearConnectionStateListeners() {
    for (final sub in _connectionStateSubscriptions.values) {
      unawaited(sub.cancel());
    }
    _connectionStateSubscriptions.clear();
  }

  // ─────────────────────────────────────────────
  // LIVE STREAMS
  // ─────────────────────────────────────────────

  Future<void> _startLiveStreamsForDevice(String deviceId) async {
    if (_isDisposed) return;

    final device = _bluetoothDeviceMap[deviceId] ??
        _deviceMap[deviceId]?.bluetoothDevice;
    if (device == null) return;

    await _readBattery(deviceId, device);
    await _subscribeHeartRate(deviceId, device);

    final existing = _deviceMap[deviceId];
    if (existing != null) {
      _deviceMap[deviceId] = existing.copyWith(
        isLiveStreaming: true,
        isCurrentlyConnected: true,
      );
      _safeNotifyListeners();
    }

    _batteryPollTimer?.cancel();
    _batteryPollTimer = Timer.periodic(_batteryPollInterval, (_) {
      if (_isDisposed) return;
      unawaited(_readBattery(deviceId, device));
    });
  }

  Future<void> _readBattery(String deviceId, BluetoothDevice device) async {
    try {
      await device.discoverServices();
      final services = device.servicesList;

      BluetoothCharacteristic? batteryChar;
      for (final service in services) {
        if (service.uuid.toString().toLowerCase().contains('180f')) {
          for (final char in service.characteristics) {
            if (char.uuid.toString().toLowerCase().contains('2a19')) {
              batteryChar = char;
              break;
            }
          }
        }
        if (batteryChar != null) break;
      }

      if (batteryChar == null) {
        if (kDebugMode) {
          debugPrint('❌ Battery characteristic (2A19) not found for $deviceId');
        }
        return;
      }

      final value = await batteryChar.read();
      if (value.isEmpty) return;

      final battery = value.first;
      if (battery < 0 || battery > 100) {
        if (kDebugMode) {
          debugPrint('❌ Invalid battery value: $battery');
        }
        return;
      }

      if (kDebugMode) {
        debugPrint('✅ REAL BATTERY FROM DEVICE: $battery%');
      }

      _batteryByDeviceId[deviceId] = battery;
      final existing = _deviceMap[deviceId];
      if (existing != null) {
        _deviceMap[deviceId] = existing.copyWith(
          batteryPercent: battery,
        );
      }
      _safeNotifyListeners();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Battery read error: $e');
      }
    }
  }

  Future<void> _subscribeHeartRate(
      String deviceId, BluetoothDevice device) async {
    await _heartRateStreamSubscriptions[deviceId]?.cancel();
    _heartRateStreamSubscriptions.remove(deviceId);

    try {
      await device.discoverServices();
      final services = device.servicesList;

      BluetoothCharacteristic? hrChar;
      for (final service in services) {
        if (service.uuid.toString().toLowerCase().startsWith('180d')) {
          for (final char in service.characteristics) {
            if (char.uuid.toString().toLowerCase().startsWith('2a37')) {
              hrChar = char;
              break;
            }
          }
        }
        if (hrChar != null) break;
      }

      if (hrChar == null) {
        if (kDebugMode) {
          debugPrint(
              '[wearables] no HR characteristic for $deviceId');
        }
        return;
      }

      await hrChar.setNotifyValue(true);

      _heartRateStreamSubscriptions[deviceId] =
          hrChar.onValueReceived.listen((data) {
        if (_isDisposed || data.isEmpty) return;

        int bpm;
        final flags = data[0];
        final isUint16 = (flags & 0x01) != 0;
        if (isUint16 && data.length >= 3) {
          bpm = data[1] | (data[2] << 8);
        } else if (data.length >= 2) {
          bpm = data[1];
        } else {
          return;
        }

        if (bpm <= 0 || bpm > 300) return;

        _heartRateByDeviceId[deviceId] = bpm;
        _heartRateHistoryByDeviceId
            .putIfAbsent(deviceId, () => [])
            .add(bpm);

        final history = _heartRateHistoryByDeviceId[deviceId]!;
        if (history.length > 60) {
          _heartRateHistoryByDeviceId[deviceId] =
              history.sublist(history.length - 60);
        }

        final existing = _deviceMap[deviceId];
        if (existing != null) {
          _deviceMap[deviceId] =
              existing.copyWith(isLiveStreaming: true);
        }

        if (kDebugMode) {
          debugPrint('[wearables] ❤️ $deviceId → $bpm bpm');
        }
        _safeNotifyListeners();
      });

      if (kDebugMode) {
        debugPrint('[wearables] ✓ HR subscribed for $deviceId');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[wearables] HR subscribe error: $e');
      }
    }
  }

  void _stopLiveStreams(String deviceId) {
    _batteryPollTimer?.cancel();
    _batteryPollTimer = null;

    _heartRateStreamSubscriptions[deviceId]?.cancel();
    _heartRateStreamSubscriptions.remove(deviceId);

    _batteryStreamSubscriptions[deviceId]?.cancel();
    _batteryStreamSubscriptions.remove(deviceId);
  }

  void _stopAllLiveStreams() {
    _batteryPollTimer?.cancel();
    _batteryPollTimer = null;

    for (final sub in _heartRateStreamSubscriptions.values) {
      unawaited(sub.cancel());
    }
    _heartRateStreamSubscriptions.clear();

    for (final sub in _batteryStreamSubscriptions.values) {
      unawaited(sub.cancel());
    }
    _batteryStreamSubscriptions.clear();
  }

  // ─────────────────────────────────────────────
  // ERROR HANDLING
  // ─────────────────────────────────────────────

  String _errorForScanIssue(WearableScanIssue issue) {
    switch (issue) {
      case WearableScanIssue.permissionsDenied:
      case WearableScanIssue.permissionsPermanentlyDenied:
        return AppStrings.bluetoothPermissionsRequired;
      case WearableScanIssue.locationServiceDisabled:
        return AppStrings.bluetoothLocationServicesRequired;
      case WearableScanIssue.bluetoothDisabled:
        return AppStrings.makeSureBluetoothEnabled;
      case WearableScanIssue.bluetoothUnsupported:
        return AppStrings.bluetoothNotSupported;
      case WearableScanIssue.none:
        return AppStrings.bluetoothScanFailed;
    }
  }

  bool _isTransientError(Object error) {
    final raw = error.toString().toLowerCase();
    return raw.contains('already') ||
        raw.contains('cancelled') ||
        raw.contains('canceled') ||
        raw.contains('in progress') ||
        raw.contains('scan failed') ||
        raw.contains('scanning too frequently') ||
        raw.contains('too frequently') ||
        raw.contains('internal error') ||
        raw.contains('out of hardware resources') ||
        raw.contains('error code 2') ||
        raw.contains('error code 6');
  }

  String _mapScanError(Object error) {
    if (error is PlatformException) {
      final msg = (error.message ?? '').toLowerCase();
      if (msg.contains('location')) {
        return AppStrings.bluetoothLocationServicesRequired;
      }
      if (msg.contains('permission')) {
        return AppStrings.bluetoothPermissionsRequired;
      }
      if (msg.contains('not supported')) {
        return AppStrings.bluetoothNotSupported;
      }
      if (msg.contains('bluetooth') &&
          (msg.contains('off') || msg.contains('disabled'))) {
        return AppStrings.makeSureBluetoothEnabled;
      }
    }
    final raw = error.toString().toLowerCase();
    if (raw.contains('location')) {
      return AppStrings.bluetoothLocationServicesRequired;
    }
    if (raw.contains('permission')) {
      return AppStrings.bluetoothPermissionsRequired;
    }
    if (raw.contains('not supported')) return AppStrings.bluetoothNotSupported;
    if (raw.contains('bluetooth') &&
        (raw.contains('off') || raw.contains('disabled'))) {
      return AppStrings.makeSureBluetoothEnabled;
    }
    return AppStrings.bluetoothScanFailed;
  }

  void _handleMappedError(Object rawError, String mappedError) {
    if (mappedError == AppStrings.bluetoothScanFailed &&
        _isTransientError(rawError) &&
        _transientScanFailureCount < _maxTransientScanRetries) {
      _transientScanFailureCount++;
      _error = null;
      _scheduleRetry();
      return;
    }
    if (mappedError == AppStrings.bluetoothScanFailed) {
      _error = null;
      return;
    }
    _error = mappedError;
  }

  void _scheduleRetry() {
    if (_isDisposed || !_hasRequestedScan) return;
    if (_scanRetryTimer?.isActive ?? false) return;
    _scanRetryTimer = Timer(_scanRetryDelay, () {
      if (_isDisposed) return;
      unawaited(startScan(
        deviceName: _lastRequestedDeviceName,
        selectedDeviceType: _lastRequestedDeviceType,
      ));
    });
  }

  // ─────────────────────────────────────────────
  // ADAPTER STATE
  // ─────────────────────────────────────────────

  Future<void> _handleAdapterStateChange(
      BluetoothAdapterState state) async {
    if (_isDisposed) return;

    _isBluetoothAdapterOn = state == BluetoothAdapterState.on;

    if (state == BluetoothAdapterState.on) {
      if (_hasRequestedScan &&
          !_isScanning &&
          (_error == AppStrings.makeSureBluetoothEnabled ||
              _deviceMap.isEmpty)) {
        await startScan(
          deviceName: _lastRequestedDeviceName,
          selectedDeviceType: _lastRequestedDeviceType,
        );
      }
      return;
    }

    if (state != BluetoothAdapterState.off &&
        state != BluetoothAdapterState.turningOff &&
        state != BluetoothAdapterState.unavailable) {
      return;
    }

    _activeScanSessionId++;
    await _scanSubscription?.cancel();
    _scanSubscription = null;
    _isScanning = false;
    _connectedDeviceId = null;
    _clearConnectionStateListeners();
    _stopAllLiveStreams();
    _error = AppStrings.makeSureBluetoothEnabled;

    for (final entry in _deviceMap.entries) {
      _deviceMap[entry.key] = entry.value.copyWith(
        isCurrentlyConnected: false,
        isLiveStreaming: false,
      );
    }

    _safeNotifyListeners();
  }

  // ─────────────────────────────────────────────
  // PAIRED DEVICE SEEDING
  // ─────────────────────────────────────────────

  void _registerPairedDevice({
    required String id,
    required String name,
    BluetoothDevice? bluetoothDevice,
    bool isCurrentlyConnected = false,
  }) {
    final nid = _normalizeId(id);
    if (nid.isEmpty) return;

    _pairedDeviceIds.add(nid);
    final visibleId = id.trim();
    if (bluetoothDevice != null) {
      _bluetoothDeviceMap[visibleId] = bluetoothDevice;
    }

    final existing = _deviceMap[visibleId];
    if (existing != null && existing.hasMeasuredSignal) return;

    _deviceMap[visibleId] = ScannedBluetoothDevice(
      id: visibleId,
      name: name.trim().isEmpty
          ? 'Paired Device ($visibleId)'
          : name.trim(),
      rssi: existing?.rssi ?? 0,
      lastSeenAt: DateTime.now(),
      bluetoothDevice: bluetoothDevice ?? existing?.bluetoothDevice,
      hasMeasuredSignal: false,
      isBondedDevice: true,
      isCurrentlyConnected:
          isCurrentlyConnected || existing?.isCurrentlyConnected == true,
      manufacturerIds: existing?.manufacturerIds ?? const {},
      appearance: existing?.appearance,
      batteryPercent: existing?.batteryPercent,
      isLiveStreaming: existing?.isLiveStreaming ?? false,
    );
  }

  Future<void> _seedPairedDevices() async {
    await _bluetoothService.rememberConnectedAndSystemDevices();

    try {
      final systemDevices = await FlutterBluePlus.systemDevices(<Guid>[
        Guid('180d'), Guid('180f'), Guid('180a'),
        Guid('1805'), Guid('fee0'), Guid('fee7'),
      ]);
      for (final device in systemDevices) {
        _bluetoothService.rememberDevice(device);
        _registerPairedDevice(
          id: device.remoteId.str,
          name: device.platformName.trim(),
          bluetoothDevice: device,
        );
        _attachConnectionStateListener(device.remoteId.str);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('[wearables] systemDevices error: $e');
    }

    try {
      final bonded = await _bluetoothService.getBondedDevices();
      for (final b in bonded) {
        final id = b['id']?.toString().trim();
        if (id == null || id.isEmpty) continue;
        final name = b['name']?.toString().trim() ?? '';
        _registerPairedDevice(
          id: id,
          name: name,
          bluetoothDevice: BluetoothDevice.fromId(id),
        );
        _attachConnectionStateListener(id);
      }
      _safeNotifyListeners();
    } catch (e) {
      if (kDebugMode) debugPrint('[wearables] getBondedDevices error: $e');
    }
  }

  // ─────────────────────────────────────────────
  // PUBLIC API
  // ─────────────────────────────────────────────

  List<ScannedBluetoothDevice> getDevices({
    String? deviceName,
    String? selectedDeviceType,
  }) {
    final filterKey = _resolveFilterKey(
      deviceName: deviceName,
      selectedDeviceType: selectedDeviceType,
    );

    if (!_isBluetoothAdapterOn) {
      final result = _deviceMap.values
          .where((d) => _isWantedWearable(d, filterKey))
          .toList()
        ..sort(_sortDevices);
      return result;
    }

    _pruneInactiveDevices();

    final result = _deviceMap.values
        .where((d) => _isAvailable(d) && _isWantedWearable(d, filterKey))
        .toList()
      ..sort(_sortDevices);

    if (kDebugMode) {
      debugPrint(
        '[wearables] getDevices: ${result.length} wearable(s). '
        'connectedId=$_connectedDeviceId',
      );
    }
    return result;
  }

  Future<int?> fetchBatteryPercent(String deviceId) async {
    final battery =
        await _bluetoothService.readBatteryPercentById(deviceId);
    if (battery != null) {
      _batteryByDeviceId[deviceId] = battery;
      final existing = _deviceMap[deviceId];
      if (existing != null) {
        _deviceMap[deviceId] = existing.copyWith(batteryPercent: battery);
        _safeNotifyListeners();
      }
      return battery;
    }
    return _batteryByDeviceId[deviceId];
  }

  // ─────────────────────────────────────────────
  // CONNECT  ←  MAIN FIX IS HERE
  // ─────────────────────────────────────────────

  Future<Map<String, dynamic>?> connectDevice(String deviceId) async {
    // ── Guard: already connected to this exact device ──
    if (_connectedDeviceId != null &&
        _normalizeId(_connectedDeviceId) == _normalizeId(deviceId)) {
      if (kDebugMode) {
        debugPrint(
          '[wearables] ✋ already connected to $deviceId — skip',
        );
      }
      // Return current state so the UI can still refresh
      final existing = _deviceMap[deviceId];
      if (existing != null) {
        return {
          'id': deviceId,
          'name': existing.name,
          'rssi': existing.rssi,
          'battery': _batteryByDeviceId[deviceId],
          'connected': true,
          'alreadyConnected': true,
        };
      }
      return null;
    }

    // ── Guard: a DIFFERENT device is already connected ──
    if (_connectedDeviceId != null) {
      if (kDebugMode) {
        debugPrint(
          '[wearables] ✋ cannot connect $deviceId — '
          '$_connectedDeviceId is already connected. '
          'Disconnect it first.',
        );
      }
      _error = AppStrings.anotherDeviceAlreadyConnected;
      _safeNotifyListeners();
      return null;
    }

    final target = _deviceMap[deviceId];
    if (target == null) {
      if (kDebugMode) {
        debugPrint('[wearables] connectDevice: not found id=$deviceId');
      }
      return null;
    }

    _error = null;
    _isConnecting = true;
    _safeNotifyListeners();

    try {
      final result = await _bluetoothService.connectById(
        target.id,
        startMonitoring: true,
      );

      if (result.connected) {
        final connectedId = result.device?.remoteId.str ?? target.id;
        final bleDevice = result.device ??
            _bluetoothDeviceMap[target.id] ??
            target.bluetoothDevice;

        // ── Mark as the ONE connected device ──
        _connectedDeviceId = connectedId;

        if (bleDevice != null) {
          _bluetoothDeviceMap[connectedId] = bleDevice;
        }

        final existing = _deviceMap[target.id];
        if (existing != null) {
          _deviceMap[target.id] = existing.copyWith(
            isCurrentlyConnected: true,
            bluetoothDevice: bleDevice,
            lastSeenAt: DateTime.now(),
          );
        }

        _attachConnectionStateListener(connectedId);
        await _startLiveStreamsForDevice(connectedId);

        final battery = _batteryByDeviceId[connectedId];

        _safeNotifyListeners();

        if (kDebugMode) {
          debugPrint(
            '[wearables] ✓ connected "${target.name}" '
            'battery=$battery%',
          );
        }

        return {
          'id': connectedId,
          'name': target.name,
          'rssi': target.rssi,
          'battery': battery,
          'connected': true,
          'alreadyConnected': false,
        };
      }

      // Scan-presence fallback
      if (target.hasMeasuredSignal && target.rssi > _minRssiThreshold) {
        if (kDebugMode) {
          debugPrint(
            '[wearables] GATT failed — scan-presence pairing '
            '"${target.name}" rssi=${target.rssi}',
          );
        }
        _connectedDeviceId = target.id;
        _safeNotifyListeners();
        return {
          'id': target.id,
          'name': target.name,
          'rssi': target.rssi,
          'battery': null,
          'connected': true,
          'alreadyConnected': false,
        };
      }

      _error = AppStrings.connectionFailed;
      _safeNotifyListeners();
      return null;
    } finally {
      _isConnecting = false;
      _safeNotifyListeners();
    }
  }

  // ─────────────────────────────────────────────
  // DISCONNECT
  // ─────────────────────────────────────────────

  Future<void> disconnectDevice(String deviceId) async {
    _stopLiveStreams(deviceId);

    try {
      final device = _bluetoothDeviceMap[deviceId] ??
          _deviceMap[deviceId]?.bluetoothDevice;
      if (device != null) {
        await device.disconnect();
      }
    } catch (e) {
      if (kDebugMode) debugPrint('[wearables] disconnect error: $e');
    }

    // Clear connected ID
    if (_normalizeId(_connectedDeviceId) == _normalizeId(deviceId)) {
      _connectedDeviceId = null;
    }

    final existing = _deviceMap[deviceId];
    if (existing != null) {
      _deviceMap[deviceId] = existing.copyWith(
        isCurrentlyConnected: false,
        isLiveStreaming: false,
      );
    }

    if (kDebugMode) {
      debugPrint('[wearables] disconnected $deviceId');
    }
    _safeNotifyListeners();
  }

  ScannedBluetoothDevice? getSelectedDevice({
    String? deviceName,
    String? selectedDeviceType,
  }) {
    if (_selectedDeviceId == null) return null;
    try {
      return getDevices(
        deviceName: deviceName,
        selectedDeviceType: selectedDeviceType,
      ).firstWhere((d) => d.id == _selectedDeviceId);
    } catch (_) {
      return null;
    }
  }

  void selectDevice(String deviceId) {
    _selectedDeviceId = deviceId;
    _safeNotifyListeners();
  }

  void setConnecting(bool value) {
    _isConnecting = value;
    _safeNotifyListeners();
  }

  // ─────────────────────────────────────────────
  // START SCAN
  // ─────────────────────────────────────────────

  Future<void> startScan({
    String? deviceName,
    String? selectedDeviceType,
  }) async {
    if (_isDisposed) return;

    _hasRequestedScan = true;
    _lastRequestedDeviceName = deviceName;
    _lastRequestedDeviceType = selectedDeviceType;

    final filterKey = _resolveFilterKey(
      deviceName: deviceName,
      selectedDeviceType: selectedDeviceType,
    );

    final scanSessionId = ++_activeScanSessionId;

    if (kDebugMode) {
      debugPrint('[wearables] startScan filter="$filterKey"');
    }

    final adapterState = await FlutterBluePlus.adapterState.first;
    if (adapterState != BluetoothAdapterState.on) {
      _scanSubscription?.cancel();
      _scanSubscription = null;
      _error = AppStrings.makeSureBluetoothEnabled;
      _isScanning = false;
      _safeNotifyListeners();
      return;
    }

    await _scanSubscription?.cancel();
    _scanSubscription = null;
    try {
      await FlutterBluePlus.stopScan();
    } catch (_) {}

    final selectedId = _selectedDeviceId;
    final selectedDevice = selectedId != null ? _deviceMap[selectedId] : null;
    final selectedBluetoothDevice =
        selectedId != null ? _bluetoothDeviceMap[selectedId] : null;
    final selectedBattery = selectedId != null ? _batteryByDeviceId[selectedId] : null;
    final selectedHeartRate =
        selectedId != null ? _heartRateByDeviceId[selectedId] : null;
    final selectedHeartRateHistory =
        selectedId != null ? _heartRateHistoryByDeviceId[selectedId] : null;

    _error = null;
    _safeNotifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (_isDisposed || scanSessionId != _activeScanSessionId) return;

    _isScanning = true;
    _safeNotifyListeners();

    try {
      final env = await _bluetoothService.ensureScanEnvironment().timeout(
        const Duration(seconds: 6),
        onTimeout: () => const WearableScanEnvironment(
          isReady: false,
          issue: WearableScanIssue.bluetoothDisabled,
          bluetoothPermissionGranted: false,
          locationPermissionGranted: false,
          locationServiceEnabled: false,
        ),
      );

      if (!env.isReady) {
        _error = _errorForScanIssue(env.issue);
        _isScanning = false;
        _safeNotifyListeners();
        return;
      }

      // Prevent old or seeded Bluetooth results from auto-populating.
      final scanStartAt = DateTime.now();
      if (_isDisposed || scanSessionId != _activeScanSessionId) return;

      _scanSubscription = _bluetoothService.scanResultsStream.listen(
        (results) {
          if (_isDisposed || scanSessionId != _activeScanSessionId) return;

          for (final result in results) {
            if (result.timeStamp.isBefore(scanStartAt)) {
              continue;
            }

            try {
              _bluetoothService.rememberScanResult(result);
            } catch (_) {}

            final id = result.device.remoteId.str;
            final nid = _normalizeId(id);
            final existing = _deviceMap[id];

            if (result.rssi <= _minRssiThreshold) continue;

            final adv = result.advertisementData;
            final platformName = result.device.platformName.trim();
            final advName = adv.advName.trim();
            final displayName = platformName.isNotEmpty
                ? platformName
                : advName.isNotEmpty
                    ? advName
                    : (existing?.name.isNotEmpty == true
                        ? existing!.name
                        : 'Unknown Device');

            final mergedMfg = {
              ...?existing?.manufacturerIds,
              ..._mfgIds(adv),
            };
            final mergedAppearance =
                adv.appearance ?? existing?.appearance;
            final serviceUuids = adv.serviceUuids
                .map((u) => u.toString().toLowerCase())
                .toList();

            final isWanted = _isWantedWearableFromScan(
              displayName,
              mergedMfg,
              mergedAppearance,
              serviceUuids,
              filterKey,
            );

            if (!isWanted) continue;

            BluetoothConnectionState? connState;
            try {
              connState = _bluetoothService.lastConnectionState(id);
            } catch (_) {}

            final isConnected =
                connState == BluetoothConnectionState.connected ||
                existing?.isCurrentlyConnected == true ||
                _normalizeId(_connectedDeviceId) == nid;

            _deviceMap[id] = ScannedBluetoothDevice(
              id: id,
              name: displayName,
              rssi: result.rssi,
              lastSeenAt: result.timeStamp,
              bluetoothDevice: result.device,
              hasMeasuredSignal: true,
              isBondedDevice: _pairedDeviceIds.contains(nid),
              isCurrentlyConnected: isConnected,
              manufacturerIds: mergedMfg,
              appearance: mergedAppearance,
              batteryPercent: existing?.batteryPercent,
              isLiveStreaming: existing?.isLiveStreaming ?? false,
            );
            _bluetoothDeviceMap[id] = result.device;

            if (kDebugMode) {
              debugPrint(
                '[wearables] ✓ "$displayName" ($id) '
                'rssi=${result.rssi} connected=$isConnected',
              );
            }
          }

          if (_deviceMap.isNotEmpty) _transientScanFailureCount = 0;
          _safeNotifyListeners();
        },
        onError: (error) {
          if (_isDisposed || scanSessionId != _activeScanSessionId) return;
          final mapped = _mapScanError(error);
          _handleMappedError(error, mapped);
          _safeNotifyListeners();
        },
      );

      await FlutterBluePlus.startScan(
        timeout: const Duration(seconds: 30),
        removeIfGone: _removeGoneFromScanAfter,
        continuousUpdates: true,
        androidUsesFineLocation: true,
      );

      if (kDebugMode) {
        debugPrint(
          '[wearables] scan done. ${_deviceMap.length} wearable(s).',
        );
      }
    } catch (e) {
      if (kDebugMode) debugPrint('[wearables] startScan exception: $e');
      final mapped = _mapScanError(e);
      if (_deviceMap.isNotEmpty && _isTransientError(e)) {
        _error = null;
      } else {
        _handleMappedError(e, mapped);
      }
    } finally {
      if (scanSessionId == _activeScanSessionId) {
        _isScanning = false;
        if (_deviceMap.isEmpty &&
            _transientScanFailureCount < _maxTransientScanRetries) {
          _transientScanFailureCount++;
          _scheduleRetry();
        }
      }
      _safeNotifyListeners();
    }
  }

  // ─────────────────────────────────────────────
  // DISPOSE
  // ─────────────────────────────────────────────

  @override
  void dispose() {
    _isDisposed = true;
    _scanRetryTimer?.cancel();
    _adapterStateSubscription?.cancel();
    _scanSubscription?.cancel();
    _clearConnectionStateListeners();
    _stopAllLiveStreams();
    try {
      FlutterBluePlus.stopScan();
    } catch (_) {}
    super.dispose();
  }
}