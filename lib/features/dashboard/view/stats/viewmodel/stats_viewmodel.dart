import 'package:flutter/foundation.dart';
import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:afiawellness/shared/services/sahha_stats_service.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:easy_localization/easy_localization.dart';

class StatsProvider with ChangeNotifier {
  DateTime _start = DateTime.now().subtract(const Duration(days: 7));
  DateTime _end = DateTime.now();
  SahhaSensor _sensor = SahhaSensor.steps;
  List<Map<String, dynamic>> _stats = [];
  bool _loading = false;
  String? _statusMessage;

  DateTime get start => _start;
  DateTime get end => _end;
  SahhaSensor get sensor => _sensor;
  List<Map<String, dynamic>> get stats => _stats;
  bool get loading => _loading;
  String? get statusMessage => _statusMessage;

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

  Future<void> fetchStats() async {
    _loading = true;
    notifyListeners();

    try {
      final res = await SahhaStatsService.getStats(_sensor, _start, _end);
      _stats = res.map((stat) => stat.toJson()).toList();
      if (res.isEmpty) {
        _statusMessage = AppStrings.noData.tr();
      } else {
        _statusMessage = 'Loaded ${res.length} records';
      }
      if (kDebugMode) debugPrint('Fetched ${res.length} stats');
    } catch (e) {
      final message = e.toString();
      if (message.contains('Sahha not authenticated')) {
        _statusMessage = AppStrings.sahhaAuthRequiredDescription.tr();
      } else {
        _statusMessage = '${AppStrings.fetchFailed.tr()}: $e';
      }
      if (kDebugMode) debugPrint('Error fetching stats: $e');
      _stats = [];
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void clearStats() {
    _stats = [];
    notifyListeners();
  }
}
