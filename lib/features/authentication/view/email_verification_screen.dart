import 'dart:async';

import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:afiawellness/core/services/sahha_service.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/components/animated_fade_slide.dart';
import '../../../core/components/gradient_button.dart';
import '../../../core/components/responsive_scaffold.dart';
import '../../../core/config/app_routes.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_icons.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/utils/app_strings.dart';
import '../../../core/utils/app_text_styles.dart';
import '../viewmodel/auth_provider.dart';
import '../viewmodel/email_verification_provider.dart';
import '../../../core/utils/last_auth_route_helper.dart';
import 'widgets/email_icon_widget.dart';

class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({super.key});

  @override
  State<EmailVerificationScreen> createState() => _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  StreamSubscription? _authSub;

  @override
  void initState() {
    super.initState();
    // Listen for auth state changes — fires when deep link establishes session
    _authSub = SupabaseService.auth.onAuthStateChange.listen((data) {
      final user = data.session?.user;
      if (user != null && user.emailConfirmedAt != null && mounted) {
        _authSub?.cancel();
        _navigateToHome();
      }
    });
  }

  void _navigateToHome() {
    LastAuthRouteHelper.clearLastAuthRoute();
    if (mounted) context.go(AppRoutes.home);
    _triggerSahhaFetch();
  }

  void _triggerSahhaFetch() {
    Future.delayed(const Duration(milliseconds: 1000), () async {
      try {
        final now = DateTime.now();
        final start = now.subtract(const Duration(days: 7));
        String fmt(DateTime d) =>
            '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
        await SahhaService.fetchAndSaveAll(
          startDate: fmt(start),
          endDate: fmt(now),
        );
        if (kDebugMode) debugPrint('✅ Auto-fetch completed after email verification');
      } catch (e) {
        if (kDebugMode) debugPrint('Auto-fetch failed (non-critical): $e');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        return Consumer<AuthProvider>(
          builder: (context, authProvider, child) {
            return ResponsiveScaffold(
              backgroundColor: AppColors.backgroundColor,
              appBar: AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                leading: IconButton(
                  icon: Icon(
                    AppIcons.arrowBack,
                    color: AppColors.textPrimary,
                    size: 24.sp,
                  ),
                  onPressed: () => context.push(AppRoutes.signup),
                ),
              ),
              body: SafeArea(
                child: SingleChildScrollView(
                  padding: AppResponsive.getResponsivePadding(context),
                  child: AppFadeSlide(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(
                          height: AppResponsive.getResponsiveHeight(
                            context,
                            40.h,
                          ),
                        ),
                        const EmailIconWidget(icon: AppIcons.emailOutlined),
                        SizedBox(height: 32.h),

                        Text(
                          AppStrings.checkYourEmail.tr(),
                          style: AppTextStyles.heading2,
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 16.h),

                        Text(
                          AppStrings.verificationEmailSent.tr(),
                          style: AppTextStyles.bodyLarge,
                          textAlign: TextAlign.center,
                        ),

                        SizedBox(height: 48.h),

                        TextButton(
                          onPressed: () {
                            final verificationProvider =
                                context.read<EmailVerificationProvider>();
                            if (!verificationProvider.isResending) {
                              _resendVerificationEmail();
                            }
                          },
                          child: Consumer<EmailVerificationProvider>(
                            builder: (context, verificationProvider, child) {
                              return Text(
                                verificationProvider.isResending
                                    ? AppStrings.sending.tr()
                                    : '${AppStrings.didntReceiveEmail.tr()} ${AppStrings.resendEmail.tr()}',
                                style: AppTextStyles.link,
                                textAlign: TextAlign.center,
                              );
                            },
                          ),
                        ),

                        SizedBox(height: 48.h),

                        GradientButton(
                          text: AppStrings.emailVerified.tr(),
                          isLoading: authProvider.isLoading,
                          onPressed: () async {
                            await _checkVerification(forceSnackIfNotVerified: true);
                          },
                          icon: Icon(
                            AppIcons.checkCircle,
                            color: AppColors.white,
                            size: 20.sp,
                          ),
                        ),

                        SizedBox(height: 24.h),

                        Text(
                          AppStrings.emailVerificationNote.tr(),
                          style: AppTextStyles.bodySmall,
                          textAlign: TextAlign.center,
                        ),

                        SizedBox(height: 32.h),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _resendVerificationEmail() async {
    final verificationProvider =
        Provider.of<EmailVerificationProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    verificationProvider.setResending(true);

    try {
      final email = SupabaseService.auth.currentUser?.email ??
          authProvider.user?.email ??
          authProvider.pendingEmail;

      if (email == null || email.trim().isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppStrings.verificationEmailFailed.tr()),
              backgroundColor: AppColors.error,
            ),
          );
        }
        return;
      }

      final ok = await authProvider.resendSignupVerification(email);
      if (ok) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppStrings.verificationEmailSuccess.tr()),
              backgroundColor: AppColors.primaryGreen,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppStrings.verificationEmailFailed.tr()),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.verificationEmailFailed.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) verificationProvider.setResending(false);
    }
  }

  
  
  
  Future<void> _checkVerification({bool forceSnackIfNotVerified = false}) async {
    try {
      // Check current user directly — do NOT call refreshSession() (throws when no session exists)
      var current = SupabaseService.auth.currentUser;

      if (current == null || current.emailConfirmedAt == null) {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        if (authProvider.pendingEmail != null && authProvider.pendingPassword != null) {
          await authProvider.signInPending();
          current = SupabaseService.auth.currentUser;
        }
      }

      if (current != null && current.emailConfirmedAt != null) {
        _authSub?.cancel();
        if (!mounted) return;
        if (kDebugMode) debugPrint('✅ Email verified! Navigating to home...');
        _navigateToHome();
        return;
      }

      if (forceSnackIfNotVerified && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.pleaseVerifyEmail.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      if (kDebugMode) debugPrint('_checkVerification error: $e');
      if (forceSnackIfNotVerified && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.pleaseVerifyEmail.tr()),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
