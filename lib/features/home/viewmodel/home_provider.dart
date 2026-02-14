import 'package:flutter/foundation.dart';
import '../model/family_member.dart';
import '../model/activity_metric.dart';

class HomeProvider extends ChangeNotifier {
  // Health Score
  double _healthScore = 87.0;
  String _healthScoreLabel = 'Good';

  // Status
  final String _currentStatus = 'Stable';
  final String _currentStatusDescription = 'No concerning changes.';

  final String _futureOutlook = 'Attention';
  final String _futureOutlookDescription = 'Validation likely ahead.';

  // Wellness Trend
  final String _wellnessTrend = 'Generally Stable';
  final List<double> _wellnessChartData = [65, 70, 68, 75, 72, 78, 80, 77, 82, 85];

  // Family Members
  final List<FamilyMember> _familyMembers = [
    FamilyMember(
      id: '1',
      name: 'Mom',
      initial: 'M',
      relation: 'Mom',
      status: HealthStatus.stable,
    ),
    FamilyMember(
      id: '2',
      name: 'Dad',
      initial: 'D',
      relation: 'Dad',
      status: HealthStatus.stable,
    ),
    FamilyMember(
      id: '3',
      name: 'Sister',
      initial: 'S',
      relation: 'Sister',
      status: HealthStatus.stable,
    ),
    FamilyMember(
      id: '4',
      name: 'Brother',
      initial: 'B',
      relation: 'Brother',
      status: HealthStatus.needsAttention,
    ),
  ];

  // Activity Metrics
  final List<ActivityMetric> _activityMetrics = [
    ActivityMetric(
      label: 'Steps',
      value: '8,240',
      unit: '/10k',
      iconType: 'steps',
    ),
    ActivityMetric(
      label: 'Sleep',
      value: '7h 20m',
      unit: '/8h',
      iconType: 'sleep',
    ),
    ActivityMetric(
      label: 'Heart Rate',
      value: '72',
      unit: 'bpm',
      iconType: 'heart_rate',
    ),
    ActivityMetric(
      label: 'Calories',
      value: '1,840',
      unit: '/2.2',
      iconType: 'calories',
    ),
  ];

  final bool _isActivityConnected = true;

  // ✅ Default selected tab: Home (center)
  int _selectedBottomNavIndex = 1;

  // Getters
  double get healthScore => _healthScore;
  String get healthScoreLabel => _healthScoreLabel;

  String get currentStatus => _currentStatus;
  String get currentStatusDescription => _currentStatusDescription;

  String get futureOutlook => _futureOutlook;
  String get futureOutlookDescription => _futureOutlookDescription;

  String get wellnessTrend => _wellnessTrend;
  List<double> get wellnessChartData => _wellnessChartData;

  List<FamilyMember> get familyMembers => _familyMembers;
  List<ActivityMetric> get activityMetrics => _activityMetrics;

  bool get isActivityConnected => _isActivityConnected;

  int get selectedBottomNavIndex => _selectedBottomNavIndex;

  // Methods
  void updateHealthScore(double score, String label) {
    _healthScore = score;
    _healthScoreLabel = label;
    notifyListeners();
  }

  void updateBottomNavIndex(int index) {
    if (_selectedBottomNavIndex == index) return; // ✅ avoid extra rebuilds
    _selectedBottomNavIndex = index;
    notifyListeners();
  }

  void refreshData() {
    notifyListeners();
  }
}