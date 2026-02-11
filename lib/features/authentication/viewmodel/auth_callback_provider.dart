import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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

    // Ensure latest session
    try {
      await SupabaseService.auth.refreshSession();
    } catch (_) {}

    // If email signup verification just happened, try pending sign-in
    var user = SupabaseService.auth.currentUser;
    if (user == null) {
      await _authProvider.signInPending();
      try {
        await SupabaseService.auth.refreshSession();
      } catch (_) {}
      user = SupabaseService.auth.currentUser;
    }

    // If still null => back to signin
    if (user == null) {
      _target = AppRoutes.signin;
      notifyListeners();
      return;
    }

    final provider = user.appMetadata['provider']?.toString();
    final isOAuthUser = provider != null && provider != 'email';
    final isEmailProvider = !isOAuthUser;

    // Password recovery handling:
    // Supabase sets a session when opening recovery link.
    // If event exists: passwordRecovery => updatePassword
    // We'll detect via onAuthStateChange stream last event (simple approach below).
    // More reliable approach: check currentSession != null + user != null + intent == null
    final session = SupabaseService.auth.currentSession;
    if (session != null && _authProvider.oauthIntent == null && isEmailProvider) {
      _target = AppRoutes.updatePassword;
      notifyListeners();
      return;
    }

    // Email provider but not verified => show verification
    if (isEmailProvider && user.emailConfirmedAt == null) {
      _target = AppRoutes.emailVerification;
      notifyListeners();
      return;
    }

    // ✅ OAuth signin OR OAuth signup => HOME (as you want)
    _target = AppRoutes.home;
    notifyListeners();
  }
}