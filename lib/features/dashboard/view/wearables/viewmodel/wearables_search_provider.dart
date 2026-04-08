import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:afiawellness/core/utils/app_strings.dart';

class ScannedBluetoothDevice {
  final String id;
  final String name;
  final int rssi;

  const ScannedBluetoothDevice({
    required this.id,
    required this.name,
    required this.rssi,
  });
}

class WearablesSearchProvider with ChangeNotifier {
  static const MethodChannel _bluetoothChannel = MethodChannel(
    'afiawellness/bluetooth',
  );

  StreamSubscription<List<ScanResult>>? _scanSubscription;
  bool _isScanning = false;
  bool _isConnecting = false;
  String? _error;
  String? _selectedDeviceId;
  bool _isDisposed = false;
  final Map<String, ScannedBluetoothDevice> _deviceMap =
      <String, ScannedBluetoothDevice>{};

  bool get isScanning => _isScanning;
  bool get isConnecting => _isConnecting;
  String? get error => _error;
  String? get selectedDeviceId => _selectedDeviceId;

  void _safeNotifyListeners() {
    if (_isDisposed) return;
    notifyListeners();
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
    }).toList()..sort((a, b) => b.rssi.compareTo(a.rssi));

    final activeDevices = values.where((device) => device.rssi != 0).toList();
    return activeDevices.isNotEmpty ? activeDevices : values;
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

  Future<void> startScan({String? deviceName, String? selectedDeviceType}) async {
    if (_isDisposed) return;

    final filterKey = _resolveFilterKey(
      deviceName: deviceName,
      selectedDeviceType: selectedDeviceType,
    );
    if (kDebugMode && filterKey.isNotEmpty) {
      debugPrint('BLE scan started with filter: $filterKey');
    }

    await _scanSubscription?.cancel();
    _scanSubscription = null;

    try {
      await FlutterBluePlus.stopScan();
    } catch (_) {}

    _isScanning = true;
    _error = null;
    _selectedDeviceId = null;
    _deviceMap.clear();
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

      final adapterState = await FlutterBluePlus.adapterState.first;
      if (adapterState != BluetoothAdapterState.on) {
        try {
          await FlutterBluePlus.turnOn();
        } catch (_) {}
      }

      // Always try to populate already paired/connected devices first.
      // This keeps the flow usable even if active BLE scan cannot start.

      try {
        final connectedDevices = FlutterBluePlus.connectedDevices;
        for (final d in connectedDevices) {
          try {
            final id = d.remoteId.str;
            final platformName = d.platformName.trim();
            final name = platformName.isNotEmpty
                ? platformName
                : 'Connected Device ($id)';
            if (!_deviceMap.containsKey(id)) {
              _deviceMap[id] = ScannedBluetoothDevice(
                id: id,
                name: name,
                rssi: 1,
              );
            }
          } catch (_) {}
        }
      } catch (_) {}

      try {
        final dynamic raw = await _bluetoothChannel.invokeMethod(
          'getBondedDevices',
        );
        if (raw is List) {
          for (final item in raw) {
            if (item is! Map) continue;
            final id = item['id']?.toString();
            if (id == null || id.trim().isEmpty) continue;
            final name = item['name']?.toString().trim();
            if (!_deviceMap.containsKey(id)) {
              _deviceMap[id] = ScannedBluetoothDevice(
                id: id,
                name: (name == null || name.isEmpty)
                    ? 'Paired Device ($id)'
                    : name,
                rssi: 0,
              );
            }
          }
        }
      } catch (_) {}

      final locationServiceEnabled = await _isLocationServiceEnabled();
      if (!locationServiceEnabled) {
        if (_deviceMap.isEmpty) {
          _error = AppStrings.bluetoothLocationServicesRequired;
        } else {
          _error = null;
        }
        return;
      }

      _scanSubscription = FlutterBluePlus.scanResults.listen(
        (results) {
          for (final result in results) {
            final id = result.device.remoteId.str;
            final platformName = result.device.platformName.trim();
            final advName = result.advertisementData.advName.trim();

            final displayName = platformName.isNotEmpty
                ? platformName
                : advName.isNotEmpty
                ? advName
                : 'Unknown Device ($id)';

            if (kDebugMode) {
              debugPrint(
                'BLE scan result: id=$id; platformName=$platformName; advName=$advName; rssi=${result.rssi}',
              );
            }

            _deviceMap[id] = ScannedBluetoothDevice(
              id: id,
              name: displayName,
              rssi: result.rssi,
            );
          }
          _safeNotifyListeners();
        },
        onError: (error) {
          _error = _mapScanError(error);
          _safeNotifyListeners();
        },
      );

      await FlutterBluePlus.startScan(
        timeout: const Duration(seconds: 8),
        androidUsesFineLocation: true,
      );
    } catch (e) {
      final mappedError = _mapScanError(e);
      if (mappedError == AppStrings.bluetoothLocationServicesRequired &&
          _deviceMap.isNotEmpty) {
        _error = null;
      } else {
        _error = mappedError;
      }
    } finally {
      _isScanning = false;
      _safeNotifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _scanSubscription?.cancel();
    try {
      unawaited(FlutterBluePlus.stopScan());
    } catch (_) {}
    super.dispose();
  }
}
