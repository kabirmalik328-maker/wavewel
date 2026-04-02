import 'package:flutter/foundation.dart';
import 'package:afiawellness/shared/services/supabase_service.dart';
import '../../../../shared/services/sahha_service.dart';
import 'package:afiawellness/features/dashboard/model/family_member.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:afiawellness/core/utils/app_strings.dart';

class HomeRepository {
  Future<List<FamilyMember>> fetchFamilyMembers() async {
    final user = SupabaseService.client.auth.currentUser;
    if (user == null) return [];

    try {
      final response = await SupabaseService.client
          .from('family_members')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      final rows = response
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();

      return rows.map(FamilyMember.fromJson).toList();
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to fetch family members: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchSahhaScores(
    String userId, {
    List<String>? types,
  }) async {
    try {
      var query = SupabaseService.client
          .from('sahha_score')
          .select('score_value, score_type, fetched_at')
          .eq('user_id', userId);

      if (types != null && types.isNotEmpty) {
        query = query.inFilter('score_type', types);
      }

      final response = await query.order('fetched_at', ascending: false);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to fetch Sahha scores: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchSahhaBiomarkers(
    String userId, {
    int limit = 300,
  }) async {
    try {
      final response = await SupabaseService.client
          .from('sahha_biomarkers')
          .select('biomarker_type, value, observed_at')
          .eq('user_id', userId)
          .order('observed_at', ascending: false)
          .limit(limit);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to fetch Sahha biomarkers: $e');
      return [];
    }
  }

  Future<List<String>> checkSahhaTablesExist() async {
    return await SahhaDataService.checkSahhaTablesExist();
  }

  Future<Map<String, dynamic>?> lookupProfileByAfiaId(String afiaId) async {
    final afiaNormalized = afiaId.trim();
    try {
      var t = await SupabaseService.client
          .from('profiles')
          .select()
          .eq('afia_id', afiaNormalized)
          .maybeSingle();

      t ??= await SupabaseService.client
          .from('profiles')
          .select()
          .ilike('afia_id', '%$afiaNormalized%')
          .maybeSingle();

      return t != null ? Map<String, dynamic>.from(t) : null;
    } catch (e) {
      if (kDebugMode) debugPrint('Profile lookup failed: $e');
      return null;
    }
  }

  Future<void> sendHealthSharingRequest({
    required String targetUserId,
    required String relationship,
    required String afiaId,
    required String targetFullName,
    String? targetAvatarUrl,
  }) async {
    final user = SupabaseService.client.auth.currentUser;
    if (user == null) return;

    final existingRequest = await SupabaseService.client
        .from('user_agreements')
        .select()
        .eq('user_id', targetUserId)
        .eq('requester_id', user.id)
        .maybeSingle();

    if (existingRequest != null) {
      // Already have request/agree line for this finder, no duplicate push.
      return;
    }

    final myProfile = await SupabaseService.client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    final requesterName =
        myProfile?['full_name'] ??
        myProfile?['afia_id'] ??
        user.email ??
        'Someone';
    final requesterAfia = myProfile?['afia_id'] ?? '';
    final requesterAvatar = myProfile?['avatar_url'];

    final requestId = DateTime.now().millisecondsSinceEpoch.toString();

    // 1. Record the agreement request (source of truth), avoids duplicate re-requests.
    await SupabaseService.client.from('user_agreements').insert({
      'user_id': targetUserId,
      'requester_id': user.id,
      'agreement_type': 'health_sharing_request',
      'accepted': false,
    });

    // 2. Create no-duplicate notification for target
    await SupabaseService.client.from('notifications').insert({
      'user_id': targetUserId,
      'title': AppStrings.healthSharingRequest.tr(),
      'body': '$requesterName ${AppStrings.wantsToMonitorHealth.tr()}',
      'is_read': false,
      'type': 'healthSharingRequest',
      'data': {
        'requestId': requestId,
        'requesterId': user.id,
        'requesterAvatar': requesterAvatar,
        'requesterName': requesterName,
        'requesterAfiaId': requesterAfia,
        'relationship': relationship,
      },
    });

    // 3. Keep this request on target side only. Avoid adding pending member entry for the requester.
    //    The target user will see the request via notification and pending row logic in RelativesProvider.
    //
    // (No upsert for requester user_id is done here.)
  }

  Future<void> upsertFamilyMember(Map<String, dynamic> data) async {
    final payload = Map<String, dynamic>.from(data);
    payload['updated_at'] ??= DateTime.now().toIso8601String();

    final hasMemberUserId =
        payload['member_user_id'] != null &&
        payload['member_user_id'].toString().trim().isNotEmpty;

    try {
      if (hasMemberUserId) {
        final existing = await SupabaseService.client
            .from('family_members')
            .select()
            .eq('user_id', payload['user_id'])
            .eq('member_user_id', payload['member_user_id'])
            .limit(1);

        if (existing.isNotEmpty) {
          await SupabaseService.client
              .from('family_members')
              .update(payload)
              .eq('id', existing.first['id']);
          return;
        }
      }

      await SupabaseService.client.from('family_members').insert(payload);
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to upsert family member: $e');
    }
  }

  Future<void> sendNotification(Map<String, dynamic> data) async {
    await SupabaseService.client.from('notifications').insert(data);
  }
}

