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
import '../../../../core/utils/wearable_setup_helper.dart';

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

  Future<bool> _hasPendingSignupCredentials() async {
    var hasPending =
        (authProvider.pendingEmail?.trim().isNotEmpty ?? false) &&
        (authProvider.pendingPassword?.isNotEmpty ?? false);

    if (!hasPending) {
      await authProvider.ensurePendingCredentialsLoaded();
      hasPending =
          (authProvider.pendingEmail?.trim().isNotEmpty ?? false) &&
          (authProvider.pendingPassword?.isNotEmpty ?? false);
    }

    return hasPending;
  }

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

    _timeoutTimer = Timer(const Duration(seconds: 20), () async {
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
          _resolveAuthenticatedTargetRoute(forceWearablesSetup: false).then((
            route,
          ) {
            if (!_disposed && context.mounted) {
              context.go(route);
            }
          });
        } else {
          final hasPendingSignupCredentials =
              await _hasPendingSignupCredentials();
          if (!_disposed && context.mounted) {
            context.go(
              hasPendingSignupCredentials
                  ? AppRoutes.wearablesSetup
                  : AppRoutes.signin,
            );
          }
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

  Future<String> _resolveAuthenticatedTargetRoute({
    required bool forceWearablesSetup,
  }) async {
    if (forceWearablesSetup) {
      return AppRoutes.wearablesSetup;
    }

    final user = SupabaseService.currentUser;
    if (user == null) return AppRoutes.signin;

    try {
      final setupComplete = await WearableSetupHelper.isSetupComplete(
        user.id,
        allowNativePermissionCheck: false,
      );
      return setupComplete ? AppRoutes.home : AppRoutes.wearablesSetup;
    } catch (_) {
      return AppRoutes.wearablesSetup;
    }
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
      final pendingEmail = authProvider.pendingEmail;
      final pendingPassword = authProvider.pendingPassword;
      final hasPendingCredentials =
          pendingEmail != null &&
          pendingEmail.trim().isNotEmpty &&
          pendingPassword != null &&
          pendingPassword.isNotEmpty;

      final hasCode = uri.queryParameters.containsKey('code');
      final hasToken =
          uri.queryParameters.containsKey('access_token') ||
          uri.queryParameters.containsKey('token_hash') ||
          uri.fragment.contains('token_hash') ||
          uri.fragment.contains('access_token');
      final errorCode = uri.queryParameters['error'];
      final errorDescription = uri.queryParameters['error_description'];

      final type =
          uri.queryParameters['type'] ??
          (uri.fragment.isNotEmpty && uri.fragment.contains('type=')
              ? Uri.parse('?${uri.fragment}').queryParameters['type']
              : null);

        final isEmailSignupCallback = type == 'signup';
        if (isEmailSignupCallback) {
        // This callback path is email-confirmation, not OAuth continuation.
        AuthProvider.oauthInProgress = false;
        authProvider.clearOAuthIntent();
        }

        final oauthIntentAtEntry = isEmailSignupCallback
          ? null
          : authProvider.oauthIntent;
      final isOAuthSignInFlow = oauthIntentAtEntry == OAuthIntent.signin;
      final isOAuthSignupFlow = oauthIntentAtEntry == OAuthIntent.signup;

      final isEmailVerification =
          type == 'signup' || (!isOAuthSignInFlow && hasPendingCredentials);
      final isSignupCompletionFlow =
          isEmailVerification || isOAuthSignupFlow;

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
        if (isSignupCompletionFlow || hasPendingCredentials || type == 'signup') {
          _navigateAfterDelay(AppRoutes.wearablesSetup);
        } else {
          _navigateAfterDelay(AppRoutes.signin);
        }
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
          await SupabaseService.client.auth.getSessionFromUrl(uri);

          if (kDebugMode) {
            final currentUserEmail =
                SupabaseService.currentUser?.email ?? 'unknown';
            debugPrint(
              'AUTH_TRACE: getSessionFromUrl response received, current user: $currentUserEmail',
            );
          }
        } catch (e) {
          if (kDebugMode) debugPrint('AUTH_TRACE: getSessionFromUrl error: $e');

          if (isEmailVerification && hasPendingCredentials) {
            _setStatus('Signing in...');
            final signedIn = await authProvider.signInWithEmail(
              email: pendingEmail,
              password: pendingPassword,
            );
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

      if (user == null && isEmailVerification && hasPendingCredentials) {
        final signedIn = await authProvider.signInWithEmail(
          email: pendingEmail,
          password: pendingPassword,
        );
        if (kDebugMode) {
          debugPrint('AUTH_TRACE: post-wait signInPending fallback result: $signedIn');
        }
        user = SupabaseService.currentUser;
      }

      if (user == null && hasPendingCredentials && !isOAuthSignInFlow) {
        final signedIn = await authProvider.signInWithEmail(
          email: pendingEmail,
          password: pendingPassword,
        );
        if (kDebugMode) {
          debugPrint(
            'AUTH_TRACE: final signInPending fallback result: $signedIn',
          );
        }
        user = SupabaseService.currentUser;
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
        if (isSignupCompletionFlow) {
          await authProvider.clearPendingCredentials();
        }

        final provider =
            (user.appMetadata['provider']?.toString() ?? '').toLowerCase();
        final isEmailProvider = provider.isEmpty || provider == 'email';
        final isVerifiedEmailUser =
            isEmailProvider && user.emailConfirmedAt != null;
        final isVerifiedEmailCallback =
            isVerifiedEmailUser && (type == 'signup' || hasCode || hasToken);

        final forceWearablesSetup =
            isSignupCompletionFlow ||
            completedIntent == OAuthIntent.signup ||
            isVerifiedEmailCallback;

        if (kDebugMode) {
          debugPrint(
            'AUTH_TRACE: callback complete => forceWearables=$forceWearablesSetup, provider=$provider, verified=${user.emailConfirmedAt != null}',
          );
        }

        final targetRoute = await _resolveAuthenticatedTargetRoute(
          forceWearablesSetup: forceWearablesSetup,
        );

        _navigateAfterDelay(
          targetRoute,
          delay: const Duration(milliseconds: 800),
        );
      } else {
        _setStatus(AppStrings.authenticationIncomplete.tr());
        if (kDebugMode) {
          debugPrint('AUTH_TRACE: No user found after processing');
        }
        if (isSignupCompletionFlow || hasPendingCredentials) {
          _navigateAfterDelay(
            AppRoutes.wearablesSetup,
            delay: const Duration(milliseconds: 500),
          );
        } else {
          _navigateAfterDelay(
            AppRoutes.signin,
            delay: const Duration(milliseconds: 500),
          );
        }
      }
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('AUTH_TRACE: Error in callback: $e');
        debugPrint('AUTH_TRACE: Stack trace: $st');
      }

      AuthProvider.oauthInProgress = false;

      if (!_navigated) {
        final hasPendingSignupCredentials =
            await _hasPendingSignupCredentials();
        _navigateAfterDelay(
          hasPendingSignupCredentials
              ? AppRoutes.wearablesSetup
              : AppRoutes.signin,
          delay: const Duration(milliseconds: 500),
        );
      }
    }
  }
}

