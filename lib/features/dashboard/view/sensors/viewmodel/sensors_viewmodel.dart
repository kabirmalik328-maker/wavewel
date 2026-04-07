import 'package:flutter/foundation.dart';
import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:afiawellness/shared/services/sahha_sensors_service.dart';
import 'package:afiawellness/shared/services/sahha_service.dart';
import 'package:afiawellness/shared/services/supabase_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SensorsProvider with ChangeNotifier {
  final Map<SahhaSensor, bool> _selected = {
    SahhaSensor.steps: true,
    SahhaSensor.sleep: true,
    SahhaSensor.heart_rate: false,
    SahhaSensor.blood_glucose: false,
    SahhaSensor.oxygen_saturation: false,
  };

  SahhaSensorStatus? _lastStatus;
  bool _loading = false;

  Map<SahhaSensor, bool> get selected => _selected;
  SahhaSensorStatus? get lastStatus => _lastStatus;
  bool get loading => _loading;

  List<SahhaSensor> get _chosenSensors =>
      _selected.entries.where((e) => e.value).map((e) => e.key).toList();

  void toggleSensor(SahhaSensor sensor, bool? value) {
    _selected[sensor] = value ?? false;
    notifyListeners();
  }

  Future<void> checkStatus() async {
    if (_chosenSensors.isEmpty) {
      return;
    }
    _loading = true;
    notifyListeners();
    try {
      final status = await SahhaSensorsService.getSensorStatus(_chosenSensors);
      _lastStatus = status;
    } catch (e) {
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> enableSensors() async {
    if (_chosenSensors.isEmpty) {
      return;
    }
    _loading = true;
    notifyListeners();
    try {
      final u = SupabaseService.currentUser;
      if (u != null) {
        final prefs = await SharedPreferences.getInstance();
        final key = 'sahha_prompt_shown_${u.id}';
        if (prefs.getBool(key) != true) {
          await prefs.setBool(key, true);
          await SupabaseService.ensureSahhaProfile();
        }
      }

      final isAuthNow = await SahhaDataService.isAuthenticated();
      if (!isAuthNow) {
        return;
      }

      final status = await SahhaSensorsService.enableSensors(_chosenSensors);
      _lastStatus = status;

      if (status == SahhaSensorStatus.enabled) {
        await SahhaDataService.syncLiveData();
      }
    } catch (e) {
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> openSettings() async {
    try {
      await SahhaSensorsService.openAppSettings();
    } catch (e) {
      rethrow;
    }
  }
}
