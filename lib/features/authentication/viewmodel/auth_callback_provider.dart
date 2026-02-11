import 'package:flutter/material.dart';
import '../../../core/config/app_routes.dart';
import '../../../core/services/supabase_service.dart';
import 'auth_provider.dart';

class AuthCallbackProvider extends ChangeNotifier {
  AuthCallbackProvider({required AuthProvider authProvider})
      : _authProvider = authProvider;

  final AuthProvider _authProvider;

  bool _started = false;
  String? _target;
  String? get target => _target;

  Future<void> start() async {
    if (_started) return;
    _started = true;

    // 1) Ensure latest session after OAuth deep-link / app resume
    try {
      await SupabaseService.auth.refreshSession();
    } catch (_) {}

    var user = SupabaseService.auth.currentUser;

    // 2) If user is still null, try pending email sign-in (verification flow)
    if (user == null) {
      await _authProvider.signInPending();

      try {
        await SupabaseService.auth.refreshSession();
      } catch (_) {}

      user = SupabaseService.auth.currentUser;
    }

    // 3) If STILL null => go signin
    if (user == null) {
      _target = AppRoutes.signin;
      notifyListeners();
      return;
    }

    // Detect provider type
    final provider = user.appMetadata['provider']?.toString();
    final isOAuthUser = provider != null && provider != 'email';
    final isEmailProvider = !isOAuthUser;

    // 4) Password recovery handling (email provider only)
    final session = SupabaseService.auth.currentSession;
    if (session != null && _authProvider.oauthIntent == null && isEmailProvider) {
      _target = AppRoutes.updatePassword;
      notifyListeners();
      return;
    }

    // 5) Email provider but not verified => verification screen
    if (isEmailProvider && user.emailConfirmedAt == null) {
      _target = AppRoutes.emailVerification;
      notifyListeners();
      return;
    }

    // 6) Resume last route ONLY when authenticated (user is not null already)
    // Also: don't resume to auth routes by mistake.
    final last = _authProvider.lastRoute;
    final isLastAuthRoute = last == AppRoutes.signin ||
        last == AppRoutes.signup ||
        last == AppRoutes.onboarding ||
        last == AppRoutes.splash ||
        last == AppRoutes.loginCallback ||
        last == AppRoutes.emailVerification ||
        last == AppRoutes.updatePassword;

    if (last != null && !isLastAuthRoute) {
      _target = last;
      notifyListeners();
      return;
    }

    // 7) Default => HOME
    _target = AppRoutes.home;
    notifyListeners();
  }
}