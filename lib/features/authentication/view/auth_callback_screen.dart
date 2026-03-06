import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/app_routes.dart';
import '../../../core/services/supabase_service.dart';
import '../../../core/utils/last_auth_route_helper.dart';
import '../viewmodel/auth_provider.dart';

class AuthCallbackScreen extends StatefulWidget {
  const AuthCallbackScreen({super.key});

  @override
  State<AuthCallbackScreen> createState() => _AuthCallbackScreenState();
}

class _AuthCallbackScreenState extends State<AuthCallbackScreen> {
  bool _started = false;
  bool _navigated = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _handle();
  }

  void _goHome() {
    if (_navigated || !mounted) return;
    _navigated = true;
    AuthProvider.oauthInProgress = false; // Ensure flag is reset
    LastAuthRouteHelper.clearLastAuthRoute();
    if (kDebugMode) debugPrint('🔗 → HOME');
    // Small delay to allow auth state to propagate before navigation
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) {
        context.go(AppRoutes.home);
      }
    });
  }

  void _goSignin() {
    if (_navigated || !mounted) return;
    _navigated = true;
    if (kDebugMode) debugPrint('🔗 → SIGNIN');
    context.go(AppRoutes.signin);
  }

  Future<void> _handle() async {
    try {
      final uri = GoRouterState.of(context).uri;
      if (kDebugMode) debugPrint('🔗 AuthCallback URI: $uri');

      final authProvider = context.read<AuthProvider>();
      
      // Ensure pending credentials are loaded
      await authProvider.ensurePendingCredentialsLoaded();

      // Password recovery takes priority
      if (authProvider.isPasswordRecovery) {
        if (_navigated || !mounted) return;
        _navigated = true;
        AuthProvider.oauthInProgress = false; // Reset flag
        authProvider.clearPasswordRecoveryFlag();
        context.push(AppRoutes.updatePassword);
        return;
      }

      final hasCode = uri.queryParameters.containsKey('code');
      final hasToken =
          uri.queryParameters.containsKey('access_token') ||
          uri.fragment.contains('access_token');

      // Detect email verification: PKCE has no type param; treat any callback
      // with pending email credentials as email verification (not OAuth).
      final hasPendingEmail = authProvider.pendingEmail != null;
      final isEmailVerificationCallback =
          uri.queryParameters['type'] == 'signup' ||
          uri.fragment.contains('type=signup') ||
          (hasCode && hasPendingEmail); // PKCE email callback has code + pending creds

      if (kDebugMode) {
        debugPrint('🔗 AuthCallback URI: $uri');
        debugPrint(
          '🔗 hasCode=$hasCode hasToken=$hasToken '
          'isEmailVerification=$isEmailVerificationCallback '
          'pendingEmail=$hasPendingEmail',
        );
      }

      // Reset OAuth flag for email verification to prevent Google auth trigger
      if (isEmailVerificationCallback) {
        AuthProvider.oauthInProgress = false;
        if (kDebugMode) debugPrint('🔗 Email verification detected → reset oauthInProgress');
      }

      if (hasCode || hasToken) {
        // ── Code / token present: exchange for session ──
        // Subscribe to auth state BEFORE calling getSessionFromUrl so we
        // don't miss the signedIn event that fires during code exchange.
        final completer = Completer<User?>();
        late StreamSubscription sub;
        sub = SupabaseService.auth.onAuthStateChange.listen((data) {
          final u = data.session?.user;
          final event = data.event;
          if (kDebugMode) {
            debugPrint('🔗 Auth event in callback: $event, user: ${u?.email}');
          }
          if (!completer.isCompleted && u != null) {
            completer.complete(u);
            sub.cancel();
          }
        });

        // Try PKCE / implicit token exchange
        try {
          if (kDebugMode) debugPrint('🔗 Starting getSessionFromUrl...');
          await SupabaseService.client.auth.getSessionFromUrl(uri);
          if (kDebugMode) debugPrint('🔗 getSessionFromUrl completed');
        } catch (e) {
          if (kDebugMode) debugPrint('🔗 getSessionFromUrl error: $e');
          // Fallback: email is now confirmed, try signing in with stored creds
          if (isEmailVerificationCallback) {
            if (kDebugMode) debugPrint('🔗 Trying signInPending fallback...');
            try {
              await authProvider.signInPending();
            } catch (fallbackError) {
              if (kDebugMode) debugPrint('🔗 signInPending failed: $fallbackError');
            }
          }
        }

        // Wait for auth state (up to 10 seconds) rather than a fixed delay
        User? user;
        try {
          if (kDebugMode) debugPrint('🔗 Waiting for auth state change...');
          user = await completer.future.timeout(const Duration(seconds: 10));
          if (kDebugMode) debugPrint('🔗 User received: ${user?.email}');
        } catch (timeoutError) {
          if (kDebugMode) debugPrint('🔗 Timeout waiting for auth state');
          sub.cancel();
          user = SupabaseService.auth.currentUser;
          if (kDebugMode) debugPrint('🔗 Current user fallback: ${user?.email}');
        }

        if (!mounted) return;

        // Password recovery from code exchange
        if (authProvider.isPasswordRecovery) {
          _navigated = true;
          AuthProvider.oauthInProgress = false; // Reset flag
          authProvider.clearPasswordRecoveryFlag();
          context.push(AppRoutes.updatePassword);
          return;
        }

        if (user != null) {
          AuthProvider.oauthInProgress = false; // Reset flag
          if (kDebugMode) debugPrint('🔗 User authenticated → navigating to home');
          
          // Clear pending credentials after successful email verification
          if (isEmailVerificationCallback) {
            await authProvider.clearPendingCredentials();
          }
          
          _goHome();
        } else if (isEmailVerificationCallback) {
          // Email was verified — pending signIn should work now
          if (kDebugMode) debugPrint('🔗 Email verification but no user, trying signInPending...');
          try {
            final success = await authProvider.signInPending();
            if (kDebugMode) debugPrint('🔗 signInPending result: $success');
          } catch (e) {
            if (kDebugMode) debugPrint('🔗 signInPending error: $e');
          }
          
          // Check one more time after signInPending
          final finalUser = SupabaseService.auth.currentUser;
          if (finalUser != null) {
            AuthProvider.oauthInProgress = false; // Reset flag
            await authProvider.clearPendingCredentials(); // Clear after successful login
            if (kDebugMode) debugPrint('🔗 User authenticated after signInPending → home');
            _goHome();
          } else {
            AuthProvider.oauthInProgress = false; // Reset flag before signin redirect
            if (kDebugMode) debugPrint('🔗 Email verification complete but signin failed → to signin');
            _goSignin();
          }
        } else {
          AuthProvider.oauthInProgress = false; // Reset flag
          if (kDebugMode) debugPrint('🔗 No user and not email verification → to signin');
          _goSignin();
        }
      } else {
        // ── No code / token — OAuth browser flow (Google/Apple) ──
        // oauthInProgress is true; wait for signedIn event.
        if (kDebugMode) debugPrint('🔗 No code — waiting for OAuth signedIn…');
        final signedIn = await authProvider.waitForSignedInUser(
          timeout: const Duration(seconds: 25),
        );
        if (!mounted) return;
        
        AuthProvider.oauthInProgress = false; // Reset flag
        if (signedIn) {
          if (kDebugMode) debugPrint('🔗 OAuth successful → home');
          _goHome();
        } else {
          if (kDebugMode) debugPrint('🔗 OAuth failed → signin');
          _goSignin();
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint('🔗 AuthCallback error: $e');
      AuthProvider.oauthInProgress = false; // Reset flag on error
      _goSignin();
    }
  }

  @override
  Widget build(BuildContext context) {
    return const SafeArea(
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Center(child: CircularProgressIndicator(color: Colors.green)),
      ),
    );
  }
}
