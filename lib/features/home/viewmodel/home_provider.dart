import 'package:flutter/foundation.dart';
import '../../../core/services/supabase_service.dart';
import '../../../core/services/sahha_service.dart';
import 'package:flutter/services.dart';
import '../model/family_member.dart';
import '../model/activity_metric.dart';

class HomeProvider extends ChangeNotifier {
  HomeProvider() {
    checkSahhaTables();
    // Load latest Sahha data from Supabase on provider init
    Future(() async {
      await loadSahhaData();
    });
  }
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

  // Internal data version to force UI updates when data changes
  int _dataVersion = 0;
  int get dataVersion => _dataVersion;

  // Sahha DB status
  bool _sahhaTablesMissing = false;
  List<String> _missingSahhaTables = [];
  bool get sahhaTablesMissing => _sahhaTablesMissing;
  List<String> get missingSahhaTables => _missingSahhaTables;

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

  /// Sahha DB status setters
  void _setMissingSahhaTables(List<String> tables) {
    _missingSahhaTables = tables;
    _sahhaTablesMissing = tables.isNotEmpty;
    notifyListeners();
  }

  void clearSahhaMissing() {
    _missingSahhaTables = [];
    _sahhaTablesMissing = false;
    notifyListeners();
  }

  /// Check Sahha tables at provider init
  void checkSahhaTables() {
    // run in background
    Future(() async {
      try {
        final missing = await SahhaService.checkSahhaTablesExist();
        if (missing.isNotEmpty) {
          _setMissingSahhaTables(missing);
        } else {
          _setMissingSahhaTables([]);
        }
      } catch (e) {
        if (kDebugMode) debugPrint('checkSahhaTables error: $e');
      }
    });
  }

  /// Re-check Sahha tables on demand and return missing table names (empty = OK)
  Future<List<String>> verifySahhaTables() async {
    try {
      final missing = await SahhaService.checkSahhaTablesExist();
      _setMissingSahhaTables(missing);
      return missing;
    } catch (e) {
      if (kDebugMode) debugPrint('verifySahhaTables error: $e');
      _setMissingSahhaTables(['error']);
      return ['error'];
    }
  }

  void updateBottomNavIndex(int index) {
    if (_selectedBottomNavIndex == index) return; // ✅ avoid extra rebuilds
    _selectedBottomNavIndex = index;
    notifyListeners();
  }

  void refreshData() {
    notifyListeners();
  }

  // Sahha fetch loading state so UI can show a loader while saving/loading
  bool _isFetchingSahha = false;
  bool get isFetchingSahha => _isFetchingSahha;
  void setFetchingSahha(bool v) {
    if (_isFetchingSahha == v) return;
    _isFetchingSahha = v;
    notifyListeners();
  }

  /// Load latest Sahha data saved in Supabase and update provider fields
  Future<void> loadSahhaData() async {
    final user = SupabaseService.currentUser;
    if (user == null) return;

    try {
      // Try to load latest score
      final scoreRes = await SupabaseService.client
          .from('sahha_score')
          .select()
          .eq('user_id', user.id)
          .order('fetched_at', ascending: false)
          .limit(1)
          .maybeSingle();

      if (scoreRes != null) {
        final val = scoreRes['score_value'];
        if (val != null) {
          double parsed = 0.0;
          try {
            parsed = (val is num) ? val.toDouble() : double.parse(val.toString());
          } catch (_) {}
          _healthScore = parsed;
          if (_healthScore >= 80) _healthScoreLabel = 'Excellent';
          else if (_healthScore >= 65) _healthScoreLabel = 'Good';
          else if (_healthScore >= 40) _healthScoreLabel = 'Fair';
          else _healthScoreLabel = 'Poor';
        }

        // If score contains breakdown/components, update status description
        try {
          final comps = scoreRes['components'];
          if (comps is Map && comps['overall'] != null) {
            _healthScoreLabel = comps['overall'].toString();
          }
        } catch (_) {}
      }

      // Try to load wellness trend (insight_trend) and extract simple numeric series
      final trendRes = await SupabaseService.client
          .from('sahha_insight_trend')
          .select()
          .eq('user_id', user.id)
          .order('fetched_at', ascending: false)
          .limit(1)
          .maybeSingle();

      if (trendRes != null && trendRes['data'] != null) {
        final data = trendRes['data'];
        // Expecting an array of numeric points under data['values'] or similar
        List<double> series = [];
        try {
          if (data is Map && data['values'] is List) {
            for (final v in data['values']) {
              if (v is num) series.add(v.toDouble());
              else if (v is Map && v['value'] is num) series.add((v['value'] as num).toDouble());
            }
          } else if (data is List) {
            for (final v in data) {
              if (v is num) series.add(v.toDouble());
            }
          }
        } catch (_) {}
        if (series.isNotEmpty) {
          _wellnessChartData.clear();
          _wellnessChartData.addAll(series);
        }
      }

      // Load recent biomarkers and map to activityMetrics
      try {
        final biomarkerRows = await SupabaseService.client
            .from('sahha_biomarkers')
            .select()
            .eq('user_id', user.id)
            .order('observed_at', ascending: false)
            .limit(50);

        final Map<String, dynamic> latest = {};
        if (biomarkerRows is List) {
          for (final r in biomarkerRows) {
            try {
              final type = (r['biomarker_type'] ?? r['type'] ?? '').toString().toLowerCase();
              if (type.isEmpty) continue;
              if (!latest.containsKey(type)) latest[type] = r;
            } catch (_) {}
          }
        }

        String _fmtNumber(dynamic v) {
          try {
            final n = (v is num) ? v.toInt() : int.parse(v.toString());
            final s = n.toString();
            final reg = RegExp(r"\B(?=(\d{3})+(?!\d))");
            return s.replaceAllMapped(reg, (m) => ',');
          } catch (_) {
            return v?.toString() ?? '';
          }
        }

        String _fmtSleep(dynamic v) {
          if (v == null) return '';
          try {
            double d = (v is num) ? v.toDouble() : double.parse(v.toString());
            // Heuristics: if value looks like seconds (> 3600) treat as seconds
            if (d > 3600) {
              final h = d ~/ 3600;
              final m = ((d % 3600) / 60).round();
              return '${h}h ${m}m';
            }
            // if value looks like minutes (> 60) treat as minutes
            if (d > 60) {
              final h = (d ~/ 60).toInt();
              final m = (d % 60).round();
              return '${h}h ${m}m';
            }
            // otherwise treat as hours (may be fractional)
            final h = d.floor();
            final m = ((d - h) * 60).round();
            return '${h}h ${m}m';
          } catch (_) {
            return v.toString();
          }
        }

        final List newMetrics = [];

        // Steps
        final stepsRow = latest['steps'] ?? latest['step_count'];
        if (stepsRow != null) {
          final val = stepsRow['value'] ?? stepsRow['response']?['value'];
          newMetrics.add(
            ActivityMetric(
              label: 'Steps',
              value: _fmtNumber(val),
              unit: '/10k',
              iconType: 'steps',
            ),
          );
        }

        // Sleep
        final sleepRow = latest['sleep_duration'] ?? latest['sleep_in_bed_duration'] ?? latest['sleep_awake_duration'];
        if (sleepRow != null) {
          final val = sleepRow['value'] ?? sleepRow['response']?['value'];
          newMetrics.add(
            ActivityMetric(
              label: 'Sleep',
              value: _fmtSleep(val),
              unit: '/8h',
              iconType: 'sleep',
            ),
          );
        }

        // Heart Rate
        final hrRow = latest['heart_rate_resting'] ?? latest['heart_rate'] ?? latest['heart_rate_sleep'];
        if (hrRow != null) {
          final val = hrRow['value'] ?? hrRow['response']?['value'];
          newMetrics.add(
            ActivityMetric(
              label: 'Heart Rate',
              value: (val != null) ? val.toString() : '',
              unit: 'bpm',
              iconType: 'heart_rate',
            ),
          );
        }

        // Calories
        final calRow = latest['active_energy_burned'] ?? latest['total_energy_burned'] ?? latest['calories'];
        if (calRow != null) {
          final val = calRow['value'] ?? calRow['response']?['value'];
          newMetrics.add(
            ActivityMetric(
              label: 'Calories',
              value: (val != null) ? _fmtNumber(val) : '',
              unit: '/2.2',
              iconType: 'calories',
            ),
          );
        }

        // Merge new metrics with existing ones so UI still shows 4 cards
        if (newMetrics.isNotEmpty) {
          final List<ActivityMetric> merged = [];
          ActivityMetric? findNew(String label) => newMetrics.cast<ActivityMetric?>().firstWhere((e) => e?.label == label, orElse: () => null);
          ActivityMetric? findOld(String label) => _activityMetrics.firstWhere((e) => e.label == label, orElse: () => ActivityMetric(label: label, value: '--', unit: null, iconType: label.toLowerCase().replaceAll(' ', '_')));

          final order = ['Steps', 'Sleep', 'Heart Rate', 'Calories'];
          for (final label in order) {
            final fromNew = findNew(label);
            if (fromNew != null) merged.add(fromNew);
            else {
              final oldMetric = findOld(label);
              if (oldMetric != null) {
                merged.add(oldMetric);
              }
            }
          }

          _activityMetrics.clear();
          _activityMetrics.addAll(merged);
        }
      } catch (e) {
        if (kDebugMode) debugPrint('Failed to load biomarkers: $e');
      }

      // bump data version to force dependent widgets to rebuild
      _dataVersion++;
      notifyListeners();
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to load Sahha data into provider: $e');
    }
  }
}