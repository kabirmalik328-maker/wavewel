import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NotificationRepository {
  final SupabaseClient _client = SupabaseService.client;

  Future<List<Map<String, dynamic>>> fetchNotifications(String userId) async {
    final res = await _client
        .from('notifications')
        .select()
        .eq('user_id', userId)
        .eq('is_read', false)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(res);
  }

  Future<List<Map<String, dynamic>>> fetchUserAgreements(String userId) async {
    final res = await _client
        .from('user_agreements')
        .select()
        .eq('user_id', userId)
        .eq('accepted', false)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(res);
  }

  Future<Map<String, dynamic>?> fetchProfile(String userId) async {
    return await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();
  }

  Future<void> markAsRead(String notificationId) async {
    await _client
        .from('notifications')
        .update({'is_read': true})
        .eq('id', notificationId);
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

  Future<void> clearAll(String userId) async {
    await _client
        .from('notifications')
        .update({'is_read': true})
        .eq('user_id', userId);
  }

  RealtimeChannel createNotificationChannel(String userId, Function(PostgresChangePayload payload) callback) {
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

  RealtimeChannel createAgreementsChannel(String userId, Function(PostgresChangePayload payload) callback) {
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

  Future<Map<String, dynamic>?> upsertFamilyMember(Map<String, dynamic> data) async {
     final res = await _client.from('family_members').upsert(data).select().maybeSingle();
     return res;
  }
  
  Future<void> sendNotification(Map<String, dynamic> data) async {
    await _client.from('notifications').insert(data);
  }
}
