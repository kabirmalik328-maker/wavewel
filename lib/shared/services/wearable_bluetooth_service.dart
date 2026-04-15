import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';

enum WearableScanIssue {
  none,
  permissionsDenied,
  permissionsPermanentlyDenied,
  locationServiceDisabled,
  bluetoothDisabled,
  bluetoothUnsupported,
}

class WearableScanEnvironment {
  final bool isReady;
  final WearableScanIssue issue;
  final bool bluetoothPermissionGranted;
  final bool locationPermissionGranted;
  final bool locationServiceEnabled;

  const WearableScanEnvironment({
    required this.isReady,
    required this.issue,
    required this.bluetoothPermissionGranted,
    required this.locationPermissionGranted,
    required this.locationServiceEnabled,
  });
}

class WearableConnectResult {
  final bool connected;
  final String deviceId;
  final BluetoothDevice? device;
  final int? batteryPercent;
  final Object? error;

  const WearableConnectResult({
    required this.connected,
    required this.deviceId,
    this.device,
    this.batteryPercent,
    this.error,
  });
}

class WearableBluetoothService {
  WearableBluetoothService._();

  static final WearableBluetoothService instance = WearableBluetoothService._();

  static const MethodChannel _bluetoothChannel = MethodChannel(
    'afiawellness/bluetooth',
  );

  static const Duration _batteryPollInterval = Duration(seconds: 12);
  static const Duration _reconnectInterval = Duration(seconds: 12);
  static const Duration _connectStateReadTimeout = Duration(seconds: 2);

  final Map<String, BluetoothDevice> _knownDevicesById =
      <String, BluetoothDevice>{};
  final Map<String, int?> _lastBatteryByDeviceId = <String, int?>{};
  final Map<String, BluetoothConnectionState> _lastConnectionByDeviceId =
      <String, BluetoothConnectionState>{};

  final Map<String, StreamController<int?>> _batteryControllers =
      <String, StreamController<int?>>{};
  final Map<String, StreamController<BluetoothConnectionState>>
  _connectionControllers =
      <String, StreamController<BluetoothConnectionState>>{};

  final Map<String, StreamSubscription<BluetoothConnectionState>>
  _connectionSubscriptions =
      <String, StreamSubscription<BluetoothConnectionState>>{};
  final Map<String, Timer> _batteryPollTimers = <String, Timer>{};
  final Map<String, Timer> _reconnectTimers = <String, Timer>{};
  final Set<String> _monitoredDeviceIds = <String>{};

  bool _isSeedingKnownDevices = false;

  String _normalizeDeviceId(String? raw) {
    return (raw ?? '').trim().toLowerCase();
  }

  Stream<List<ScanResult>> get scanResultsStream => FlutterBluePlus.scanResults;

  Stream<BluetoothAdapterState> get adapterStateStream =>
      FlutterBluePlus.adapterState;

  BluetoothConnectionState? lastConnectionState(String deviceId) {
    final key = _normalizeDeviceId(deviceId);
    if (key.isEmpty) {
      return null;
    }
    return _lastConnectionByDeviceId[key];
  }

  int? lastBatteryPercent(String deviceId) {
    final key = _normalizeDeviceId(deviceId);
    if (key.isEmpty) {
      return null;
    }
    return _lastBatteryByDeviceId[key];
  }

  Stream<BluetoothConnectionState> connectionStream(String deviceId) {
    final key = _normalizeDeviceId(deviceId);
    final controller = _connectionControllers.putIfAbsent(
      key,
      () => StreamController<BluetoothConnectionState>.broadcast(),
    );
    return controller.stream;
  }

  Stream<int?> batteryStream(String deviceId) {
    final key = _normalizeDeviceId(deviceId);
    final controller = _batteryControllers.putIfAbsent(
      key,
      () => StreamController<int?>.broadcast(),
    );
    return controller.stream;
  }

  Future<void> stopScan() async {
    try {
      await FlutterBluePlus.stopScan();
    } catch (_) {
      // Ignore stale scan-stop errors.
    }
  }

  Future<void> startScan({
    required Duration timeout,
    required Duration removeIfGone,
    bool androidUsesFineLocation = false,
  }) async {
    await FlutterBluePlus.startScan(
      timeout: timeout,
      removeIfGone: removeIfGone,
      androidUsesFineLocation: androidUsesFineLocation,
    );
  }

  Future<WearableScanEnvironment> ensureScanEnvironment({
    bool requestPermissions = true,
    bool attemptTurnOn = true,
  }) async {
    var bluetoothPermissionGranted = true;
    var locationPermissionGranted = true;
    var locationServiceEnabled = true;

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        final scanStatus = requestPermissions
            ? await Permission.bluetoothScan.request()
            : await Permission.bluetoothScan.status;
        final connectStatus = requestPermissions
            ? await Permission.bluetoothConnect.request()
            : await Permission.bluetoothConnect.status;
        final locationStatus = requestPermissions
            ? await Permission.locationWhenInUse.request()
            : await Permission.locationWhenInUse.status;
        final legacyLocationStatus = requestPermissions
            ? await Permission.location.request()
            : await Permission.location.status;

        bluetoothPermissionGranted =
            scanStatus.isGranted && connectStatus.isGranted;
        locationPermissionGranted =
            locationStatus.isGranted || legacyLocationStatus.isGranted;

        if (!bluetoothPermissionGranted || !locationPermissionGranted) {
          final permanentlyDenied =
              scanStatus.isPermanentlyDenied ||
              connectStatus.isPermanentlyDenied ||
              locationStatus.isPermanentlyDenied ||
              legacyLocationStatus.isPermanentlyDenied;

          return WearableScanEnvironment(
            isReady: false,
            issue: permanentlyDenied
                ? WearableScanIssue.permissionsPermanentlyDenied
                : WearableScanIssue.permissionsDenied,
            bluetoothPermissionGranted: bluetoothPermissionGranted,
            locationPermissionGranted: locationPermissionGranted,
            locationServiceEnabled: false,
          );
        }
      } catch (_) {
        return const WearableScanEnvironment(
          isReady: false,
          issue: WearableScanIssue.permissionsDenied,
          bluetoothPermissionGranted: false,
          locationPermissionGranted: false,
          locationServiceEnabled: false,
        );
      }

      locationServiceEnabled = await _isLocationServiceEnabled();
      if (!locationServiceEnabled) {
        return WearableScanEnvironment(
          isReady: false,
          issue: WearableScanIssue.locationServiceDisabled,
          bluetoothPermissionGranted: bluetoothPermissionGranted,
          locationPermissionGranted: locationPermissionGranted,
          locationServiceEnabled: false,
        );
      }
    }

    final isSupported = await FlutterBluePlus.isSupported;
    if (!isSupported) {
      return WearableScanEnvironment(
        isReady: false,
        issue: WearableScanIssue.bluetoothUnsupported,
        bluetoothPermissionGranted: bluetoothPermissionGranted,
        locationPermissionGranted: locationPermissionGranted,
        locationServiceEnabled: locationServiceEnabled,
      );
    }

    var adapterState = await FlutterBluePlus.adapterState.first.timeout(
      _connectStateReadTimeout,
      onTimeout: () => BluetoothAdapterState.unknown,
    );

    // If stream is stale, try reading again or use current state if available.
    if (adapterState == BluetoothAdapterState.unknown) {
      adapterState = await FlutterBluePlus.adapterState.first;
    }

    if (adapterState != BluetoothAdapterState.on && attemptTurnOn) {
      try {
        await FlutterBluePlus.turnOn();
        // Wait a small window for state change
        await Future.delayed(const Duration(milliseconds: 500));
        adapterState = await FlutterBluePlus.adapterState.first.timeout(
          _connectStateReadTimeout,
          onTimeout: () => adapterState,
        );
      } catch (_) {
        // Ignore if platform disallows app-driven toggle.
      }
    }

    if (adapterState != BluetoothAdapterState.on) {
      return WearableScanEnvironment(
        isReady: false,
        issue: WearableScanIssue.bluetoothDisabled,
        bluetoothPermissionGranted: bluetoothPermissionGranted,
        locationPermissionGranted: locationPermissionGranted,
        locationServiceEnabled: locationServiceEnabled,
      );
    }

    return WearableScanEnvironment(
      isReady: true,
      issue: WearableScanIssue.none,
      bluetoothPermissionGranted: bluetoothPermissionGranted,
      locationPermissionGranted: locationPermissionGranted,
      locationServiceEnabled: locationServiceEnabled,
    );
  }

  Future<void> rememberConnectedAndSystemDevices() async {
    if (_isSeedingKnownDevices) {
      return;
    }

    _isSeedingKnownDevices = true;
    try {
      try {
        for (final device in FlutterBluePlus.connectedDevices) {
          rememberDevice(device);
        }
      } catch (_) {
        // Ignore transient platform errors.
      }

      try {
        final systemDevices = await FlutterBluePlus.systemDevices(<Guid>[
          Guid('180d'), // Heart Rate
          Guid('180f'), // Battery
          Guid('180a'), // Device Information
          Guid('1805'), // Current Time
          Guid('fee0'), // Mi Band
          Guid('fee7'), // Tencent
        ]).timeout(const Duration(seconds: 2));
        for (final device in systemDevices) {
          rememberDevice(device);
        }
      } catch (_) {
        // Ignore transient platform errors or timeouts.
      }
    } finally {
      _isSeedingKnownDevices = false;
    }
  }

  void rememberScanResult(ScanResult result) {
    rememberDevice(result.device);
  }

  void rememberDevice(BluetoothDevice device) {
    final normalizedId = _normalizeDeviceId(device.remoteId.str);
    if (normalizedId.isEmpty) {
      return;
    }
    _knownDevicesById[normalizedId] = device;
  }

  Future<List<Map<String, dynamic>>> getBondedDevices() async {
    try {
      final dynamic raw = await _bluetoothChannel.invokeMethod(
        'getBondedDevices',
      ).timeout(const Duration(seconds: 2), onTimeout: () => null);
      if (raw is! List) {
        return const <Map<String, dynamic>>[];
      }

      final devices = <Map<String, dynamic>>[];
      for (final item in raw) {
        if (item is Map) {
          devices.add(Map<String, dynamic>.from(item));
        }
      }
      return devices;
    } catch (_) {
      return const <Map<String, dynamic>>[];
    }
  }

  Future<BluetoothDevice?> resolveDeviceById(String deviceId) async {
    final normalizedId = _normalizeDeviceId(deviceId);
    if (normalizedId.isEmpty) {
      return null;
    }

    final known = _knownDevicesById[normalizedId];
    if (known != null) {
      return known;
    }

    await rememberConnectedAndSystemDevices();
    final seeded = _knownDevicesById[normalizedId];
    if (seeded != null) {
      return seeded;
    }

    final bondedDevices = await getBondedDevices();
    for (final bonded in bondedDevices) {
      final id = bonded['id']?.toString().trim();
      if (id == null || id.isEmpty) {
        continue;
      }

      final key = _normalizeDeviceId(id);
      _knownDevicesById.putIfAbsent(key, () => BluetoothDevice.fromId(id));
    }

    return _knownDevicesById[normalizedId];
  }

  Future<WearableConnectResult> connectById(
    String deviceId, {
    Duration timeout = const Duration(seconds: 6),
    bool startMonitoring = true,
  }) async {
    final normalizedId = _normalizeDeviceId(deviceId);
    if (normalizedId.isEmpty) {
      return WearableConnectResult(
        connected: false,
        deviceId: deviceId,
        error: ArgumentError('deviceId is empty'),
      );
    }

    final device = await resolveDeviceById(deviceId);
    if (device == null) {
      return WearableConnectResult(
        connected: false,
        deviceId: deviceId,
        error: StateError('No bluetooth device found for $deviceId'),
      );
    }

    try {
      final connected = await _ensureConnected(device, timeout: timeout);
      if (!connected) {
        return WearableConnectResult(
          connected: false,
          deviceId: deviceId,
          device: device,
        );
      }

      final battery = await readBatteryPercentByDevice(device);

      if (startMonitoring) {
        beginMonitoring(device.remoteId.str);
      }

      return WearableConnectResult(
        connected: true,
        deviceId: device.remoteId.str,
        device: device,
        batteryPercent: battery,
      );
    } catch (e) {
      return WearableConnectResult(
        connected: false,
        deviceId: device.remoteId.str,
        device: device,
        error: e,
      );
    }
  }

  void beginMonitoring(String deviceId) {
    final normalizedId = _normalizeDeviceId(deviceId);
    if (normalizedId.isEmpty) {
      return;
    }

    _monitoredDeviceIds.add(normalizedId);
    unawaited(_bootstrapMonitoring(deviceId));
  }

  Future<void> stopMonitoring(
    String deviceId, {
    bool disconnect = false,
  }) async {
    final normalizedId = _normalizeDeviceId(deviceId);
    if (normalizedId.isEmpty) {
      return;
    }

    _monitoredDeviceIds.remove(normalizedId);
    _batteryPollTimers.remove(normalizedId)?.cancel();
    _reconnectTimers.remove(normalizedId)?.cancel();
    await _connectionSubscriptions.remove(normalizedId)?.cancel();

    if (disconnect) {
      final device = _knownDevicesById[normalizedId];
      if (device != null) {
        try {
          await device.disconnect();
        } catch (_) {
          // Ignore disconnect race conditions.
        }
      }
    }

    _emitConnection(normalizedId, BluetoothConnectionState.disconnected);
  }

  Future<int?> readBatteryPercentById(String deviceId) async {
    final device = await resolveDeviceById(deviceId);
    if (device == null) {
      return lastBatteryPercent(deviceId);
    }

    return readBatteryPercentByDevice(device);
  }

  Future<int?> readBatteryPercentByDevice(BluetoothDevice device) async {
    try {
      final services = await device.discoverServices().timeout(
        const Duration(seconds: 3),
        onTimeout: () => <BluetoothService>[],
      );

      for (final service in services) {
        if (!service.uuid.str.toLowerCase().contains('180f')) {
          continue;
        }

        for (final characteristic in service.characteristics) {
          if (!characteristic.uuid.str.toLowerCase().contains('2a19')) {
            continue;
          }

          final value = await characteristic.read().timeout(
            const Duration(seconds: 2),
            onTimeout: () => <int>[],
          );

          final battery = _extractBatteryPercent(value);
          final normalizedId = _normalizeDeviceId(device.remoteId.str);
          _emitBattery(normalizedId, battery);
          return battery;
        }
      }
    } catch (_) {
      // Keep last known battery if current read fails.
    }

    final key = _normalizeDeviceId(device.remoteId.str);
    return _lastBatteryByDeviceId[key];
  }

  Future<void> _bootstrapMonitoring(String deviceId) async {
    final normalizedId = _normalizeDeviceId(deviceId);
    final device = await resolveDeviceById(deviceId);
    if (device == null) {
      return;
    }

    _attachConnectionListener(normalizedId, device);
    _startBatteryPolling(normalizedId, device);

    final state = await device.connectionState.first.timeout(
      _connectStateReadTimeout,
      onTimeout: () => BluetoothConnectionState.disconnected,
    );
    _emitConnection(normalizedId, state);

    if (state != BluetoothConnectionState.connected) {
      _scheduleReconnect(normalizedId);
    }
  }

  void _attachConnectionListener(String normalizedId, BluetoothDevice device) {
    _connectionSubscriptions.remove(normalizedId)?.cancel();

    _connectionSubscriptions[normalizedId] = device.connectionState
        .distinct()
        .listen((state) {
          _emitConnection(normalizedId, state);

          if (state == BluetoothConnectionState.connected) {
            _reconnectTimers.remove(normalizedId)?.cancel();
            _startBatteryPolling(normalizedId, device);
            unawaited(_refreshBatteryNow(normalizedId, device));
            return;
          }

          if (_monitoredDeviceIds.contains(normalizedId)) {
            _scheduleReconnect(normalizedId);
          }
        });
  }

  void _startBatteryPolling(String normalizedId, BluetoothDevice device) {
    _batteryPollTimers[normalizedId]?.cancel();

    _batteryPollTimers[normalizedId] = Timer.periodic(_batteryPollInterval, (
      _,
    ) {
      unawaited(_refreshBatteryNow(normalizedId, device));
    });

    unawaited(_refreshBatteryNow(normalizedId, device));
  }

  Future<void> _refreshBatteryNow(
    String normalizedId,
    BluetoothDevice device,
  ) async {
    final battery = await readBatteryPercentByDevice(device);
    _emitBattery(normalizedId, battery);
  }

  void _scheduleReconnect(String normalizedId) {
    if (!_monitoredDeviceIds.contains(normalizedId)) {
      return;
    }

    if (_reconnectTimers[normalizedId]?.isActive ?? false) {
      return;
    }

    _reconnectTimers[normalizedId] = Timer.periodic(_reconnectInterval, (_) {
      unawaited(() async {
        if (!_monitoredDeviceIds.contains(normalizedId)) {
          _reconnectTimers.remove(normalizedId)?.cancel();
          return;
        }

        final device = await resolveDeviceById(normalizedId);
        if (device == null) {
          return;
        }

        final connected = await _ensureConnected(
          device,
          timeout: const Duration(seconds: 5),
        );

        if (connected) {
          _emitConnection(normalizedId, BluetoothConnectionState.connected);
          _attachConnectionListener(normalizedId, device);
          _startBatteryPolling(normalizedId, device);
          _reconnectTimers.remove(normalizedId)?.cancel();
        }
      }());
    });
  }

  Future<bool> _ensureConnected(
    BluetoothDevice device, {
    required Duration timeout,
  }) async {
    rememberDevice(device);

    try {
      final state = await device.connectionState.first.timeout(
        _connectStateReadTimeout,
        onTimeout: () => BluetoothConnectionState.disconnected,
      );

      if (state == BluetoothConnectionState.connected) {
        return true;
      }

      try {
        await device.connect(timeout: timeout, autoConnect: false);
      } catch (e) {
        final raw = e.toString().toLowerCase();
        if (!raw.contains('already') && !raw.contains('connected')) {
          rethrow;
        }
      }

      final verifyState = await device.connectionState.first.timeout(
        _connectStateReadTimeout,
        onTimeout: () => BluetoothConnectionState.disconnected,
      );

      if (verifyState != BluetoothConnectionState.connected) {
        return false;
      }

      try {
        await device.discoverServices().timeout(
          const Duration(seconds: 3),
          onTimeout: () => <BluetoothService>[],
        );
      } catch (_) {
        // Service discovery can fail for some vendors while connection is valid.
      }

      return true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('BLE connect failed for ${device.remoteId.str}: $e');
      }
      return false;
    }
  }

  Future<bool> _isLocationServiceEnabled() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return true;
    }

    try {
      final status = await Permission.locationWhenInUse.serviceStatus;
      return status.isEnabled;
    } catch (_) {
      return true;
    }
  }

  int? _extractBatteryPercent(List<int> rawValue) {
    if (rawValue.isEmpty) {
      return null;
    }

    final value = rawValue.first;
    if (value < 0) {
      return null;
    }
    if (value > 100) {
      return 100;
    }
    return value;
  }

  void _emitConnection(String normalizedId, BluetoothConnectionState state) {
    _lastConnectionByDeviceId[normalizedId] = state;
    final controller = _connectionControllers[normalizedId];
    if (controller != null && !controller.isClosed) {
      controller.add(state);
    }
  }

  void _emitBattery(String normalizedId, int? battery) {
    if (battery != null) {
      _lastBatteryByDeviceId[normalizedId] = battery;
    }

    final controller = _batteryControllers[normalizedId];
    if (controller != null && !controller.isClosed) {
      controller.add(battery);
    }
  }
}
