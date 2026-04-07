import 'package:flutter/foundation.dart';
import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:afiawellness/shared/services/sahha_samples_service.dart';
import 'package:afiawellness/features/dashboard/view/samples/model/sahha_sample_model.dart';

class SamplesProvider with ChangeNotifier {
  SahhaSensor _sensor = SahhaSensor.steps;
  DateTime _start = DateTime.now().subtract(const Duration(hours: 1));
  DateTime _end = DateTime.now();
  bool _loading = false;
  List<SahhaSample> _samples = [];

  SahhaSensor get sensor => _sensor;
  DateTime get start => _start;
  DateTime get end => _end;
  bool get loading => _loading;
  List<SahhaSample> get samples => _samples;

  void setSensor(SahhaSensor sensor) {
    _sensor = sensor;
    notifyListeners();
  }

  void setStartDate(DateTime date) {
    _start = date;
    notifyListeners();
  }

  void setEndDate(DateTime date) {
    _end = date;
    notifyListeners();
  }

  Future<void> fetchSamples() async {
    if (_start.isAfter(_end)) {
      return;
    }
    _loading = true;
    _samples = [];
    notifyListeners();
    try {
      final res = await SahhaSamplesService.getSamples(_sensor, _start, _end);
      _samples = res;
    } catch (e) {
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
