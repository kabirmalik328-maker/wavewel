import 'dart:async';

import 'package:afiawellness/features/authentication/view/auth_callback_screen.dart';
import 'package:afiawellness/features/authentication/view/email_verification_screen.dart';
import 'package:afiawellness/features/authentication/view/forgot_password_screen.dart';
import 'package:afiawellness/features/authentication/view/check_your_email_screen.dart';
import 'package:afiawellness/features/authentication/view/language_selection_screen.dart';
import 'package:afiawellness/core/utils/language_screen_helper.dart';
import 'package:afiawellness/features/authentication/view/loading_screen.dart';
import 'package:afiawellness/features/authentication/view/onboarding_screen.dart';
import 'package:afiawellness/features/authentication/view/signin_screen.dart';
import 'package:afiawellness/features/authentication/view/signup_screen.dart';
import 'package:afiawellness/features/authentication/view/splash_screen.dart';
import 'package:afiawellness/features/authentication/view/update_password_screen.dart';
import 'package:afiawellness/features/exercise/view/exercise_screen.dart';
import 'package:afiawellness/features/home/view/home_screen.dart';
import 'package:afiawellness/features/profile/view/profile_screen.dart';
import 'package:afiawellness/features/plans/view/plans_screen.dart';
import 'package:afiawellness/features/wearables/wearables_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:afiawellness/core/utils/last_auth_route_helper.dart';

import '../services/supabase_service.dart';
import 'app_routes.dart';

class _AuthRefresh extends ChangeNotifier {
  StreamSubscription<AuthState>? _sub;
  Timer? _pollTimer;
  String? _lastUserId;

  _AuthRefresh() {
    _attachListenerOrPoll();
  }

  void _attachListenerOrPoll() {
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
    initialLocation: '/', // Use root as entry point
    refreshListenable: _authRefresh,

    routes: [
      GoRoute(
        path: '/',
        redirect: (context, state) async {
          final seen = await LanguageScreenHelper.hasSeenLanguageScreen();
          if (!seen) {
            return AppRoutes.language;
          } else {
            return AppRoutes.signin;
          }
        },
      ),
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
      GoRoute(
        path: AppRoutes.exercise,
        builder: (context, state) => const ExerciseScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.checkYourEmail,
        builder: (context, state) {
          final email = state.uri.queryParameters['email'] ?? '';
          return CheckYourEmailScreen(email: email);
        },
      ),
      GoRoute(
        path: AppRoutes.updatePassword,
        builder: (context, state) => const UpdatePasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.plans,
        builder: (context, state) => const PlansScreen(),
      ),
      GoRoute(
        path: AppRoutes.wearables,
        builder: (context, state) => const WearablesScreen(),
      ),

    ],

    redirect: (context, state) async {
      // Show language screen only on first launch
      // Prevent redirect loop: if already seen, never allow language screen again
      if (state.matchedLocation == AppRoutes.language) {
        final seen = await LanguageScreenHelper.hasSeenLanguageScreen();
        if (seen) {
          return AppRoutes.signin;
        }
      }
      // ✅ FIX #1: Use matchedLocation (more reliable than uri.path)
      final currentPath = state.matchedLocation;

      // ✅ Always allow callback route to resolve first
      if (currentPath == AppRoutes.loginCallback) return null;

      // Current user/session
      final user = SupabaseService.auth.currentUser;
      final isAuthenticated = user != null;

        // Public routes
        // Remove AppRoutes.language from public routes if already seen
        final seenLang = await LanguageScreenHelper.hasSeenLanguageScreen();
        final isPublicRoute =
          currentPath == AppRoutes.splash ||
          (!seenLang && currentPath == AppRoutes.language) ||
          currentPath == AppRoutes.loading ||
          currentPath == AppRoutes.onboarding ||
          currentPath == AppRoutes.signin ||
          currentPath == AppRoutes.signup ||
          currentPath == AppRoutes.emailVerification ||
          currentPath == AppRoutes.forgotPassword ||
          currentPath == AppRoutes.checkYourEmail ||
          currentPath == AppRoutes.updatePassword;

      // Auth screens where logged-in user should not stay
      final isAuthScreen =
          currentPath == AppRoutes.signin ||
          currentPath == AppRoutes.signup ||
          currentPath == AppRoutes.onboarding ||
          currentPath == AppRoutes.splash;

      if (kDebugMode) {
        debugPrint(
          'redirect -> path=$currentPath auth=$isAuthenticated user=${user?.email}',
        );
      }

      // ✅ FIX #2: If authenticated, never stay on auth screens -> HOME
      // EXCEPT: Allow updatePassword even when authenticated (for password recovery)
      if (isAuthenticated && isAuthScreen) {
        return AppRoutes.home;
      }

      // ✅ If not authenticated, block protected routes
      if (!isAuthenticated && !isPublicRoute) {
        // Try to restore last auth route
        final lastAuthRoute = await LastAuthRouteHelper.getLastAuthRoute();
        if (lastAuthRoute != null && (lastAuthRoute == AppRoutes.signin || lastAuthRoute == AppRoutes.signup)) {
          return lastAuthRoute;
        }
        // If language screen not seen, go there, else signin
        final seen = await LanguageScreenHelper.hasSeenLanguageScreen();
        return seen ? AppRoutes.signin : AppRoutes.language;
      }

      return null;
    },
  );
}
