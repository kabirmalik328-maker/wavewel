import 'dart:async';

import 'package:afiawellness/features/authentication/view/auth_callback_screen.dart';
import 'package:afiawellness/features/authentication/viewmodel/auth_provider.dart';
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
import 'package:afiawellness/features/home/view/relatives_screen.dart';
import 'package:afiawellness/features/profile/view/profile_screen.dart';
import 'package:afiawellness/features/plans/view/plans_screen.dart';
import 'package:afiawellness/features/wearables/wearables_screen.dart';
import 'package:afiawellness/features/demographics/view/demographics_screen.dart';
import 'package:afiawellness/features/sensors/view/sensors_screen.dart';
import 'package:afiawellness/features/sensors/view/samples_screen.dart';
import 'package:afiawellness/features/sensors/view/stats_screen.dart';
import 'package:afiawellness/features/sensors/view/biomarkers_screen.dart';
import 'package:afiawellness/features/sensors/view/scores_screen.dart';
import 'package:afiawellness/features/sensors/view/webhooks_screen.dart';
import 'package:afiawellness/features/authentication/view/sahha_profile_demo_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:afiawellness/core/utils/last_auth_route_helper.dart';

import '../services/supabase_service.dart';
import 'app_routes.dart';
import 'package:afiawellness/core/utils/app_strings.dart';

class _AuthRefresh extends ChangeNotifier {
  StreamSubscription<AuthState>? _sub;
  Timer? _pollTimer;
  String? _lastUserId;

  _AuthRefresh() {
    _attachListenerOrPoll();
  }

  void _attachListenerOrPoll() {
    try {
      // Only notify when the authenticated user id changes to avoid
      // spurious refreshes (token refreshes or other minor events).
      _sub = Supabase.instance.client.auth.onAuthStateChange.listen((event) {
        try {
          final uid = SupabaseService.currentUser?.id;
          if (uid != _lastUserId) {
            _lastUserId = uid;
            notifyListeners();
          }
        } catch (_) {}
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
    initialLocation: '/',
    refreshListenable: _authRefresh,

    routes: [
      GoRoute(
        path: '/',
        redirect: (context, state) async {
          // If OAuth is in progress, show loading screen instead of signin
          if (AuthProvider.oauthInProgress) {
            return AppRoutes.loginCallback;
          }

          final lastAuth = await LastAuthRouteHelper.getLastAuthRoute();
          if (lastAuth == AppRoutes.signin || lastAuth == AppRoutes.signup) {
            return lastAuth;
          }

          final seen = await LanguageScreenHelper.hasSeenLanguageScreen();
          if (!seen) return AppRoutes.language;

          return AppRoutes.signin;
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
        path: AppRoutes.relatives,
        builder: (context, state) => const RelativesScreen(),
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
          final email = state.uri.queryParameters[AppStrings.email.tr()] ?? '';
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
      GoRoute(
        path: AppRoutes.sensors,
        builder: (context, state) => const SensorsPage(),
      ),
      GoRoute(
        path: AppRoutes.samples,
        builder: (context, state) => const SamplesPage(),
      ),
      GoRoute(
        path: AppRoutes.stats,
        builder: (context, state) => const StatsPage(),
      ),
      GoRoute(
        path: AppRoutes.biomarkers,
        builder: (context, state) => const BiomarkersPage(),
      ),
      GoRoute(
        path: AppRoutes.scores,
        builder: (context, state) => const ScoresPage(),
      ),
      GoRoute(
        path: AppRoutes.webhooks,
        builder: (context, state) => const WebhooksScreen(),
      ),
      GoRoute(
        path: AppRoutes.demographics,
        builder: (context, state) => const DemographicsPage(),
      ),
      GoRoute(
        path: AppRoutes.sahhaProfileDemo,
        builder: (context, state) => const SahhaProfileDemoScreen(),
      ),
    ],

    redirect: (context, state) async {
      final currentPath = state.matchedLocation;

      final user = SupabaseService.auth.currentUser;
      final isAuthenticated = user != null;

      // IMPORTANT: Don't interfere with callback screen navigation
      // Let the callback screen handle its own navigation logic
      if (currentPath == AppRoutes.loginCallback) {
        // Only redirect if auth state changes while on callback screen
        // This allows the callback screen to complete its processing
        return null;
      }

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

      if (isAuthenticated && user != null) {
        final provider = (user.appMetadata['provider']?.toString() ?? '').toLowerCase();
        final isEmailProvider = provider.isEmpty || provider == 'email';
        final isVerified = user.emailConfirmedAt != null;

        if (isEmailProvider && !isVerified &&
            currentPath != AppRoutes.emailVerification &&
            currentPath != AppRoutes.checkYourEmail) {
          return AppRoutes.emailVerification;
        }
      }

      if (isAuthenticated && isAuthScreen) {
        return AppRoutes.home;
      }

      if (!isAuthenticated && !isPublicRoute) {
        // If OAuth is in progress, show loading screen instead of signin
        if (AuthProvider.oauthInProgress) {
          return AppRoutes.loginCallback;
        }
        final lastAuthRoute = await LastAuthRouteHelper.getLastAuthRoute();
        if (lastAuthRoute != null &&
            (lastAuthRoute == AppRoutes.signin ||
                lastAuthRoute == AppRoutes.signup)) {
          return lastAuthRoute;
        }
        return seenLang ? AppRoutes.signin : AppRoutes.language;
      }

      return null;
    },
  );
}