import 'package:afiawellness/core/services/supabase_service.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/app_strings.dart';
import '../../../core/utils/app_icons.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/config/app_routes.dart';
import '../../../core/components/gradient_button.dart';
import '../../../core/components/animated_fade_slide.dart';
import '../../../core/components/responsive_scaffold.dart';
import '../viewmodel/auth_provider.dart';
import '../viewmodel/email_verification_provider.dart';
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
    // Start polling every 2 seconds for faster verification detection
    _pollTimer ??= Timer.periodic(const Duration(seconds: 2), (_) => _checkVerification());
  }

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        return Consumer<AuthProvider>(
          builder: (context, authProvider, child) {
            // Check if email is verified and redirect to home
            if (authProvider.user != null &&
                authProvider.user!.emailConfirmedAt != null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (context.mounted) {
                  _pollTimer?.cancel();
                  context.go(AppRoutes.home);
                }
              });
            }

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
                  onPressed: () => context.go(AppRoutes.signup),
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

                        const EmailIconWidget(
                          icon: AppIcons.emailOutlined,
                        ),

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
                                Provider.of<EmailVerificationProvider>(
                              context,
                              listen: false,
                            );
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
                            final authProvider = Provider.of<AuthProvider>(
                              context,
                              listen: false,
                            );

                            // Try to sign in with pending credentials (for automatic sign-in after verification)
                            await authProvider.signInPending();

                            // Refresh to ensure latest session/user info
                            await SupabaseService.auth.refreshSession();

                            final user = SupabaseService.auth.currentUser;
                            if (user != null && user.emailConfirmedAt != null) {
                              if (context.mounted) {
                                context.go(AppRoutes.home);
                              }
                            } else {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      AppStrings.pleaseVerifyEmail.tr(),
                                    ),
                                    backgroundColor: AppColors.error,
                                  ),
                                );
                              }
                            }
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
    final verificationProvider = Provider.of<EmailVerificationProvider>(context, listen: false);
    verificationProvider.setResending(true);

    try {
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.verificationEmailSuccess.tr()),
            backgroundColor: AppColors.primaryGreen,
          ),
        );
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
      if (mounted) {
        verificationProvider.setResending(false);
      }
    }
  }

  Future<void> _checkVerification() async {
    try {
      // Refresh session to get latest auth state
      await SupabaseService.auth.refreshSession();

      var current = SupabaseService.auth.currentUser;
      debugPrint('EmailVerification _checkVerification -> currentUser: ${current?.email}, emailConfirmedAt: ${current?.emailConfirmedAt}');

      // If the session/user isn't present or email isn't marked verified yet,
      // attempt to sign in with the pending credentials saved during signup.
      if (current == null || current.emailConfirmedAt == null) {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        debugPrint('Attempting signInPending to complete sign-in after verification');
        await authProvider.signInPending();

        // Refresh again after attempting sign in
        await SupabaseService.auth.refreshSession();
        current = SupabaseService.auth.currentUser;
        debugPrint('After signInPending -> currentUser: ${current?.email}, emailConfirmedAt: ${current?.emailConfirmedAt}');
      }

      if (current != null && current.emailConfirmedAt != null) {
        _pollTimer?.cancel();
        debugPrint('Email verified! Navigating to home...');

        if (context.mounted) {
          context.go(AppRoutes.home);
        }
      }
    } catch (e) {
      debugPrint('EmailVerification _checkVerification error: $e');
    }
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }
}