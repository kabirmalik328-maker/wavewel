import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/config/app_routes.dart';
import '../../../core/services/supabase_service.dart';
import '../viewmodel/auth_provider.dart';

class AuthCallbackScreen extends StatefulWidget {
  const AuthCallbackScreen({super.key});

  @override
  State<AuthCallbackScreen> createState() => _AuthCallbackScreenState();
}

class _AuthCallbackScreenState extends State<AuthCallbackScreen> {
  bool _started = false;
  bool _done = false; // guard to ensure callback handled only once

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _handle();
  }

  Future<void> _handle() async {
    if (_done) return; // already handled
    _done = true;

    try {
      final uri = GoRouterState.of(context).uri;

      if (kDebugMode) {
        debugPrint('🔗 AuthCallback URI: $uri');
      }

      // Check if this is a real OAuth/deeplink callback (has a code or token)
      // or if we were navigated here programmatically as a loading screen.
      final hasCode = uri.queryParameters.containsKey('code');
      final hasToken =
          uri.queryParameters.containsKey('access_token') ||
          uri.fragment.contains('access_token');

      if (hasCode || hasToken) {
        // ── Real deep-link callback: exchange the code for a session ──────────
        try {
          await SupabaseService.client.auth.getSessionFromUrl(uri);
        } catch (e) {
          // Ignore common 'invalid flow state' errors when the callback is delivered twice
          if (kDebugMode) {
            debugPrint('🔗 getSessionFromUrl error (ignored): $e');
          }
        }

        // Give supabase a moment to settle and fire auth listeners
        await Future.delayed(const Duration(milliseconds: 800));
      } else {
        // ── Programmatic navigation (loading screen) ────────────────────────
        // We were pushed here by _launchOAuth BEFORE the browser returned.
        // Just wait for Supabase to fire the signedIn event (up to 20s).
        if (kDebugMode) {
          debugPrint('🔗 No code in URL — waiting for OAuth to complete…');
        }
        final authProvider = context.read<AuthProvider>();
        final signedIn = await authProvider.waitForSignedInUser(
          timeout: const Duration(seconds: 20),
        );
        if (!mounted) return;

        if (signedIn) {
          if (kDebugMode) debugPrint('🔗 OAuth complete (polled) → home');
          context.go(AppRoutes.home);
        } else {
          if (kDebugMode) debugPrint('🔗 OAuth timed out → signin');
          context.go(AppRoutes.signin);
        }
        return;
      }

      if (!mounted) return;

      // If getSessionFromUrl didn't create a session (common for email-verify links),
      // try pending sign-in using stored credentials (email/password signup flow).
      final authProvider = context.read<AuthProvider>();
      var user = SupabaseService.auth.currentUser;
      if (user == null) {
        try {
          if (kDebugMode) {
            debugPrint('🔗 No session from URL — attempting signInPending');
          }
          await authProvider.signInPending();
          // give GoTrue a moment to refresh
          try {
            await SupabaseService.auth.refreshSession();
          } catch (_) {}
          user = SupabaseService.auth.currentUser;
        } catch (e) {
          if (kDebugMode) debugPrint('🔗 signInPending failed: $e');
        }
      }

      // Check if password recovery event was fired
      if (authProvider.isPasswordRecovery) {
        if (kDebugMode) {
          debugPrint('🔗 Password recovery detected → Update Password screen');
        }
        authProvider.clearPasswordRecoveryFlag();
        context.push(AppRoutes.updatePassword);
        return;
      }

      if (kDebugMode) {
        debugPrint(
          '🔗 User: ${user?.email}, navigating to ${user != null ? "HOME" : "SIGNIN"}',
        );
      }

      context.go(user != null ? AppRoutes.home : AppRoutes.signin);
    } catch (e) {
      if (kDebugMode) debugPrint('🔗 AuthCallback error: $e');
      if (!mounted) return;
      context.go(AppRoutes.signin);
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
