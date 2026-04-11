import 'dart:async';

import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/shared/services/wearable_bluetooth_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class ScannedBluetoothDevice {
  final String id;
  final String name;
  final int rssi;
  final DateTime lastSeenAt;
  final BluetoothDevice? bluetoothDevice;
  final bool hasMeasuredSignal;
  final bool isBondedDevice;
  final bool isCurrentlyConnected;
  /// Bluetooth SIG company identifiers from advertisement manufacturer data.
  final Set<int> manufacturerIds;
  /// BLE appearance value when provided by the stack (e.g. wristwatch = 192).
  final int? appearance;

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
  });
}

class WearablesSearchProvider with ChangeNotifier {
  final WearableBluetoothService _bluetoothService =
      WearableBluetoothService.instance;

  StreamSubscription<List<ScanResult>>? _scanSubscription;
  StreamSubscription<BluetoothAdapterState>? _adapterStateSubscription;
  final Map<String, StreamSubscription<BluetoothConnectionState>>
  _connectionStateSubscriptions =
      <String, StreamSubscription<BluetoothConnectionState>>{};
  Timer? _scanRetryTimer;
  bool _isScanning = false;
  bool _isConnecting = false;
  String? _error;
  String? _selectedDeviceId;
  bool _isDisposed = false;
  static const Duration _activeSignalWindow = Duration(seconds: 12);
  static const Duration _removeGoneFromScanAfter = Duration(seconds: 8);
  static const Duration _scanRetryDelay = Duration(seconds: 2);
  static const int _maxTransientScanRetries = 3;
  int _activeScanSessionId = 0;
  int _transientScanFailureCount = 0;
  bool _hasRequestedScan = false;
  String? _lastRequestedDeviceName;
  String? _lastRequestedDeviceType;
  final Set<String> _pairedDeviceIds = <String>{};
  final Map<String, ScannedBluetoothDevice> _deviceMap =
      <String, ScannedBluetoothDevice>{};
  final Map<String, BluetoothDevice> _bluetoothDeviceMap =
      <String, BluetoothDevice>{};
  final Map<String, int> _batteryByDeviceId = <String, int>{};

  /// Bluetooth SIG company IDs commonly seen on watches / bands.
  /// https://www.bluetooth.com/specifications/assigned-numbers/company-identifiers/
  static const Set<int> _watchlikeManufacturerCompanyIds = {
    0x004c, // 76   Apple
    0x0075, // 117  Samsung Electronics
    0x0087, // 135  Garmin International
    0x006b, // 107  Polar Electro Oy
    0x0157, // 343  Anhui Huami (Amazfit / Zepp / Xiaomi ecosystem)
    0x00e0, // 224  Google
    0x012d, // 301  Fossil Group
    0x0171, // 369  OnePlus Technology
    0x0198, // 408  Montblanc Simplo
    0x02e6, // 742  Huawei Technologies (also uses 16-bit aliases below)
    0xfd9c, // 64924 Huawei
    0xfd9d, // 64925 Huawei
    0xfdd0, // 64976 Huawei
    0xfdd1, // 64977 Huawei
    0xfe35, // 65077 Huawei
    0xfe36, // 65078 Huawei
    0xfe86, // 65158 Huawei
    0xfdab, // 64939 Xiaomi Inc.
    0xfdac, // 64940 Xiaomi Inc.
    0xfdaa, // 64938 Xiaomi Inc.
  };

  /// Wristwatch / watch appearance range (Bluetooth assigned appearance).
  static const int _appearanceWristwatchMin = 192;
  static const int _appearanceWristwatchMax = 199;

  /// Unnamed devices must be very close to reduce random BLE peripherals.
  static const int _unnamedWatchMinRssi = -70;

  static final Set<String> _nonWatchNameHints = {
    'tv',
    'printer',
    'keyboard',
    'speaker',
    'headphones',
    'headset',
    'airpods',
    'airpod',
    'earbuds',
    'sonos',
    'laptop',
    'chrome',
    'chromecast',
    'mouse',
    'buds',
    'jbl',
    'bose',
    'vehicle',
  };

  WearablesSearchProvider() {
    _adapterStateSubscription = _bluetoothService.adapterStateStream.listen((
      state,
    ) {
      if (_isDisposed) {
        return;
      }
      unawaited(_handleAdapterStateChange(state));
    });
  }

  bool get isScanning => _isScanning;
  bool get isConnecting => _isConnecting;
  String? get error => _error;
  String? get selectedDeviceId => _selectedDeviceId;

  void _safeNotifyListeners() {
    if (_isDisposed) return;
    notifyListeners();
  }

  String _normalizeDeviceId(String? raw) {
    return (raw ?? '').trim().toLowerCase();
  }

  String _resolveFilterKey({String? deviceName, String? selectedDeviceType}) {
    final typeKey = (selectedDeviceType ?? '').trim().toLowerCase();
    if (typeKey.isNotEmpty) return typeKey;
    return (deviceName ?? '').trim().toLowerCase();
  }

  /// True when [filterKey] is only smart-watch or smart-ring setup (strict list).
  bool _isStrictWearableTypeFilter(String filterKey) {
    final k = filterKey.toLowerCase();
    return k.contains('watch') || k.contains('ring');
  }

  bool _matchesRingName(String name) {
    final n = name.toLowerCase().trim();
    if (n.isEmpty || n == 'unknown device') return false;
    // Avoid substring false positives (e.g. "during", "buffering").
    if (RegExp(r'\bring\b').hasMatch(n)) return true;
    return n.contains('oura') ||
        n.contains('ringconn') ||
        n.contains('ultrahuman') ||
        n.contains('circular');
  }

  bool _matchesWatchName(String name) {
    final n = name.toLowerCase().trim();
    if (n.isEmpty || n == 'unknown device') return false;
    if (_matchesRingName(name)) return false;

    if (n.contains('watch')) return true;
    if (RegExp(r'\bband\b').hasMatch(n)) return true;
    if (n.contains('galaxy')) return true;
    if (n.contains('garmin')) return true;
    if (n.contains('fitbit')) return true;
    if (n.contains('amazfit')) return true;
    if (n.contains('zepp')) return true;
    if (n.contains('polar')) return true;
    if (n.contains('coros')) return true;
    if (n.contains('suunto')) return true;
    if (n.contains('ticwatch')) return true;
    if (n.contains('wear')) return true;
    if (n.contains('gts') || n.contains('gtr')) return true;
    if (n.contains('huawei') || n.contains('honor')) return true;
    if (n.contains('fossil') || n.contains('skagen')) return true;
    if (n.contains('michael kors') || n.contains('diesel')) return true;
    if (n.contains('casio') || n.contains('citizen')) return true;
    // Common no-name BLE watch chips / clones
    if (RegExp(
      r'\b(hw\d+|t800|y68|dtno|w\d+|smart\s*watch)\b',
      caseSensitive: false,
    ).hasMatch(n)) {
      return true;
    }
    return false;
  }

  Set<int> _manufacturerIdsFromAdvertisement(AdvertisementData adv) {
    return adv.manufacturerData.keys.toSet();
  }

  bool _isWatchLikeAppearance(int? appearance) {
    if (appearance == null) return false;
    return appearance >= _appearanceWristwatchMin &&
        appearance <= _appearanceWristwatchMax;
  }

  bool _hasWatchlikeManufacturer(Set<int> ids) {
    for (final id in ids) {
      if (_watchlikeManufacturerCompanyIds.contains(id)) return true;
    }
    return false;
  }

  bool _nameHintsNonWatch(String nameLower) {
    for (final hint in _nonWatchNameHints) {
      if (nameLower.contains(hint)) return true;
    }
    return false;
  }

  bool _looksLikeMacAddress(String raw) {
    final s = raw.trim();
    final compact = s.replaceAll(RegExp(r'[:-]'), '');
    if (compact.length == 12 &&
        RegExp(r'^[0-9A-Fa-f]{12}$', caseSensitive: false).hasMatch(compact)) {
      return true;
    }
    return RegExp(
      r'^([0-9A-Fa-f]{2}[:-]){5}([0-9A-Fa-f]{2})$',
      caseSensitive: false,
    ).hasMatch(s);
  }

  bool _isLikelyUnnamedNearbyWatch(ScannedBluetoothDevice d) {
    if (!d.hasMeasuredSignal || d.rssi < _unnamedWatchMinRssi) return false;
    final n = d.name.toLowerCase();
    if (_nameHintsNonWatch(n)) return false;
    if (_matchesRingName(d.name)) return false;
    if (n.contains('unknown')) return true;
    if (_looksLikeMacAddress(d.id)) return true;
    final paren = RegExp(
      r'\(([0-9A-Fa-f:]{11,})\)',
      caseSensitive: false,
    ).firstMatch(n);
    if (paren != null && _looksLikeMacAddress(paren.group(1)!)) {
      return true;
    }
    return false;
  }

  bool _matchesWatchDevice(ScannedBluetoothDevice device) {
    if (_matchesRingName(device.name)) return false;
    if (_matchesWatchName(device.name)) return true;
    if (_hasWatchlikeManufacturer(device.manufacturerIds)) return true;
    if (_isWatchLikeAppearance(device.appearance)) return true;
    return _isLikelyUnnamedNearbyWatch(device);
  }

  bool _matchesRingDevice(ScannedBluetoothDevice device) {
    return _matchesRingName(device.name);
  }

  bool _deviceMatchesFilter(ScannedBluetoothDevice device, String filterKey) {
    final fk = filterKey.toLowerCase();
    if (fk.contains('watch')) {
      return _matchesWatchDevice(device);
    }
    if (fk.contains('ring')) {
      return _matchesRingDevice(device);
    }

    final name = device.name.toLowerCase();
    if (fk.contains('phone') || fk.contains('smartphone')) {
      return name.contains('phone') ||
          name.contains('pixel') ||
          name.contains('iphone') ||
          name.contains('android');
    }
    if (fk.contains('fitness') || fk.contains('tracker')) {
      return name.contains('fitness') ||
          name.contains('tracker') ||
          name.contains('band');
    }
    return true;
  }

  bool _isDeviceActivelyAvailable(ScannedBluetoothDevice device) {
    // Phone Bluetooth is on (scan only runs in that state). A peripheral must
    // be actively connected to this phone or currently advertising — we cannot
    // read the watch's own Bluetooth toggle, but no advertisement implies it
    // is off or out of range.
    if (device.isBondedDevice) {
      if (device.isCurrentlyConnected) {
        return true;
      }
      if (device.hasMeasuredSignal) {
        if (device.rssi == 0 || device.rssi <= -95) {
          return false;
        }
        final age = DateTime.now().difference(device.lastSeenAt);
        return age <= _activeSignalWindow;
      }
      return false;
    }

    if (!device.hasMeasuredSignal) {
      if (!device.isCurrentlyConnected) {
        return false;
      }

      final age = DateTime.now().difference(device.lastSeenAt);
      return age <= _activeSignalWindow;
    }

    if (device.rssi == 0 || device.rssi <= -95) {
      return false;
    }

    final age = DateTime.now().difference(device.lastSeenAt);
    return age <= _activeSignalWindow;
  }

  bool _isLikelyTransientScanError(Object error) {
    final raw = error.toString().toLowerCase();
    return raw.contains('already') ||
        raw.contains('cancelled') ||
        raw.contains('canceled') ||
        raw.contains('stopped') ||
        raw.contains('in progress') ||
        raw.contains('application registration failed') ||
        raw.contains('scan failed') ||
        raw.contains('scanning too frequently') ||
        raw.contains('too frequently') ||
        raw.contains('internal error') ||
        raw.contains('out of hardware resources') ||
        raw.contains('scanner') ||
        raw.contains('error code 2') ||
        raw.contains('error 2') ||
        raw.contains('error code 6') ||
        raw.contains('error 6');
  }

  void _scheduleTransientRetry() {
    if (_isDisposed || !_hasRequestedScan) return;
    if (_scanRetryTimer?.isActive ?? false) return;

    _scanRetryTimer = Timer(_scanRetryDelay, () {
      if (_isDisposed) return;
      unawaited(
        startScan(
          deviceName: _lastRequestedDeviceName,
          selectedDeviceType: _lastRequestedDeviceType,
        ),
      );
    });
  }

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

  void _attachConnectionStateListener(String deviceId) {
    final normalizedId = _normalizeDeviceId(deviceId);
    if (normalizedId.isEmpty ||
        _connectionStateSubscriptions.containsKey(normalizedId)) {
      return;
    }

    _connectionStateSubscriptions[normalizedId] = _bluetoothService
        .connectionStream(deviceId)
        .listen((state) {
          final isConnected = state == BluetoothConnectionState.connected;

          final targetEntry = _deviceMap.entries.firstWhere(
            (entry) => _normalizeDeviceId(entry.key) == normalizedId,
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

          if (targetEntry.key.isEmpty) {
            return;
          }

          final existing = targetEntry.value;
          _deviceMap[targetEntry.key] = ScannedBluetoothDevice(
            id: existing.id,
            name: existing.name,
            rssi: existing.rssi,
            lastSeenAt: DateTime.now(),
            bluetoothDevice: existing.bluetoothDevice,
            hasMeasuredSignal: existing.hasMeasuredSignal,
            isBondedDevice: existing.isBondedDevice,
            isCurrentlyConnected: isConnected,
            manufacturerIds: existing.manufacturerIds,
            appearance: existing.appearance,
          );
          _safeNotifyListeners();
        });
  }

  void _clearConnectionStateListeners() {
    for (final sub in _connectionStateSubscriptions.values) {
      unawaited(sub.cancel());
    }
    _connectionStateSubscriptions.clear();
  }

  void _handleMappedScanError(Object rawError, String mappedError) {
    if (mappedError == AppStrings.bluetoothScanFailed &&
        _isLikelyTransientScanError(rawError) &&
        _transientScanFailureCount < _maxTransientScanRetries) {
      _transientScanFailureCount++;
      _error = null;
      _scheduleTransientRetry();
      return;
    }

    if (mappedError == AppStrings.bluetoothScanFailed) {
      _error = null;
      return;
    }

    _error = mappedError;
  }

  void _pruneInactiveDevices() {
    final now = DateTime.now();
    final staleIds = _deviceMap.entries
        .where((entry) {
          final device = entry.value;
          if (!device.hasMeasuredSignal) {
            if (!device.isCurrentlyConnected) {
              return true;
            }

            final age = now.difference(device.lastSeenAt);
            return age > _activeSignalWindow;
          }

          if (device.rssi == 0 || device.rssi <= -95) {
            return true;
          }

          final age = now.difference(device.lastSeenAt);
          return age > _activeSignalWindow;
        })
        .map((entry) => entry.key)
        .toList();

    for (final id in staleIds) {
      final normalizedId = _normalizeDeviceId(id);
      _connectionStateSubscriptions.remove(normalizedId)?.cancel();
      _deviceMap.remove(id);
      _bluetoothDeviceMap.remove(id);
      _batteryByDeviceId.remove(id);
      if (_selectedDeviceId == id) {
        _selectedDeviceId = null;
      }
    }
  }

  Future<void> _handleAdapterStateChange(BluetoothAdapterState state) async {
    if (_isDisposed) return;

    if (state == BluetoothAdapterState.on) {
      final shouldAutoScan =
          _hasRequestedScan &&
          !_isScanning &&
          (_error == AppStrings.makeSureBluetoothEnabled || _deviceMap.isEmpty);
      if (!shouldAutoScan) {
        return;
      }

      await startScan(
        deviceName: _lastRequestedDeviceName,
        selectedDeviceType: _lastRequestedDeviceType,
      );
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
    _selectedDeviceId = null;
    _deviceMap.clear();
    _pairedDeviceIds.clear();
    _bluetoothDeviceMap.clear();
    _batteryByDeviceId.clear();
    _clearConnectionStateListeners();
    _error = AppStrings.makeSureBluetoothEnabled;
    _safeNotifyListeners();
  }

  int _sortDevices(ScannedBluetoothDevice a, ScannedBluetoothDevice b) {
    if (a.isCurrentlyConnected != b.isCurrentlyConnected) {
      return a.isCurrentlyConnected ? -1 : 1;
    }

    final aIsAvailable = _isDeviceActivelyAvailable(a);
    final bIsAvailable = _isDeviceActivelyAvailable(b);
    if (aIsAvailable != bIsAvailable) {
      return aIsAvailable ? -1 : 1;
    }

    if (a.isBondedDevice != b.isBondedDevice) {
      return a.isBondedDevice ? -1 : 1;
    }

    if (a.hasMeasuredSignal != b.hasMeasuredSignal) {
      return a.hasMeasuredSignal ? -1 : 1;
    }

    final signalStrength = b.rssi.compareTo(a.rssi);
    if (signalStrength != 0) {
      return signalStrength;
    }

    return a.name.toLowerCase().compareTo(b.name.toLowerCase());
  }

  void _registerPairedDevice({
    required String id,
    required String name,
    BluetoothDevice? bluetoothDevice,
    bool isCurrentlyConnected = false,
  }) {
    final normalizedId = _normalizeDeviceId(id);
    if (normalizedId.isEmpty) {
      return;
    }

    _pairedDeviceIds.add(normalizedId);

    final visibleId = id.trim();
    if (bluetoothDevice != null) {
      _bluetoothDeviceMap[visibleId] = bluetoothDevice;
    }

    final existing = _deviceMap[visibleId];
    if (existing != null && existing.hasMeasuredSignal) {
      return;
    }

    _deviceMap[visibleId] = ScannedBluetoothDevice(
      id: visibleId,
      name: name.trim().isEmpty ? 'Paired Device ($visibleId)' : name.trim(),
      rssi: existing?.rssi ?? 0,
      lastSeenAt: DateTime.now(),
      bluetoothDevice: bluetoothDevice ?? existing?.bluetoothDevice,
      hasMeasuredSignal: false,
      isBondedDevice: true,
      isCurrentlyConnected:
          isCurrentlyConnected || existing?.isCurrentlyConnected == true,
      manufacturerIds: existing?.manufacturerIds ?? const {},
      appearance: existing?.appearance,
    );
  }

  Future<bool> _isGattConnected(BluetoothDevice device) async {
    try {
      final state = await device.connectionState.first.timeout(
        const Duration(milliseconds: 900),
        onTimeout: () => BluetoothConnectionState.disconnected,
      );
      return state == BluetoothConnectionState.connected;
    } catch (_) {
      return false;
    }
  }

  /// Seeds OS-paired devices. When [strictWearablePairing] is true (smart watch /
  /// ring add flow), only devices with a **live GATT connected** state are listed —
  /// no bonded-only or system-cache entries (they stay visible when the wearable
  /// radio is off).
  Future<void> _seedPairedDevices({
    required bool strictWearablePairing,
  }) async {
    await _bluetoothService.rememberConnectedAndSystemDevices();

    try {
      final connectedDevices = FlutterBluePlus.connectedDevices;
      for (final device in connectedDevices) {
        if (!await _isGattConnected(device)) {
          continue;
        }
        _bluetoothService.rememberDevice(device);
        _registerPairedDevice(
          id: device.remoteId.str,
          name: device.platformName.trim(),
          bluetoothDevice: device,
          isCurrentlyConnected: true,
        );
        _attachConnectionStateListener(device.remoteId.str);
      }
    } catch (_) {}

    if (strictWearablePairing) {
      if (kDebugMode) {
        debugPrint(
          '[wearables] strict pairing: skipping systemDevices + bonded seed',
        );
      }
      _safeNotifyListeners();
      return;
    }

    try {
      final systemDevices = await FlutterBluePlus.systemDevices(<Guid>[
        Guid('180d'), // Heart Rate
        Guid('180f'), // Battery
        Guid('180a'), // Device Information
        Guid('1805'), // Current Time
        Guid('fee0'), // Mi Band
        Guid('fee7'), // Tencent
      ]);
      for (final device in systemDevices) {
        if (!await _isGattConnected(device)) {
          continue;
        }
        _bluetoothService.rememberDevice(device);
        _registerPairedDevice(
          id: device.remoteId.str,
          name: device.platformName.trim(),
          bluetoothDevice: device,
          isCurrentlyConnected: true,
        );
        _attachConnectionStateListener(device.remoteId.str);
      }
    } catch (_) {}

    try {
      final bondedDevices = await _bluetoothService.getBondedDevices();
      var bondedCount = 0;
      for (final bonded in bondedDevices) {
        final id = bonded['id']?.toString().trim();
        if (id == null || id.isEmpty) {
          continue;
        }

        final name = bonded['name']?.toString().trim() ?? '';
        _registerPairedDevice(
          id: id,
          name: name,
          bluetoothDevice: BluetoothDevice.fromId(id),
        );
        _attachConnectionStateListener(id);
        bondedCount++;
      }

      if (bondedCount > 0) {
        if (kDebugMode) {
          debugPrint(
            '[wearables] seeded $bondedCount OS-bonded device(s) — notifying UI',
          );
        }
        _safeNotifyListeners();
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[wearables] getBondedDevices failed: $e');
      }
    }
  }

  String _mapScanError(Object error) {
    if (error is PlatformException) {
      final code = error.code.toLowerCase();
      final message = (error.message ?? '').toLowerCase();

      if (message.contains('location services are required') ||
          message.contains('location service') ||
          code.contains('startscan')) {
        return AppStrings.bluetoothLocationServicesRequired;
      }

      if (message.contains('permission') || code.contains('permission')) {
        return AppStrings.bluetoothPermissionsRequired;
      }

      if (message.contains('not supported')) {
        return AppStrings.bluetoothNotSupported;
      }

      if (message.contains('bluetooth') &&
          (message.contains('off') || message.contains('disabled'))) {
        return AppStrings.makeSureBluetoothEnabled;
      }
    }

    final raw = error.toString().toLowerCase();
    if (raw.contains('location services are required') ||
        raw.contains('location service')) {
      return AppStrings.bluetoothLocationServicesRequired;
    }
    if (raw.contains('permission')) {
      return AppStrings.bluetoothPermissionsRequired;
    }
    if (raw.contains('not supported')) {
      return AppStrings.bluetoothNotSupported;
    }

    if (raw.contains('bluetooth') &&
        (raw.contains('off') || raw.contains('disabled'))) {
      return AppStrings.makeSureBluetoothEnabled;
    }

    return AppStrings.bluetoothScanFailed;
  }

  List<ScannedBluetoothDevice> getDevices({
    String? deviceName,
    String? selectedDeviceType,
  }) {
    _pruneInactiveDevices();

    final filterKey = _resolveFilterKey(
      deviceName: deviceName,
      selectedDeviceType: selectedDeviceType,
    );
    final templateName = (deviceName ?? '').toLowerCase().trim();

    final values = _deviceMap.values.where((device) {
      final name = device.name.toLowerCase();

      // Do not show the template placeholder name in the scan results.
      if (templateName.isNotEmpty && name == templateName) {
        return false;
      }

      return true;
    }).toList()..sort(_sortDevices);

    final allActive = values.where(_isDeviceActivelyAvailable).toList();

    final strictType = _isStrictWearableTypeFilter(filterKey);

    final matchingValues = allActive.where((device) {
      if (!strictType && device.isBondedDevice) {
        return true;
      }
      return _deviceMatchesFilter(device, filterKey);
    }).toList()..sort(_sortDevices);

    if (strictType) {
      // Smart watch / smart ring flows: list only that category (no TVs, phones, etc.).
      return matchingValues;
    }

    final nonMatchingValues = allActive.where((device) {
      if (device.isBondedDevice) {
        return false;
      }
      return !_deviceMatchesFilter(device, filterKey);
    }).toList()..sort(_sortDevices);

    return [...matchingValues, ...nonMatchingValues];
  }

  Future<int?> fetchBatteryPercent(String deviceId) async {
    final battery = await _bluetoothService.readBatteryPercentById(deviceId);
    if (battery != null) {
      _batteryByDeviceId[deviceId] = battery;
      return battery;
    }
    return _batteryByDeviceId[deviceId];
  }

  Future<Map<String, dynamic>?> connectDevice(String deviceId) async {
    final target = _deviceMap[deviceId];
    if (target == null) {
      if (kDebugMode) {
        debugPrint(
          '[wearables] connectDevice: no device found for id=$deviceId',
        );
      }
      return null;
    }

    if (kDebugMode) {
      debugPrint(
        '[wearables] connect requested: ${target.id} (${target.name}) rssi=${target.rssi}',
      );
    }

    _error = null;
    final result = await _bluetoothService.connectById(
      target.id,
      startMonitoring: true,
    );

    if (result.connected) {
      // Full GATT connection succeeded — read live battery
      final connectedId = result.device?.remoteId.str ?? target.id;
      final battery =
          result.batteryPercent ??
          await _bluetoothService.readBatteryPercentById(connectedId);

      if (battery != null) {
        _batteryByDeviceId[connectedId] = battery;
      }

      final existing = _deviceMap[target.id];
      if (existing != null) {
        _deviceMap[target.id] = ScannedBluetoothDevice(
          id: existing.id,
          name: existing.name,
          rssi: existing.rssi,
          lastSeenAt: DateTime.now(),
          bluetoothDevice: result.device ?? existing.bluetoothDevice,
          hasMeasuredSignal: existing.hasMeasuredSignal,
          isBondedDevice: existing.isBondedDevice,
          isCurrentlyConnected: true,
          manufacturerIds: existing.manufacturerIds,
          appearance: existing.appearance,
        );
      }

      _attachConnectionStateListener(connectedId);
      _safeNotifyListeners();

      if (kDebugMode) {
        debugPrint(
          '[wearables] GATT connected: id=$connectedId battery=$battery',
        );
      }

      return <String, dynamic>{
        'id': connectedId,
        'name': target.name,
        'rssi': target.rssi,
        'battery': battery,
        'connected': true,
      };
    }

    // --- SCAN FALLBACK ---
    // Most real-world watches (Galaxy Watch, Xiaomi, Apple Watch via Bluetooth)
    // are managed by a companion app and refuse direct GATT connections.
    // They DO show up in BLE scan, which means the device is nearby and belongs
    // to this user. We allow pairing through scan presence alone.
    if (target.hasMeasuredSignal && target.rssi > -100) {
      if (kDebugMode) {
        debugPrint(
          '[wearables] GATT connect failed for ${target.name} (${result.error}). '
          'Falling back to scan-presence pairing. rssi=${target.rssi}',
        );
      }

      _safeNotifyListeners();

      return <String, dynamic>{
        'id': target.id,
        'name': target.name,
        'rssi': target.rssi,
        'battery': null, // will be RSSI-estimated in controller
        'connected': true, // device IS present — verified by scan signal
      };
    }

    // Device has no scan signal — genuine connection failure
    _error = AppStrings.connectionFailed;
    if (kDebugMode) {
      debugPrint(
        '[wearables] connect failed: id=${target.id}, error=${result.error}',
      );
    }
    _safeNotifyListeners();
    return null;
  }

  ScannedBluetoothDevice? getSelectedDevice({
    String? deviceName,
    String? selectedDeviceType,
  }) {
    if (_selectedDeviceId == null) return null;
    final devices = getDevices(
      deviceName: deviceName,
      selectedDeviceType: selectedDeviceType,
    );
    for (final d in devices) {
      if (d.id == _selectedDeviceId) {
        return d;
      }
    }
    return null;
  }

  void selectDevice(String deviceId) {
    _selectedDeviceId = deviceId;
    _safeNotifyListeners();
  }

  void setConnecting(bool value) {
    _isConnecting = value;
    _safeNotifyListeners();
  }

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
    if (kDebugMode && filterKey.isNotEmpty) {
      debugPrint('BLE scan started with filter: $filterKey');
    }

    await _scanSubscription?.cancel();
    _scanSubscription = null;

    await _bluetoothService.stopScan();

    await Future<void>.delayed(const Duration(milliseconds: 400));

    _isScanning = true;
    _error = null;
    _selectedDeviceId = null;
    // We purposely don't clear the map here to avoid UI flickering 
    // when 'Scan Again' is pressed. FlutterBluePlus provides a full list 
    // of results on each broadcast, and our filtering logic handles updates.

    try {
      final scanEnvironment = await _bluetoothService.ensureScanEnvironment();
      if (!scanEnvironment.isReady) {
        _error = _errorForScanIssue(scanEnvironment.issue);
        return;
      }

      await _seedPairedDevices(
        strictWearablePairing: _isStrictWearableTypeFilter(filterKey),
      );
      _safeNotifyListeners();

      _scanSubscription = _bluetoothService.scanResultsStream.listen(
        (results) {
          if (_isDisposed || scanSessionId != _activeScanSessionId) {
            return;
          }

          for (final result in results) {
            _bluetoothService.rememberScanResult(result);

            final id = result.device.remoteId.str;
            final normalizedId = _normalizeDeviceId(id);
            final existing = _deviceMap[id];
            final platformName = result.device.platformName.trim();
            final advName = result.advertisementData.advName.trim();
            final lastSeenAt = result.timeStamp;
            final currentState = _bluetoothService.lastConnectionState(id);

            if (result.rssi == 0 || result.rssi <= -95) {
              continue;
            }

            if (DateTime.now().difference(lastSeenAt) > _activeSignalWindow) {
              continue;
            }

            final displayName = platformName.isNotEmpty
                ? platformName
                : advName.isNotEmpty
                ? advName
                : (existing?.name ?? 'Unknown Device ($id)');

            if (kDebugMode) {
              final adv = result.advertisementData;
              debugPrint(
                'RAW DEVICE: $platformName | $advName | id=$id | rssi=${result.rssi} '
                '| mfg=${adv.manufacturerData.keys.toList()} | ap=${adv.appearance}',
              );
            }

            final adv = result.advertisementData;
            final mergedMfg = {
              ...?existing?.manufacturerIds,
              ..._manufacturerIdsFromAdvertisement(adv),
            };
            final mergedAppearance = adv.appearance ?? existing?.appearance;

            _deviceMap[id] = ScannedBluetoothDevice(
              id: id,
              name: displayName,
              rssi: result.rssi,
              lastSeenAt: lastSeenAt,
              bluetoothDevice: result.device,
              hasMeasuredSignal: true,
              isBondedDevice: _pairedDeviceIds.contains(normalizedId),
              isCurrentlyConnected:
                  currentState == BluetoothConnectionState.connected ||
                  existing?.isCurrentlyConnected == true,
              manufacturerIds: mergedMfg,
              appearance: mergedAppearance,
            );
            _bluetoothDeviceMap[id] = result.device;
          }

          _pruneInactiveDevices();
          if (_deviceMap.isNotEmpty) {
            _transientScanFailureCount = 0;
          }
          _safeNotifyListeners();
        },
        onError: (error) {
          if (_isDisposed || scanSessionId != _activeScanSessionId) {
            return;
          }
          final mappedError = _mapScanError(error);
          _handleMappedScanError(error, mappedError);
          _safeNotifyListeners();
        },
      );

      await _bluetoothService.startScan(
        timeout: const Duration(seconds: 15),
        removeIfGone: _removeGoneFromScanAfter,
        androidUsesFineLocation:
            true, // Required for accurate RSSI on Android 12+
      );
    } catch (e) {
      final mappedError = _mapScanError(e);
      if (_deviceMap.isNotEmpty &&
          (mappedError == AppStrings.bluetoothLocationServicesRequired ||
              _isLikelyTransientScanError(e))) {
        _error = null;
      } else {
        _handleMappedScanError(e, mappedError);
      }
    } finally {
      if (scanSessionId == _activeScanSessionId) {
        _isScanning = false;
      }
      _safeNotifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _scanRetryTimer?.cancel();
    _adapterStateSubscription?.cancel();
    _scanSubscription?.cancel();
    _clearConnectionStateListeners();
    unawaited(_bluetoothService.stopScan());
    super.dispose();
  }
}
