// Controller for LoadingScreen - All navigation logic
// Location: lib/features/auth/view/viewmodel/loading_screen_controller.dart

import 'package:afiawellness/features/auth/viewmodel/auth_provider.dart';
import 'package:afiawellness/features/settings/view/account_settings_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/utils/last_app_route_helper.dart';
import '../../../../core/utils/last_auth_route_helper.dart';
import '../../../../core/utils/wearable_setup_helper.dart';
import '../../../../shared/services/local_notification_service.dart';
import '../../../../shared/services/supabase_service.dart';
import 'package:afiawellness/core/utils/app_strings.dart';

class LoadingScreenController {
  static const String _callbackSource = 'auth_callback';
  static bool _navigationInFlight = false;
  static DateTime? _oauthWaitStartedAt;

  final BuildContext context;
  final AuthProvider authProvider;

  LoadingScreenController({required this.context, required this.authProvider});

  // ==================== Navigation Logic ====================

  Future<bool> navigateFromLoading() async {
    if (_navigationInFlight) return false;
    _navigationInFlight = true;

    var navigated = false;

    void safeGo(String route) {
      if (navigated || !context.mounted) return;
      navigated = true;
      context.go(route);
    }

    try {
    final prefs = await SharedPreferences.getInstance();
    await _maybeRequestNotificationPermission(prefs);

    if (!context.mounted) return false;

    var user = SupabaseService.currentUser;
    final isOAuthFlow = AuthProvider.oauthInProgress;
    final source = _currentSource();

    // Wait for OAuth to complete
    if (isOAuthFlow && user == null) {
      _oauthWaitStartedAt ??= DateTime.now();
      final waited = DateTime.now().difference(_oauthWaitStartedAt!);

      if (waited >= const Duration(seconds: 6)) {
        AuthProvider.oauthInProgress = false;
        authProvider.clearOAuthIntent();

        final lastAuthRoute = await LastAuthRouteHelper.getLastAuthRoute();
        safeGo(
          lastAuthRoute == AppRoutes.signup
              ? AppRoutes.signup
              : AppRoutes.signin,
        );
        return navigated;
      }

      return false;
    }
    _oauthWaitStartedAt = null;

    // Handle return to specific screen
    final returnAfter = prefs.getString('return_after_loading');
    if (returnAfter != null && returnAfter == AppStrings.accountSettings) {
      await prefs.remove('return_after_loading');
      if (!context.mounted) return false;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const AccountSettingsScreen()),
      );
      navigated = true;
      return true;
    }

    if (user == null && source == _callbackSource) {
      await authProvider.waitForSignedInUser(
        timeout: const Duration(seconds: 2),
      );
      user = SupabaseService.currentUser;

      if (!context.mounted) return false;

      await authProvider.ensurePendingCredentialsLoaded();
      if (user == null &&
          authProvider.pendingEmail != null &&
          authProvider.pendingPassword != null) {
        await authProvider.signInPending();
        user = SupabaseService.currentUser;
      }
    }

    if (user != null) {
      if (!context.mounted) return false;
      final targetRoute = await _resolveAuthenticatedRoute(user);
      if (!context.mounted) return false;
      safeGo(targetRoute);
      return navigated;
    }

    if (source == _callbackSource) {
      if (!context.mounted) return false;
      await authProvider.ensurePendingCredentialsLoaded();
      final hasPendingSignupCredentials =
          (authProvider.pendingEmail?.trim().isNotEmpty ?? false) &&
          (authProvider.pendingPassword?.isNotEmpty ?? false);

      safeGo(
        hasPendingSignupCredentials
            ? AppRoutes.wearablesSetup
            : AppRoutes.signin,
      );
      return navigated;
    }

    // Check if first time user
    final isFirstTime = prefs.getBool('first_time_user') ?? true;

    if (isFirstTime) {
      if (!context.mounted) return false;
      safeGo(AppRoutes.onboarding);
      return navigated;
    }

    if (!context.mounted) return false;
    safeGo(AppRoutes.signin);
    return navigated;
    } finally {
      _navigationInFlight = false;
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

  String? _currentSource() {
    try {
      return GoRouterState.of(context).uri.queryParameters['source'];
    } catch (_) {
      return null;
    }
  }

  Future<String> _resolveAuthenticatedRoute(User currentUser) async {
    final provider = (currentUser.appMetadata['provider']?.toString() ?? '')
        .toLowerCase();
    final isEmailProvider = provider.isEmpty || provider == 'email';
    final verified = currentUser.emailConfirmedAt != null;

    if (isEmailProvider && !verified) {
      return AppRoutes.emailVerification;
    }

    final setupComplete = await WearableSetupHelper.isSetupComplete(
      currentUser.id,
      allowNativePermissionCheck: false,
    );

    if (!setupComplete) {
      return AppRoutes.wearablesSetup;
    }

    final lastAppRoute = await LastAppRouteHelper.getLastAppRoute();
    return lastAppRoute ?? AppRoutes.home;
  }

  // ==================== Conditional Navigation ====================

  bool shouldNavigate({
    required bool isOAuthFlow,
    required bool shouldNavigateFromProvider,
  }) {
    final user = SupabaseService.currentUser;

    if (isOAuthFlow || user != null) {
      return true;
    }

    if (shouldNavigateFromProvider) {
      return true;
    }

    return false;
  }
}

