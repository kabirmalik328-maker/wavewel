import 'package:flutter/foundation.dart';
import 'package:afiawellness/shared/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NotificationRepository {
  final SupabaseClient _client = SupabaseService.client;

  Future<List<Map<String, dynamic>>> fetchNotifications(String userId) async {
    try {
      final res = await _client
          .from('notifications')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(res);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('fetchNotifications primary query failed: $e');
      }

      // Compatibility fallback for environments where created_at ordering
      // or strict query operators are unavailable.
      try {
        final res = await _client
            .from('notifications')
            .select()
            .eq('user_id', userId);

        return List<Map<String, dynamic>>.from(res);
      } catch (fallbackError) {
        if (kDebugMode) {
          debugPrint('fetchNotifications fallback failed: $fallbackError');
        }
        return [];
      }
    }
  }

  Future<List<Map<String, dynamic>>> fetchUserAgreements(String userId) async {
    try {
      final res = await _client
          .from('user_agreements')
          .select()
          .eq('user_id', userId)
          .eq('accepted', false)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(res);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('fetchUserAgreements primary query failed: $e');
      }

      // Compatibility fallback for environments that differ on accepted/
      // created_at columns. We fetch by user and filter in memory.
      try {
        final res = await _client
            .from('user_agreements')
            .select()
            .eq('user_id', userId);

        final rows = List<Map<String, dynamic>>.from(res);
        final pending = rows.where((row) {
          final accepted = row['accepted'];
          if (accepted == true) return false;
          if (accepted is String && accepted.toLowerCase() == 'true') {
            return false;
          }
          return true;
        }).toList();

        pending.sort((a, b) {
          final aTs =
              DateTime.tryParse(
                a['created_at']?.toString() ?? '',
              )?.millisecondsSinceEpoch ??
              0;
          final bTs =
              DateTime.tryParse(
                b['created_at']?.toString() ?? '',
              )?.millisecondsSinceEpoch ??
              0;
          return bTs.compareTo(aTs);
        });

        return pending;
      } catch (fallbackError) {
        if (kDebugMode) {
          debugPrint('fetchUserAgreements fallback failed: $fallbackError');
        }
        return [];
      }
    }
  }

  Future<List<Map<String, dynamic>>> fetchRecentlyAcceptedAgreements(
    String userId,
  ) async {
    try {
      // Fetch agreements where I am the requester and they were accepted in the last 5 minutes
      final fiveMinutesAgo = DateTime.now().subtract(
        const Duration(minutes: 5),
      );

      final result = await _client
          .from('user_agreements')
          .select()
          .eq('requester_id', userId)
          .eq('accepted', true)
          .gte('accepted_at', fiveMinutesAgo.toIso8601String())
          .order('accepted_at', ascending: false);

      return List<Map<String, dynamic>>.from(result);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to fetch recently accepted agreements: $e');
      }
      return [];
    }
  }

  Future<Map<String, dynamic>?> fetchProfile(String userId) async {
    final res = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();

    if (res == null) return null;
    return Map<String, dynamic>.from(res);
  }

  Future<void> markAsRead(String notificationId) async {
    await _client
        .from('notifications')
        .update({'is_read': true})
        .eq('id', notificationId);
  }

  Future<void> markHealthSharingRequestsRead({
    required String userId,
    required String requesterId,
  }) async {
    try {
      // Fast path: single query update using JSON filter.
      await _client
          .from('notifications')
          .update({'is_read': true})
          .eq('user_id', userId)
          .eq('type', 'healthSharingRequest')
          .eq('is_read', false)
          .filter('data->>requesterId', 'eq', requesterId);
    } catch (e) {
      // Compatibility fallback for environments where JSON filter update is limited.
      try {
        final rows = await _client
            .from('notifications')
            .select()
            .eq('user_id', userId)
            .eq('type', 'healthSharingRequest')
            .eq('is_read', false);

        for (final row in List<Map<String, dynamic>>.from(rows)) {
          final data = row['data'] is Map
              ? Map<String, dynamic>.from(row['data'])
              : <String, dynamic>{};

          final rqId =
              data['requesterId']?.toString() ??
              data['requester_id']?.toString() ??
              '';

          if (rqId == requesterId) {
            await _client
                .from('notifications')
                .update({'is_read': true})
                .eq('id', row['id']);
          }
        }
      } catch (fallbackError) {
        if (kDebugMode) {
          debugPrint(
            'markHealthSharingRequestsRead failed: $e; fallback failed: $fallbackError',
          );
        }
      }
    }
  }

  Future<void> deleteHealthSharingRequestNotifications({
    required String userId,
    String? requesterId,
    String? requestId,
    String? agreementId,
  }) async {
    final normalizedRequester = requesterId?.trim() ?? '';
    final normalizedRequest = requestId?.trim() ?? '';
    final normalizedAgreement = agreementId?.trim() ?? '';

    try {
      if (normalizedRequester.isNotEmpty) {
        await _client
            .from('notifications')
            .delete()
            .eq('user_id', userId)
            .eq('type', 'healthSharingRequest')
            .filter('data->>requesterId', 'eq', normalizedRequester);

        await _client
            .from('notifications')
            .delete()
            .eq('user_id', userId)
            .eq('type', 'healthSharingRequest')
            .filter('data->>requester_id', 'eq', normalizedRequester);
      }

      if (normalizedRequest.isNotEmpty) {
        await _client
            .from('notifications')
            .delete()
            .eq('user_id', userId)
            .eq('type', 'healthSharingRequest')
            .filter('data->>requestId', 'eq', normalizedRequest);

        await _client
            .from('notifications')
            .delete()
            .eq('user_id', userId)
            .eq('type', 'healthSharingRequest')
            .filter('data->>request_id', 'eq', normalizedRequest);
      }

      if (normalizedAgreement.isNotEmpty) {
        await _client
            .from('notifications')
            .delete()
            .eq('user_id', userId)
            .eq('type', 'healthSharingRequest')
            .filter('data->>agreementId', 'eq', normalizedAgreement);

        await _client
            .from('notifications')
            .delete()
            .eq('user_id', userId)
            .eq('type', 'healthSharingRequest')
            .filter('data->>agreement_id', 'eq', normalizedAgreement);
      }
    } catch (_) {
      // Fall through to compatibility delete.
    }

    try {
      final rows = await _client
          .from('notifications')
          .select('id, data')
          .eq('user_id', userId)
          .eq('type', 'healthSharingRequest');

      for (final row in List<Map<String, dynamic>>.from(rows)) {
        final id = row['id']?.toString() ?? '';
        if (id.isEmpty) continue;

        final data = row['data'] is Map
            ? Map<String, dynamic>.from(row['data'])
            : <String, dynamic>{};

        final rowRequester =
            data['requesterId']?.toString() ??
            data['requester_id']?.toString() ??
            '';
        final rowRequestId =
            data['requestId']?.toString() ??
            data['request_id']?.toString() ??
            data['agreementId']?.toString() ??
            data['agreement_id']?.toString() ??
            id;

        var shouldDelete = false;
        if (normalizedRequester.isNotEmpty &&
            rowRequester == normalizedRequester) {
          shouldDelete = true;
        }
        if (!shouldDelete &&
            normalizedRequest.isNotEmpty &&
            rowRequestId == normalizedRequest) {
          shouldDelete = true;
        }
        if (!shouldDelete &&
            normalizedAgreement.isNotEmpty &&
            rowRequestId == normalizedAgreement) {
          shouldDelete = true;
        }

        if (shouldDelete) {
          await _client.from('notifications').delete().eq('id', id);
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('deleteHealthSharingRequestNotifications failed: $e');
      }
    }
  }

  Future<void> updateAgreement(String agreementId, bool accepted) async {
    await _client
        .from('user_agreements')
        .update({
          'accepted': accepted,
          'accepted_at': DateTime.now().toIso8601String(),
        })
        .eq('id', agreementId);
  }

  Future<void> deleteAgreement(String agreementId) async {
    await _client.from('user_agreements').delete().eq('id', agreementId);
  }

  Future<void> clearAll(String userId) async {
    await _client.from('notifications').delete().eq('user_id', userId);
  }

  RealtimeChannel createNotificationChannel(
    String userId,
    Function(PostgresChangePayload payload) callback,
  ) {
    final channel = _client.channel('public:notifications_user_$userId');

    channel.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'notifications',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'user_id',
        value: userId,
      ),
      callback: (payload) => callback(payload),
    );

    return channel;
  }

  RealtimeChannel createAgreementsChannel(
    String userId,
    Function(PostgresChangePayload payload) callback,
  ) {
    final channel = _client.channel('public:user_agreements_$userId');

    channel.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'user_agreements',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'user_id',
        value: userId,
      ),
      callback: (payload) => callback(payload),
    );

    return channel;
  }

  RealtimeChannel createRequesterAgreementsChannel(
    String userId,
    Function(PostgresChangePayload payload) callback,
  ) {
    final channel = _client.channel('public:user_agreements_req_$userId');

    channel.onPostgresChanges(
      event: PostgresChangeEvent.update,
      schema: 'public',
      table: 'user_agreements',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'requester_id',
        value: userId,
      ),
      callback: (payload) => callback(payload),
    );

    return channel;
  }

  Future<Map<String, dynamic>?> upsertFamilyMember(
    Map<String, dynamic> data,
  ) async {
    final payload = Map<String, dynamic>.from(data);

    payload['updated_at'] ??= DateTime.now().toIso8601String();
    payload['health_status'] ??= 'pending';
    payload['is_active'] ??= false;

    final hasMemberUserId =
        payload['member_user_id'] != null &&
        payload['member_user_id'].toString().trim().isNotEmpty;

    try {
      if (hasMemberUserId) {
        final existing = await _client
            .from('family_members')
            .select()
            .eq('user_id', payload['user_id'])
            .eq('member_user_id', payload['member_user_id'])
            .limit(1);

        if (existing.isNotEmpty) {
          final res = await _client
              .from('family_members')
              .update(payload)
              .eq('id', existing.first['id'])
              .select()
              .maybeSingle();
          if (res != null) return Map<String, dynamic>.from(res);
          return null;
        }
      } else {
        final existing = await _client
            .from('family_members')
            .select()
            .eq('user_id', payload['user_id'])
            .eq('member_name', payload['member_name'])
            .limit(1);

        if (existing.isNotEmpty) {
          final res = await _client
              .from('family_members')
              .update(payload)
              .eq('id', existing.first['id'])
              .select()
              .maybeSingle();
          if (res != null) return Map<String, dynamic>.from(res);
          return null;
        }
      }

      final res = await _client
          .from('family_members')
          .insert(payload)
          .select()
          .maybeSingle();
      if (res != null) return Map<String, dynamic>.from(res);
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<void> updateFamilyMemberStatus(
    String userId,
    String memberUserId,
    String status,
    bool isActive,
  ) async {
    await _client
        .from('family_members')
        .update({
          'health_status': status,
          'is_active': isActive,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('user_id', userId)
        .eq('member_user_id', memberUserId);
  }

  Future<void> deleteFamilyMember(String userId, String memberUserId) async {
    await _client
        .from('family_members')
        .delete()
        .eq('user_id', userId)
        .eq('member_user_id', memberUserId);
  }

  Future<void> sendNotification(Map<String, dynamic> data) async {
    await _client.from('notifications').insert(data);
  }
}
