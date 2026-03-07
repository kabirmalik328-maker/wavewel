import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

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
  bool _isProcessing = false;
  bool _navigated = false;
  String _status = 'Processing authentication...';
  Timer? _timeoutTimer;
  Timer? _delayedNavigationTimer;

  @override
  void initState() {
    super.initState();
    // Add small delay to let router settle before handling callback
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted && !_navigated) {
        _handleCallback();
      }
    });
    
    // Add timeout to prevent infinite loading
    _timeoutTimer = Timer(const Duration(seconds: 20), () {
      if (mounted && !_navigated) {
        if (kDebugMode) debugPrint('AUTH_TRACE: Callback timeout - forcing navigation');
        _navigated = true;
        AuthProvider.oauthInProgress = false;
        
        // Check if user is authenticated before deciding where to go
        final isAuth = SupabaseService.currentUser != null;
        if (isAuth) {
          context.go(AppRoutes.home);
        } else {
          context.go(AppRoutes.signin);
        }
      }
    });
  }

  @override
  void dispose() {
    _timeoutTimer?.cancel();
    _delayedNavigationTimer?.cancel();
    super.dispose();
  }

  void _setStatus(String value) {
    if (!mounted) return;
    setState(() => _status = value);
    if (kDebugMode) debugPrint('AUTH_TRACE: $_status');
  }

  void _navigateAfterDelay(String route, {Duration delay = const Duration(milliseconds: 500)}) {
    if (_navigated) return;
    
    _delayedNavigationTimer?.cancel();
    _delayedNavigationTimer = Timer(delay, () {
      if (mounted && !_navigated) {
        _navigated = true;
        if (kDebugMode) debugPrint('AUTH_TRACE: Navigating to $route');
        context.go(route);
      }
    });
  }

  Future<void> _handleCallback() async {
    // Prevent multiple processing attempts
    if (_isProcessing || _navigated) return;
    _isProcessing = true;

    try {
      _setStatus('Processing authentication...');
      
      // Get the current URI from GoRouter
      final uri = GoRouterState.of(context).uri;
      if (kDebugMode) {
        debugPrint('AUTH_TRACE: Callback URI: $uri');
        debugPrint('AUTH_TRACE: Query params: ${uri.queryParameters}');
        debugPrint('AUTH_TRACE: Fragment: ${uri.fragment}');
      }

      final authProvider = context.read<AuthProvider>();
      
      // Load any pending credentials
      await authProvider.ensurePendingCredentialsLoaded();

      // Check if this is an OAuth callback (has code or token)
      final hasCode = uri.queryParameters.containsKey('code');
      final hasToken = uri.queryParameters.containsKey('access_token') || 
                       uri.fragment.contains('access_token');
      final errorCode = uri.queryParameters['error'];
      final errorDescription = uri.queryParameters['error_description'];
      
      // Check if this is email verification
      final type = uri.queryParameters['type'] ?? 
                   (uri.fragment.isNotEmpty && uri.fragment.contains('type=') 
                     ? Uri.parse('?${uri.fragment}').queryParameters['type']
                     : null);
      final isEmailVerification = type == 'signup' || 
                                  (hasCode && authProvider.pendingEmail != null);

      if (kDebugMode) {
        debugPrint('AUTH_TRACE: hasCode=$hasCode');
        debugPrint('AUTH_TRACE: hasToken=$hasToken');
        debugPrint('AUTH_TRACE: type=$type');
        debugPrint('AUTH_TRACE: isEmailVerification=$isEmailVerification');
        debugPrint('AUTH_TRACE: error=$errorCode');
        debugPrint('AUTH_TRACE: oauthInProgress=${AuthProvider.oauthInProgress}');
      }

      // Handle OAuth errors
      if (errorCode != null) {
        if (kDebugMode) {
          debugPrint('AUTH_TRACE: OAuth error: $errorCode - $errorDescription');
        }
        AuthProvider.oauthInProgress = false;
        authProvider.clearOAuthIntent();
        _navigateAfterDelay(AppRoutes.signin);
        return;
      }

      // If this is a password recovery flow
      if (authProvider.isPasswordRecovery || type == 'recovery') {
        _setStatus('Redirecting to password update...');
        authProvider.clearPasswordRecoveryFlag();
        AuthProvider.oauthInProgress = false;
        _navigateAfterDelay(AppRoutes.updatePassword);
        return;
      }

      // Process the session from URL if we have a code or token
      if (hasCode || hasToken) {
        _setStatus('Finalizing sign in...');
        
        try {
          // Let Supabase handle the callback
          final response = await SupabaseService.client.auth.getSessionFromUrl(uri);
          
          if (kDebugMode) {
            debugPrint('AUTH_TRACE: getSessionFromUrl response - session: ${response.session != null}, user: ${response.session?.user.email}');
          }
          
          // Session established successfully
          if (response.session != null) {
            // For email verification, clear pending credentials
            if (isEmailVerification) {
              await authProvider.clearPendingCredentials();
            }
          }
        } catch (e) {
          if (kDebugMode) debugPrint('AUTH_TRACE: getSessionFromUrl error: $e');
          
          // If this is email verification and getSessionFromUrl failed,
          // try signing in with pending credentials
          if (isEmailVerification && authProvider.pendingEmail != null) {
            _setStatus('Signing in...');
            final signedIn = await authProvider.signInPending();
            if (kDebugMode) debugPrint('AUTH_TRACE: signInPending result: $signedIn');
          }
        }
      }

      // Wait for authentication to complete
      _setStatus('Verifying authentication...');
      
      // Give the auth state change listener time to update
      await Future.delayed(const Duration(milliseconds: 800));
      
      // Check if user is authenticated
      var user = SupabaseService.currentUser;
      
      // If not authenticated yet, wait a bit longer
      if (user == null) {
        final success = await authProvider.waitForSignedInUser(
          timeout: const Duration(seconds: 8),
        );
        user = SupabaseService.currentUser;
        
        if (kDebugMode) {
          debugPrint('AUTH_TRACE: waitForSignedInUser result: $success, user: ${user?.email}');
        }
      }

      if (!mounted || _navigated) return;

      // Clear OAuth flags
      AuthProvider.oauthInProgress = false;
      authProvider.clearOAuthIntent();

      if (user != null) {
        _setStatus('Success! Redirecting...');
        
        // Clear last auth route
        await LastAuthRouteHelper.clearLastAuthRoute();
        
        // Navigate to home with delay to show success message
        _navigateAfterDelay(AppRoutes.home, delay: const Duration(milliseconds: 800));
      } else {
        _setStatus('Authentication incomplete');
        if (kDebugMode) debugPrint('AUTH_TRACE: No user found after processing');
        _navigateAfterDelay(AppRoutes.signin, delay: const Duration(milliseconds: 500));
      }
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('AUTH_TRACE: Error in callback: $e');
        debugPrint('AUTH_TRACE: Stack trace: $st');
      }
      
      AuthProvider.oauthInProgress = false;
      
      if (!mounted || _navigated) return;
      
      _navigateAfterDelay(AppRoutes.signin, delay: const Duration(milliseconds: 500));
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // Prevent back button during processing
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Simple, reliable loading indicator
                const SizedBox(
                  width: 48,
                  height: 48,
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                    strokeWidth: 3,
                  ),
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    _status,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}