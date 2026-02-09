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

    if (user != null && user.emailConfirmedAt != null) {
      _target = AppRoutes.home;
    } else if (user != null) {
      _target = AppRoutes.emailVerification;
    } else {
      _target = AppRoutes.signin;
    }

    notifyListeners();
  }
}
