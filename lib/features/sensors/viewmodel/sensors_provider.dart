import 'package:flutter/foundation.dart';
import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:afiawellness/core/services/sahha_sensors_service.dart';

/// Provider for Sensors Screen
class SensorsProvider with ChangeNotifier {
  final Map<SahhaSensor, bool> _selected = {};
  bool _loading = false;
  SahhaSensorStatus? _lastStatus;

  Map<SahhaSensor, bool> get selected => _selected;
  bool get loading => _loading;
  SahhaSensorStatus? get lastStatus => _lastStatus;

  void initializeSensors(List<SahhaSensor> sensors) {
    for (var sensor in sensors) {
      _selected[sensor] = false;
    }
    notifyListeners();
  }

  void setSensorSelected(SahhaSensor sensor, bool isSelected) {
    _selected[sensor] = isSelected;
    notifyListeners();
  }

  List<SahhaSensor> get selectedSensors {
    return _selected.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();
  }

  Future<void> getSensorStatus() async {
    _loading = true;
    notifyListeners();

    try {
      final status = await SahhaSensorsService.getSensorStatus(selectedSensors);
      _lastStatus = status;
      if (kDebugMode) debugPrint('Sensor status: $status');
    } catch (e) {
      if (kDebugMode) debugPrint('Error getting sensor status: $e');
      _lastStatus = null;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> enableSensors() async {
    if (selectedSensors.isEmpty) {
      if (kDebugMode) debugPrint('No sensors selected');
      return;
    }

    _loading = true;
    notifyListeners();

    try {
      final success = await SahhaSensorsService.enableSensors(selectedSensors);
      
      if (success == true) {
        // Get updated status
        final status = await SahhaSensorsService.getSensorStatus([selectedSensors.first]);
        _lastStatus = status;
        if (kDebugMode) debugPrint('Sensors enabled successfully');
      } else {
        if (kDebugMode) debugPrint('Failed to enable sensors');
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Error enabling sensors: $e');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void clearSelection() {
    for (var key in _selected.keys) {
      _selected[key] = false;
    }
    notifyListeners();
  }
}
