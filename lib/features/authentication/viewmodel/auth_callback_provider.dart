import 'package:flutter/material.dart';

import '../../../core/config/app_routes.dart';
import '../../../core/services/supabase_service.dart';
import '../../../core/utils/app_strings.dart';
import 'auth_provider.dart';

class AuthCallbackProvider extends ChangeNotifier {
  AuthCallbackProvider({required AuthProvider authProvider})
    : _authProvider = authProvider;

  final AuthProvider _authProvider;

  bool _started = false;
  String? _target;

  String? get target => _target;

  Future<void> start() async {
    if (_started) {
      return;
    }
    _started = true;

    try {
      await SupabaseService.auth.refreshSession();
    } catch (_) {
      // Ignore refresh failures and keep checking auth state below.
    }

    var user = SupabaseService.auth.currentUser;
    if (user == null || user.emailConfirmedAt == null) {
      await _authProvider.signInPending();
      try {
        await SupabaseService.auth.refreshSession();
      } catch (_) {
        // Ignore refresh failures.
      }
      user = SupabaseService.auth.currentUser;
    }

    if (user != null) {
      final provider = user.appMetadata['provider']?.toString();
      final isOAuthUser = provider != null && provider != 'email';

      // Treat first-time OAuth sign-in as a "signup" to show verification screen.
      bool isFirstOAuthSignIn = false;
      if (isOAuthUser) {
        final createdAt = DateTime.tryParse(user.createdAt);
        final lastSignInAtStr = user.lastSignInAt;
        final lastSignInAt = lastSignInAtStr != null
            ? DateTime.tryParse(lastSignInAtStr)
            : null;
        if (createdAt != null && lastSignInAt != null) {
          final diff = lastSignInAt.difference(createdAt).abs();
          isFirstOAuthSignIn = diff < const Duration(minutes: 1);
        }
      }

      final intent = _authProvider.oauthIntent;
      if (isOAuthUser && isFirstOAuthSignIn && intent == OAuthIntent.signin) {
        await _authProvider.signOut();
        _authProvider.setErrorMessage(AppStrings.pleaseSignUpFirst);
        _target = AppRoutes.signin;
      } else if (isOAuthUser && intent == OAuthIntent.signup) {
        // Always show verification screen first for OAuth signup
        _target = AppRoutes.emailVerification;
      } else if (isOAuthUser) {
        // OAuth sign-in for existing users
        _target = AppRoutes.home;
      } else if (user.emailConfirmedAt != null) {
        _target = AppRoutes.home;
      } else {
        _target = AppRoutes.emailVerification;
      }
    } else {
      _target = AppRoutes.signin;
    }

    notifyListeners();
  }
}
