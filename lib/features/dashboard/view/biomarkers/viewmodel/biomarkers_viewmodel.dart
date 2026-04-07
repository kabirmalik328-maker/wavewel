import 'package:flutter/foundation.dart';
import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:afiawellness/shared/services/sahha_biomarkers_service.dart';
import 'package:afiawellness/features/dashboard/view/biomarkers/model/sahha_biomarker_model.dart';

class BiomarkersProvider with ChangeNotifier {
  final Map<SahhaBiomarkerCategory, bool> _categories = {
    for (var c in SahhaBiomarkerCategory.values) c: false,
  };
  final Map<SahhaBiomarkerType, bool> _types = {
    for (var t in SahhaBiomarkerType.values) t: false,
  };

  DateTime _start = DateTime.now();
  DateTime _end = DateTime.now();
  bool _loading = false;
  List<SahhaBiomarker> _biomarkers = [];

  Map<SahhaBiomarkerCategory, bool> get categories => _categories;
  Map<SahhaBiomarkerType, bool> get types => _types;
  DateTime get start => _start;
  DateTime get end => _end;
  bool get loading => _loading;
  List<SahhaBiomarker> get biomarkers => _biomarkers;

  List<SahhaBiomarkerCategory> get _chosenCategories =>
      _categories.entries.where((e) => e.value).map((e) => e.key).toList();
  List<SahhaBiomarkerType> get _chosenTypes =>
      _types.entries.where((e) => e.value).map((e) => e.key).toList();

  void toggleCategory(SahhaBiomarkerCategory category, bool value) {
    _categories[category] = value;
    notifyListeners();
  }

  void toggleType(SahhaBiomarkerType type, bool? value) {
    _types[type] = value ?? false;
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

  Future<void> fetchBiomarkers() async {
    if (_chosenCategories.isEmpty || _chosenTypes.isEmpty) {
      return;
    }
    if (_start.isAfter(_end)) {
      return;
    }

    _loading = true;
    _biomarkers = [];
    notifyListeners();
    try {
      final res = await SahhaBiomarkersService.getBiomarkers(
        categories: _chosenCategories,
        types: _chosenTypes,
        start: _start,
        end: _end,
      );
      _biomarkers = res;
    } catch (e) {
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
