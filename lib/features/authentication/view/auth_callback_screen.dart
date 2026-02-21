import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/config/app_routes.dart';
import '../../../core/services/supabase_service.dart';
import '../../../core/utils/app_colors.dart';
import '../viewmodel/auth_provider.dart';
import 'package:afiawellness/core/utils/app_strings.dart';

class AuthCallbackScreen extends StatefulWidget {
  const AuthCallbackScreen({super.key});

  @override
  State<AuthCallbackScreen> createState() => _AuthCallbackScreenState();
}

class _AuthCallbackScreenState extends State<AuthCallbackScreen> {
  bool _started = false;
  bool _done = false; 

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _handle();
  }

  Future<void> _handle() async {
    if (_done) return; 
    _done = true;

    try {
      final uri = GoRouterState.of(context).uri;
      
      if (kDebugMode) {
        debugPrint('🔗 AuthCallback URI: $uri');
      }
      
      
      try {
        await SupabaseService.client.auth.getSessionFromUrl(uri);
      } catch (e) {
        
        if (kDebugMode) {
          debugPrint('🔗 getSessionFromUrl error (ignored): $e');
        }
      }

      
      await Future.delayed(const Duration(milliseconds: 1000));

      if (!mounted) return;

      
      
      final authProvider = context.read<AuthProvider>();
      var user = SupabaseService.auth.currentUser;
      if (user == null) {
        try {
          if (kDebugMode) debugPrint('🔗 No session from URL — attempting signInPending');
          await authProvider.signInPending();
          
          await SupabaseService.auth.refreshSession();
          user = SupabaseService.auth.currentUser;
        } catch (e) {
          if (kDebugMode) debugPrint('🔗 signInPending failed: $e');
        }
      }

      
      if (authProvider.isPasswordRecovery) {
        if (kDebugMode) {
          debugPrint('🔗 Password recovery detected → Update Password screen');
        }
        authProvider.clearPasswordRecoveryFlag();
        context.push(AppRoutes.updatePassword);
        return;
      }

      if (kDebugMode) {
        debugPrint('🔗 User: ${user?.email}, navigating to ${user != null ? AppStrings.home.tr() : "SIGNIN"}');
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
        backgroundColor: AppColors.white,
        body: Center(child: CircularProgressIndicator(color: AppColors.primaryGreen)),
      ),
    );
  }
}
