import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/supabase_service.dart';
import 'app_routes.dart';

import '../../features/authentication/view/splash_screen.dart';
import '../../features/authentication/view/language_selection_screen.dart';
import '../../features/authentication/view/loading_screen.dart';
import '../../features/authentication/view/onboarding_screen.dart';
import '../../features/authentication/view/signin_screen.dart';
import '../../features/authentication/view/signup_screen.dart';
import '../../features/authentication/view/email_verification_screen.dart';
import '../../features/authentication/view/auth_callback_screen.dart';
import '../../features/authentication/view/forgot_password_screen.dart';
import '../../features/authentication/view/update_password_screen.dart';
import '../../features/home/view/home_screen.dart';

class _AuthRefresh extends ChangeNotifier {
  StreamSubscription<AuthState>? _sub;
  Timer? _pollTimer;
  String? _lastUserId;

  _AuthRefresh() {
    _attach();
  }

  void _attach() {
    try {
      _sub = Supabase.instance.client.auth.onAuthStateChange.listen((_) {
        notifyListeners();
      });
    } catch (_) {
      _pollTimer ??= Timer.periodic(const Duration(seconds: 1), (_) {
        try {
          final uid = SupabaseService.currentUser?.id;
          if (uid != _lastUserId) {
            _lastUserId = uid;
            notifyListeners();
          }
        } catch (_) {}
      });
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _pollTimer?.cancel();
    super.dispose();
  }
}

class AppRouter {
  static final _authRefresh = _AuthRefresh();

  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: _authRefresh,
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (c, s) => const SplashScreen()),
      GoRoute(
        path: AppRoutes.language,
        builder: (c, s) => const LanguageSelectionScreen(),
      ),
      GoRoute(
        path: AppRoutes.loading,
        builder: (c, s) => const LoadingScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (c, s) => const OnboardingScreen(),
      ),

      GoRoute(path: AppRoutes.signin, builder: (c, s) => const SignInScreen()),
      GoRoute(path: AppRoutes.signup, builder: (c, s) => const SignUpScreen()),

      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (c, s) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.updatePassword,
        builder: (c, s) => const UpdatePasswordScreen(),
      ),

      GoRoute(
        path: AppRoutes.emailVerification,
        builder: (c, s) => const EmailVerificationScreen(),
      ),

      GoRoute(
        path: AppRoutes.loginCallback,
        builder: (c, s) => const AuthCallbackScreen(),
      ),

      GoRoute(path: AppRoutes.home, builder: (c, s) => const HomeScreen()),
    ],
    redirect: (context, state) {
      final user = SupabaseService.auth.currentUser;
      final isAuthed = user != null;

      final provider = user?.appMetadata['provider']?.toString();
      final isEmailProvider = (provider == null || provider == 'email');

      final isEmailVerified = user?.emailConfirmedAt != null;
      final path = state.uri.path;

      try {
        debugPrint(
          '[Router] path=$path authed=$isAuthed provider=$provider verified=$isEmailVerified email=${user?.email}',
        );
      } catch (_) {}

      // Always allow callback to resolve
      if (path == AppRoutes.loginCallback) return null;

      // Public routes (always accessible)
      final isPublic =
          path == AppRoutes.splash ||
          path == AppRoutes.language ||
          path == AppRoutes.loading ||
          path == AppRoutes.onboarding ||
          path == AppRoutes.signin ||
          path == AppRoutes.signup ||
          path == AppRoutes.forgotPassword ||
          path == AppRoutes.updatePassword ||
          path == AppRoutes.emailVerification;

      // If not authenticated
      if (!isAuthed) {
        return isPublic ? null : AppRoutes.signin;
      }

      // If authenticated with EMAIL provider but not verified => force verification
      // if (isEmailProvider &&
      //     !isEmailVerified &&
      //     path != AppRoutes.emailVerification) {
      //   return AppRoutes.emailVerification;
      // }

      // If authenticated & verified => don't allow staying on auth screens
      final shouldGoHome =
          (path == AppRoutes.signin ||
              path == AppRoutes.signup ||
              path == AppRoutes.emailVerification ||
              path == AppRoutes.forgotPassword ||
              path == AppRoutes.updatePassword) &&
          (!isEmailProvider || isEmailVerified);

      if (shouldGoHome) return AppRoutes.home;

      return null;
    },
  );
}
