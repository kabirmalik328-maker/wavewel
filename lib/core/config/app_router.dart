
import 'package:afiawellness/features/authentication/view/onboarding_screen.dart';
import 'package:afiawellness/features/authentication/view/signin_screen.dart';
import 'package:afiawellness/features/authentication/view/signup_screen.dart';
import 'package:afiawellness/features/home/view/home_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:async';
import 'package:flutter/foundation.dart';
import '../services/supabase_service.dart';
import '../../features/authentication/view/splash_screen.dart';
import '../../features/authentication/view/language_selection_screen.dart';
import '../../features/authentication/view/loading_screen.dart';
import '../../features/authentication/view/email_verification_screen.dart';
import '../../features/authentication/view/auth_callback_screen.dart';
import 'app_routes.dart';

class _AuthRefresh extends ChangeNotifier {
  Timer? _pollTimer;
  String? _lastUserId;

  _AuthRefresh() {
    _attachListenerOrPoll();
  }

  void _attachListenerOrPoll() {
    try {
      // Try to attach the Supabase real listener first
      Supabase.instance.client.auth.onAuthStateChange.listen((_) {
        notifyListeners();
      });
    } catch (_) {
      // If Supabase isn't initialized yet or listener can't be attached,
      // fallback to a lightweight poll that detects auth user changes.
      _pollTimer ??= Timer.periodic(const Duration(seconds: 1), (_) {
        try {
          final uid = SupabaseService.currentUser?.id;
          if (uid != _lastUserId) {
            _lastUserId = uid;
            notifyListeners();
          }
        } catch (_) {
          // ignore polling errors
        }
      });
    }
  }

  @override
  void dispose() {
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
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.language,
        builder: (context, state) => const LanguageSelectionScreen(),
      ),
      GoRoute(
        path: AppRoutes.loading,
        builder: (context, state) => const LoadingScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.signin,
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: AppRoutes.signup,
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: AppRoutes.emailVerification,
        builder: (context, state) => const EmailVerificationScreen(),
      ),
      GoRoute(
        path: AppRoutes.loginCallback,
        builder: (context, state) => const AuthCallbackScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
    ],
    redirect: (context, state) {
      final user = SupabaseService.auth.currentUser;
      final isAuthenticated = user != null;
      final isEmailVerified = user?.emailConfirmedAt != null;
      final currentPath = state.uri.path;

      // Debug logging to help trace redirect decisions during signup/verification
      try {
        debugPrint(
          'Router redirect check -> path: $currentPath, isAuthenticated: $isAuthenticated, isEmailVerified: $isEmailVerified, user: ${user?.email}',
        );
      } catch (e) {
        // ignore logging failures
      }

      // Always allow the OAuth callback route to resolve first.
      if (currentPath == AppRoutes.loginCallback) {
        return null;
      }

      // If authenticated but email not verified, always redirect to verification.
      if (isAuthenticated &&
          !isEmailVerified &&
          currentPath != AppRoutes.emailVerification) {
        return AppRoutes.emailVerification;
      }

      // Allow access to public routes (include email verification so
      // users can be shown the verification screen immediately after signup)
      if (currentPath == AppRoutes.splash ||
          currentPath == AppRoutes.language ||
          currentPath == AppRoutes.loading ||
          currentPath == AppRoutes.onboarding ||
          currentPath == AppRoutes.signin ||
          currentPath == AppRoutes.signup ||
          currentPath == AppRoutes.emailVerification) {
        return null;
      }

      // If not authenticated, redirect to sign in
      if (!isAuthenticated) {
        return AppRoutes.signin;
      }

      // If authenticated and email verified, allow access to protected routes
      return null;
    },
  );
}
