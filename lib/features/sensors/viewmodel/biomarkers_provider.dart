import 'package:afiawellness/features/sensors/model/sahha_biomarker_model.dart';
import 'package:flutter/foundation.dart';
import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:afiawellness/core/services/sahha_biomarkers_service.dart';

/// Provider for Biomarkers Screen
class BiomarkersProvider with ChangeNotifier {
  DateTime _start = DateTime.now().subtract(const Duration(days: 7));
  DateTime _end = DateTime.now();
  final Map<SahhaBiomarkerCategory, bool> _categories = {
    SahhaBiomarkerCategory.activity: true,
    SahhaBiomarkerCategory.sleep: true,
    SahhaBiomarkerCategory.body: false,
  };
  final Map<SahhaBiomarkerType, bool> _types = {
    SahhaBiomarkerType.steps: true,
    SahhaBiomarkerType.floors_climbed: false,
    SahhaBiomarkerType.sleep_duration: true,
    SahhaBiomarkerType.heart_rate_resting: false,
  };
  List<SahhaBiomarker> _biomarkers = [];
  bool _loading = false;

  DateTime get start => _start;
  DateTime get end => _end;
  Map<SahhaBiomarkerCategory, bool> get categories => _categories;
  Map<SahhaBiomarkerType, bool> get types => _types;
  List<SahhaBiomarker> get biomarkers => _biomarkers;
  bool get loading => _loading;

  void setStartDate(DateTime date) {
    _start = date;
    notifyListeners();
  }

  void setEndDate(DateTime date) {
    _end = date;
    notifyListeners();
  }

  void setCategoryEnabled(SahhaBiomarkerCategory category, bool enabled) {
    _categories[category] = enabled;
    notifyListeners();
  }

  void setTypeEnabled(SahhaBiomarkerType type, bool enabled) {
    _types[type] = enabled;
    notifyListeners();
  }

  List<SahhaBiomarkerCategory> get enabledCategories {
    return _categories.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();
  }

  List<SahhaBiomarkerType> get enabledTypes {
    return _types.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();
  }

  Future<void> fetchBiomarkers() async {
    _loading = true;
    notifyListeners();

    try {
      final res = await SahhaBiomarkersService.getBiomarkers(
        categories: enabledCategories,
        types: enabledTypes,
        start: _start,
        end: _end,
      );
      _biomarkers = res;
      if (kDebugMode) debugPrint('Fetched ${res.length} biomarkers');
    } catch (e) {
      if (kDebugMode) debugPrint('Error fetching biomarkers: $e');
      _biomarkers = [];
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void clearBiomarkers() {
    _biomarkers = [];
    notifyListeners();
  }
}
