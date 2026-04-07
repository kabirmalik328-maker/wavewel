// Controller for AuthCallbackScreen - All callback handling logic
// Location: lib/features/auth/view/viewmodel/auth_callback_controller.dart

import 'dart:async';
import 'package:afiawellness/features/auth/model/auth_models.dart';
import 'package:afiawellness/features/auth/viewmodel/auth_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../shared/services/supabase_service.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import '../../../../core/utils/last_auth_route_helper.dart';

class AuthCallbackController {
  final BuildContext context;
  final AuthProvider authProvider;

  bool _isProcessing = false;
  bool _navigated = false;
  bool _disposed = false;
  String _status = AppStrings.processingAuthentication.tr();
  Timer? _timeoutTimer;
  Timer? _delayedNavigationTimer;

  final Function(String) onStatusChanged;

  AuthCallbackController({
    required this.context,
    required this.authProvider,
    required this.onStatusChanged,
  });

  String get status => _status;

  // ==================== Lifecycle ====================

  void init() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_disposed || _navigated || !context.mounted) {
        return;
      }
      if (!_navigated) {
        handleCallback();
      }
    });

    _timeoutTimer = Timer(const Duration(seconds: 20), () {
      if (_disposed || _navigated || !context.mounted) {
        return;
      }
      if (!_navigated) {
        if (kDebugMode) {
          debugPrint('AUTH_TRACE: Callback timeout - forcing navigation');
        }
        _navigated = true;
        AuthProvider.oauthInProgress = false;

        final isAuth = SupabaseService.currentUser != null;
        if (isAuth) {
          context.go(AppRoutes.home);
        } else {
          context.go(AppRoutes.signin);
        }
      }
    });
  }

  void dispose() {
    _disposed = true;
    _timeoutTimer?.cancel();
    _delayedNavigationTimer?.cancel();
  }

  // ==================== Status Management ====================

  void _setStatus(String value) {
    if (_disposed) return;
    _status = value;
    onStatusChanged(value);
    if (kDebugMode) debugPrint('AUTH_TRACE: $_status');
  }

  // ==================== Navigation ====================

  void _navigateAfterDelay(
    String route, {
    Duration delay = const Duration(milliseconds: 500),
  }) {
    if (_disposed || _navigated) return;

    _delayedNavigationTimer?.cancel();
    _delayedNavigationTimer = Timer(delay, () {
      if (_disposed || _navigated || !context.mounted) return;
      if (!_navigated) {
        _navigated = true;
        if (kDebugMode) debugPrint('AUTH_TRACE: Navigating to $route');
        context.go(route);
      }
    });
  }

  // ==================== Callback Handling ====================

  Future<void> handleCallback() async {
    if (_disposed || _isProcessing || _navigated || !context.mounted) return;
    _isProcessing = true;

    try {
      _setStatus(AppStrings.processingAuthentication.tr());

      if (!context.mounted) return;

      final uri = GoRouterState.of(context).uri;

      if (kDebugMode) {
        debugPrint('AUTH_TRACE: Callback URI: $uri');
        debugPrint('AUTH_TRACE: Query params: ${uri.queryParameters}');
        debugPrint('AUTH_TRACE: Fragment: ${uri.fragment}');
      }

      await authProvider.ensurePendingCredentialsLoaded();

      final hasCode = uri.queryParameters.containsKey('code');
      final hasToken =
          uri.queryParameters.containsKey('access_token') ||
          uri.fragment.contains('access_token');
      final errorCode = uri.queryParameters['error'];
      final errorDescription = uri.queryParameters['error_description'];

      final type =
          uri.queryParameters['type'] ??
          (uri.fragment.isNotEmpty && uri.fragment.contains('type=')
              ? Uri.parse('?${uri.fragment}').queryParameters['type']
              : null);

      final isEmailVerification =
          type == 'signup' || (hasCode && authProvider.pendingEmail != null);

      if (kDebugMode) {
        debugPrint('AUTH_TRACE: hasCode=$hasCode');
        debugPrint('AUTH_TRACE: hasToken=$hasToken');
        debugPrint('AUTH_TRACE: type=$type');
        debugPrint('AUTH_TRACE: isEmailVerification=$isEmailVerification');
        debugPrint('AUTH_TRACE: error=$errorCode');
        debugPrint(
          'AUTH_TRACE: oauthInProgress=${AuthProvider.oauthInProgress}',
        );
      }

      // Handle OAuth errors
      if (errorCode != null) {
        if (kDebugMode) {
          debugPrint('AUTH_TRACE: OAuth error: $errorCode - $errorDescription');
        }
        AuthProvider.oauthInProgress = false;
        authProvider.clearOAuthIntent();
        _navigateAfterDelay(AppRoutes.signin);
        return;
      }

      // Handle password recovery
      if (authProvider.isPasswordRecovery || type == 'recovery') {
        _setStatus(AppStrings.redirectingToPasswordUpdate.tr());
        authProvider.clearPasswordRecoveryFlag();
        AuthProvider.oauthInProgress = false;
        _navigateAfterDelay(AppRoutes.updatePassword);
        return;
      }

      // Handle authentication token
      if (hasCode || hasToken) {
        _setStatus(AppStrings.processingAuthentication.tr());

        try {
          final response = await SupabaseService.client.auth.getSessionFromUrl(
            uri,
          );

          if (kDebugMode) {
            debugPrint(
              'AUTH_TRACE: getSessionFromUrl response - session: true, user: ${response.session.user.email}',
            );
          }

          if (isEmailVerification) {
            await authProvider.clearPendingCredentials();
          }
        } catch (e) {
          if (kDebugMode) debugPrint('AUTH_TRACE: getSessionFromUrl error: $e');

          if (isEmailVerification && authProvider.pendingEmail != null) {
            _setStatus('Signing in...');
            final signedIn = await authProvider.signInPending();
            if (kDebugMode) {
              debugPrint('AUTH_TRACE: signInPending result: $signedIn');
            }
          }
        }
      }

      _setStatus(AppStrings.verifyingAuthentication.tr());
      await Future.delayed(const Duration(milliseconds: 800));

      var user = SupabaseService.currentUser;

      if (user == null) {
        final success = await authProvider.waitForSignedInUser(
          timeout: const Duration(seconds: 8),
        );
        user = SupabaseService.currentUser;

        if (kDebugMode) {
          debugPrint(
            'AUTH_TRACE: waitForSignedInUser result: $success, user: ${user?.email}',
          );
        }
      }

      if (_navigated) return;

      final completedIntent = authProvider.oauthIntent;
      if (completedIntent == OAuthIntent.signup) {
        await authProvider.resetBiometricStateForSignup();
      }

      AuthProvider.oauthInProgress = false;
      authProvider.clearOAuthIntent();

      if (user != null) {
        _setStatus(AppStrings.successRedirecting.tr());
        await LastAuthRouteHelper.clearLastAuthRoute();
        _navigateAfterDelay(
          AppRoutes.home,
          delay: const Duration(milliseconds: 800),
        );
      } else {
        _setStatus(AppStrings.authenticationIncomplete.tr());
        if (kDebugMode) {
          debugPrint('AUTH_TRACE: No user found after processing');
        }
        _navigateAfterDelay(
          AppRoutes.signin,
          delay: const Duration(milliseconds: 500),
        );
      }
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('AUTH_TRACE: Error in callback: $e');
        debugPrint('AUTH_TRACE: Stack trace: $st');
      }

      AuthProvider.oauthInProgress = false;

      if (!_navigated) {
        _navigateAfterDelay(
          AppRoutes.signin,
          delay: const Duration(milliseconds: 500),
        );
      }
    }
  }
}

