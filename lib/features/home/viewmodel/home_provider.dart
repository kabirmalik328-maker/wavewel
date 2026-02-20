import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../../core/services/supabase_service.dart';
import '../../../core/services/sahha_service.dart';
import '../model/family_member.dart';
import '../model/activity_metric.dart';

class HomeProvider extends ChangeNotifier {
  HomeProvider() {
    _init();
    _sahhaSavedSub = SahhaService.onDataSaved.listen((_) async {
      await loadSahhaData();
    });
  }

  StreamSubscription<void>? _sahhaSavedSub;

  // ─── DATA VERSION ─────────────────────────────
  int _dataVersion = 0;
  int get dataVersion => _dataVersion;

  void _incrementDataVersion() {
    _dataVersion++;
    notifyListeners();
  }

  // ─── INIT ─────────────────────────────
  Future<void> _init() async {
    await checkSahhaTables();
    await debugPrintDatabaseContents();
    await loadSahhaData();
    await loadFamilyMembers();
  }

  // ─── BOTTOM NAV ─────────────────────────────
  int _selectedBottomNavIndex = 1;
  int get selectedBottomNavIndex => _selectedBottomNavIndex;

  void updateBottomNavIndex(int index) {
    _selectedBottomNavIndex = index;
    notifyListeners();
  }

  // ─── HEALTH SCORE ─────────────────────────────
  double _healthScore = 0;
  String _healthScoreLabel = 'Loading...';

  double get healthScore => _healthScore;
  String get healthScoreLabel => _healthScoreLabel;

  // ─── WELLNESS TREND ─────────────────────────────
  final List<double> _wellnessChartData = [];
  List<double> get wellnessChartData => _wellnessChartData;

  String get wellnessTrend {
    if (_wellnessChartData.isEmpty) return '--';
    return '${_wellnessChartData.last.toStringAsFixed(0)}%';
  }

  // ─── ACTIVITY METRICS ─────────────────────────────
  final List<ActivityMetric> _activityMetrics = [
    ActivityMetric(label: 'Steps', value: '--', unit: '/10k', iconType: 'steps'),
    ActivityMetric(label: 'Sleep', value: '--', unit: '/8h', iconType: 'sleep'),
    ActivityMetric(label: 'Heart Rate', value: '--', unit: 'bpm', iconType: 'heart_rate'),
    ActivityMetric(label: 'Calories', value: '--', unit: '/2.2k', iconType: 'calories'),
  ];
  List<ActivityMetric> get activityMetrics => _activityMetrics;

  // ─── FAMILY MEMBERS ─────────────────────────────
  final List<FamilyMember> _familyMembers = [];
  List<FamilyMember> get familyMembers => _familyMembers;

  void setFamilyMembers(List<FamilyMember> members) {
    _familyMembers
      ..clear()
      ..addAll(members);
    _incrementDataVersion();
  }

  // ─── SAHHA TABLE CHECK ─────────────────────────────
  bool _sahhaTablesMissing = false;
  List<String> _missingSahhaTables = [];

  bool get sahhaTablesMissing => _sahhaTablesMissing;
  List<String> get missingSahhaTables => _missingSahhaTables;

  void _setMissingSahhaTables(List<String> tables) {
    _missingSahhaTables = tables;
    _sahhaTablesMissing = tables.isNotEmpty;
    notifyListeners();
  }

  Future<void> checkSahhaTables() async {
    try {
      final missing = await SahhaService.checkSahhaTablesExist();
      _setMissingSahhaTables(missing);
    } catch (e) {
      if (kDebugMode) debugPrint('checkSahhaTables error: $e');
    }
  }

  void clearSahhaMissing() => _setMissingSahhaTables([]);

  // ─── FETCHING STATE ─────────────────────────────
  bool _isFetchingSahha = false;
  bool get isFetchingSahha => _isFetchingSahha;

  void setFetchingSahha(bool val) {
    _isFetchingSahha = val;
    notifyListeners();
  }

  // ─── DEBUG DATABASE CONTENTS ─────────────────────────────
  Future<void> debugPrintDatabaseContents() async {
    final user = SupabaseService.client.auth.currentUser;
    if (user == null) return;

    try {
      debugPrint('=== DEBUG: Database Contents ===');

      final scores = await SupabaseService.client
          .from('sahha_score')
          .select('id, user_id, score_type, score_value, fetched_at, created_at')
          .eq('user_id', user.id)
          .order('fetched_at', ascending: false)
          .limit(5);

      debugPrint('Scores found: ${scores is List ? scores.length : 0}');
      if (scores is List && scores.isNotEmpty) {
        debugPrint('Latest score row: ${scores.first}');
      }

      final biomarkers = await SupabaseService.client
          .from('sahha_biomarkers')
          .select('id, user_id, biomarker_type, value, unit, observed_at')
          .eq('user_id', user.id)
          .order('observed_at', ascending: false)
          .limit(5);

      debugPrint('Biomarkers found: ${biomarkers is List ? biomarkers.length : 0}');
      if (biomarkers is List && biomarkers.isNotEmpty) {
        debugPrint('Latest biomarker: ${biomarkers.first}');
      }

      debugPrint('=== END DEBUG ===');
    } catch (e) {
      debugPrint('Debug error: $e');
    }
  }

  // ─── LOAD FAMILY MEMBERS ─────────────────────────────
  Future<void> loadFamilyMembers() async {
    final user = SupabaseService.client.auth.currentUser;
    if (user == null) return;

    try {
      final response = await SupabaseService.client
          .from('family_members')
          .select()
          .eq('user_id', user.id);

      if (response is List) {
        setFamilyMembers(response.map((e) => FamilyMember.fromJson(e)).toList());
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to load family members: $e');
    }
  }

  // ─── HELPERS ─────────────────────────────
  void _setHealthLabelFromScore(double score) {
    if (score >= 80) {
      _healthScoreLabel = 'Excellent';
    } else if (score >= 65) {
      _healthScoreLabel = 'Good';
    } else if (score >= 40) {
      _healthScoreLabel = 'Fair';
    } else if (score > 0) {
      _healthScoreLabel = 'Poor';
    } else {
      _healthScoreLabel = 'No Data';
    }
  }

  // ─── LOAD SAHHA DATA ─────────────────────────────
  Future<void> loadSahhaData() async {
    final user = SupabaseService.client.auth.currentUser;
    if (user == null) return;

    try {
      setFetchingSahha(true);

      // 1) SCORE
      const preferredTypes = <String>[
        'overall', 'wellbeing', 'readiness', 'mental_wellbeing', 'sleep', 'activity',
      ];

      Map<String, dynamic>? scoreRow;
      for (final t in preferredTypes) {
        final row = await SupabaseService.client
            .from('sahha_score')
            .select('score_value, score_type, fetched_at')
            .eq('user_id', user.id)
            .eq('score_type', t)
            .order('fetched_at', ascending: false)
            .limit(1)
            .maybeSingle();
        if (row != null && row['score_value'] != null) {
          scoreRow = row;
          break;
        }
      }

      scoreRow ??= await SupabaseService.client
          .from('sahha_score')
          .select('score_value, score_type, fetched_at')
          .eq('user_id', user.id)
          .order('fetched_at', ascending: false)
          .limit(1)
          .maybeSingle();

      if (scoreRow != null && scoreRow['score_value'] != null) {
        _healthScore = (scoreRow['score_value'] as num).toDouble();
        _setHealthLabelFromScore(_healthScore);
      } else {
        _healthScore = 0;
        _healthScoreLabel = 'No Data';
      }

      // 2) CHART DATA
      _wellnessChartData.clear();

      final scoreHistory = await SupabaseService.client
          .from('sahha_score')
          .select('score_value, fetched_at')
          .eq('user_id', user.id)
          .order('fetched_at', ascending: true)
          .limit(30);

      if (scoreHistory is List && scoreHistory.isNotEmpty) {
        for (final row in scoreHistory) {
          final v = row['score_value'];
          if (v is num) _wellnessChartData.add(v.toDouble());
        }
      }

      // Placeholder chart so widget doesn't break before first fetch
      if (_wellnessChartData.isEmpty) {
        final base = _healthScore > 0 ? _healthScore : 50;
        _wellnessChartData.addAll(
          [base - 10, base - 5, base, base + 3, base + 6, base + 8, base + 10]
              .map((e) => e.clamp(0.0, 100.0).toDouble()),
        );
      }

      // 3) BIOMARKER METRICS
      final biomarkerRows = await SupabaseService.client
          .from('sahha_biomarkers')
          .select('biomarker_type, value, observed_at')
          .eq('user_id', user.id)
          .order('observed_at', ascending: false)
          .limit(300);

      if (biomarkerRows is List && biomarkerRows.isNotEmpty) {
        final Map<String, Map<String, dynamic>> latestByType = {};
        for (final r in biomarkerRows) {
          final type = r['biomarker_type']?.toString();
          if (type == null) continue;
          latestByType.putIfAbsent(type, () => Map<String, dynamic>.from(r));
        }

        void updateMetric(String label, List<String> typeKeys) {
          for (final key in typeKeys) {
            final row = latestByType[key];
            if (row == null || row['value'] == null) continue;
            final value = (row['value'] as num).toDouble();
            final idx = _activityMetrics.indexWhere((e) => e.label == label);
            if (idx == -1) return;

            String formatted;
            if (label == 'Heart Rate') {
              formatted = value.round().toString();
            } else if (label == 'Sleep') {
              formatted = (value > 100 ? (value / 60.0) : value).toStringAsFixed(1);
            } else if (label == 'Steps' || label == 'Calories') {
              formatted = value >= 1000
                  ? '${(value / 1000).toStringAsFixed(1)}k'
                  : value.round().toString();
            } else {
              formatted = value.toStringAsFixed(0);
            }

            _activityMetrics[idx] = ActivityMetric(
              label: label,
              value: formatted,
              unit: _activityMetrics[idx].unit,
              iconType: _activityMetrics[idx].iconType,
            );
            return;
          }
        }

        updateMetric('Steps', ['steps']);
        updateMetric('Sleep', ['sleep_duration', 'sleep_in_bed_duration']);
        updateMetric('Heart Rate', ['heart_rate_resting', 'heart_rate_sleep']);
        updateMetric('Calories', ['active_energy_burned', 'total_energy_burned']);
      }

      _incrementDataVersion();
      if (kDebugMode) debugPrint('Sahha data loaded successfully ✓');
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to load Sahha data: $e');
    } finally {
      setFetchingSahha(false);
    }
  }

  Future<void> refreshData() async {
    await loadFamilyMembers();
    await loadSahhaData();
  }

  @override
  void dispose() {
    _sahhaSavedSub?.cancel();
    super.dispose();
  }
}