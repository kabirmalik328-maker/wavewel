import 'package:flutter/foundation.dart';
import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:afiawellness/core/services/notification_service.dart';
import '../../../../core/services/sahha_service.dart';
import 'package:afiawellness/features/home/model/family_member.dart';
import 'package:afiawellness/features/home/model/activity_metric.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:flutter/material.dart';

class HomeRepository {
  Future<List<FamilyMember>> fetchFamilyMembers() async {
    final user = SupabaseService.client.auth.currentUser;
    if (user == null) return [];

    try {
      final response = await SupabaseService.client
          .from('family_members')
          .select()
          .eq('user_id', user.id)
          .eq('is_active', true)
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

  Future<List<Map<String, dynamic>>> fetchSahhaScores(String userId, {List<String>? types}) async {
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

  Future<List<Map<String, dynamic>>> fetchSahhaBiomarkers(String userId, {int limit = 300}) async {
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

      if (t == null) {
        t = await SupabaseService.client
            .from('profiles')
            .select()
            .ilike('afia_id', '%$afiaNormalized%')
            .maybeSingle();
      }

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

    final myProfile = await SupabaseService.client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    final requesterName = myProfile?['full_name'] ?? myProfile?['afia_id'] ?? user.email ?? 'Someone';
    final requesterAfia = myProfile?['afia_id'] ?? '';
    final requesterAvatar = myProfile?['avatar_url'];

    // 1. Create notification for target
    await SupabaseService.client.from('notifications').insert({
      'user_id': targetUserId,
      'title': AppStrings.healthSharingRequest.tr(),
      'body': '$requesterName wants to monitor your health',
      'is_read': false,
      'type': 'healthSharingRequest',
      'data': {
        'requesterId': user.id,
        'requesterAvatar': requesterAvatar,
        'requesterName': requesterName,
        'requesterAfiaId': requesterAfia,
        'relationship': relationship,
      },
    });

    // 2. Create family_member entry as pending
    await SupabaseService.client.from('family_members').upsert({
      'user_id': user.id,
      'member_name': targetFullName,
      'relationship': relationship,
      'avatar_url': targetAvatarUrl,
      'health_status': 'pending',
      'is_active': false,
    }, onConflict: 'user_id, member_name');
  }
}
