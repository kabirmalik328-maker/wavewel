import 'package:afiawellness/features/home/viewmodel/home_provider.dart';
import 'package:afiawellness/features/home/viewmodel/home_provider.dart';
import 'package:flutter/material.dart';
import 'package:afiawellness/features/home/viewmodel/relatives_viewmodel.dart';
import 'package:afiawellness/features/home/repository/home_repository.dart';
import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:afiawellness/core/services/notification_service.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:afiawellness/features/home/model/family_member.dart';
// import 'package:afiawellness/features/home/viewmodel/home_provider.dart';
import 'package:provider/provider.dart';

class RelativesController {
  final BuildContext context;
  final RelativesViewModel viewModel;
  final HomeRepository repository;

  RelativesController({
    required this.context,
    required this.viewModel,
    required this.repository,
  });

  Future<void> loadMembers() async {
    viewModel.setLoading(true);
    try {
      final members = await repository.fetchFamilyMembers();
      viewModel.updateMembers(members);
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to load members: $e');
    } finally {
      viewModel.setLoading(false);
    }
  }

  Future<void> handleDisconnectMember(
    String memberId,
    String memberName,
  ) async {
    try {
      final user = SupabaseService.client.auth.currentUser;
      if (user == null) return;

      if (memberId.startsWith('temp_')) {
        final prefs = await SharedPreferences.getInstance();
        final key = 'pending_relatives_${user.id}';
        final raw = prefs.getString(key);
        if (raw != null) {
          final decoded = jsonDecode(raw) as List;
          decoded.removeWhere((p) => p['id'] == memberId);
          await prefs.setString(key, jsonEncode(decoded));
        }
      } else {
        await SupabaseService.client
            .from('family_members')
            .delete()
            .eq('id', memberId)
            .eq('user_id', user.id);

        // Notify other user if possible (omitting complex lookup for brevity, or we can keep it)
        // For now, simple delete is enough for the core requirement.
      }

      await loadMembers();
      NotificationService.show(context, AppStrings.disconnected.tr());
    } catch (e) {
      NotificationService.showError(
        context,
        '${AppStrings.failedToDisconnect.tr()}: $e',
      );
    }
  }

  Future<void> handleAddRelative(String afiaId, String relationship) async {
    final user = SupabaseService.client.auth.currentUser;
    if (user == null) return;

    final tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';

    try {
      // 1. Lookup profile by afiaId
      final target = await repository.lookupProfileByAfiaId(afiaId);

      if (target == null) {
        NotificationService.show(context, AppStrings.userNotFoundAfia.tr());
        return;
      }

      if (target['id'] == user.id) {
        NotificationService.show(context, AppStrings.cannotRequestSelf.tr());
        return;
      }

      // 2. Create notification and family_member entry
      await repository.sendHealthSharingRequest(
        targetUserId: target['id'],
        relationship: relationship,
        afiaId: afiaId,
        targetFullName: target['full_name'] ?? afiaId,
        targetAvatarUrl: target['avatar_url'],
      );

      // 3. Save to local pending list
      await _saveToLocalPending(tempId, target, relationship);

      await loadMembers();
      NotificationService.show(context, AppStrings.requestSent.tr());
    } catch (e) {
      if (kDebugMode) debugPrint('Add relative failed: $e');
      NotificationService.showError(
        context,
        '${AppStrings.failedToSendRequest.tr()}: $e',
      );
    }
  }

  Future<void> _saveToLocalPending(
    String tempId,
    Map<String, dynamic> target,
    String relationship,
  ) async {
    final user = SupabaseService.client.auth.currentUser;
    if (user == null) return;

    final prefs = await SharedPreferences.getInstance();
    final key = 'pending_relatives_${user.id}';
    final raw = prefs.getString(key);
    List pending = raw != null ? jsonDecode(raw) : [];

    final fullName = target['full_name'] ?? target['afia_id'] ?? '';
    final avatarUrl = target['avatar_url'];
    final targetUserId = target['id']?.toString() ?? '';

    final sentTemp = {
      'id': tempId,
      'member_user_id': targetUserId,
      'member_name': fullName,
      'relationship': relationship,
      'member_avatar_url': avatarUrl,
      'avatar_url': avatarUrl,
      'is_active': false,
      'health_status': 'warning',
      'created_at': DateTime.now().toIso8601String(),
    };

    pending.insert(0, sentTemp);
    await prefs.setString(key, jsonEncode(pending));

    // Update HomeProvider if needed
    try {
      final homeVM = Provider.of<HomeProvider>(context, listen: false);
      homeVM.insertTempFamilyMember(FamilyMember.fromJson(sentTemp));
    } catch (_) {}
  }
}
