import 'package:flutter/foundation.dart';
import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:afiawellness/core/services/sahha_samples_service.dart';

/// Provider for Samples Screen
class SamplesProvider with ChangeNotifier {
  DateTime _start = DateTime.now().subtract(const Duration(days: 1));
  DateTime _end = DateTime.now();
  SahhaSensor _sensor = SahhaSensor.steps;
  List<Map<String, dynamic>> _samples = [];
  bool _loading = false;

  DateTime get start => _start;
  DateTime get end => _end;
  SahhaSensor get sensor => _sensor;
  List<Map<String, dynamic>> get samples => _samples;
  bool get loading => _loading;

  void setStartDate(DateTime date) {
    _start = date;
    notifyListeners();
  }

  void setEndDate(DateTime date) {
    _end = date;
    notifyListeners();
  }

  void setSensor(SahhaSensor sensor) {
    _sensor = sensor;
    notifyListeners();
  }

  Future<void> fetchSamples() async {
    _loading = true;
    notifyListeners();

    try {
      final res = await SahhaSamplesService.getSamples(
        _sensor,
        _start,
        _end,
      );
      _samples = res.map((sample) => sample.toJson()).toList();
      if (kDebugMode) debugPrint('Fetched ${res.length} samples');
    } catch (e) {
      if (kDebugMode) debugPrint('Error fetching samples: $e');
      _samples = [];
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void clearSamples() {
    _samples = [];
    notifyListeners();
  }
}
