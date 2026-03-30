import 'dart:convert';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:flutter/foundation.dart';
import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RelativesProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _members = [];
  bool _loading = true;

  List<Map<String, dynamic>> get members => _members;
  bool get loading => _loading;

  void _setLoading(bool v) {
    _loading = v;
    notifyListeners();
  }

  void _setMembers(List<Map<String, dynamic>> list) {
    try {
      final prev = jsonEncode(_members);
      final next = jsonEncode(list);
      if (prev == next) return;
    } catch (_) {}
    _members = list;
    notifyListeners();
  }

  void insertTemp(Map<String, dynamic> temp) {
    _members.insert(0, temp);
    notifyListeners();
    _persistPendingForCurrentUser();
  }

  void removeById(String id) {
    _members.removeWhere((m) => m['id'] == id);
    notifyListeners();
    _persistPendingForCurrentUser();
  }

  void updateById(String id, Map<String, dynamic> updates) {
    final idx = _members.indexWhere((m) => m['id'] == id);
    if (idx != -1) {
      _members[idx] = {..._members[idx], ...updates};
      notifyListeners();
      _persistPendingForCurrentUser();
    }
  }

  Future<void> loadMembers() async {
    _setLoading(true);

    final user = SupabaseService.client.auth.currentUser;
    if (user == null) {
      _setLoading(false);
      return;
    }

    try {
      final res = await SupabaseService.client
          .from('family_members')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      final list = List<Map<String, dynamic>>.from(res);

      // Resolve avatars
      await Future.wait(
        list.map((m) async {
          try {
            final av =
                m['avatar_url'] ??
                m['avatarUrl'] ??
                m['profile_image'] ??
                m['photo_url'] ??
                m['member_avatar_url'];
            if (av != null && av.toString().trim().isNotEmpty) {
              final resolved = await SupabaseService.getPublicUrlForPath(
                av.toString(),
              );
              if (resolved != null && resolved.isNotEmpty) {
                m['avatar_url'] = resolved;
              }
            }
          } catch (e) {
            if (kDebugMode) debugPrint('Avatar resolve failed: $e');
          }
        }),
      );

      // **SYNC FIX: Check user_agreements for accepted requests**
      try {
        final acceptedAgreements = await SupabaseService.client
            .from('user_agreements')
            .select('user_id')
            .eq('requester_id', user.id)
            .eq('accepted', true);

        final acceptedMap = <String, bool>{};
        for (final ag in List<Map<String, dynamic>>.from(acceptedAgreements)) {
          final receiverId = ag['user_id']?.toString();
          if (receiverId != null && receiverId.isNotEmpty) {
            acceptedMap[receiverId] = true;
          }
        }

        // Update pending members to stable if accepted
        for (int i = 0; i < list.length; i++) {
          final m = list[i];
          final statusStr = (m['health_status'] ?? '').toString().toLowerCase();
          if (statusStr == 'stable' || statusStr == 'active') continue;

          final memberUserId = (m['member_user_id'] ?? '').toString();
          if (memberUserId.isEmpty) continue;

          if (acceptedMap.containsKey(memberUserId)) {
            if (kDebugMode) {
              debugPrint(
                '🟢 Sync: Updating pending member to stable: ${m['member_name']}',
              );
            }
            list[i]['health_status'] = 'stable';
            list[i]['is_active'] = true;
            list[i]['updated_at'] = DateTime.now().toIso8601String();

            // Persist to database
            try {
              await SupabaseService.client.from('family_members').upsert({
                'user_id': user.id,
                'member_user_id': memberUserId,
                'member_name': m['member_name'],
                'relationship': m['relationship'],
                'health_status': 'stable',
                'is_active': true,
                'updated_at': DateTime.now().toIso8601String(),
              }, onConflict: 'user_id,member_user_id');
            } catch (_) {}
          }
        }
      } catch (e) {
        if (kDebugMode) debugPrint('Sync check failed: $e');
      }

      // Merge pending relatives from SharedPreferences
      try {
        final prefs = await SharedPreferences.getInstance();
        final key = 'pending_relatives_${user.id}';
        final raw = prefs.getString(key);
        if (raw != null && raw.isNotEmpty) {
          final decoded = jsonDecode(raw);
          if (decoded is List) {
            for (final p in decoded) {
              if (p is Map<String, dynamic>) {
                final exists = list.any((m) => m['id'] == p['id']);
                if (!exists) list.insert(0, Map<String, dynamic>.from(p));
              }
            }
          }
        }
      } catch (e) {
        if (kDebugMode) debugPrint('Failed to merge pending relatives: $e');
      }

      // Fetch pending from notifications/agreements
      try {
        final prefs = await SharedPreferences.getInstance();
        final key = 'pending_relatives_${user.id}';
        final raw = prefs.getString(key);
        final existingMemberIds = list
            .where((m) => m['member_user_id'] != null)
            .map((m) => m['member_user_id']?.toString() ?? '')
            .where((id) => id.isNotEmpty)
            .toSet();

        final hasLocalPending = raw != null && raw.isNotEmpty;

        if (!hasLocalPending) {
          try {
            final notifs = await SupabaseService.client
                .from('notifications')
                .select()
                .eq('user_id', user.id)
                .eq('is_read', false)
                .eq('type', 'healthSharingRequest')
                .order('created_at', ascending: false);

            final notifList = List<Map<String, dynamic>>.from(notifs);
            for (final n in notifList) {
              try {
                final nid = n['id']?.toString() ?? '';
                final data = n['data'] is Map
                    ? Map<String, dynamic>.from(n['data'])
                    : <String, dynamic>{};
                final tempId = 'temp_$nid';
                final requesterId = data['requesterId']?.toString() ?? '';
                final requesterName = data['requesterName']?.toString() ?? '';
                final avatar = data['requesterAvatar']?.toString();
                final relationship =
                    data[AppStrings.relationship]?.toString() ??
                    data['relationship']?.toString() ??
                    'Other';

                if (requesterId.isNotEmpty &&
                    existingMemberIds.contains(requesterId)) {
                  continue;
                }

                final exists = list.any(
                  (m) =>
                      (m['id'] ?? '') == tempId ||
                      (m['member_name'] ?? '') == requesterName,
                );

                if (!exists) {
                  final temp = {
                    'id': tempId,
                    'member_user_id': requesterId,
                    'member_name': requesterName,
                    'relationship': relationship,
                    'member_avatar_url': avatar,
                    'avatar_url': avatar,
                    'is_active': false,
                    'health_status': 'pending',
                    'created_at': DateTime.now().toIso8601String(),
                  };
                  list.insert(0, Map<String, dynamic>.from(temp));
                }
              } catch (_) {}
            }
          } catch (_) {}
        }
      } catch (_) {}

      // Sync accepted requests from notifications so pending relatives
      // turn stable immediately after another user accepts.
      try {
        final acceptedNotifs = await SupabaseService.client
            .from('notifications')
            .select()
            .eq('user_id', user.id)
            .eq('type', 'healthSharingAccepted')
            .order('created_at', ascending: false)
            .limit(20);

        for (final n in List<Map<String, dynamic>>.from(acceptedNotifs)) {
          final data = n['data'] is Map
              ? Map<String, dynamic>.from(n['data'])
              : {};

          final acceptorId = data['acceptorId']?.toString() ?? '';
          if (acceptorId.isEmpty) continue;

          final acceptorName = data['acceptorName']?.toString() ?? 'Relative';
          final relationship = data['relationship']?.toString() ?? 'Other';

          bool changed = false;

          for (int i = 0; i < list.length; i++) {
            final m = list[i];
            final memberUserId = (m['member_user_id'] ?? '').toString();
            if (memberUserId != acceptorId) continue;

            list[i] = {
              ...m,
              'member_name': (m['member_name'] ?? acceptorName),
              'relationship': relationship,
              'health_status': 'stable',
              'is_active': true,
              'updated_at': DateTime.now().toIso8601String(),
            };
            changed = true;
          }

          // Best-effort DB upsert so other widgets also see it.
          if (changed) {
            try {
              await SupabaseService.client.from('family_members').upsert({
                'user_id': user.id,
                'member_user_id': acceptorId,
                'member_name': acceptorName,
                'relationship': relationship,
                'health_status': 'stable',
                'is_active': true,
                'updated_at': DateTime.now().toIso8601String(),
              }, onConflict: 'user_id,member_user_id');
            } catch (_) {}
          }
        }
      } catch (e) {
        if (kDebugMode) debugPrint('Accepted notification sync failed: $e');
      }

      // Remove duplicate temp entries
      try {
        final cleaned = List<Map<String, dynamic>>.from(list);
        final temps = cleaned
            .where((m) => (m['id'] ?? '').toString().startsWith('temp_'))
            .toList();

        for (final t in temps) {
          final tName = (t['member_name'] ?? '').toString().toLowerCase();
          final hasServerMatch = cleaned.any(
            (m) =>
                !(m['id'] ?? '').toString().startsWith('temp_') &&
                (m['member_name'] ?? '').toString().toLowerCase() == tName,
          );
          if (hasServerMatch) {
            cleaned.removeWhere(
              (m) => (m['id'] ?? '').toString() == (t['id'] ?? '').toString(),
            );
          }
        }
        _setMembers(cleaned);
      } catch (e) {
        if (kDebugMode) debugPrint('Failed to clean temp rows: $e');
        _setMembers(list);
      }

      try {
        await _persistPendingForCurrentUser();
      } catch (_) {}

      try {
        await _ensureSubscription(user.id);
      } catch (_) {}
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('Load error: $e');
        debugPrintStack(stackTrace: st);
      }
    } finally {
      _setLoading(false);
    }
  }

  RealtimeChannel? _channel;
  RealtimeChannel? _agreementsChannel;

  Future<void> _persistPendingForCurrentUser() async {
    try {
      final user = SupabaseService.client.auth.currentUser;
      if (user == null) return;
      final prefs = await SharedPreferences.getInstance();
      final key = 'pending_relatives_${user.id}';
      final pending = _members
          .where(
            (m) => m['id'] != null && (m['id'] as String).startsWith('temp_'),
          )
          .toList();
      if (pending.isEmpty) {
        await prefs.remove(key);
        return;
      }
      final encoded = jsonEncode(pending);
      await prefs.setString(key, encoded);
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to persist pending relatives: $e');
    }
  }

  Future<void> _ensureSubscription(String userId) async {
    if (_channel != null) return;
    try {
      _channel = SupabaseService.client.channel(
        'public:family_members_user_$userId',
      );
      final uid = userId.toString();
      _channel!.onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'family_members',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'user_id',
          value: uid,
        ),
        callback: (payload) {
          try {
            loadMembers();
          } catch (_) {}
        },
      );
      _channel!.subscribe();
    } catch (e) {
      if (kDebugMode) debugPrint('Realtime subscription failed: $e');
      _channel = null;
    }

    if (_agreementsChannel != null) return;
    try {
      _agreementsChannel = SupabaseService.client.channel(
        'public:user_agreements_req_$userId',
      );
      _agreementsChannel!.onPostgresChanges(
        event: PostgresChangeEvent.update,
        schema: 'public',
        table: 'user_agreements',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'requester_id',
          value: userId,
        ),
        callback: (payload) {
          if (payload.newRecord['accepted'] == true) {
            loadMembers();
          }
        },
      );
      _agreementsChannel!.subscribe();
    } catch (e) {
      if (kDebugMode) debugPrint('Agreements subscription failed: $e');
      _agreementsChannel = null;
    }
  }

  @override
  void dispose() {
    try {
      if (_channel != null) {
        try {
          SupabaseService.client.removeChannel(_channel!);
        } catch (_) {}
        _channel = null;
      }
      if (_agreementsChannel != null) {
        try {
          SupabaseService.client.removeChannel(_agreementsChannel!);
        } catch (_) {}
        _agreementsChannel = null;
      }
    } catch (_) {}
    super.dispose();
  }
}
