import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:afiawellness/core/services/sahha_service.dart';
import 'package:afiawellness/core/services/sahha_stats_service.dart';
import 'package:afiawellness/features/home/model/family_member.dart';
import 'package:afiawellness/features/home/model/activity_metric.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/features/home/repository/home_repository.dart';
import 'package:afiawellness/features/home/viewmodel/home_viewmodel.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:easy_localization/easy_localization.dart';

class HomeProvider extends HomeViewModel {
  HomeProvider({required HomeRepository repository})
    : super(repository: repository);

  @override
  bool get isDisposed => super.isDisposed;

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
    await checkSahhaTables();
    await debugPrintDatabaseContents();
    await loadSahhaData();

    final hasData = activityMetricsInternal.any((m) => m.value != '--');
    if (!hasData) {
      if (kDebugMode) debugPrint('No database data, attempting local stats...');
      await loadLocalStats();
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

    if (_subscribedUserId == userId && familyMembersInternalChannel != null)
      return;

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
          debugPrint('🔄 Family members changed: ${payload.eventType}');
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

      if (scores.isNotEmpty) {
        final score = scores.first;
        final scoreVal = (score['score'] as num?)?.toDouble() ?? 0.0;
        healthScoreInternal = scoreVal * 100;
        _setHealthLabelFromScore(healthScoreInternal);

        wellnessChartDataInternal.clear();
        wellnessChartDataInternal.addAll(
          scores.reversed
              .take(7)
              .map((e) => ((e['score'] as num?)?.toDouble() ?? 0.0) * 100)
              .toList(),
        );
      }

      if (biomarkers.isNotEmpty) {
        _updateMetricsFromBiomarkers(biomarkers);
      }

      incrementDataVersion();
    } catch (e) {
      if (kDebugMode) debugPrint('Load Sahha error: $e');
    }
  }

  void _updateMetricsFromBiomarkers(List<Map<String, dynamic>> biomarkers) {
    for (int i = 0; i < activityMetricsInternal.length; i++) {
      final m = activityMetricsInternal[i];
      try {
        final b = biomarkers.firstWhere(
          (element) =>
              element['category'] == m.iconType ||
              element['name'] == m.iconType,
          orElse: () => {},
        );
        if (b.isNotEmpty) {
          final val = b['value']?.toString() ?? '--';
          activityMetricsInternal[i] = m.copyWith(value: val);
        }
      } catch (_) {}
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

  Future<void> refreshData() async {
    await loadSahhaData();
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

      // Also fetch pending requests from notifications to avoid "disappearing" data
      try {
        final notifs = await SupabaseService.client
            .from('notifications')
            .select()
            .eq('user_id', user.id)
            .eq('is_read', false)
            .eq('type', 'healthSharingRequest');

        for (final n in List<Map<String, dynamic>>.from(notifs)) {
          final data = n['data'] is Map
              ? Map<String, dynamic>.from(n['data'])
              : {};
          final name = data['requesterName']?.toString() ?? 'Relative';
          final avatar = data['requesterAvatar']?.toString();

          final exists = resolvedMembers.any((m) => m.name == name);
          if (!exists) {
            resolvedMembers.add(
              FamilyMember(
                id: 'pending_${n['id']}',
                name: name,
                relationship: data['relationship']?.toString() ?? 'Other',
                status: HealthStatus.needsAttention,
                avatarUrl: avatar,
                isActive: false,
              ),
            );
          }
        }
      } catch (e) {
        if (kDebugMode) debugPrint('Failed to load pending notifs: $e');
      }

      // Merge from SharedPreferences ONLY if DB doesn't already have that member 
      // OR if we can verify User B accepted it!
      try {
        final prefs = await SharedPreferences.getInstance();
        final key = 'pending_relatives_${user.id}';
        final raw = prefs.getString(key);
        if (raw != null && raw.isNotEmpty) {
          final decoded = jsonDecode(raw);
          if (decoded is List) {
            bool changed = false;
            final toKeep = <dynamic>[];
            for (final p in decoded) {
              try {
                if (p is Map<String, dynamic>) {
                  final fm = FamilyMember.fromJson(p);
                  final memberUserId = (p['member_user_id'] ?? '').toString();
                  
                  // Check if User B has already created a 'stable' row pointing back to User A
                  // This completely bypasses the notification RLS block.
                  bool userBAccepted = false;
                  if (memberUserId.isNotEmpty) {
                     try {
                        final verifyRes = await SupabaseService.client
                          .from('family_members')
                          .select('health_status, is_active')
                          .eq('user_id', memberUserId)
                          .eq('member_user_id', user.id)
                          .maybeSingle();
                          
                        if (verifyRes != null && verifyRes['health_status'] == 'stable') {
                           userBAccepted = true;
                        }
                     } catch (_) {}
                  }

                  final alreadyInDbIndex = resolvedMembers.indexWhere(
                    (m) => m.name == fm.name ||
                           (memberUserId.isNotEmpty && m.memberUserId == memberUserId),
                  );

                  if (userBAccepted) {
                     // User B accepted! Forcibly turn this member GREEN for User A.
                     // 1. Insert/Update User A's database to stable
                     try {
                        await repository.upsertFamilyMember({
                          'user_id': user.id,
                          'member_user_id': memberUserId,
                          'member_name': fm.name,
                          'relationship': fm.relationship,
                          if (fm.avatarUrl != null) 'avatar_url': fm.avatarUrl,
                          'health_status': 'stable',
                          'is_active': true,
                          'updated_at': DateTime.now().toIso8601String(),
                        });
                     } catch(_) {}
                     
                     final stableFm = FamilyMember(
                       id: fm.id,
                       name: fm.name,
                       relationship: fm.relationship,
                       avatarUrl: fm.avatarUrl,
                       isActive: true,
                       status: HealthStatus.stable,
                       memberUserId: memberUserId,
                     );

                     if (alreadyInDbIndex >= 0) {
                       resolvedMembers[alreadyInDbIndex] = stableFm;
                     } else {
                       resolvedMembers.insert(0, stableFm);
                     }
                     // Remove from SharedPreferences (so changed = true)
                     changed = true;
                  } else {
                    if (alreadyInDbIndex >= 0) {
                      // Drop the stale SharedPrefs entry – DB row wins
                      changed = true;
                    } else {
                      toKeep.add(p);
                      resolvedMembers.insert(0, fm);
                    }
                  }
                }
              } catch (_) {}
            }
            if (changed) {
              await prefs.setString(key, jsonEncode(toKeep));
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
              '🔄 Accept request detected → refreshing family members',
            );
          }
          await loadFamilyMembers();
        });
      } catch (e) {
        if (kDebugMode) debugPrint('Failed to subscribe to acceptStream: $e');
      }
    }
  }

  void _onNotificationChanged() {
    return;
  }
}
