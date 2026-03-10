import 'dart:async';
import 'dart:convert';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/supabase_service.dart';
import '../../../core/services/sahha_service.dart';
import '../../../core/services/sahha_stats_service.dart';
import '../model/family_member.dart';
import '../model/activity_metric.dart';
import 'package:afiawellness/core/utils/app_strings.dart';

class HomeProvider extends ChangeNotifier {
  HomeProvider();

  bool _isDisposed = false;

  bool get isDisposed => _isDisposed;

  @override
  void notifyListeners() {
    if (_isDisposed) return;
    super.notifyListeners();
  }

  StreamSubscription<void>? _sahhaSavedSub;
  StreamSubscription<void>? _acceptRequestSub;

  int _dataVersion = 0;
  int get dataVersion => _dataVersion;

  void _incrementDataVersion() {
    _dataVersion++;
    notifyListeners();
  }

  Future<void> _init() async {
    await checkSahhaTables();
    await debugPrintDatabaseContents();
    await loadSahhaData();

    // If no data in database, try loading local stats
    final hasData = _activityMetrics.any((m) => m.value != '--');
    if (!hasData) {
      if (kDebugMode) debugPrint('No database data, attempting local stats...');
      await loadLocalStats();
    }

    await loadFamilyMembers();
  }

  bool _initialized = false;

  Future<void> initialize() async {
    if (_isDisposed) return;
    // Cancel any previous subscription before creating a new one so repeated
    // calls to initialize() (e.g. from widget rebuilds) don't stack up.
    try {
      await _sahhaSavedSub?.cancel();
    } catch (_) {}
    _sahhaSavedSub = SahhaService.onDataSaved.listen((_) async {
      if (_isDisposed) return;
      await loadSahhaData();
    });

    if (_initialized) return; // don't re-run _init on subsequent calls
    _initialized = true;
    await _init();
  }

  int _selectedBottomNavIndex = 1;
  int get selectedBottomNavIndex => _selectedBottomNavIndex;

  void updateBottomNavIndex(int index) {
    _selectedBottomNavIndex = index;
    notifyListeners();
  }

  double _healthScore = 0;
  String _healthScoreLabel = 'Loading...';

  double get healthScore => _healthScore;
  String get healthScoreLabel => _healthScoreLabel;

  final List<double> _wellnessChartData = [];
  List<double> get wellnessChartData => _wellnessChartData;

  String get wellnessTrend {
    if (_wellnessChartData.isEmpty) return '--';
    return '${_wellnessChartData.last.toStringAsFixed(0)}%';
  }

  final List<ActivityMetric> _activityMetrics = [
    ActivityMetric(
      label: 'Steps',
      value: '--',
      unit: '/10k',
      iconType: 'steps',
    ),
    ActivityMetric(label: 'Sleep', value: '--', unit: '/8h', iconType: 'sleep'),
    ActivityMetric(
      label: 'Heart Rate',
      value: '--',
      unit: 'bpm',
      iconType: 'heart_rate',
    ),
    ActivityMetric(
      label: 'Calories',
      value: '--',
      unit: '/2.2k',
      iconType: 'calories',
    ),
  ];
  List<ActivityMetric> get activityMetrics => _activityMetrics;

  final List<FamilyMember> _familyMembers = [];
  List<FamilyMember> get familyMembers => _familyMembers;

  void setFamilyMembers(List<FamilyMember> members) {
    _familyMembers
      ..clear()
      ..addAll(members);
    _incrementDataVersion();
  }

  void insertTempFamilyMember(FamilyMember member) {
    final exists = _familyMembers.any(
      (m) => m.id == member.id || m.name == member.name,
    );
    if (!exists) {
      _familyMembers.insert(0, member);
      _incrementDataVersion();
    }
  }

  void removeTempFamilyMemberById(String id) {
    _familyMembers.removeWhere((m) => m.id == id || m.id == 'temp_$id');
    _incrementDataVersion();
  }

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
    if (_isDisposed) return;
    try {
      final missing = await SahhaService.checkSahhaTablesExist();
      if (_isDisposed) return;
      _setMissingSahhaTables(missing);
    } catch (e) {
      if (kDebugMode) debugPrint('checkSahhaTables error: $e');
    }
  }

  void clearSahhaMissing() => _setMissingSahhaTables([]);

  bool _isFetchingSahha = false;
  bool get isFetchingSahha => _isFetchingSahha;

  void setFetchingSahha(bool val) {
    if (_isDisposed) return;
    _isFetchingSahha = val;
    notifyListeners();
  }

  Future<void> debugPrintDatabaseContents() async {
    final user = SupabaseService.client.auth.currentUser;
    if (user == null) return;

    try {
      debugPrint('=== DEBUG: Database Contents ===');

      final scores = await SupabaseService.client
          .from('sahha_score')
          .select(
            'id, user_id, score_type, score_value, fetched_at, created_at',
          )
          .eq('user_id', user.id)
          .order('fetched_at', ascending: false)
          .limit(5);

      debugPrint('Scores found: ${scores.length}');
      if (scores.isNotEmpty) {
        debugPrint('Latest score row: ${scores.first}');
      }

      final biomarkers = await SupabaseService.client
          .from('sahha_biomarkers')
          .select('id, user_id, biomarker_type, value, unit, observed_at')
          .eq('user_id', user.id)
          .order('observed_at', ascending: false)
          .limit(5);

      debugPrint('Biomarkers found: ${biomarkers.length}');
      if (biomarkers.isNotEmpty) {
        debugPrint('Latest biomarker: ${biomarkers.first}');
      }

      debugPrint('=== END DEBUG ===');
    } catch (e) {
      debugPrint('Debug error: $e');
    }
  }

  Future<void> loadFamilyMembers() async {
    if (_isDisposed) return;
    final user = SupabaseService.client.auth.currentUser;
    if (user == null) return;

    try {
      final response = await SupabaseService.client
          .from('family_members')
          .select()
          .eq('user_id', user.id)
          .eq('is_active', true)
          .order('created_at', ascending: false);
      if (_isDisposed) return;

      final rows = response
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();

      final members = rows.map(FamilyMember.fromJson).toList();

      final resolvedMembers = await Future.wait(
        members.map((m) async {
          final av = m.avatarUrl;
          if (av == null || av.trim().isEmpty) return m;

          if (av.startsWith('http://') || av.startsWith('https://')) {
            return m;
          }

          try {
            final publicUrl = await SupabaseService.getPublicUrlForPath(av);
            if (publicUrl != null && publicUrl.isNotEmpty) {
              return m.copyWith(avatarUrl: publicUrl);
            }
          } catch (e) {
            if (kDebugMode) debugPrint('Avatar resolve failed forav: $e');
          }

          return m;
        }),
      );
      if (_isDisposed) return;
      try {
        final prefs = await SharedPreferences.getInstance();
        final key = 'pending_relatives_${user.id}';
        final raw = prefs.getString(key);
        if (raw != null && raw.isNotEmpty) {
          final decoded = jsonDecode(raw);
          if (decoded is List) {
            for (final p in decoded) {
              try {
                if (p is Map<String, dynamic>) {
                  final fm = FamilyMember.fromJson(p);
                  final exists = resolvedMembers.any(
                    (m) => m.id == fm.id || m.name == fm.name,
                  );
                  if (!exists) resolvedMembers.insert(0, fm);
                }
              } catch (_) {}
            }
          }
        }
      } catch (_) {}

      setFamilyMembers(resolvedMembers);
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('Failed to load family members: $e');
        debugPrintStack(stackTrace: st);
      }
    }
  }

  void _setHealthLabelFromScore(double score) {
    if (score >= 80) {
      _healthScoreLabel = 'Excellent';
    } else if (score >= 65) {
      _healthScoreLabel = AppStrings.good.tr();
    } else if (score >= 40) {
      _healthScoreLabel = 'Fair';
    } else if (score > 0) {
      _healthScoreLabel = 'Poor';
    } else {
      _healthScoreLabel = 'No Data';
    }
  }

  Future<void> loadSahhaData() async {
    if (_isDisposed) return;
    final user = SupabaseService.client.auth.currentUser;
    if (user == null) return;

    try {
      setFetchingSahha(true);
      final preferredTypes = <String>[
        'overall',
        'wellbeing',
        'readiness',
        'mental_wellbeing',
        'sleep',
        'activity',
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
        if (_isDisposed) return;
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
      if (_isDisposed) return;

      if (scoreRow != null && scoreRow['score_value'] != null) {
        _healthScore = (scoreRow['score_value'] as num).toDouble();
        _setHealthLabelFromScore(_healthScore);
      } else {
        _healthScore = 0;
        _healthScoreLabel = 'No Data';
      }

      _wellnessChartData.clear();

      final scoreHistory = await SupabaseService.client
          .from('sahha_score')
          .select('score_value, fetched_at')
          .eq('user_id', user.id)
          .order('fetched_at', ascending: true)
          .limit(30);
      if (_isDisposed) return;

      if (scoreHistory.isNotEmpty) {
        for (final row in scoreHistory) {
          final v = row['score_value'];
          if (v is num) _wellnessChartData.add(v.toDouble());
        }
      }

      if (_wellnessChartData.isEmpty) {
        final base = _healthScore > 0 ? _healthScore : 50;
        _wellnessChartData.addAll(
          [
            base - 10,
            base - 5,
            base,
            base + 3,
            base + 6,
            base + 8,
            base + 10,
          ].map((e) => e.clamp(0.0, 100.0).toDouble()),
        );
      }

      final biomarkerRows = await SupabaseService.client
          .from('sahha_biomarkers')
          .select('biomarker_type, value, observed_at')
          .eq('user_id', user.id)
          .order('observed_at', ascending: false)
          .limit(300);
      if (_isDisposed) return;

      final Map<String, Map<String, dynamic>> latestByType = {};
      if (biomarkerRows.isNotEmpty) {
        if (kDebugMode)
          debugPrint('Biomarker rows count: ${biomarkerRows.length}');
        for (final r in biomarkerRows) {
          final type = r['biomarker_type']?.toString();
          if (type == null) continue;
          latestByType.putIfAbsent(type, () => Map<String, dynamic>.from(r));
        }
        if (kDebugMode)
          debugPrint('Biomarker types found:{latestByType.keys.toList()}');

        void updateMetric(String label, List<String> typeKeys) {
          for (final key in typeKeys) {
            final row = latestByType[key];
            if (row == null || row['value'] == null) continue;
            final value = (row['value'] as num).toDouble();
            final idx = _activityMetrics.indexWhere((e) {
              final t = e.iconType.toLowerCase();
              final normE = t.replaceAll(RegExp(r'[_\s]'), '');
              final matchByType = typeKeys.any((k) {
                final nk = k.toString().toLowerCase().replaceAll(
                  RegExp(r'[_\s]'),
                  '',
                );
                return nk.contains(normE) ||
                    normE.contains(nk) ||
                    t.contains(k.toString().toLowerCase());
              });
              if (matchByType) return true;
              return e.label == label;
            });
            if (idx == -1) continue;

            if (kDebugMode) {
              debugPrint(
                'Matched biomarker "$key" -> metric indexidx (metric.iconType=${_activityMetrics[idx].iconType}, label=${_activityMetrics[idx].label})',
              );
            }

            String formatted;
            if (label == 'Heart Rate') {
              formatted = value.round().toString();
            } else if (label == AppStrings.sleep.tr()) {
              formatted = (value > 100 ? (value / 60.0) : value)
                  .toStringAsFixed(1);
            } else if (label == AppStrings.steps.tr() || label == 'Calories') {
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
        updateMetric('Steps', [
          'steps',
          'step_count',
          'step_count_total',
          'step_count_daily',
          'step',
        ]);
        updateMetric('Sleep', [
          'sleep',
          'sleep_duration',
          'sleep_in_bed_duration',
        ]);
        updateMetric('Heart Rate', [
          'heart_rate_resting',
          'heart_rate_sleep',
          'heart_rate',
          'resting_heart_rate',
          'rhr',
          'hr',
        ]);
        updateMetric('Calories', [
          'active_energy_burned',
          'total_energy_burned',
          'calories',
        ]);
      }
      final unmatchedMetricIndexes = <int>[];
      for (var i = 0; i < _activityMetrics.length; i++) {
        if (_activityMetrics[i].value.trim() == '--')
          unmatchedMetricIndexes.add(i);
      }

      if (unmatchedMetricIndexes.isNotEmpty) {
        if (kDebugMode)
          debugPrint(
            'Fallback mapping: attempting substring matches for ${unmatchedMetricIndexes.length} metrics',
          );
        for (final idx in unmatchedMetricIndexes) {
          final metric = _activityMetrics[idx];
          final key = metric.iconType.toLowerCase();
          String? chosenType;
          latestByType.forEach((type, row) {
            final normType = type.toLowerCase().replaceAll(
              RegExp(r'[_\s]'),
              '',
            );
            if (chosenType != null) return;
            if (key.contains('step') && normType.contains('step'))
              chosenType = type;
            if (key.contains('heart') &&
                (normType.contains('heart') ||
                    normType.contains('hr') ||
                    normType.contains('rhr')))
              chosenType = type;
            if (key.contains('sleep') && normType.contains('sleep'))
              chosenType = type;
            if (key.contains('calor') &&
                (normType.contains('calor') || normType.contains('kcal')))
              chosenType = type;
          });

          if (chosenType != null) {
            final row = latestByType[chosenType];
            final v = row?['value'];
            if (v != null) {
              final value = v is num
                  ? v.toDouble()
                  : double.tryParse(v.toString());
              if (value != null) {
                String formatted;
                if (metric.label == 'Heart Rate') {
                  formatted = value.round().toString();
                } else if (metric.label == AppStrings.sleep.tr()) {
                  formatted = (value > 100 ? (value / 60.0) : value)
                      .toStringAsFixed(1);
                } else if (metric.label == AppStrings.steps.tr() ||
                    metric.label == 'Calories') {
                  formatted = value >= 1000
                      ? '${(value / 1000).toStringAsFixed(1)}k'
                      : value.round().toString();
                } else {
                  formatted = value.toStringAsFixed(0);
                }
                _activityMetrics[idx] = ActivityMetric(
                  label: metric.label,
                  value: formatted,
                  unit: metric.unit,
                  iconType: metric.iconType,
                );
                if (kDebugMode)
                  debugPrint(
                    'Fallback mapped biomarker "$chosenType" -> ${metric.label} = $formatted',
                  );
              }
            }
          }
        }
      }

      _incrementDataVersion();
      if (kDebugMode) debugPrint('Sahha data loaded successfully ✓');
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to load Sahha data: $e');
    } finally {
      if (!_isDisposed) {
        setFetchingSahha(false);
      }
    }
  }

  /// Load local sensor stats from device (real-time data)
  /// This is called when Sahha API data is empty but sensors are enabled
  Future<void> loadLocalStats() async {
    if (_isDisposed) return;
    try {
      if (kDebugMode) debugPrint('📱 Fetching local sensor stats...');

      final statsMap = await SahhaStatsService.getTodaysStats();
      if (_isDisposed) return;

      if (statsMap.isEmpty) {
        if (kDebugMode) debugPrint('No local stats available yet');
        return;
      }

      // Update steps
      if (statsMap.containsKey('steps')) {
        final stepStats = statsMap['steps']!;
        final totalSteps = SahhaStatsService.getAggregatedValue(stepStats);
        if (totalSteps > 0) {
          final idx = _activityMetrics.indexWhere((m) => m.iconType == 'steps');
          if (idx != -1) {
            final formatted = totalSteps >= 1000
                ? '${(totalSteps / 1000).toStringAsFixed(1)}k'
                : totalSteps.round().toString();
            _activityMetrics[idx] = ActivityMetric(
              label: _activityMetrics[idx].label,
              value: formatted,
              unit: _activityMetrics[idx].unit,
              iconType: 'steps',
            );
            if (kDebugMode) debugPrint('✅ Steps updated: $formatted');
          }
        }
      }

      // Update sleep
      if (statsMap.containsKey('sleep')) {
        final sleepStats = statsMap['sleep']!;
        final totalMinutes = SahhaStatsService.getAggregatedValue(sleepStats);
        if (totalMinutes > 0) {
          final idx = _activityMetrics.indexWhere((m) => m.iconType == 'sleep');
          if (idx != -1) {
            final hours = totalMinutes / 60.0;
            _activityMetrics[idx] = ActivityMetric(
              label: _activityMetrics[idx].label,
              value: hours.toStringAsFixed(1),
              unit: _activityMetrics[idx].unit,
              iconType: 'sleep',
            );
            if (kDebugMode)
              debugPrint('✅ Sleep updated: ${hours.toStringAsFixed(1)}h');
          }
        }
      }

      // Update heart rate (average instead of sum)
      if (statsMap.containsKey('heart_rate')) {
        final hrStats = statsMap['heart_rate']!;
        if (hrStats.isNotEmpty) {
          final avgHr =
              SahhaStatsService.getAggregatedValue(hrStats) / hrStats.length;
          final idx = _activityMetrics.indexWhere(
            (m) => m.iconType == 'heart_rate',
          );
          if (idx != -1) {
            _activityMetrics[idx] = ActivityMetric(
              label: _activityMetrics[idx].label,
              value: avgHr.round().toString(),
              unit: _activityMetrics[idx].unit,
              iconType: 'heart_rate',
            );
            if (kDebugMode)
              debugPrint('✅ Heart rate updated: ${avgHr.round()} bpm');
          }
        }
      }

      // Update exercise/calories
      if (statsMap.containsKey('exercise')) {
        final exStats = statsMap['exercise']!;
        final totalCal = SahhaStatsService.getAggregatedValue(exStats);
        if (totalCal > 0) {
          final idx = _activityMetrics.indexWhere(
            (m) => m.iconType == 'calories',
          );
          if (idx != -1) {
            final formatted = totalCal >= 1000
                ? '${(totalCal / 1000).toStringAsFixed(1)}k'
                : totalCal.round().toString();
            _activityMetrics[idx] = ActivityMetric(
              label: _activityMetrics[idx].label,
              value: formatted,
              unit: _activityMetrics[idx].unit,
              iconType: 'calories',
            );
            if (kDebugMode) debugPrint('✅ Calories updated: $formatted');
          }
        }
      }

      _incrementDataVersion();
      if (kDebugMode) debugPrint('✅ Local stats loaded successfully');
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('❌ Failed to load local stats: $e');
        debugPrintStack(stackTrace: st);
      }
    }
  }

  Future<void> refreshData() async {
    if (_isDisposed) return;
    await loadFamilyMembers();
    if (_isDisposed) return;
    await loadSahhaData();

    // If still no data after database load, try local stats
    final hasData = _activityMetrics.any((m) => m.value != '--');
    if (!hasData) {
      if (kDebugMode)
        debugPrint('No data after refresh, trying local stats...');
      await loadLocalStats();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _sahhaSavedSub?.cancel();
    _acceptRequestSub?.cancel();
    try {
      _notificationProvider?.removeListener(_onNotificationChanged);
    } catch (_) {}
    super.dispose();
  }

  dynamic _notificationProvider;

  void attachNotificationProvider(dynamic provider) {
    if (_notificationProvider == provider) return;
    try {
      _notificationProvider?.removeListener(_onNotificationChanged);
    } catch (_) {}
    try {
      _acceptRequestSub?.cancel();
    } catch (_) {}

    _notificationProvider = provider;

    // Listen to acceptStream to refresh family members when a request is accepted
    if (provider != null) {
      try {
        _acceptRequestSub = provider.acceptStream.listen((_) async {
          if (_isDisposed) return;
          if (kDebugMode)
            debugPrint(
              '🔄 Accept request detected → refreshing family members',
            );
          await loadFamilyMembers();
        });
      } catch (e) {
        if (kDebugMode) debugPrint('Failed to subscribe to acceptStream: $e');
      }
    }
    // Intentionally not adding listener to notification provider
    // to avoid automatic refreshes caused by notification state changes.
  }

  void _onNotificationChanged() {
    // Auto-refresh disabled: do not trigger data reloads on notification changes.
    return;
  }
}
