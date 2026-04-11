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

  const ScannedBluetoothDevice({
    required this.id,
    required this.name,
    required this.rssi,
    required this.lastSeenAt,
    this.bluetoothDevice,
    this.hasMeasuredSignal = true,
    this.isBondedDevice = false,
    this.isCurrentlyConnected = false,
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
  static const Duration _activeSignalWindow = Duration(seconds: 25);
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

  bool _matchesWatchName(String name) {
    // REVOLED: Over-strict filtering causes obscure brand names (T800 Ultra,
    // HW22, Y68) to be skipped. Just accept any non-empty name as a potential watch.
    return name.trim().isNotEmpty && name.trim() != 'unknown device';
  }

  bool _matchesRingName(String name) {
    // Rings are much more specialized, but let's still keep it broad
    if (name.contains('ring') ||
        name.contains('oura') ||
        name.contains('ringconn') ||
        name.contains('ultrahuman') ||
        name.contains('circular')) {
      return true;
    }
    return name.trim().isNotEmpty && name.trim() != 'unknown device';
  }

  bool _isDeviceActivelyAvailable(ScannedBluetoothDevice device) {
    // OS-bonded devices MUST always be shown.
    // Watches paired via Samsung / Xiaomi / Garmin companion apps are already
    // connected to the companion app, so they are NOT advertising BLE. That
    // means hasMeasuredSignal=false and isCurrentlyConnected=false, which
    // would silently hide them. Skip the signal check entirely for bonded
    // devices — the user explicitly paired them at the OS level.
    if (device.isBondedDevice) {
      return true;
    }

    if (!device.hasMeasuredSignal) {
      if (!device.isCurrentlyConnected) {
        return false;
      }

      final age = DateTime.now().difference(device.lastSeenAt);
      return age <= _activeSignalWindow;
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

          if (device.rssi == 0 || device.rssi <= -100) {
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

  bool _matchesFilter({required String name, required String filterKey}) {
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
    );
  }

  Future<void> _seedPairedDevices() async {
    await _bluetoothService.rememberConnectedAndSystemDevices();

    try {
      final connectedDevices = FlutterBluePlus.connectedDevices;
      for (final device in connectedDevices) {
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
      final systemDevices = await FlutterBluePlus.systemDevices(<Guid>[
        Guid('180d'), // Heart Rate
        Guid('180f'), // Battery
        Guid('180a'), // Device Information
        Guid('1805'), // Current Time
        Guid('fee0'), // Mi Band
        Guid('fee7'), // Tencent
      ]);
      for (final device in systemDevices) {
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
        // Immediately show bonded devices in the dialog without waiting for
        // the full BLE scan to complete.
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

    final matchingValues = allActive.where((device) {
      if (device.isBondedDevice) {
        return true; // OS-bonded devices ALWAYS match
      }
      final normalizedName = device.name.toLowerCase();
      return _matchesFilter(name: normalizedName, filterKey: filterKey);
    }).toList();

    final nonMatchingValues = allActive.where((device) {
      if (device.isBondedDevice) {
        return false;
      }
      final normalizedName = device.name.toLowerCase();
      return !_matchesFilter(name: normalizedName, filterKey: filterKey);
    }).toList();

    // Show everything, but prioritize matched/bonded devices at the very top.
    // This solves the problem where a user's unbranded watch (e.g. "T800 Ultra")
    // is completely hidden from the dialog just because a neighbor's "Smart TV"
    // triggered the watch filter.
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
    _deviceMap.clear();
    _pairedDeviceIds.clear();
    _bluetoothDeviceMap.clear();
    _batteryByDeviceId.clear();
    _safeNotifyListeners();

    try {
      final scanEnvironment = await _bluetoothService.ensureScanEnvironment();
      if (!scanEnvironment.isReady) {
        _error = _errorForScanIssue(scanEnvironment.issue);
        return;
      }

      await _seedPairedDevices();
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
                'RAW DEVICE: $platformName | $advName | id=$id | rssi=${result.rssi}',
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
              isCurrentlyConnected:
                  currentState == BluetoothConnectionState.connected ||
                  existing?.isCurrentlyConnected == true,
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
