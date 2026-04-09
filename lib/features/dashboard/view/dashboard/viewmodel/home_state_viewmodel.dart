import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:afiawellness/shared/services/supabase_service.dart';
import 'package:afiawellness/shared/services/sahha_service.dart';
import 'package:afiawellness/shared/services/sahha_stats_service.dart';
import 'package:afiawellness/shared/services/sahha_sensors_service.dart';
import 'package:afiawellness/features/dashboard/view/relatives/model/family_member.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/viewmodel/home_viewmodel.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sahha_flutter/sahha_flutter.dart';
import 'package:afiawellness/shared/services/sahha_scores_service.dart';
import 'package:afiawellness/shared/services/sahha_biomarkers_service.dart';

class HomeProvider extends HomeViewModel {
  HomeProvider({required super.repository});

  @override
  void notifyListeners() {
    if (isDisposed) return;
    super.notifyListeners();
  }

  void setFamilyMembers(List<FamilyMember> members) {
    familyMembersInternal.clear();
    familyMembersInternal.addAll(members);
    incrementDataVersion();
  }

  StreamSubscription<void>? _sahhaSavedSub;
  RealtimeChannel? familyMembersInternalChannel;
  String? _subscribedUserId;

  Future<void> _init() async {
    await Future.wait([checkSahhaTables(), checkSahhaConnectionStatus()]);
    if (kDebugMode) {
      unawaited(debugPrintDatabaseContents());
    }
    await loadSahhaData();

    var hasData = activityMetricsInternal.any((m) => m.value != '--');
    if (!hasData) {
      if (kDebugMode) debugPrint('No database data, attempting local stats...');
      await loadLocalStats();
      hasData = activityMetricsInternal.any((m) => m.value != '--');
    }

    if (!hasData) {
      if (kDebugMode) {
        debugPrint('No local stats data, attempting Sahha SDK data...');
      }
      await loadSahhaPluginData();
      hasData = activityMetricsInternal.any((m) => m.value != '--');
    }

    await loadFamilyMembers();
    await _setupFamilyMembersSubscription();
  }

  bool _initialized = false;

  Future<void> initialize() async {
    if (isDisposed) return;

    try {
      await _sahhaSavedSub?.cancel();
    } catch (_) {}
    _sahhaSavedSub = SahhaDataService.onDataSaved.listen((_) async {
      if (isDisposed) return;
      await loadSahhaData();
    });

    if (_initialized) return;
    _initialized = true;
    await _init();
  }

  Future<void> _setupFamilyMembersSubscription() async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return;

    if (_subscribedUserId == userId && familyMembersInternalChannel != null) {
      return;
    }

    _cleanupFamilyChannel();
    _subscribedUserId = userId;

    familyMembersInternalChannel = SupabaseService.client.channel(
      'family_members_$userId',
    );
    familyMembersInternalChannel!.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'family_members',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'user_id',
        value: userId,
      ),
      callback: (payload) async {
        if (isDisposed) return;
        if (kDebugMode) {
          debugPrint('ðŸ”„ Family members changed: ${payload.eventType}');
        }
        await loadFamilyMembers();
      },
    );
    familyMembersInternalChannel!.subscribe();
  }

  void _cleanupFamilyChannel() {
    if (familyMembersInternalChannel != null) {
      try {
        SupabaseService.client.removeChannel(familyMembersInternalChannel!);
      } catch (_) {}
      familyMembersInternalChannel = null;
    }
  }

  bool sahhaConnectionChecking = true;
  bool sahhaConnected = false;
  bool wellnessPastDaysExpanded = false;
  int aiHealthTimelineIndex = 1;

  void toggleWellnessPastDaysExpanded() {
    wellnessPastDaysExpanded = !wellnessPastDaysExpanded;
    notifyListeners();
  }

  void setAiHealthTimelineIndex(int index) {
    aiHealthTimelineIndex = index;
    notifyListeners();
  }

  Future<void> checkSahhaConnectionStatus() async {
    sahhaConnectionChecking = true;
    notifyListeners();

    try {
      final user = SupabaseService.currentUser;
      if (user == null) {
        sahhaConnected = false;
        return;
      }

      final profile = await SupabaseService.client
          .from('profiles')
          .select('sahha_profile_id, sahha_profile_token')
          .eq('id', user.id)
          .maybeSingle();

      final profileId = profile?['sahha_profile_id']?.toString();
      final profileToken = profile?['sahha_profile_token']?.toString();
      final isAuth = await SahhaDataService.isAuthenticated();

      sahhaConnected = profileId != null &&
          profileId.trim().isNotEmpty &&
          profileToken != null &&
          profileToken.trim().isNotEmpty &&
          isAuth;
    } catch (e) {
      sahhaConnected = false;
      if (kDebugMode) debugPrint('checkSahhaConnectionStatus error: $e');
    } finally {
      sahhaConnectionChecking = false;
      notifyListeners();
    }
  }

  Future<void> checkSahhaTables() async {
    final tables = await SahhaDataService.checkSahhaTablesExist();
    setSahhaMissing(tables);
  }

  Future<void> loadSahhaData() async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return;

    try {
      final scores = await repository.fetchSahhaScores(userId);
      final biomarkers = await repository.fetchSahhaBiomarkers(userId);
      final normalizedScores = _normalizeWellnessScores(scores);

      wellnessHistoryInternal
        ..clear()
        ..addAll(normalizedScores.take(15));

      if (normalizedScores.isNotEmpty) {
        final score = normalizedScores.first;
        healthScoreInternal = score.score;
        _setHealthLabelFromScore(healthScoreInternal);

        wellnessChartDataInternal
          ..clear()
          ..addAll(
            normalizedScores
                .take(7)
                .toList()
                .reversed
                .map((entry) => entry.score),
          );
      }

      if (biomarkers.isNotEmpty) {
        _updateMetricsFromBiomarkers(biomarkers);
      }

      // Fallback to local (real-time) sensor stats if backend data is empty.
      if (normalizedScores.isEmpty && biomarkers.isEmpty) {
        if (kDebugMode) {
          debugPrint('No Sahha DB data â€” falling back to local stats.');
        }
        await loadLocalStats();
      }

      incrementDataVersion();
    } catch (e) {
      if (kDebugMode) debugPrint('Load Sahha error: $e');
    }
  }

  Future<bool> _attemptSensorSyncAndReload() async {
    try {
      if (kDebugMode) debugPrint('Attempting full sensor sync path...');

      final sensorStatusMap = await SahhaSensorsService.getIndividualStatuses([
        SahhaSensor.steps,
        SahhaSensor.sleep,
        SahhaSensor.heart_rate,
        SahhaSensor.exercise,
      ]);

      // Attempt to refresh status from service.
      try {
        final status = SahhaSensorsService.checkSensorStatus([
          SahhaSensor.steps,
          SahhaSensor.sleep,
          SahhaSensor.heart_rate,
          SahhaSensor.exercise,
        ]);
        if (kDebugMode) {
          debugPrint('Individual sensor status (service): $status');
        }
      } catch (e) {
        if (kDebugMode) {
          debugPrint('Failed to get individual sensor status: $e');
        }
      }

      if (kDebugMode) {
        debugPrint(
          'Sensor status map: ${SahhaSensorsService.statusesForLog(sensorStatusMap)}',
        );
      }

      final syncResult = await SahhaDataService.syncLiveData();
      if (kDebugMode) {
        debugPrint('SahhaDataService.syncLiveData result: $syncResult');
      }

      if (!syncResult) {
        if (kDebugMode) {
          debugPrint('âš ï¸ syncLiveData failed; waiting before retry');
        }
      }

      await Future.delayed(const Duration(seconds: 15));
      await loadSahhaData();

      final hasData = activityMetricsInternal.any((m) => m.value != '--');
      if (!hasData && kDebugMode) {
        debugPrint(
          'Still no metrics after sync retry â€” likely no HealthConnect/GoogleFit data.',
        );
      }

      return hasData;
    } catch (e) {
      if (kDebugMode) debugPrint('Sensor sync/reload failed: $e');
      return false;
    }
  }

  void _updateMetricsFromBiomarkers(List<Map<String, dynamic>> biomarkers) {
    for (int i = 0; i < activityMetricsInternal.length; i++) {
      final m = activityMetricsInternal[i];
      try {
        final b = biomarkers.firstWhere(
          (element) => _matchesBiomarkerType(
            element['biomarker_type']?.toString(),
            m.iconType,
          ),
          orElse: () => {},
        );
        if (b.isNotEmpty) {
          final val = _formatBiomarkerValue(
            b['value']?.toString() ?? '--',
            m.iconType,
          );
          activityMetricsInternal[i] = m.copyWith(value: val);
        }
      } catch (_) {}
    }
  }

  List<WellnessHistoryPoint> _normalizeWellnessScores(
    List<Map<String, dynamic>> rows,
  ) {
    if (rows.isEmpty) return const [];

    final preferred = rows.where((row) {
      final type = (row['score_type']?.toString() ?? '').toLowerCase();
      return type.contains('wellbeing') ||
          type.contains('wellness') ||
          type.contains('health');
    }).toList();

    final sourceRows = preferred.isNotEmpty ? preferred : rows;
    final sortedRows = List<Map<String, dynamic>>.from(sourceRows)
      ..sort((a, b) {
        final aDate = DateTime.tryParse(a['fetched_at']?.toString() ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = DateTime.tryParse(b['fetched_at']?.toString() ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });

    final latestPerDay = <String, WellnessHistoryPoint>{};
    for (final row in sortedRows) {
      final fetchedAt = DateTime.tryParse(row['fetched_at']?.toString() ?? '');
      if (fetchedAt == null) continue;

      final rawScore =
          (row['score'] as num?)?.toDouble() ??
          (row['score_value'] as num?)?.toDouble();
      if (rawScore == null) continue;

      final normalizedScore = rawScore <= 1.5 ? rawScore * 100 : rawScore;
      final localDate = fetchedAt.toLocal();
      final dayKey =
          '${localDate.year.toString().padLeft(4, '0')}-'
          '${localDate.month.toString().padLeft(2, '0')}-'
          '${localDate.day.toString().padLeft(2, '0')}';

      latestPerDay.putIfAbsent(
        dayKey,
        () => WellnessHistoryPoint(
          date: localDate,
          score: normalizedScore.clamp(0, 100).toDouble(),
          type: row['score_type']?.toString() ?? '',
        ),
      );
    }

    final points = latestPerDay.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return points;
  }

  bool _matchesBiomarkerType(String? rawType, String metricType) {
    final biomarkerType = (rawType ?? '').toLowerCase();
    final metric = metricType.toLowerCase();

    if (metric == 'steps') {
      return biomarkerType.contains('steps');
    }
    if (metric == 'sleep') {
      return biomarkerType.contains('sleep');
    }
    if (metric == 'heart_rate') {
      return biomarkerType.contains('heart') || biomarkerType.contains('hr');
    }
    if (metric == 'calories') {
      return biomarkerType.contains('calor') ||
          biomarkerType.contains('energy') ||
          biomarkerType.contains('active_energy');
    }

    return biomarkerType.contains(metric);
  }

  String _formatBiomarkerValue(String rawValue, String metricType) {
    final numericValue = double.tryParse(rawValue);
    if (numericValue == null) {
      return rawValue.trim().isEmpty ? '--' : rawValue;
    }

    switch (metricType) {
      case 'steps':
        if (numericValue >= 1000) {
          return '${(numericValue / 1000).toStringAsFixed(1)}k';
        }
        return numericValue.round().toString();
      case 'sleep':
        final hours = numericValue / 60;
        if (hours >= 1) {
          final wholeHours = hours.floor();
          final minutes = ((hours - wholeHours) * 60).round();
          return minutes == 0 ? '${wholeHours}h' : '${wholeHours}h ${minutes}m';
        }
        return '${numericValue.round()}m';
      case 'heart_rate':
      case 'calories':
        return numericValue.round().toString();
      default:
        return numericValue.toStringAsFixed(
          numericValue == numericValue.roundToDouble() ? 0 : 1,
        );
    }
  }

  Future<void> loadLocalStats() async {
    final stats = await SahhaStatsService.getTodaysStats();
    if (stats.isEmpty) return;

    for (int i = 0; i < activityMetricsInternal.length; i++) {
      final m = activityMetricsInternal[i];
      final key = m.iconType == 'heart_rate' ? 'heart_rate' : m.iconType;
      if (stats.containsKey(key)) {
        activityMetricsInternal[i] = m.copyWith(value: stats[key].toString());
      }
    }
    incrementDataVersion();
  }

  Future<void> loadSahhaPluginData() async {
    final now = DateTime.now();
    final start = now.subtract(const Duration(days: 7));

    try {
      final pluginScores = await SahhaScoresService.getScores(
        [
          SahhaScoreType.sleep,
          SahhaScoreType.activity,
          SahhaScoreType.wellbeing,
        ],
        start,
        now,
      );

      if (pluginScores.isNotEmpty) {
        final wellbeingEntries = pluginScores
            .where((e) => e.type.toLowerCase() == 'wellbeing')
            .toList()
          ..sort((a, b) => b.scoreDateTime.compareTo(a.scoreDateTime));

        final chartSource = wellbeingEntries.isNotEmpty
            ? wellbeingEntries
            : List.of(pluginScores)
              ..sort((a, b) => b.scoreDateTime.compareTo(a.scoreDateTime));

        final wellbeing = chartSource.firstWhere(
          (e) => e.type.toLowerCase() == 'wellbeing',
          orElse: () => chartSource.first,
        );

        healthScoreInternal = (wellbeing.score * 100).clamp(0.0, 100.0);
        _setHealthLabelFromScore(healthScoreInternal);
        wellnessHistoryInternal
          ..clear()
          ..addAll(
            chartSource.take(15).map(
              (entry) => WellnessHistoryPoint(
                date: entry.scoreDateTime.toLocal(),
                score: (entry.score * 100).clamp(0.0, 100.0),
                type: entry.type,
              ),
            ),
          );
        wellnessChartDataInternal
          ..clear()
          ..addAll(
            chartSource
                .take(7)
                .toList()
                .reversed
                .map((entry) => (entry.score * 100).clamp(0.0, 100.0)),
          );

        final sleepScore = pluginScores.firstWhere(
          (e) => e.type.toLowerCase() == 'sleep',
          orElse: () => pluginScores.first,
        );

        final activityScore = pluginScores.firstWhere(
          (e) => e.type.toLowerCase() == 'activity',
          orElse: () => pluginScores.first,
        );

        activityMetricsInternal[0] = activityMetricsInternal[0].copyWith(
          value: (activityScore.score * 100).toStringAsFixed(0),
        );
        activityMetricsInternal[1] = activityMetricsInternal[1].copyWith(
          value: (sleepScore.score * 100).toStringAsFixed(0),
        );
        activityMetricsInternal[2] = activityMetricsInternal[2].copyWith(
          value: (wellbeing.score * 100).toStringAsFixed(0),
        );

        incrementDataVersion();
        return;
      }

      final pluginBiomarkers = await SahhaBiomarkersService.getBiomarkers(
        categories: [
          SahhaBiomarkerCategory.activity,
          SahhaBiomarkerCategory.sleep,
        ],
        types: [
          SahhaBiomarkerType.steps,
          SahhaBiomarkerType.heart_rate_resting,
          SahhaBiomarkerType.sleep_duration,
        ],
        start: start,
        end: now,
      );

      if (pluginBiomarkers.isNotEmpty) {
        // map some available biomarker data to metrics
        for (final p in pluginBiomarkers) {
          final key = p.category.toLowerCase();
          if (key == 'activity' || key == 'body') {
            activityMetricsInternal[0] = activityMetricsInternal[0].copyWith(
              value: p.value.isNotEmpty ? p.value : '--',
            );
          } else if (key == 'sleep') {
            activityMetricsInternal[1] = activityMetricsInternal[1].copyWith(
              value: p.value.isNotEmpty ? p.value : '--',
            );
          }
        }
        incrementDataVersion();
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Sahha plugin data load failed: $e');
    }
  }

  Future<void> refreshData() async {
    await loadSahhaData();

    final hasMetrics = activityMetricsInternal.any((m) => m.value != '--');
    if (!hasMetrics) {
      if (kDebugMode) {
        debugPrint('refreshData: no metrics, trying sensor sync + reload...');
      }
      await _attemptSensorSyncAndReload();
    }

    await loadFamilyMembers();
  }

  @override
  Future<void> loadFamilyMembers() async {
    if (isDisposed) return;
    final user = SupabaseService.client.auth.currentUser;
    if (user == null) return;

    try {
      final response = await SupabaseService.client
          .from('family_members')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);
      if (isDisposed) return;

      final rows = List<Map<String, dynamic>>.from(response);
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
            if (kDebugMode) debugPrint('Avatar resolve failed: $e');
          }

          return m;
        }),
      );
      if (isDisposed) return;

      // Receiver-side pending requests should not appear in Family Circle.
      // Accept/decline must happen from notifications.
      try {
        final outgoingPendingAgreements = await SupabaseService.client
            .from('user_agreements')
            .select('user_id')
            .eq('requester_id', user.id)
            .eq('accepted', false);

        final outgoingTargetIds = Set<String>.from(
          List<Map<String, dynamic>>.from(outgoingPendingAgreements)
              .map((row) => row['user_id']?.toString() ?? '')
              .where((id) => id.isNotEmpty),
        );

        final incomingAgreements = await SupabaseService.client
            .from('user_agreements')
            .select('requester_id')
            .eq('user_id', user.id)
            .eq('accepted', false);

        final incomingRequesterIds = Set<String>.from(
          List<Map<String, dynamic>>.from(incomingAgreements)
              .map((row) => row['requester_id']?.toString() ?? '')
              .where((id) => id.isNotEmpty),
        );

        if (incomingRequesterIds.isNotEmpty) {
          resolvedMembers.removeWhere((member) {
            if (member.status != HealthStatus.pending) {
              return false;
            }

            final memberUserId = member.memberUserId ?? '';
            return memberUserId.isNotEmpty &&
                incomingRequesterIds.contains(memberUserId) &&
                !outgoingTargetIds.contains(memberUserId);
          });
        }
      } catch (e) {
        if (kDebugMode) {
          debugPrint('Failed to filter incoming pending family members: $e');
        }
      }

      // Show only outgoing pending requests (requests I sent).
      // Incoming requests should be handled from notification actions, not as
      // pending cards in Family Circle.
      final activeOutgoingPendingTargetIds = <String>{};
      var hasLoadedOutgoingPendingTargets = false;
      try {
        // Avoid duplicates: build existing member set to skip pending insertions
        final existingMemberIds = resolvedMembers
            .where((m) => m.memberUserId != null && m.memberUserId!.isNotEmpty)
            .map((m) => m.memberUserId!.toString())
            .toSet();

        final acceptedOutgoing = await SupabaseService.client
            .from('user_agreements')
            .select('user_id')
            .eq('requester_id', user.id)
            .eq('accepted', true);

        final acceptedReceiverIds = Set<String>.from(
          List<Map<String, dynamic>>.from(acceptedOutgoing)
              .map((row) => row['user_id']?.toString() ?? '')
              .where((id) => id.isNotEmpty),
        );

        final outgoingAgreements = await SupabaseService.client
            .from('user_agreements')
            .select()
            .eq('requester_id', user.id)
            .eq('accepted', false)
            .order('created_at', ascending: false);
        hasLoadedOutgoingPendingTargets = true;

        for (final ag in List<Map<String, dynamic>>.from(outgoingAgreements)) {
          final targetUserId = ag['user_id']?.toString() ?? '';
          if (targetUserId.isEmpty || targetUserId == user.id) continue;

          if (acceptedReceiverIds.contains(targetUserId)) continue;
          if (existingMemberIds.contains(targetUserId)) continue;

          final exists = resolvedMembers.any(
            (m) => m.memberUserId == targetUserId,
          );
          if (exists) continue;

          activeOutgoingPendingTargetIds.add(targetUserId);

          var name = 'Relative';
          String? avatar;

          try {
            final prof = await SupabaseService.client
                .from('profiles')
                .select()
                .eq('id', targetUserId)
                .maybeSingle();

            if (prof != null) {
              name =
                  prof['full_name']?.toString() ??
                  prof['name']?.toString() ??
                  prof['display_name']?.toString() ??
                  name;
              avatar =
                  prof['avatar_url']?.toString() ??
                  prof['avatarUrl']?.toString() ??
                  prof['profile_image']?.toString() ??
                  prof['photo_url']?.toString();
            }
          } catch (_) {}

          resolvedMembers.add(
            FamilyMember(
              id: 'pending_out_${ag['id']}',
              name: name,
              relationship: ag['relationship']?.toString() ?? 'Other',
              status: HealthStatus.pending,
              avatarUrl: avatar,
              isActive: false,
              memberUserId: targetUserId,
            ),
          );
          existingMemberIds.add(targetUserId);
        }
      } catch (e) {
        if (kDebugMode) debugPrint('Failed to load pending requests: $e');
      }

      bool listChanged = false;
      // Robust Sync: Check if User B has already accepted User A's request
      try {
        for (int i = 0; i < resolvedMembers.length; i++) {
          final fm = resolvedMembers[i];
          if (fm.status == HealthStatus.stable) continue;

          final memberUserId = (fm.memberUserId ?? '').toString();
          if (memberUserId.isEmpty) continue;

          // Check if User B has already created a 'stable' row pointing back to User A
          bool userBAccepted = false;
          try {
            // Check family_members (might be blocked by RLS)
            final verifyRes = await SupabaseService.client
                .from('family_members')
                .select('health_status, is_active')
                .eq('user_id', memberUserId)
                .eq('member_user_id', user.id)
                .maybeSingle();

            if (verifyRes != null) {
              final s = verifyRes['health_status']?.toString().toLowerCase();
              if (s == 'stable' ||
                  s == 'active' ||
                  s == 'accepted' ||
                  s == 'approved') {
                userBAccepted = true;
              }
            }

            // ALSO check user_agreements (more reliable across RLS)
            if (!userBAccepted) {
              final agreement = await SupabaseService.client
                  .from('user_agreements')
                  .select('accepted')
                  .eq('user_id', memberUserId)
                  .eq('requester_id', user.id)
                  .eq('accepted', true)
                  .maybeSingle();
              if (agreement != null) {
                userBAccepted = true;
              }
            }
          } catch (_) {}

          if (userBAccepted) {
            // User B accepted! Forcibly turn this member GREEN (Stable) for User A.
            listChanged = true;
            final stableFm = fm.copyWith(
              status: HealthStatus.stable,
              isActive: true,
            );
            resolvedMembers[i] = stableFm;

            // Also update User A's database row so we don't need to re-check next time
            try {
              await repository.upsertFamilyMember({
                'user_id': user.id,
                'member_user_id': memberUserId,
                'member_name': fm.name,
                'relationship': fm.relationship,
                if (fm.avatarUrl != null) 'member_avatar_url': fm.avatarUrl,
                'health_status': 'stable',
                'is_active': true,
                'updated_at': DateTime.now().toIso8601String(),
              });
            } catch (_) {}
          }
        }

        // Also merge from SharedPreferences (for very fresh requests not yet in DB)
        final prefs = await SharedPreferences.getInstance();
        final key = 'pending_relatives_${user.id}';
        final raw = prefs.getString(key);
        if (raw != null && raw.isNotEmpty) {
          final decoded = jsonDecode(raw);
          if (decoded is List) {
            final toKeep = <dynamic>[];
            bool prefsChanged = false;

            for (final p in decoded) {
              if (p is! Map<String, dynamic>) continue;
              final fm = FamilyMember.fromJson(p);
              final memberUserId = (p['member_user_id'] ?? '').toString();

              // If this cached pending entry is no longer backed by an
              // outgoing pending agreement, treat it as stale and clear it.
              if (hasLoadedOutgoingPendingTargets &&
                  (memberUserId.isEmpty ||
                      !activeOutgoingPendingTargetIds.contains(memberUserId))) {
                prefsChanged = true;
                continue;
              }

              // Check if already in the list (possibly updated to stable above)
              final existingIndex = resolvedMembers.indexWhere(
                (m) =>
                    (memberUserId.isNotEmpty && m.memberUserId == memberUserId),
              );

              if (existingIndex >= 0) {
                // If DB fallback stored a generic relationship, keep the
                // cached selected relationship visible until DB catches up.
                final cachedRelationship =
                    (p['relationship'] ?? '').toString().trim();
                final existingRelationship =
                    resolvedMembers[existingIndex].relationship
                        .trim()
                        .toLowerCase();

                if (cachedRelationship.isNotEmpty &&
                    (existingRelationship.isEmpty ||
                        existingRelationship == 'other')) {
                  resolvedMembers[existingIndex] = resolvedMembers[existingIndex]
                      .copyWith(relationship: cachedRelationship);
                  toKeep.add(p);
                  listChanged = true;
                  continue;
                }

                // Already in list (DB row won), remove from SharedPrefs
                prefsChanged = true;
                continue;
              }

              // Not in list yet - check if User B accepted
              bool acceptedNow = false;
              if (memberUserId.isNotEmpty) {
                try {
                  final verifyRes = await SupabaseService.client
                      .from('family_members')
                      .select('health_status')
                      .eq('user_id', memberUserId)
                      .eq('member_user_id', user.id)
                      .maybeSingle();

                  if (verifyRes != null) {
                    final s = verifyRes['health_status']
                        ?.toString()
                        .toLowerCase();
                    if (s == 'stable' ||
                        s == 'active' ||
                        s == 'accepted' ||
                        s == 'approved') {
                      acceptedNow = true;
                    }
                  }
                } catch (_) {}
              }

              if (acceptedNow) {
                // User B accepted! Add as stable to list and drop from SharedPrefs
                final stableFm = fm.copyWith(
                  status: HealthStatus.stable,
                  isActive: true,
                );
                resolvedMembers.insert(0, stableFm);
                prefsChanged = true;
                listChanged = true;

                // Persist to DB
                try {
                  await repository.upsertFamilyMember({
                    'user_id': user.id,
                    'member_user_id': memberUserId,
                    'member_name': fm.name,
                    'relationship': fm.relationship,
                    if (fm.avatarUrl != null) 'member_avatar_url': fm.avatarUrl,
                    'health_status': 'stable',
                    'is_active': true,
                  });
                } catch (_) {}
              } else {
                // Still pending, keep in SharedPrefs and add to list
                toKeep.add(p);
                resolvedMembers.insert(0, fm);
                listChanged = true;
              }
            }

            if (prefsChanged) {
              if (toKeep.isEmpty) {
                await prefs.remove(key);
              } else {
                await prefs.setString(key, jsonEncode(toKeep));
              }
            }
          }
        }
      } catch (e) {
        if (kDebugMode) debugPrint('Error in family sync logic: $e');
      }

      setFamilyMembers(resolvedMembers);
      if (listChanged) incrementDataVersion();
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('Failed to load family members: $e');
        debugPrintStack(stackTrace: st);
      }
    }
  }

  void _setHealthLabelFromScore(double score) {
    if (score >= 80) {
      healthScoreLabelKeyInternal = AppStrings.excellent;
    } else if (score >= 65) {
      healthScoreLabelKeyInternal = AppStrings.good;
    } else if (score >= 40) {
      healthScoreLabelKeyInternal = AppStrings.fair;
    } else {
      healthScoreLabelKeyInternal = AppStrings.attention;
    }
  }

  Future<void> debugPrintDatabaseContents() async {
    if (!kDebugMode) return;
    final user = SupabaseService.client.auth.currentUser;
    if (user == null) return;

    try {
      debugPrint('=== DEBUG DATABASE CONTENTS ===');
      debugPrint('User ID: ${user.id}');

      final scores = await SupabaseService.client
          .from('sahha_score')
          .select()
          .eq('user_id', user.id)
          .order('id', ascending: false)
          .limit(5);

      debugPrint('Scores found: ${scores.length}');
      if (scores.isNotEmpty) {
        debugPrint('Latest score: ${scores.first}');
      }

      final biomarkers = await SupabaseService.client
          .from('sahha_biomarkers')
          .select()
          .eq('user_id', user.id)
          .order('id', ascending: false)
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

  @override
  void dispose() {
    _sahhaSavedSub?.cancel();
    _cleanupFamilyChannel();
    _notificationProvider?.removeListener(_onNotificationChanged);
    super.dispose();
  }

  dynamic _notificationProvider;
  StreamSubscription? _acceptRequestSub;

  void attachNotificationProvider(dynamic provider) {
    if (_notificationProvider == provider) return;
    try {
      _notificationProvider?.removeListener(_onNotificationChanged);
    } catch (_) {}
    try {
      _acceptRequestSub?.cancel();
    } catch (_) {}

    _notificationProvider = provider;

    if (provider != null) {
      try {
        _acceptRequestSub = provider.acceptStream.listen((_) async {
          if (isDisposed) return;
          if (kDebugMode) {
            debugPrint(
              'ðŸ”„ Dynamic refresh detected (accept/acceptnotif) â†’ refreshing',
            );
          }
          await loadFamilyMembers();
        });
      } catch (e) {
        if (kDebugMode) debugPrint('Failed to subscribe: $e');
      }
    }
  }

  void _onNotificationChanged() {
    return;
  }
}

