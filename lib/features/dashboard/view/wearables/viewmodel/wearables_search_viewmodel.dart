import 'dart:async';

import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';

class ScannedBluetoothDevice {
  final String id;
  final String name;
  final int rssi;
  final DateTime lastSeenAt;
  final BluetoothDevice? bluetoothDevice;
  final bool hasMeasuredSignal;
  final bool isBondedDevice;

  const ScannedBluetoothDevice({
    required this.id,
    required this.name,
    required this.rssi,
    required this.lastSeenAt,
    this.bluetoothDevice,
    this.hasMeasuredSignal = true,
    this.isBondedDevice = false,
  });
}

class WearablesSearchProvider with ChangeNotifier {
  static const MethodChannel _bluetoothChannel = MethodChannel(
    'afiawellness/bluetooth',
  );
  StreamSubscription<List<ScanResult>>? _scanSubscription;
  StreamSubscription<BluetoothAdapterState>? _adapterStateSubscription;
  Timer? _scanRetryTimer;
  bool _isScanning = false;
  bool _isConnecting = false;
  String? _error;
  String? _selectedDeviceId;
  bool _isDisposed = false;
  static const Duration _activeSignalWindow = Duration(seconds: 15);
  static const Duration _removeGoneFromScanAfter = Duration(seconds: 10);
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

  WearablesSearchProvider() {
    _adapterStateSubscription = FlutterBluePlus.adapterState.listen((state) {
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

  bool _matchesWatchName(String name) {
    return name.contains('watch') ||
        name.contains('apple watch') ||
        name.contains('galaxy watch') ||
        name.contains('fitbit') ||
        name.contains('garmin') ||
        name.contains('amazfit') ||
        name.contains('cmf') ||
        name.contains('noise') ||
        name.contains('boat') ||
        name.contains('mibro') ||
        name.contains('redmi') ||
        name.contains('realme') ||
        name.contains('haylou') ||
        name.contains('suunto') ||
        name.contains('polar') ||
        name.contains('whoop') ||
        name.contains('ticwatch') ||
        name.contains('oneplus watch') ||
        name.contains('huawei watch');
  }

  bool _matchesRingName(String name) {
    return name.contains('ring') ||
        name.contains('oura') ||
        name.contains('ringconn') ||
        name.contains('ultrahuman') ||
        name.contains('circular') ||
        name.contains('galaxy ring');
  }

  bool _isDeviceActivelyAvailable(ScannedBluetoothDevice device) {
    if (!device.hasMeasuredSignal || device.isBondedDevice) {
      return true;
    }

    if (device.rssi == 0 || device.rssi <= -100) {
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
          if (!device.hasMeasuredSignal || device.isBondedDevice) {
            return false;
          }

          if (device.rssi == 0 || device.rssi <= -100) {
            return true;
          }

          final age = now.difference(device.lastSeenAt);
          return age > _activeSignalWindow;
        })
        .map((entry) => entry.key)
        .toList();

    for (final id in staleIds) {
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
    _error = AppStrings.makeSureBluetoothEnabled;
    _safeNotifyListeners();
  }

  bool _matchesFilter({
    required String name,
    required String filterKey,
  }) {
    if (filterKey.contains('watch')) {
      return _matchesWatchName(name);
    }

    if (filterKey.contains('ring')) {
      return _matchesRingName(name);
    }

    if (filterKey.contains('phone') || filterKey.contains('smartphone')) {
      return name.contains('phone') ||
          name.contains('pixel') ||
          name.contains('iphone') ||
          name.contains('android');
    }

    if (filterKey.contains('fitness') || filterKey.contains('tracker')) {
      return name.contains('fitness') ||
          name.contains('tracker') ||
          name.contains('band');
    }

    return true;
  }

  int _sortDevices(ScannedBluetoothDevice a, ScannedBluetoothDevice b) {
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
      lastSeenAt: existing?.lastSeenAt ?? DateTime.now(),
      bluetoothDevice: bluetoothDevice ?? existing?.bluetoothDevice,
      hasMeasuredSignal: false,
      isBondedDevice: true,
    );
  }

  Future<void> _seedPairedDevices() async {
    try {
      final connectedDevices = FlutterBluePlus.connectedDevices;
      for (final device in connectedDevices) {
        _registerPairedDevice(
          id: device.remoteId.str,
          name: device.platformName.trim(),
          bluetoothDevice: device,
        );
      }
    } catch (_) {}

    try {
      final systemDevices = await FlutterBluePlus.connectedSystemDevices;
      for (final device in systemDevices) {
        _registerPairedDevice(
          id: device.remoteId.str,
          name: device.platformName.trim(),
          bluetoothDevice: device,
        );
      }
    } catch (_) {}

    try {
      final raw = await _bluetoothChannel.invokeMethod<dynamic>(
        'getBondedDevices',
      );

      if (raw is! List) {
        return;
      }

      for (final item in raw) {
        if (item is! Map) {
          continue;
        }

        final id = item['id']?.toString();
        if (id == null || id.trim().isEmpty) {
          continue;
        }

        final name = item['name']?.toString() ?? '';
        _registerPairedDevice(id: id, name: name);
      }
    } catch (_) {}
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

  Future<bool> _ensureBluetoothPermissions() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return true;
    }

    try {
      final scanStatus = await Permission.bluetoothScan.request();
      final connectStatus = await Permission.bluetoothConnect.request();

      // Keep older Android devices functional where bluetoothScan/connect may
      // map differently by also checking location permission.
      final locationStatus = await Permission.locationWhenInUse.request();
      final legacyLocationStatus = await Permission.location.request();

      final hasBluetoothAccess =
          scanStatus.isGranted && connectStatus.isGranted;
      final hasLegacyLocation =
          locationStatus.isGranted || legacyLocationStatus.isGranted;

      return hasBluetoothAccess || hasLegacyLocation;
    } catch (_) {
      return false;
    }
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

    final matchingValues = values.where((device) {
      final normalizedName = device.name.toLowerCase();
      return _matchesFilter(name: normalizedName, filterKey: filterKey);
    }).where(_isDeviceActivelyAvailable).toList();

    if (matchingValues.isNotEmpty || filterKey.isEmpty) {
      return matchingValues;
    }

    final bondedFallback = values
        .where((device) => device.isBondedDevice)
        .where(_isDeviceActivelyAvailable)
        .toList();
    if (bondedFallback.isNotEmpty) {
      return bondedFallback;
    }

    return values.where(_isDeviceActivelyAvailable).toList();
  }

  int? _extractBatteryPercent(List<int> value) {
    if (value.isEmpty) return null;
    final raw = value.first;
    if (raw < 0) return null;
    if (raw > 100) return 100;
    return raw;
  }

  Future<int?> fetchBatteryPercent(String deviceId) async {
    final cachedBattery = _batteryByDeviceId[deviceId];
    if (cachedBattery != null) {
      return cachedBattery;
    }

    final bluetoothDevice = _bluetoothDeviceMap[deviceId];
    if (bluetoothDevice == null) {
      return null;
    }

    try {
      final state = await bluetoothDevice.connectionState.first.timeout(
        const Duration(milliseconds: 900),
        onTimeout: () => BluetoothConnectionState.disconnected,
      );

      if (state != BluetoothConnectionState.connected) {
        try {
          await bluetoothDevice.connect(
            timeout: const Duration(seconds: 4),
            autoConnect: false,
          );
        } catch (_) {
          // Ignore connect errors and still attempt service discovery below.
        }
      }

      final services = await bluetoothDevice.discoverServices().timeout(
        const Duration(seconds: 3),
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
          final battery = _extractBatteryPercent(value);
          if (battery != null) {
            _batteryByDeviceId[deviceId] = battery;
            return battery;
          }
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to fetch battery for $deviceId: $e');
      }
    }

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

    try {
      await FlutterBluePlus.stopScan();
    } catch (_) {}

    await Future<void>.delayed(const Duration(milliseconds: 400));

    _isScanning = true;
    _error = null;
    _selectedDeviceId = null;
    _deviceMap.clear();
    _pairedDeviceIds.clear();
    _bluetoothDeviceMap.clear();
    _batteryByDeviceId.clear();
    _safeNotifyListeners();

    try {
      final hasPermissions = await _ensureBluetoothPermissions();
      if (!hasPermissions) {
        _error = AppStrings.bluetoothPermissionsRequired;
        return;
      }

      final isSupported = await FlutterBluePlus.isSupported;
      if (!isSupported) {
        _error = AppStrings.bluetoothNotSupported;
        return;
      }

      var adapterState = await FlutterBluePlus.adapterState.first;
      if (adapterState != BluetoothAdapterState.on) {
        try {
          await FlutterBluePlus.turnOn();
        } catch (_) {}

        try {
          adapterState = await FlutterBluePlus.adapterState.first.timeout(
            const Duration(seconds: 2),
            onTimeout: () => adapterState,
          );
        } catch (_) {}

        if (adapterState != BluetoothAdapterState.on) {
          _error = AppStrings.makeSureBluetoothEnabled;
          return;
        }
      }

      await _seedPairedDevices();
      _safeNotifyListeners();

      _scanSubscription = FlutterBluePlus.scanResults.listen(
        (results) {
          if (_isDisposed || scanSessionId != _activeScanSessionId) {
            return;
          }

          for (final result in results) {
            final id = result.device.remoteId.str;
            final normalizedId = _normalizeDeviceId(id);
            final existing = _deviceMap[id];
            final platformName = result.device.platformName.trim();
            final advName = result.advertisementData.advName.trim();
            final lastSeenAt = result.timeStamp;

            if (result.rssi == 0 || result.rssi <= -100) {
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
              debugPrint(
                'BLE scan result: id=$id; platformName=$platformName; advName=$advName; rssi=${result.rssi}',
              );
            }

            _deviceMap[id] = ScannedBluetoothDevice(
              id: id,
              name: displayName,
              rssi: result.rssi,
              lastSeenAt: lastSeenAt,
              bluetoothDevice: result.device,
              hasMeasuredSignal: true,
              isBondedDevice: _pairedDeviceIds.contains(normalizedId),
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

      await FlutterBluePlus.startScan(
        timeout: const Duration(seconds: 12),
        removeIfGone: _removeGoneFromScanAfter,
        androidUsesFineLocation: false,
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
    try {
      unawaited(FlutterBluePlus.stopScan());
    } catch (_) {}
    super.dispose();
  }
}
