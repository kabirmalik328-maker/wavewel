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
  final Set<String> _existingIdSet = {};
  final Set<String> _existingNameSet = {};

  List<Map<String, dynamic>> get members => _members;
  bool get loading => _loading;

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

      // Fetch pending requests from notifications and agreements to avoid "disappearing" data
      try {
        for (final m in list) {
          final mid = (m['member_user_id'] ?? '').toString();
          if (mid.isNotEmpty) _existingIdSet.add(mid);
          final mname = (m['member_name'] ?? '').toString();
          if (mname.isNotEmpty) _existingNameSet.add(mname);
        }

        final pendingByRequester = <String, Map<String, dynamic>>{};
        final pendingByName = <String, Map<String, dynamic>>{};

        // 1. Fetch notifications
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
          final rId = data['requesterId']?.toString();

          if (rId != null && rId.isNotEmpty && _existingIdSet.contains(rId)) {
            // Existing relationship already known, skip duplication
            continue;
          }

          if (name.isNotEmpty &&
              _existingNameSet.contains(name) &&
              (rId == null ||
                  rId.isEmpty ||
                  !pendingByRequester.containsKey(rId))) {
            continue;
          }

          final entry = {
            'id': 'pending_notif_${n['id']}',
            'member_name': name,
            'relationship': data['relationship']?.toString() ?? 'Other',
            'health_status': 'pending',
            'member_avatar_url': data['requesterAvatar']?.toString(),
            'is_active': false,
            'member_user_id': rId,
            'requester_afia_id': data['requesterAfiaId']?.toString() ?? '',
          };

          if (rId != null && rId.isNotEmpty) {
            pendingByRequester[rId] = entry;
            _existingIdSet.add(rId);
          } else {
            pendingByName[name] = entry;
          }
          _existingNameSet.add(name);
        }

        // 2. Fetch user_agreements (The reliable path)
        final agreements = await SupabaseService.client
            .from('user_agreements')
            .select()
            .eq('user_id', user.id)
            .eq('accepted', false);

        if (agreements.isNotEmpty) {
          final requesterIds = agreements
              .map((ag) => ag['requester_id']?.toString())
              .whereType<String>()
              .toList();

          final profilesRes = await SupabaseService.client
              .from('profiles')
              .select()
              .inFilter('id', requesterIds);

          final profilesMap = {
            for (var p in List<Map<String, dynamic>>.from(profilesRes))
              p['id']: p,
          };

          for (final ag in List<Map<String, dynamic>>.from(agreements)) {
            final requesterId = ag['requester_id']?.toString();
            if (requesterId == null || requesterId.isEmpty) continue;

            final name = ag['requester_name']?.toString() ?? 'Relative';
            final prof = profilesMap[requesterId];
            String? avatar;
            String effectiveName = name;

            if (prof != null) {
              effectiveName =
                  prof['full_name']?.toString() ??
                  prof['name']?.toString() ??
                  prof['display_name']?.toString() ??
                  name;
              avatar =
                  prof['avatar_url']?.toString() ??
                  prof['avatarUrl']?.toString() ??
                  prof['profile_image']?.toString();
            }

            final entry = {
              'id': 'pending_ag_${ag['id']}',
              'member_name': effectiveName,
              'health_status': 'pending',
              'member_avatar_url': avatar,
              'is_active': false,
              'member_user_id': requesterId,
              'requester_afia_id': ag['requester_afia_id']?.toString() ?? '',
            };

            pendingByRequester[requesterId] = entry;
            _existingIdSet.add(requesterId);
            _existingNameSet.add(effectiveName);
          }
        }

        list.addAll(pendingByRequester.values);

        for (final entry in pendingByName.values) {
          final rId = (entry['member_user_id'] ?? '').toString();
          if (rId.isNotEmpty && pendingByRequester.containsKey(rId)) continue;
          list.add(entry);
        }

        // 3. Merge local SharedPreferences pending requests (for instant UI after send)
        try {
          final prefs = await SharedPreferences.getInstance();
          final key = 'pending_relatives_${user.id}';
          final raw = prefs.getString(key);

          if (raw != null && raw.isNotEmpty) {
            final decoded = jsonDecode(raw);
            if (decoded is List) {
              for (final item in decoded) {
                if (item is! Map<String, dynamic>) continue;

                final memberUserId = (item['member_user_id'] ?? '').toString();
                final memberName = (item['member_name'] ?? '').toString();

                if (memberUserId.isNotEmpty &&
                    _existingIdSet.contains(memberUserId)) {
                  continue;
                }

                if (memberName.isNotEmpty &&
                    _existingNameSet.contains(memberName)) {
                  continue;
                }

                final temp = {
                  'id':
                      item['id'] ??
                      'temp_${DateTime.now().millisecondsSinceEpoch}',
                  'member_name': memberName,
                  'relationship': item['relationship'] ?? 'Other',
                  'health_status': item['health_status'] ?? 'pending',
                  'member_avatar_url': item['member_avatar_url'],
                  'is_active': false,
                  'member_user_id': memberUserId,
                  'requester_afia_id': item['requester_afia_id'] ?? '',
                };

                if (memberUserId.isNotEmpty) _existingIdSet.add(memberUserId);
                if (memberName.isNotEmpty) _existingNameSet.add(memberName);

                list.insert(0, temp);
              }
            }
          }
        } catch (e) {
          if (kDebugMode) {
            debugPrint('Failed to merge local pending relatives: $e');
          }
        }
      } catch (e) {
        if (kDebugMode) debugPrint('Failed to load pending requests: $e');
      }

      // Sync accepted requests from notifications so User A updates to
      // stable immediately after User B accepts.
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

          final acceptorId = data['acceptorId']?.toString();
          if (acceptorId == null || acceptorId.isEmpty) continue;

          final acceptorName = data['acceptorName']?.toString() ?? 'Relative';
          final relationship = data['relationship']?.toString() ?? 'Other';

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

              if (memberName.isNotEmpty && _existingNameSet.contains(memberName)) {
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
    _members.insert(0, temp);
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

  @override
  void dispose() {
    _cleanupChannel();
    super.dispose();
  }
}
