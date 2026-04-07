import 'package:flutter/foundation.dart';
import 'package:afiawellness/shared/services/supabase_service.dart';
import 'package:afiawellness/shared/services/sahha_service.dart';
import 'package:afiawellness/features/dashboard/view/relatives/model/family_member.dart';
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
          .select('score:score_value, score_type, fetched_at')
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

    var requestId = DateTime.now().millisecondsSinceEpoch.toString();
    String? agreementId;

    try {
      final existingAgreement = await SupabaseService.client
          .from('user_agreements')
          .select('id, accepted')
          .eq('user_id', targetUserId)
          .eq('requester_id', user.id)
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();

      if (existingAgreement != null) {
        agreementId = existingAgreement['id']?.toString();
        final acceptedValue = existingAgreement['accepted'];
        final isAccepted =
            acceptedValue == true ||
            acceptedValue?.toString().toLowerCase() == 'true';

        if (agreementId != null && agreementId.isNotEmpty) {
          requestId = agreementId;
        }

        if (isAccepted) {
          return;
        }

        await _upsertHealthSharingRequestNotification(
          targetUserId: targetUserId,
          requesterId: user.id,
          title: AppStrings.healthSharingRequest.tr(),
          body: '$requesterName ${AppStrings.wantsToMonitorHealth.tr()}',
          data: {
            'requestId': requestId,
            'requesterId': user.id,
            'requesterAvatar': requesterAvatar,
            'requesterName': requesterName,
            'requesterAfiaId': requesterAfia,
            'relationship': relationship,
          },
        );
        return;
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Existing agreement lookup failed: $e');
      }
    }

    final agreementPayloadBase = {
      'user_id': targetUserId,
      'requester_id': user.id,
      'agreement_type': 'health_sharing_request',
      'accepted': false,
    };

    // 1. Record the agreement request (source of truth), avoids duplicate re-requests.
    try {
      final insertedAgreement = await SupabaseService.client
          .from('user_agreements')
          .insert({
            ...agreementPayloadBase,
            'requester_name': requesterName,
            'requester_afia_id': requesterAfia,
            'requester_avatar': requesterAvatar,
            'relationship': relationship,
          })
          .select('id')
          .maybeSingle();

      agreementId = insertedAgreement?['id']?.toString();
      if (agreementId != null && agreementId.isNotEmpty) {
        requestId = agreementId;
      }
    } catch (e) {
      final lower = e.toString().toLowerCase();
      final duplicateAgreement =
          lower.contains('23505') ||
          lower.contains('duplicate key') ||
          lower.contains('unique_user_requester_pair');
      final missingExtendedColumns =
          lower.contains('42703') ||
          lower.contains('column') &&
              (lower.contains('requester_name') ||
                  lower.contains('requester_afia_id') ||
                  lower.contains('relationship'));

      if (duplicateAgreement) {
        if (agreementId != null && agreementId.isNotEmpty) {
          requestId = agreementId;
        }
        await _upsertHealthSharingRequestNotification(
          targetUserId: targetUserId,
          requesterId: user.id,
          title: AppStrings.healthSharingRequest.tr(),
          body: '$requesterName ${AppStrings.wantsToMonitorHealth.tr()}',
          data: {
            'requestId': requestId,
            'requesterId': user.id,
            'requesterAvatar': requesterAvatar,
            'requesterName': requesterName,
            'requesterAfiaId': requesterAfia,
            'relationship': relationship,
          },
        );
        return;
      }

      if (missingExtendedColumns) {
        try {
          await SupabaseService.client
              .from('user_agreements')
              .insert(agreementPayloadBase)
              .select('id')
              .maybeSingle();
          // Fallback insert succeeded; continue request flow.
        } catch (fallbackError) {
          final fallbackLower = fallbackError.toString().toLowerCase();
          final duplicateFallback =
              fallbackLower.contains('23505') ||
              fallbackLower.contains('duplicate key') ||
              fallbackLower.contains('unique_user_requester_pair');

          if (duplicateFallback) {
            await _upsertHealthSharingRequestNotification(
              targetUserId: targetUserId,
              requesterId: user.id,
              title: AppStrings.healthSharingRequest.tr(),
              body: '$requesterName ${AppStrings.wantsToMonitorHealth.tr()}',
              data: {
                'requestId': requestId,
                'requesterId': user.id,
                'requesterAvatar': requesterAvatar,
                'requesterName': requesterName,
                'requesterAfiaId': requesterAfia,
                'relationship': relationship,
              },
            );
            return;
          }

          rethrow;
        }

        try {
          final resolvedAgreement = await SupabaseService.client
              .from('user_agreements')
              .select('id')
              .eq('user_id', targetUserId)
              .eq('requester_id', user.id)
              .order('created_at', ascending: false)
              .limit(1)
              .maybeSingle();
          agreementId = resolvedAgreement?['id']?.toString();
          if (agreementId != null && agreementId.isNotEmpty) {
            requestId = agreementId;
          }
        } catch (_) {}
      } else {
        rethrow;
      }
    }

    // 2. Keep only one actionable request notification per requester.
    await _upsertHealthSharingRequestNotification(
      targetUserId: targetUserId,
      requesterId: user.id,
      title: AppStrings.healthSharingRequest.tr(),
      body: '$requesterName ${AppStrings.wantsToMonitorHealth.tr()}',
      data: {
        'requestId': requestId,
        'requesterId': user.id,
        'requesterAvatar': requesterAvatar,
        'requesterName': requesterName,
        'requesterAfiaId': requesterAfia,
        'relationship': relationship,
      },
    );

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

  Future<void> _upsertHealthSharingRequestNotification({
    required String targetUserId,
    required String requesterId,
    required String title,
    required String body,
    required Map<String, dynamic> data,
  }) async {
    final payload = {
      'user_id': targetUserId,
      'title': title,
      'body': body,
      'is_read': false,
      'type': 'healthSharingRequest',
      'data': data,
    };

    try {
      final existingRows = await SupabaseService.client
          .from('notifications')
          .select('id, data, created_at')
          .eq('user_id', targetUserId)
          .eq('type', 'healthSharingRequest')
          .order('created_at', ascending: false);

      final matchingRows = List<Map<String, dynamic>>.from(existingRows)
          .where((row) {
            final rowData = row['data'] is Map
                ? Map<String, dynamic>.from(row['data'])
                : <String, dynamic>{};
            final rowRequesterId =
                rowData['requesterId']?.toString() ??
                rowData['requester_id']?.toString() ??
                '';
            return rowRequesterId == requesterId;
          })
          .toList(growable: false);

      if (matchingRows.isEmpty) {
        await SupabaseService.client.from('notifications').insert(payload);
        return;
      }

      final latestNotificationId = matchingRows.first['id']?.toString() ?? '';
      if (latestNotificationId.isNotEmpty) {
        await SupabaseService.client
            .from('notifications')
            .update({
              ...payload,
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('id', latestNotificationId);
      } else {
        await SupabaseService.client.from('notifications').insert(payload);
      }

      for (final staleRow in matchingRows.skip(1)) {
        final staleId = staleRow['id']?.toString() ?? '';
        if (staleId.isEmpty || staleId == latestNotificationId) continue;
        try {
          await SupabaseService.client
              .from('notifications')
              .delete()
              .eq('id', staleId);
        } catch (_) {}
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint(
          'Failed to upsert health sharing request notification: $e',
        );
      }

      try {
        await SupabaseService.client.from('notifications').insert(payload);
      } catch (_) {}
    }
  }
}
