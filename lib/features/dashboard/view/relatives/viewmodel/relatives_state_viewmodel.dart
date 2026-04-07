import 'dart:async';
import 'dart:convert';
import 'package:afiawellness/shared/services/supabase_service.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RelativesProvider with ChangeNotifier {
  List<Map<String, dynamic>> _members = [];
  bool _loading = true;
  RealtimeChannel? _familyChannel;
  RealtimeChannel? _agreementsChannel;
  RealtimeChannel? _incomingAgreementsChannel;
  final Set<String> _existingIdSet = {};
  final Set<String> _existingNameSet = {};

  List<Map<String, dynamic>> get members => _members;
  bool get loading => _loading;

  // Triggers a lightweight rebuild for live time labels in relatives UI.
  void notifyLiveTick() {
    notifyListeners();
  }

  void init() {
    _loadMembers();
    _setupRealtimeSubscription();
  }

  void _setupRealtimeSubscription() {
    final user = SupabaseService.client.auth.currentUser;
    if (user == null) return;

    // 1. Listen for changes in my own family_members list
    _familyChannel = SupabaseService.client.channel('relatives_${user.id}');
    _familyChannel!.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'family_members',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'user_id',
        value: user.id,
      ),
      callback: (payload) {
        if (kDebugMode) {
          debugPrint(
            'ðŸ”„ Relatives family_members update: ${payload.eventType}',
          );
        }
        _loadMembers();
      },
    );
    _familyChannel!.subscribe();

    // 2. Listen for when my outgoing requests are accepted (User A side sync)
    _agreementsChannel = SupabaseService.client.channel(
      'agreements_sync_${user.id}',
    );
    _agreementsChannel!.onPostgresChanges(
      event: PostgresChangeEvent.update,
      schema: 'public',
      table: 'user_agreements',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'requester_id',
        value: user.id,
      ),
      callback: (payload) {
        if (kDebugMode) {
          debugPrint(
            'ðŸ”„ Relatives user_agreements update: ${payload.eventType}',
          );
        }
        // If the agreement was marked as accepted, refresh to turn green
        if (payload.newRecord['accepted'] == true) {
          _loadMembers();
        }
      },
    );
    _agreementsChannel!.subscribe();

    _incomingAgreementsChannel = SupabaseService.client.channel(
      'incoming_agreements_${user.id}',
    );
    _incomingAgreementsChannel!.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'user_agreements',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'user_id',
        value: user.id,
      ),
      callback: (payload) {
        if (kDebugMode) {
          debugPrint(
            'Incoming relatives agreement update: ${payload.eventType}',
          );
        }
        _loadMembers();
      },
    );
    _incomingAgreementsChannel!.subscribe();
  }

  void _cleanupChannel() {
    if (_familyChannel != null) {
      try {
        SupabaseService.client.removeChannel(_familyChannel!);
      } catch (_) {}
      _familyChannel = null;
    }
    if (_agreementsChannel != null) {
      try {
        SupabaseService.client.removeChannel(_agreementsChannel!);
      } catch (_) {}
      _agreementsChannel = null;
    }
    if (_incomingAgreementsChannel != null) {
      try {
        SupabaseService.client.removeChannel(_incomingAgreementsChannel!);
      } catch (_) {}
      _incomingAgreementsChannel = null;
    }
  }

  Future<void> _loadMembers() async {
    _loading = true;
    notifyListeners();

    final user = SupabaseService.client.auth.currentUser;
    if (user == null) {
      _loading = false;
      notifyListeners();
      return;
    }

    try {
      _existingIdSet.clear();
      _existingNameSet.clear();

      final res = await SupabaseService.client
          .from('family_members')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      final list = List<Map<String, dynamic>>.from(res);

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
              final avStr = av.toString().trim();
              if (avStr.startsWith('http://') || avStr.startsWith('https://')) {
                m['avatar_url'] = avStr;
              } else {
                final resolved = await SupabaseService.getPublicUrlForPath(
                  avStr,
                );
                if (resolved != null && resolved.isNotEmpty) {
                  m['avatar_url'] = resolved;
                }
              }
            }
          } catch (e) {
            if (kDebugMode) debugPrint('Avatar resolve failed: $e');
          }
        }),
      );

      // Receiver-side incoming requests should not be rendered as pending
      // relative cards. Actions are handled from notifications.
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
          list.removeWhere((member) {
            final memberUserId =
                (member['member_user_id'] ?? '').toString().trim();
            if (memberUserId.isEmpty) return false;

            final status = _getHealthStatus(member).toLowerCase();
            return status == 'pending' &&
                incomingRequesterIds.contains(memberUserId) &&
                !outgoingTargetIds.contains(memberUserId);
          });
        }
      } catch (e) {
        if (kDebugMode) {
          debugPrint('Failed to filter incoming pending relatives: $e');
        }
      }

      // Build identity sets from actual family members only.
      try {
        for (final m in list) {
          final mid = (m['member_user_id'] ?? '').toString();
          if (mid.isNotEmpty) _existingIdSet.add(mid);
          final mname = (m['member_name'] ?? '').toString();
          if (mname.isNotEmpty) _existingNameSet.add(mname);
        }
      } catch (e) {
        if (kDebugMode) {
          debugPrint('Failed to build member identity sets: $e');
        }
      }

      // Sync accepted requests from notifications so User A updates to
      // stable immediately after User B accepts.
      try {
        final acceptedNotifs = await SupabaseService.client
            .from('notifications')
            .select('id, data')
            .eq('user_id', user.id)
            .eq('type', 'healthSharingAccepted')
            .eq('is_read', false)
            .order('created_at', ascending: false)
            .limit(20);

        final processedAcceptorIds = <String>{};

        for (final n in List<Map<String, dynamic>>.from(acceptedNotifs)) {
          final notifId = n['id']?.toString() ?? '';
          final data = n['data'] is Map
              ? Map<String, dynamic>.from(n['data'])
              : {};

          final acceptorId = data['acceptorId']?.toString();
          if (acceptorId == null || acceptorId.isEmpty) continue;
          if (processedAcceptorIds.contains(acceptorId)) {
            if (notifId.isNotEmpty) {
              try {
                await SupabaseService.client
                    .from('notifications')
                    .update({'is_read': true})
                    .eq('id', notifId);
              } catch (_) {}
            }
            continue;
          }

          processedAcceptorIds.add(acceptorId);

          final acceptorName = data['acceptorName']?.toString() ?? 'Relative';
          final relationship = data['relationship']?.toString() ?? 'Other';

          var foundInList = false;

          for (int i = 0; i < list.length; i++) {
            final m = list[i];
            final memberUserId = (m['member_user_id'] ?? '').toString();
            if (memberUserId != acceptorId) continue;

            foundInList = true;

            list[i] = {
              ...m,
              'member_name': (m['member_name'] ?? acceptorName),
              'relationship': relationship,
              'health_status': 'stable',
              'is_active': true,
              'updated_at': DateTime.now().toIso8601String(),
            };
          }

          if (!foundInList) {
            list.insert(0, {
              'id': 'accepted_notif_${notifId.isEmpty ? acceptorId : notifId}',
              'member_user_id': acceptorId,
              'member_name': acceptorName,
              'relationship': relationship,
              'health_status': 'stable',
              'is_active': true,
              'updated_at': DateTime.now().toIso8601String(),
            });
            _existingIdSet.add(acceptorId);
            _existingNameSet.add(acceptorName);
          }

          // Best-effort DB upsert (for consistency with other widgets).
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

          if (notifId.isNotEmpty) {
            try {
              await SupabaseService.client
                  .from('notifications')
                  .update({'is_read': true})
                  .eq('id', notifId);
            } catch (_) {}
          }
        }
      } catch (e) {
        if (kDebugMode) debugPrint('Accepted notification sync failed: $e');
      }

      // Robust Sync: Check if User B has already accepted User A's requests
      try {
        final acceptedAgreements = await SupabaseService.client
            .from('user_agreements')
            .select('user_id')
            .eq('requester_id', user.id)
            .eq('accepted', true);

        final acceptedReceiverIds = Set<String>.from(
          List<Map<String, dynamic>>.from(acceptedAgreements)
              .map((ag) => ag['user_id']?.toString() ?? '')
              .where((id) => id.isNotEmpty),
        );

        for (int i = 0; i < list.length; i++) {
          final m = list[i];
          if (_getHealthStatus(m) == 'stable') continue;

          final memberUserId = (m['member_user_id'] ?? '').toString();
          if (memberUserId.isEmpty) continue;

          if (acceptedReceiverIds.contains(memberUserId)) {
            final stableEntry = Map<String, dynamic>.from(m);
            stableEntry['health_status'] = 'stable';
            stableEntry['is_active'] = true;
            list[i] = stableEntry;

            // Also best-effort upsert A's own family_members row to stable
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

        // Merge from SharedPreferences for pending relatives
        final prefs = await SharedPreferences.getInstance();
        final key = 'pending_relatives_${user.id}';
        final raw = prefs.getString(key);

        if (raw != null && raw.isNotEmpty) {
          final decoded = jsonDecode(raw);
          if (decoded is List) {
            bool prefsChanged = false;
            final toKeep = <dynamic>[];

            for (final item in decoded) {
              if (item is! Map<String, dynamic>) continue;

              final memberUserId = (item['member_user_id'] ?? '').toString();
              final memberName = (item['member_name'] ?? '').toString();

              if (memberUserId.isNotEmpty &&
                  _existingIdSet.contains(memberUserId)) {
                prefsChanged = true;
                continue;
              }

              if (memberName.isNotEmpty &&
                  _existingNameSet.contains(memberName)) {
                prefsChanged = true;
                continue;
              }

              toKeep.add(item);
            }

            if (prefsChanged) {
              await prefs.setString(key, jsonEncode(toKeep));
            }
          }
        }
      } catch (e) {
        if (kDebugMode) debugPrint('Accepted agreement sync failed: $e');
      }

      await _mergePendingMembers(user.id, list);

      _members = list;
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to load members: $e');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  String _getHealthStatus(Map<String, dynamic> m) {
    return (m['health_status'] ?? '').toString();
  }

  Future<void> refresh() async {
    await _loadMembers();
  }

  void insertTemp(Map<String, dynamic> temp) {
    final identityKey = _memberIdentityKey(temp);
    final existingIndex = _members.indexWhere(
      (member) => _memberIdentityKey(member) == identityKey,
    );

    if (existingIndex == -1) {
      _members.insert(0, temp);
    } else {
      _members[existingIndex] = {
        ..._members[existingIndex],
        ...temp,
      };
    }
    notifyListeners();
  }

  void removeWhere(bool Function(Map<String, dynamic>) test) {
    _members.removeWhere(test);
    notifyListeners();
  }

  void updateMemberById(
    String id,
    void Function(Map<String, dynamic> member) update,
  ) {
    final index = _members.indexWhere((m) => m['id']?.toString() == id);
    if (index == -1) return;
    final member = Map<String, dynamic>.from(_members[index]);
    update(member);
    _members[index] = member;
    notifyListeners();
  }

  Future<void> _mergePendingMembers(
    String userId,
    List<Map<String, dynamic>> list,
  ) async {
    final seenKeys = list
        .map(_memberIdentityKey)
        .where((key) => key.isNotEmpty)
        .toSet();
    final outgoingTargetIds = <String>{};

    // Also merge requests sent by me but not yet accepted so Need Attention
    // cards remain visible after refresh/reload.
    try {
      final outgoingAgreements = await SupabaseService.client
          .from('user_agreements')
          .select()
          .eq('requester_id', userId)
          .eq('accepted', false)
          .order('created_at', ascending: false);

      for (final agreement in List<Map<String, dynamic>>.from(outgoingAgreements)) {
        final targetUserId = agreement['user_id']?.toString() ?? '';
        if (targetUserId.isEmpty || targetUserId == userId) {
          continue;
        }
        if (_existingIdSet.contains(targetUserId)) {
          continue;
        }
        if (!outgoingTargetIds.add(targetUserId)) {
          continue;
        }

        final relationship =
            agreement['relationship']?.toString().trim().isNotEmpty == true
            ? agreement['relationship'].toString().trim()
            : 'Other';

        var memberName = 'Relative';
        String? avatarUrl;

        try {
          final profile = await SupabaseService.client
              .from('profiles')
              .select()
              .eq('id', targetUserId)
              .maybeSingle();

          if (profile != null) {
            final fullName = profile['full_name']?.toString().trim();
            final fallbackName = profile['name']?.toString().trim();
            final displayName = profile['display_name']?.toString().trim();

            for (final candidate in [fullName, fallbackName, displayName]) {
              if (candidate != null && candidate.isNotEmpty) {
                memberName = candidate;
                break;
              }
            }

            avatarUrl =
                profile['avatar_url']?.toString() ??
                profile['avatarUrl']?.toString() ??
                profile['profile_image']?.toString() ??
                profile['photo_url']?.toString();
          }
        } catch (_) {}

        final pendingMember = <String, dynamic>{
          'id': 'pending_out_${agreement['id']}',
          'member_user_id': targetUserId,
          'member_name': memberName,
          'relationship': relationship,
          'health_status': 'pending',
          'is_active': false,
          'created_at': agreement['created_at'],
          'updated_at': agreement['updated_at'] ?? agreement['created_at'],
          if (avatarUrl != null && avatarUrl.trim().isNotEmpty)
            'avatar_url': avatarUrl.trim(),
        };

        final identityKey = _memberIdentityKey(pendingMember);
        if (identityKey.isEmpty || !seenKeys.add(identityKey)) {
          continue;
        }

        list.insert(0, pendingMember);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to merge outgoing pending agreements: $e');
      }
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final key = 'pending_relatives_$userId';
      final raw = prefs.getString(key);
      if (raw == null || raw.isEmpty) return;

      final decoded = jsonDecode(raw);
      if (decoded is! List) return;

      final toKeep = <Map<String, dynamic>>[];
      final cacheKeys = <String>{};
      var prefsChanged = false;

      for (final entry in decoded) {
        if (entry is! Map) {
          prefsChanged = true;
          continue;
        }

        final pendingMember = Map<String, dynamic>.from(entry);
        final memberUserId =
            pendingMember['member_user_id']?.toString().trim() ?? '';
        final memberName =
            pendingMember['member_name']?.toString().trim() ?? '';

        if (memberUserId.isNotEmpty && _existingIdSet.contains(memberUserId)) {
          prefsChanged = true;
          continue;
        }
        if (memberName.isNotEmpty && _existingNameSet.contains(memberName)) {
          prefsChanged = true;
          continue;
        }

        final cacheKey = _memberIdentityKey(pendingMember);
        if (cacheKey.isEmpty || !cacheKeys.add(cacheKey)) {
          prefsChanged = true;
          continue;
        }

        toKeep.add(pendingMember);

        final existingIndex = list.indexWhere(
          (member) => _memberIdentityKey(member) == cacheKey,
        );
        if (existingIndex >= 0) {
          final existing = Map<String, dynamic>.from(list[existingIndex]);
          final existingRelationship =
              (existing['relationship'] ?? '').toString().trim().toLowerCase();
          final cachedRelationship =
              (pendingMember['relationship'] ?? '').toString().trim();

          if (cachedRelationship.isNotEmpty &&
              (existingRelationship.isEmpty || existingRelationship == 'other')) {
            list[existingIndex] = {
              ...existing,
              'relationship': cachedRelationship,
              'updated_at': DateTime.now().toIso8601String(),
            };
          }
          continue;
        }

        if (seenKeys.add(cacheKey)) {
          list.insert(0, pendingMember);
        }
      }

      if (prefsChanged || toKeep.length != decoded.length) {
        await prefs.setString(key, jsonEncode(toKeep));
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to merge pending cache rows: $e');
    }
  }

  String _memberIdentityKey(Map<String, dynamic> member) {
    final memberUserId = (member['member_user_id'] ?? '').toString().trim();
    if (memberUserId.isNotEmpty) {
      return 'id:$memberUserId';
    }

    final memberName = (member['member_name'] ?? '').toString().trim();
    if (memberName.isNotEmpty) {
      return 'name:${memberName.toLowerCase()}';
    }

    final id = (member['id'] ?? '').toString().trim();
    if (id.isNotEmpty) {
      return 'row:$id';
    }

    return '';
  }

  @override
  void dispose() {
    _cleanupChannel();
    super.dispose();
  }
}
