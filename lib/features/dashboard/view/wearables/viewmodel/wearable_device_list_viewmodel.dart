import 'package:flutter/material.dart';

class WearableDeviceListProvider with ChangeNotifier {
  final List<Map<String, dynamic>> _devices = [];

  List<Map<String, dynamic>> get devices => List.unmodifiable(_devices);

  void addDevice(Map<String, dynamic> device) {
    _devices.insert(0, device);
    notifyListeners();
  }

  void updateDevice(String id, Map<String, dynamic> updatedValues) {
    final index = _devices.indexWhere((d) => d['id'] == id);
    if (index == -1) return;

    _devices[index] = {
      ..._devices[index],
      ...updatedValues,
    };

    notifyListeners();
  }

  void removeDevice(String id) {
    _devices.removeWhere((d) => d['id'] == id);
    notifyListeners();
  }

  void clear() {
    _devices.clear();
    notifyListeners();
  }
}
