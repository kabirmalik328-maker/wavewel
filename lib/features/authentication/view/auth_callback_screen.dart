import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/app_routes.dart';
import '../../../core/services/supabase_service.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_strings.dart';
import '../viewmodel/auth_provider.dart';
import '../../../core/components/animated_fade_slide.dart';

class AuthCallbackScreen extends StatefulWidget {
  const AuthCallbackScreen({super.key});

  @override
  State<AuthCallbackScreen> createState() => _AuthCallbackScreenState();
}

class _AuthCallbackScreenState extends State<AuthCallbackScreen> {
  @override
  void initState() {
    super.initState();
    _handleCallback();
  }

  Future<void> _handleCallback() async {
    try {
      await SupabaseService.auth.refreshSession();
    } catch (_) {
      // Ignore refresh failures and keep checking auth state below.
    }

    var user = SupabaseService.auth.currentUser;
    if (user == null || user.emailConfirmedAt == null) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.signInPending();
      try {
        await SupabaseService.auth.refreshSession();
      } catch (_) {
        // Ignore refresh failures.
      }
      user = SupabaseService.auth.currentUser;
    }

    final String target;
    if (user != null && user.emailConfirmedAt != null) {
      target = AppRoutes.home;
    } else if (user != null) {
      target = AppRoutes.emailVerification;
    } else {
      target = AppRoutes.signin;
    }

    if (mounted) {
      context.go(target);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: Center(
          child: AppFadeSlide(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(
                  color: AppColors.primaryGreen,
                ),
                SizedBox(height: 16.h),
                Text(
                  AppStrings.loading.tr(),
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
