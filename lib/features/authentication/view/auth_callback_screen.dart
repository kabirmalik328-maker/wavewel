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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _handle();
  }

  Future<void> _handle() async {
    try {
      final uri = GoRouterState.of(context).uri;
      
      if (kDebugMode) {
        debugPrint('🔗 AuthCallback URI: $uri');
      }
      
      // Process the session from URL (works for both OAuth and password recovery)
      try {
        await SupabaseService.client.auth.getSessionFromUrl(uri);
      } catch (e) {
        if (kDebugMode) {
          debugPrint('🔗 getSessionFromUrl error: $e');
        }
      }
      
      // Wait for auth listener to process events (especially passwordRecovery)
      await Future.delayed(const Duration(milliseconds: 1000));
      
      if (!mounted) return;
      
      // Check if password recovery event was fired
      final authProvider = context.read<AuthProvider>();
      if (authProvider.isPasswordRecovery) {
        if (kDebugMode) {
          debugPrint('🔗 Password recovery detected → Update Password screen');
        }
        authProvider.clearPasswordRecoveryFlag();
        context.push(AppRoutes.updatePassword);
        return;
      }

      // Regular OAuth login - navigate based on auth state
      final user = SupabaseService.auth.currentUser;
      
      if (kDebugMode) {
        debugPrint('🔗 User: ${user?.email}, navigating to ${user != null ? "HOME" : "SIGNIN"}');
      }
      
      context.push(user != null ? AppRoutes.home : AppRoutes.signin);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('🔗 AuthCallback error: $e');
      }
      if (!mounted) return;
      context.push(AppRoutes.signin);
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
