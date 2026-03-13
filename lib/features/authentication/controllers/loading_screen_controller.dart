// Controller for LoadingScreen - All navigation logic
// Location: lib/features/authentication/view/controllers/loading_screen_controller.dart

import 'package:afiawellness/features/authentication/viewmodel/auth_provider.dart';
import 'package:afiawellness/features/settings/view/account_settings_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../core/config/app_routes.dart';
import '../../../../core/services/local_notification_service.dart';
import '../../../../core/services/supabase_service.dart';
import '../../../../core/utils/app_strings.dart';

class LoadingScreenController {
  final BuildContext context;
  final AuthProvider authProvider;

  LoadingScreenController({
    required this.context,
    required this.authProvider,
  });

  // ==================== Navigation Logic ====================

  Future<void> navigateFromLoading() async {
    final prefs = await SharedPreferences.getInstance();
    await _maybeRequestNotificationPermission(prefs);
    
    if (!context.mounted) return;

    final user = SupabaseService.auth.currentUser;
    final isOAuthFlow = AuthProvider.oauthInProgress;

    // Wait for OAuth to complete
    if (isOAuthFlow && user == null) {
      return;
    }

    // Handle return to specific screen
    final returnAfter = prefs.getString('return_after_loading');
    if (returnAfter != null && returnAfter == AppStrings.accountSettings.tr()) {
      await prefs.remove('return_after_loading');
      if (!context.mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const AccountSettingsScreen()),
      );
      return;
    }

    // Check if first time user
    final isFirstTime = prefs.getBool('first_time_user') ?? true;

    if (isFirstTime) {
      if (!context.mounted) return;
      context.go(AppRoutes.onboarding);
      return;
    }

    // No user - go to sign in
    if (SupabaseService.auth.currentUser == null) {
      if (!context.mounted) return;
      context.go(AppRoutes.signin);
      return;
    }

    // User exists - check email verification
    final currentUser = SupabaseService.auth.currentUser!;
    final provider = (currentUser.appMetadata['provider']?.toString() ?? '')
        .toLowerCase();
    final isEmailProvider = provider.isEmpty || provider == 'email';
    final verified = currentUser.emailConfirmedAt != null;

    if (!context.mounted) return;

    if (isEmailProvider && !verified) {
      context.go(AppRoutes.emailVerification);
    } else {
      context.go(AppRoutes.home);
    }
  }

  // ==================== Notification Permission ====================

  Future<void> _maybeRequestNotificationPermission(
    SharedPreferences prefs,
  ) async {
    const promptKey = 'notification_permission_prompted';
    if (prefs.getBool(promptKey) == true) return;

    try {
      await LocalNotificationService.requestNotificationPermission();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error requesting notification permission: $e');
      }
    } finally {
      await prefs.setBool(promptKey, true);
    }
  }

  // ==================== Conditional Navigation ====================

  bool shouldNavigate({
    required bool isOAuthFlow,
    required bool shouldNavigateFromProvider,
  }) {
    final user = SupabaseService.auth.currentUser;

    if (isOAuthFlow || user != null) {
      return true;
    }

    if (shouldNavigateFromProvider) {
      return true;
    }

    return false;
  }
}