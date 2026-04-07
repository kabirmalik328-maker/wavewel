import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:afiawellness/features/dashboard/view/relatives/model/family_member.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/model/activity_metric.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/repository/home_repository.dart';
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

class WellnessHistoryPoint {
  const WellnessHistoryPoint({
    required this.date,
    required this.score,
    required this.type,
  });

  final DateTime date;
  final double score;
  final String type;
}

class HomeViewModel extends HomeViewModelBase {
  final HomeRepository _repository;

  @protected
  HomeRepository get repository => _repository;

  HomeViewModel({required HomeRepository repository})
    : _repository = repository;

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

  @protected
  double healthScoreInternal = 0;
  @protected
  String healthScoreLabelKeyInternal = AppStrings.loading;
  double get healthScore => healthScoreInternal;
  String get healthScoreLabel => healthScoreLabelKeyInternal.tr();

  @protected
  final List<double> wellnessChartDataInternal = [];
  List<double> get wellnessChartData => wellnessChartDataInternal;

  @protected
  final List<WellnessHistoryPoint> wellnessHistoryInternal = [];
  List<WellnessHistoryPoint> get wellnessHistory => wellnessHistoryInternal;

  String get wellnessTrend {
    if (wellnessChartDataInternal.isEmpty) return '--';
    return '${wellnessChartDataInternal.last.toStringAsFixed(0)}%';
  }

  @protected
  final List<ActivityMetric> activityMetricsInternal = [
    ActivityMetric(
      label: AppStrings.steps,
      value: '--',
      unit: '/10k',
      iconType: 'steps',
    ),
    ActivityMetric(
      label: AppStrings.sleep,
      value: '--',
      unit: '/8h',
      iconType: 'sleep',
    ),
    ActivityMetric(
      label: AppStrings.heartRate,
      value: '--',
      unit: 'bpm',
      iconType: 'heart_rate',
    ),
    ActivityMetric(
      label: AppStrings.calories,
      value: '--',
      unit: '/2.2k',
      iconType: 'calories',
    ),
  ];
  List<ActivityMetric> get activityMetrics => activityMetricsInternal;

  @protected
  final List<FamilyMember> familyMembersInternal = [];
  List<FamilyMember> get familyMembers => familyMembersInternal;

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
    healthScoreInternal = score;
    healthScoreLabelKeyInternal = label;
    wellnessChartDataInternal.clear();
    wellnessChartDataInternal.addAll(chartData);
    activityMetricsInternal.clear();
    activityMetricsInternal.addAll(metrics);
    incrementDataVersion();
  }

  void updateFamilyMembers(List<FamilyMember> members) {
    familyMembersInternal.clear();
    familyMembersInternal.addAll(members);
    incrementDataVersion();
  }

  void insertTempFamilyMember(FamilyMember member) {
    if (!familyMembersInternal.any((m) => m.id == member.id)) {
      familyMembersInternal.insert(0, member);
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

