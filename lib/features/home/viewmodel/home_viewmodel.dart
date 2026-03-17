import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:afiawellness/features/home/model/family_member.dart';
import 'package:afiawellness/features/home/model/activity_metric.dart';
import 'package:afiawellness/features/home/repository/home_repository.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:easy_localization/easy_localization.dart';

abstract class HomeViewModelBase extends ChangeNotifier {
  int get selectedBottomNavIndex;
  void updateBottomNavIndex(int index);
  int get dataVersion;
  bool get isDisposed;
  @override
  void notifyListeners();
}

class HomeViewModel extends HomeViewModelBase {
  final HomeRepository _repository;

  HomeViewModel({required HomeRepository repository}) : _repository = repository;

  bool _isDisposed = false;
  @override
  bool get isDisposed => _isDisposed;

  @override
  void notifyListeners() {
    if (_isDisposed) return;
    super.notifyListeners();
  }

  int _dataVersion = 0;
  @override
  int get dataVersion => _dataVersion;

  void incrementDataVersion() {
    _dataVersion++;
    notifyListeners();
  }

  int _selectedBottomNavIndex = 1;
  @override
  int get selectedBottomNavIndex => _selectedBottomNavIndex;

  @override
  void updateBottomNavIndex(int index) {
    _selectedBottomNavIndex = index;
    notifyListeners();
  }

  double _healthScore = 0;
  // Store the localization key; view will translate on demand so locale changes update automatically.
  String _healthScoreLabelKey = AppStrings.loading;
  double get healthScore => _healthScore;
  String get healthScoreLabel => _healthScoreLabelKey.tr();

  final List<double> _wellnessChartData = [];
  List<double> get wellnessChartData => _wellnessChartData;

  String get wellnessTrend {
    if (_wellnessChartData.isEmpty) return '--';
    return '${_wellnessChartData.last.toStringAsFixed(0)}%';
  }

  final List<ActivityMetric> _activityMetrics = [
    ActivityMetric(label: AppStrings.steps, value: '--', unit: '/10k', iconType: 'steps'),
    ActivityMetric(label: AppStrings.sleep, value: '--', unit: '/8h', iconType: 'sleep'),
    ActivityMetric(label: AppStrings.heartRate, value: '--', unit: 'bpm', iconType: 'heart_rate'),
    ActivityMetric(label: AppStrings.calories, value: '--', unit: '/2.2k', iconType: 'calories'),
  ];
  List<ActivityMetric> get activityMetrics => _activityMetrics;

  final List<FamilyMember> _familyMembers = [];
  List<FamilyMember> get familyMembers => _familyMembers;

  bool _sahhaTablesMissing = false;
  List<String> _missingSahhaTables = [];
  bool get sahhaTablesMissing => _sahhaTablesMissing;
  List<String> get missingSahhaTables => _missingSahhaTables;

  bool _isFetchingSahha = false;
  bool get isFetchingSahha => _isFetchingSahha;

  void setFetchingSahha(bool val) {
    _isFetchingSahha = val;
    notifyListeners();
  }

  void setSahhaMissing(List<String> tables) {
    _missingSahhaTables = tables;
    _sahhaTablesMissing = tables.isNotEmpty;
    notifyListeners();
  }

  void updateHealthData({
    required double score,
    required String label,
    required List<double> chartData,
    required List<ActivityMetric> metrics,
  }) {
    _healthScore = score;
    _healthScoreLabelKey = label;
    _wellnessChartData.clear();
    _wellnessChartData.addAll(chartData);
    _activityMetrics.clear();
    _activityMetrics.addAll(metrics);
    incrementDataVersion();
  }

  void updateFamilyMembers(List<FamilyMember> members) {
    _familyMembers.clear();
    _familyMembers.addAll(members);
    incrementDataVersion();
  }

  void insertTempFamilyMember(FamilyMember member) {
    if (!_familyMembers.any((m) => m.id == member.id)) {
      _familyMembers.insert(0, member);
      notifyListeners();
    }
  }

  Future<void> loadFamilyMembers() async {
    final members = await _repository.fetchFamilyMembers();
    updateFamilyMembers(members);
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
