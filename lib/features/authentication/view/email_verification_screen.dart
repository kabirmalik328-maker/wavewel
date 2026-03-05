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
  Timer? _pollTimer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _pollTimer ??= Timer.periodic(
      const Duration(seconds: 2),
      (_) => _checkVerification(),
    );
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
                                    : '${AppStrings.didntReceiveEmail.tr()}{AppStrings.resendEmail.tr()}',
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
      await SupabaseService.auth.refreshSession();

      var current = SupabaseService.auth.currentUser;
      debugPrint(
        'EmailVerification _checkVerification -> currentUser:{current?.email}, emailConfirmedAt:{current?.emailConfirmedAt}',
      );

      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      
      if (current == null || current.emailConfirmedAt == null) {
        debugPrint('Attempting signInPending...');
        await authProvider.signInPending();

        await SupabaseService.auth.refreshSession();
        current = SupabaseService.auth.currentUser;
        debugPrint(
          'After signInPending -> currentUser:{current?.email}, emailConfirmedAt:{current?.emailConfirmedAt}',
        );
      }

      
      if (current != null && current.emailConfirmedAt != null) {
        _pollTimer?.cancel();
        if (!mounted) return;
        await LastAuthRouteHelper.clearLastAuthRoute();
        
        // Navigate directly to home (skip loading screen to avoid redirect loops)
        if (kDebugMode) {
          debugPrint('✅ Email verified! Navigating directly to home...');
        }
        
        if (mounted) {
          context.go(AppRoutes.home);
        }
        
        // Auto-fetch Sahha data in background after navigation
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
            
            if (kDebugMode) {
              debugPrint('✅ Auto-fetch completed after email verification');
            }
          } catch (e) {
            if (kDebugMode) {
              debugPrint('Auto-fetch failed (non-critical): $e');
            }
          }
        });
        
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
      debugPrint('EmailVerification _checkVerification error: $e');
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
    _pollTimer?.cancel();
    super.dispose();
  }
}
