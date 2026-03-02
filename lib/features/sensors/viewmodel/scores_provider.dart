import 'package:flutter/foundation.dart';
import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:afiawellness/core/services/sahha_scores_service.dart';

/// Provider for Scores Screen
class ScoresProvider with ChangeNotifier {
  DateTime _start = DateTime.now().subtract(const Duration(days: 7));
  DateTime _end = DateTime.now();
  final Map<SahhaScoreType, bool> _types = {
    SahhaScoreType.activity: true,
    SahhaScoreType.sleep: true,
    SahhaScoreType.readiness: false,
    SahhaScoreType.mental_wellbeing: false,
  };
  List<Map<String, dynamic>> _scores = [];
  bool _loading = false;

  DateTime get start => _start;
  DateTime get end => _end;
  Map<SahhaScoreType, bool> get types => _types;
  List<Map<String, dynamic>> get scores => _scores;
  bool get loading => _loading;

  void setStartDate(DateTime date) {
    _start = date;
    notifyListeners();
  }

  void setEndDate(DateTime date) {
    _end = date;
    notifyListeners();
  }

  void setTypeEnabled(SahhaScoreType type, bool enabled) {
    _types[type] = enabled;
    notifyListeners();
  }

  List<SahhaScoreType> get enabledTypes {
    return _types.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();
  }

  Future<void> fetchScores() async {
    _loading = true;
    notifyListeners();

    try {
      final res = await SahhaScoresService.getScores(
        enabledTypes,
        _start,
        _end,
      );
      _scores = res.map((score) => score as Map<String, dynamic>).toList();
      if (kDebugMode) debugPrint('Fetched ${res.length} scores');
    } catch (e) {
      if (kDebugMode) debugPrint('Error fetching scores: $e');
      _scores = [];
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void clearScores() {
    _scores = [];
    notifyListeners();
  }
}
