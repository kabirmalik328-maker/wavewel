import 'package:flutter/foundation.dart';
import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:afiawellness/shared/services/sahha_scores_service.dart';
import 'package:afiawellness/features/dashboard/view/scores/model/sahha_score_model.dart';

class ScoresProvider with ChangeNotifier {
  final Map<SahhaScoreType, bool> _types = {
    for (var t in SahhaScoreType.values) t: false,
  };
  DateTime _start = DateTime.now();
  DateTime _end = DateTime.now();
  bool _loading = false;
  List<SahhaScore> _scores = [];

  Map<SahhaScoreType, bool> get types => _types;
  DateTime get start => _start;
  DateTime get end => _end;
  bool get loading => _loading;
  List<SahhaScore> get scores => _scores;

  List<SahhaScoreType> get _chosenTypes =>
      _types.entries.where((e) => e.value).map((e) => e.key).toList();

  void toggleType(SahhaScoreType type, bool? value) {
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

  Future<void> fetchScores() async {
    if (_chosenTypes.isEmpty) {
      return;
    }
    if (_start.isAfter(_end)) {
      return;
    }

    _loading = true;
    _scores = [];
    notifyListeners();
    try {
      final res = await SahhaScoresService.getScores(
        _chosenTypes,
        _start,
        _end,
      );
      _scores = res;
    } catch (e) {
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
