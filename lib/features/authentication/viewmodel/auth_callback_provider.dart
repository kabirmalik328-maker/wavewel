import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../core/config/app_routes.dart';
import '../../../core/services/supabase_service.dart';
import 'auth_provider.dart';
import 'package:afiawellness/core/utils/app_strings.dart';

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

    
    try {
      await SupabaseService.auth.refreshSession();
    } catch (_) {}

    var user = SupabaseService.auth.currentUser;

    
    if (user == null) {
      await _authProvider.signInPending();

      try {
        await SupabaseService.auth.refreshSession();
      } catch (_) {}

      user = SupabaseService.auth.currentUser;
    }

    
    if (user == null) {
      _target = AppRoutes.signin;
      notifyListeners();
      return;
    }

    
    final provider = user.appMetadata['provider']?.toString();
    final isOAuthUser = provider != null && provider != AppStrings.email.tr();
    final isEmailProvider = !isOAuthUser;

    
    final session = SupabaseService.auth.currentSession;
    if (session != null && _authProvider.oauthIntent == null && isEmailProvider) {
      _target = AppRoutes.updatePassword;
      notifyListeners();
      return;
    }

    
    if (isEmailProvider && user.emailConfirmedAt == null) {
      _target = AppRoutes.emailVerification;
      notifyListeners();
      return;
    }

    
    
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

    
    _target = AppRoutes.home;
    notifyListeners();
  }
}