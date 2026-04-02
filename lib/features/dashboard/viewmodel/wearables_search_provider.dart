import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter/services.dart';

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
  final Map<String, ScannedBluetoothDevice> _deviceMap =
      <String, ScannedBluetoothDevice>{};

  bool get isScanning => _isScanning;
  bool get isConnecting => _isConnecting;
  String? get error => _error;
  String? get selectedDeviceId => _selectedDeviceId;

  List<ScannedBluetoothDevice> getDevices(String? deviceName) {
    final filterKey = (deviceName ?? '').toLowerCase();
    final templateName = (deviceName ?? '').toLowerCase();

    final values = _deviceMap.values.where((device) {
      final name = device.name.toLowerCase();

      // Do not show the template placeholder name in the scan results.
      if (name == templateName) {
        return false;
      }

      if (filterKey.contains('watch')) {
        return name.contains('watch') ||
            name.contains('apple watch') ||
            name.contains('galaxy watch');
      }

      if (filterKey.contains('phone') || filterKey.contains('smartphone')) {
        return name.contains('phone') ||
            name.contains('pixel') ||
            name.contains('iphone');
      }

      if (filterKey.contains('fitness') || filterKey.contains('tracker')) {
        return name.contains('fitness') ||
            name.contains('tracker') ||
            name.contains('band');
      }

      return true;
    }).toList()
      ..sort((a, b) => b.rssi.compareTo(a.rssi));

    return values;
  }

  ScannedBluetoothDevice? getSelectedDevice(String? deviceName) {
    if (_selectedDeviceId == null) return null;
    final devices = getDevices(deviceName);
    for (final d in devices) {
      if (d.id == _selectedDeviceId) {
        return d;
      }
    }
    return null;
  }

  void selectDevice(String deviceId) {
    _selectedDeviceId = deviceId;
    notifyListeners();
  }

  void setConnecting(bool value) {
    _isConnecting = value;
    notifyListeners();
  }

  Future<void> startScan(String? deviceName) async {
    await _scanSubscription?.cancel();
    _scanSubscription = null;
    _isScanning = true;
    _error = null;
    _selectedDeviceId = null;
    _deviceMap.clear();
    notifyListeners();

    try {
      final adapterState = await FlutterBluePlus.adapterState.first;
      if (adapterState != BluetoothAdapterState.on) {
        try {
          await FlutterBluePlus.turnOn();
        } catch (_) {}
      }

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
                rssi: 0,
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

      _scanSubscription = FlutterBluePlus.scanResults.listen((results) {
        for (final result in results) {
          final id = result.device.remoteId.str;
          final platformName = result.device.platformName.trim();
          final deviceName = result.device.name.trim();
          final advName = result.advertisementData.advName.trim();
          final localName = result.advertisementData.localName.trim();

          final displayName = platformName.isNotEmpty
              ? platformName
              : deviceName.isNotEmpty
                  ? deviceName
                  : advName.isNotEmpty
                      ? advName
                      : localName.isNotEmpty
                          ? localName
                          : 'Unknown Device ($id)';

          if (kDebugMode) {
            debugPrint(
              'BLE scan result: id=$id; platformName=$platformName; deviceName=$deviceName; advName=$advName; localName=$localName; rssi=${result.rssi}',
            );
          }

          _deviceMap[id] = ScannedBluetoothDevice(
            id: id,
            name: displayName,
            rssi: result.rssi,
          );
        }
        notifyListeners();
      });

      await FlutterBluePlus.startScan(
        timeout: const Duration(seconds: 8),
        androidUsesFineLocation: true,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isScanning = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _scanSubscription?.cancel();
    unawaited(FlutterBluePlus.stopScan());
    super.dispose();
  }
}
