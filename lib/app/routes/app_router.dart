import 'dart:async';

import 'package:afiawellness/app/routes/screens.dart';
import 'package:afiawellness/features/auth/viewmodel/auth_provider.dart';
import 'package:afiawellness/features/auth/repository/auth_repository.dart';
import 'package:afiawellness/features/auth/services/auth_service.dart';
import 'package:afiawellness/core/utils/language_screen_helper.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:afiawellness/shared/services/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:afiawellness/core/utils/last_auth_route_helper.dart';
import 'package:afiawellness/core/utils/last_app_route_helper.dart';
import 'package:afiawellness/core/utils/wearable_setup_helper.dart';
import 'package:afiawellness/features/notifications/view/notification_screen.dart';

import 'app_routes.dart';
import 'package:afiawellness/core/utils/app_strings.dart';

class _AuthRefresh extends ChangeNotifier {
  StreamSubscription<AuthState>? _sub;
  Timer? _pollTimer;
  Timer? _startupPollTimer;
  String? _lastUserId;
  int _startupPollTicks = 0;
  static const int _maxStartupPollTicks = 8;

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
        _startupPollTimer?.cancel();
        _startupPollTimer = null;
        notifyListeners();
      }
    } catch (_) {}
  }

  void _startStartupPolling() {
    _startupPollTimer ??= Timer.periodic(const Duration(milliseconds: 200), (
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
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();
  static const String _pendingEmailKey = 'pending_email';
  static const String _pendingPasswordKey = 'pending_password';
  static bool _startupSessionRestoreAttempted = false;
  static const Duration _wearablesSetupAuthGraceDuration = Duration(
    seconds: 12,
  );
  static DateTime? _wearablesSetupAuthGraceUntil;
  static const Duration _routeTransitionDuration = Duration(milliseconds: 320);
  static const Duration _routeReverseTransitionDuration = Duration(
    milliseconds: 240,
  );
  static const Set<String> _nonRestorableRoutes = {
    AppRoutes.splash,
    AppRoutes.loading,
    AppRoutes.onboarding,
    AppRoutes.language,
    AppRoutes.signin,
    AppRoutes.signup,
    AppRoutes.forgotPassword,
    AppRoutes.updatePassword,
    AppRoutes.checkYourEmail,
    AppRoutes.emailVerification,
    AppRoutes.loginCallback,
    AppRoutes.relatives,
    AppRoutes.wearablesSetup,
  };

  static User? _activeUser() {
    return SupabaseService.auth.currentUser ??
        SupabaseService.auth.currentSession?.user;
  }

  static bool _isRestorableRoute(String route) {
    return route.isNotEmpty && !_nonRestorableRoutes.contains(route);
  }

  static CustomTransitionPage<void> _animatedPage(
    GoRouterState state,
    Widget child,
  ) {
    return CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: _routeTransitionDuration,
      reverseTransitionDuration: _routeReverseTransitionDuration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );

        final slide = Tween<Offset>(
          begin: const Offset(0.06, 0.0),
          end: Offset.zero,
        ).animate(curved);

        return FadeTransition(
          opacity: curved,
          child: SlideTransition(position: slide, child: child),
        );
      },
    );
  }

  static Future<String?> _getRestorableRoute() async {
    final lastRoute = await LastAppRouteHelper.getLastAppRoute();
    if (lastRoute == null || !_isRestorableRoute(lastRoute)) {
      if (lastRoute != null) {
        await LastAppRouteHelper.clearLastAppRoute();
      }
      return null;
    }
    return lastRoute;
  }

  static Future<bool> _restoreSessionIfPossible() async {
    if (_activeUser() != null) {
      return true;
    }

    if (_startupSessionRestoreAttempted && kDebugMode) {
      // If we already tried restoring and still have no user, 
      // don't keep blocking redirects with async calls.
      return false;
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

    final refreshToken = SupabaseService.auth.currentSession?.refreshToken;
    if (refreshToken != null && refreshToken.trim().isNotEmpty) {
      try {
        await SupabaseService.auth.refreshSession();
      } catch (_) {}
    }

    return _activeUser() != null;
  }

  static bool _hasAuthRedirectPayload(Uri uri) {
    if (uri.queryParameters.containsKey('code') ||
        uri.queryParameters.containsKey('access_token') ||
        uri.queryParameters.containsKey('token_hash') ||
        uri.queryParameters.containsKey('type')) {
      return true;
    }

    if (uri.fragment.isEmpty) {
      return false;
    }

    try {
      final fragmentParams = Uri.splitQueryString(uri.fragment);
      return fragmentParams.containsKey('access_token') ||
          fragmentParams.containsKey('token_hash') ||
          fragmentParams.containsKey('type');
    } catch (_) {
      return uri.fragment.contains('access_token') ||
          uri.fragment.contains('token_hash') ||
          uri.fragment.contains('type=');
    }
  }

  static String? _resolveHostDeepLinkRoute(Uri uri) {
    final host = uri.host.trim().toLowerCase();
    if (host == 'wearables-setup') return AppRoutes.wearablesSetup;
    if (host == 'login-callback') return AppRoutes.loginCallback;
    return null;
  }

  static String _withQueryAndFragment(String route, Uri uri) {
    final query = uri.hasQuery ? '?${uri.query}' : '';
    final fragment = uri.fragment.isNotEmpty ? '#${uri.fragment}' : '';
    return '$route$query$fragment';
  }

  static Future<bool> _hasPendingSignupCredentials() async {
    try {
      final pendingEmail = await _secureStorage.read(key: _pendingEmailKey);
      final pendingPassword = await _secureStorage.read(
        key: _pendingPasswordKey,
      );

      return (pendingEmail?.trim().isNotEmpty ?? false) &&
          (pendingPassword?.isNotEmpty ?? false);
    } catch (_) {
      return false;
    }
  }

  static void _activateWearablesSetupAuthGrace() {
    _wearablesSetupAuthGraceUntil = DateTime.now().add(
      _wearablesSetupAuthGraceDuration,
    );
  }

  static bool _isWearablesSetupAuthGraceActive() {
    final until = _wearablesSetupAuthGraceUntil;
    if (until == null) {
      return false;
    }

    final active = DateTime.now().isBefore(until);
    if (!active) {
      _wearablesSetupAuthGraceUntil = null;
    }
    return active;
  }

  static final GoRouter router = GoRouter(
    initialLocation: '/',
    refreshListenable: _authRefresh,

    routes: [
      GoRoute(
        path: '/',
        redirect: (context, state) async {
          final hostRoute = _resolveHostDeepLinkRoute(state.uri);
          if (hostRoute != null) {
            return _withQueryAndFragment(hostRoute, state.uri);
          }

          if (AuthProvider.oauthInProgress) {
            return AppRoutes.loginCallback;
          }

          final isAuthenticated = await _restoreSessionIfPossible();
          if (isAuthenticated) {
            final lastAppRoute = await _getRestorableRoute();
            return lastAppRoute ?? AppRoutes.home;
          }

          final hasPendingSignupCredentials =
              await _hasPendingSignupCredentials();
          if (hasPendingSignupCredentials && _hasAuthRedirectPayload(state.uri)) {
            _activateWearablesSetupAuthGrace();
            return AppRoutes.wearablesSetup;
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
        pageBuilder: (context, state) =>
            _animatedPage(state, const SplashScreen()),
      ),
      GoRoute(
        path: AppRoutes.language,
        pageBuilder: (context, state) =>
            _animatedPage(state, const LanguageSelectionScreen()),
      ),
      GoRoute(
        path: AppRoutes.loading,
        pageBuilder: (context, state) =>
            _animatedPage(state, const LoadingScreen()),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        pageBuilder: (context, state) =>
            _animatedPage(state, const OnboardingScreen()),
      ),
      GoRoute(
        path: AppRoutes.signin,
        pageBuilder: (context, state) =>
            _animatedPage(state, const SignInScreen()),
      ),
      GoRoute(
        path: AppRoutes.relatives,
        pageBuilder: (context, state) =>
            _animatedPage(state, const RelativesScreen()),
      ),
      GoRoute(
        path: AppRoutes.signup,
        pageBuilder: (context, state) =>
            _animatedPage(state, const SignUpScreen()),
      ),
      GoRoute(
        path: AppRoutes.emailVerification,
        pageBuilder: (context, state) =>
            _animatedPage(state, const EmailVerificationScreen()),
      ),

      GoRoute(
        path: AppRoutes.loginCallback,
        pageBuilder: (context, state) =>
            _animatedPage(state, const AuthCallbackScreen()),
      ),

      GoRoute(
        path: AppRoutes.home,
        pageBuilder: (context, state) =>
            _animatedPage(state, const HomeScreen()),
      ),
      GoRoute(
        path: AppRoutes.exercise,
        pageBuilder: (context, state) =>
            _animatedPage(state, const ExerciseScreen()),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        pageBuilder: (context, state) =>
            _animatedPage(state, const ForgotPasswordScreen()),
      ),
      GoRoute(
        path: AppRoutes.checkYourEmail,
        pageBuilder: (context, state) {
          final email = state.uri.queryParameters[AppStrings.email] ?? '';
          return _animatedPage(state, CheckYourEmailScreen(email: email));
        },
      ),
      GoRoute(
        path: AppRoutes.updatePassword,
        pageBuilder: (context, state) =>
            _animatedPage(state, const UpdatePasswordScreen()),
      ),
      GoRoute(
        path: AppRoutes.profile,
        pageBuilder: (context, state) =>
            _animatedPage(state, const ProfileScreen()),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        pageBuilder: (context, state) =>
        _animatedPage(state, const NotificationScreen()),
      ),
      GoRoute(
        path: AppRoutes.plans,
        pageBuilder: (context, state) =>
            _animatedPage(state, const PlansScreen()),
      ),
      GoRoute(
        path: AppRoutes.wearables,
        pageBuilder: (context, state) =>
            _animatedPage(state, const WearablesScreen()),
      ),
      GoRoute(
        path: AppRoutes.wearablesSetup,
        pageBuilder: (context, state) =>
            _animatedPage(state, const WearablesScreen(isSetupFlow: true)),
      ),
      GoRoute(
        path: AppRoutes.sensors,
        pageBuilder: (context, state) =>
            _animatedPage(state, const SensorsPage()),
      ),
      GoRoute(
        path: AppRoutes.samples,
        pageBuilder: (context, state) =>
            _animatedPage(state, const SamplesPage()),
      ),
      GoRoute(
        path: AppRoutes.stats,
        pageBuilder: (context, state) =>
            _animatedPage(state, const StatsPage()),
      ),
      GoRoute(
        path: AppRoutes.biomarkers,
        pageBuilder: (context, state) =>
            _animatedPage(state, const BiomarkersPage()),
      ),
      GoRoute(
        path: AppRoutes.scores,
        pageBuilder: (context, state) =>
            _animatedPage(state, const ScoresPage()),
      ),
      GoRoute(
        path: AppRoutes.webhooks,
        pageBuilder: (context, state) =>
            _animatedPage(state, const WebhooksScreen()),
      ),
      GoRoute(
        path: AppRoutes.demographics,
        pageBuilder: (context, state) =>
            _animatedPage(state, const DemographicsPage()),
      ),
      GoRoute(
        path: AppRoutes.sahhaProfileDemo,
        pageBuilder: (context, state) =>
            _animatedPage(state, const SahhaProfileDemoScreen()),
      ),
    ],

    redirect: (context, state) async {
      final currentPath = state.matchedLocation;
      final uri = state.uri;
      final hostRoute = _resolveHostDeepLinkRoute(uri);

      if (hostRoute != null && currentPath != hostRoute) {
        return _withQueryAndFragment(hostRoute, uri);
      }

      final isCustomWearablesSetupDeepLink =
          uri.scheme.toLowerCase() == 'afiawellness' &&
          uri.host.toLowerCase() == 'wearables-setup';

        final hasAuthPayload = _hasAuthRedirectPayload(uri);

      final hasPendingSignupCredentials =
          currentPath == AppRoutes.wearablesSetup ||
            currentPath == AppRoutes.signin
          ? await _hasPendingSignupCredentials()
          : false;

        if (hasPendingSignupCredentials &&
          (hasAuthPayload || isCustomWearablesSetupDeepLink)) {
        _activateWearablesSetupAuthGrace();
        }

      var user = _activeUser();
      var isAuthenticated = user != null;

      if (!isAuthenticated && currentPath != AppRoutes.loginCallback) {
        final restored = await _restoreSessionIfPossible();
        if (restored) {
          user = _activeUser();
          isAuthenticated = user != null;
        }
      }

      if (currentPath == AppRoutes.loginCallback ||
          currentPath == AppRoutes.loading ||
          (currentPath == AppRoutes.wearablesSetup &&
            (hasAuthPayload ||
              hasPendingSignupCredentials ||
              isCustomWearablesSetupDeepLink ||
              _isWearablesSetupAuthGraceActive()))) {
        return null;
      }

      if (!isAuthenticated &&
          currentPath == AppRoutes.signin &&
          hasPendingSignupCredentials &&
          _isWearablesSetupAuthGraceActive()) {
        return AppRoutes.wearablesSetup;
      }

      if (isAuthenticated && _isRestorableRoute(currentPath)) {
        await LastAppRouteHelper.setLastAppRoute(currentPath);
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
        _wearablesSetupAuthGraceUntil = null;
        final provider = (user!.appMetadata['provider']?.toString() ?? '')
            .toLowerCase();
        final isEmailProvider = provider.isEmpty || provider == 'email';
        final isVerified = user.emailConfirmedAt != null;
        final canProceedToSetup = !isEmailProvider || isVerified;

        if (isEmailProvider &&
            !isVerified &&
            currentPath != AppRoutes.emailVerification &&
            currentPath != AppRoutes.checkYourEmail) {
          return AppRoutes.emailVerification;
        }

        if (canProceedToSetup) {
          final setupComplete = await WearableSetupHelper.isSetupComplete(
            user.id,
            allowNativePermissionCheck: false,
          );

          if (!setupComplete && currentPath != AppRoutes.wearablesSetup) {
            return AppRoutes.wearablesSetup;
          }

          if (setupComplete && currentPath == AppRoutes.wearablesSetup) {
            final lastAppRoute = await _getRestorableRoute();
            return lastAppRoute ?? AppRoutes.home;
          }
        }
      }

      if (isAuthenticated && isAuthScreen) {
        final lastAppRoute = await _getRestorableRoute();
        return lastAppRoute ?? AppRoutes.home;
      }

      if (!isAuthenticated && !isPublicRoute) {
        if (AuthProvider.oauthInProgress) {
          return AppRoutes.loginCallback;
        }
        final lastAuthRoute = await LastAuthRouteHelper.getLastAuthRoute();
        if (lastAuthRoute == AppRoutes.signin) {
          return AppRoutes.signin;
        }
        if (lastAuthRoute == AppRoutes.signup) {
          await LastAuthRouteHelper.clearLastAuthRoute();
        }
        return seenLang ? AppRoutes.signin : AppRoutes.language;
      }

      return null;
    },
  );
}
