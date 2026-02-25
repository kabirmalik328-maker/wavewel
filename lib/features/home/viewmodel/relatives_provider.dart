import 'dart:convert';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:easy_localization/easy_localization.dart';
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
          .eq('is_active', true)
          .order('created_at', ascending: false);

      final list = List<Map<String, dynamic>>.from(res);
      await Future.wait(list.map((m) async {
        try {
          final av = m['avatar_url'] ?? m['avatarUrl'] ?? m['profile_image'] ?? m['photo_url'];
          if (av != null && av.toString().trim().isNotEmpty) {
            final resolved = await SupabaseService.getPublicUrlForPath(av.toString());
            if (resolved != null && resolved.isNotEmpty) m['avatar_url'] = resolved;
          }
        } catch (e) {
          if (kDebugMode) debugPrint('Avatar resolve failed: $e');
        }
      }));
      // merge any locally-persisted pending temp rows for this user
      try {
        final prefs = await SharedPreferences.getInstance();
        final key = 'pending_relatives_${user.id}';
        final raw = prefs.getString(key);
        if (raw != null && raw.isNotEmpty) {
          final decoded = jsonDecode(raw);
          if (decoded is List) {
            for (final p in decoded) {
              if (p is Map<String, dynamic>) {
                // ensure we don't duplicate server rows
                final exists = list.any((m) => m['id'] == p['id']);
                if (!exists) list.insert(0, Map<String, dynamic>.from(p));
              }
            }
          }
        }
      } catch (e) {
        if (kDebugMode) debugPrint('Failed to merge pending relatives: $e');
      }

      // If no local pending entries exist, attempt to recover pending
      // requests from the server-side `notifications` table so the
      // NEED ATTENTION card remains visible until the request is accepted.
      try {
        final prefs = await SharedPreferences.getInstance();
        final key = 'pending_relatives_${user.id}';
        final raw = prefs.getString(key);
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
            final notifList = List<Map<String, dynamic>>.from(notifs ?? []);
            for (final n in notifList) {
              try {
                final nid = n['id']?.toString() ?? '';
                final data = n['data'] is Map ? Map<String, dynamic>.from(n['data']) : <String, dynamic>{};
                final tempId = 'temp_${nid}';
                final requesterName = data['requesterName']?.toString() ?? '';
                final avatar = data['requesterAvatar']?.toString();
                final relationship = data['${AppStrings.relationship.tr()}']?.toString() ?? data['relationship']?.toString() ?? 'Other';
                final exists = list.any((m) => (m['id'] ?? '') == tempId || (m['member_name'] ?? '') == requesterName);
                if (!exists) {
                  final temp = {
                    'id': tempId,
                    'member_name': requesterName,
                    'relationship': relationship,
                    'avatar_url': avatar,
                    'is_active': false,
                    'health_status': 'warning',
                    'created_at': DateTime.now().toIso8601String(),
                  };
                  list.insert(0, Map<String, dynamic>.from(temp));
                }
              } catch (_) {}
            }
          } catch (_) {}
        }
      } catch (_) {}

      // Remove local temp entries if a matching server-side row exists
      try {
        final cleaned = List<Map<String, dynamic>>.from(list);
        final temps = cleaned.where((m) => (m['id'] ?? '').toString().startsWith('temp_')).toList();
        for (final t in temps) {
          final tName = (t['member_name'] ?? '').toString().toLowerCase();
          final hasServerMatch = cleaned.any((m) => !(m['id'] ?? '').toString().startsWith('temp_') && (m['member_name'] ?? '').toString().toLowerCase() == tName);
          if (hasServerMatch) {
            cleaned.removeWhere((m) => (m['id'] ?? '').toString() == (t['id'] ?? '').toString());
          }
        }
        _setMembers(cleaned);
      } catch (e) {
        if (kDebugMode) debugPrint('Failed to clean temp rows: $e');
        _setMembers(list);
      }

      // persist pending state (will remove persisted temps if none)
      try {
        await _persistPendingForCurrentUser();
      } catch (_) {}
      // ensure realtime subscription exists so this provider updates
      // automatically when server-side rows change for this user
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

  Future<void> _persistPendingForCurrentUser() async {
    try {
      final user = SupabaseService.client.auth.currentUser;
      if (user == null) return;
      final prefs = await SharedPreferences.getInstance();
      final key = 'pending_relatives_${user.id}';
      final pending = _members.where((m) => m['id'] != null && (m['id'] as String).startsWith('temp_')).toList();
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
      _channel = SupabaseService.client.channel('public:family_members_user_$userId');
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
            // reload members when any change occurs for this user's family_members rows
            loadMembers();
          } catch (_) {}
        },
      );
      _channel!.subscribe();
    } catch (e) {
      if (kDebugMode) debugPrint('Realtime subscription failed: $e');
      _channel = null;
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
    } catch (_) {}
    super.dispose();
  }
}
