import 'dart:async';

import 'package:afiawellness/app/routes/screens.dart';
import 'package:afiawellness/features/auth/viewmodel/auth_provider.dart';
import 'package:afiawellness/features/auth/repository/auth_repository.dart';
import 'package:afiawellness/features/auth/services/auth_service.dart';
import 'package:afiawellness/core/utils/language_screen_helper.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:afiawellness/shared/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:afiawellness/core/utils/last_auth_route_helper.dart';

import 'app_routes.dart';
import 'package:afiawellness/core/utils/app_strings.dart';

class _AuthRefresh extends ChangeNotifier {
  StreamSubscription<AuthState>? _sub;
  Timer? _pollTimer;
  Timer? _startupPollTimer;
  String? _lastUserId;
  int _startupPollTicks = 0;
  static const int _maxStartupPollTicks = 12;

  _AuthRefresh() {
    _lastUserId = _currentAuthUserId();
    _attachListenerOrPoll();
    _startStartupPolling();
  }

  String? _currentAuthUserId() {
    return SupabaseService.currentUser?.id ??
        SupabaseService.auth.currentSession?.user.id;
  }

  void _onPotentialAuthChange() {
    try {
      final uid = _currentAuthUserId();
      if (uid != _lastUserId) {
        _lastUserId = uid;
        notifyListeners();
      }
    } catch (_) {}
  }

  void _startStartupPolling() {
    _startupPollTimer ??= Timer.periodic(const Duration(milliseconds: 500), (
      timer,
    ) {
      _onPotentialAuthChange();
      _startupPollTicks += 1;
      if (_startupPollTicks >= _maxStartupPollTicks) {
        timer.cancel();
        _startupPollTimer = null;
      }
    });
  }

  void _attachListenerOrPoll() {
    try {
      _sub = Supabase.instance.client.auth.onAuthStateChange.listen((_) {
        _onPotentialAuthChange();
      });
    } catch (_) {
      _pollTimer ??= Timer.periodic(const Duration(seconds: 1), (_) {
        _onPotentialAuthChange();
      });
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _pollTimer?.cancel();
    _startupPollTimer?.cancel();
    super.dispose();
  }
}

class AppRouter {
  static final _authRefresh = _AuthRefresh();
  static bool _startupSessionRestoreAttempted = false;

  static User? _activeUser() {
    return SupabaseService.auth.currentUser ??
        SupabaseService.auth.currentSession?.user;
  }

  static Future<bool> _restoreSessionIfPossible() async {
    if (_activeUser() != null) {
      return true;
    }

    if (!_startupSessionRestoreAttempted) {
      _startupSessionRestoreAttempted = true;
      try {
        final authService = AuthService(AuthRepository());
        await authService.syncSessionOnStart();
      } catch (_) {}

      if (_activeUser() != null) {
        return true;
      }
    }

    try {
      await SupabaseService.auth.refreshSession();
    } catch (_) {}

    return _activeUser() != null;
  }

  static final GoRouter router = GoRouter(
    initialLocation: '/',
    refreshListenable: _authRefresh,

    routes: [
      GoRoute(
        path: '/',
        redirect: (context, state) async {
          if (AuthProvider.oauthInProgress) {
            return AppRoutes.loginCallback;
          }

          final isAuthenticated = await _restoreSessionIfPossible();
          if (isAuthenticated) {
            return AppRoutes.home;
          }

          final seen = await LanguageScreenHelper.hasSeenLanguageScreen();
          if (!seen) return AppRoutes.language;

          final lastAuth = await LastAuthRouteHelper.getLastAuthRoute();
          if (lastAuth == AppRoutes.signin || lastAuth == AppRoutes.signup) {
            return lastAuth;
          }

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

      var user = _activeUser();
      var isAuthenticated = user != null;

      if (!isAuthenticated && currentPath != AppRoutes.loginCallback) {
        final restored = await _restoreSessionIfPossible();
        if (restored) {
          user = _activeUser();
          isAuthenticated = user != null;
        }
      }

      if (currentPath == AppRoutes.loginCallback) {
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

      if (isAuthenticated) {
        final provider = (user!.appMetadata['provider']?.toString() ?? '')
            .toLowerCase();
        final isEmailProvider = provider.isEmpty || provider == 'email';
        final isVerified = user.emailConfirmedAt != null;

        if (isEmailProvider &&
            !isVerified &&
            currentPath != AppRoutes.emailVerification &&
            currentPath != AppRoutes.checkYourEmail) {
          return AppRoutes.emailVerification;
        }
      }

      if (isAuthenticated && isAuthScreen) {
        return AppRoutes.home;
      }

      if (!isAuthenticated && !isPublicRoute) {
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

