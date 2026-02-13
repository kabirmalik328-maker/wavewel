import 'package:afiawellness/core/components/animated_fade_slide.dart';
import 'package:afiawellness/core/components/custom_text_field.dart';
import 'package:afiawellness/core/components/gradient_button.dart';
import 'package:afiawellness/core/components/responsive_scaffold.dart';
import 'package:afiawellness/core/config/app_routes.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_images.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

import '../viewmodel/auth_provider.dart';
import 'widgets/app_logo_widget.dart';
import 'widgets/auth_header_widget.dart';
import 'widgets/back_button_widget.dart';

/// ✅ NOTE:
/// - Theme/layout bilkul ForgotPassword jaisi rakhi gayi hai
/// - Social login buttons remove kar diye (Forgot password screen par usually nahi hotay)
/// - Only reset-link flow + back to signin
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {Color? bgColor}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: bgColor ?? AppColors.error,
      ),
    );
  }

  Future<void> _onResetPressed() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final authProvider = context.read<AuthProvider>();
    final email = _emailController.text.trim();

    final ok = await authProvider.sendPasswordResetEmail(email);

    if (!context.mounted) return;

    if (ok) {
      // Navigate to Check Your Email screen
      context.push('${AppRoutes.checkYourEmail}?email=$email');
    } else {
      _showSnackBar(
        authProvider.errorMessage ?? AppStrings.failed.tr(),
        bgColor: AppColors.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return OrientationBuilder(
      builder: (context, orientation) {
        return SafeArea(
          child: ResponsiveScaffold(
            backgroundColor: AppColors.backgroundColor,
            body: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: 24.h),

                  Align(
                    alignment: Alignment.centerLeft,
                    child: BackButtonWidget(
                      text: AppStrings.backToSignIn,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                  ),
                                              SizedBox(height: 140.h),


                  Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: 360.w),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            height: 71.61.h,
                            width: 96.w,
                            padding: EdgeInsets.all(6.w),
                            child: SvgPicture.asset(
                              AppImages.logo,
                              fit: BoxFit.contain,
                              color: AppColors.primaryGreen,
                            ),
                          ),

                          SizedBox(height: 32.h),

                          AuthHeaderWidget(
                            title: AppStrings.forgotPassword,
                            subtitle: AppStrings.enterYourEmailToResetPassword,
                          ),

                          SizedBox(height: 32.h),

                          Form(
                            key: _formKey,
                            child: Column(
                              children: [
                                CustomTextField(
                                  label: AppStrings.emailAddress.tr(),
                                  hint: AppStrings.enterYourEmail.tr(),
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  prefixIcon: Padding(
                                    padding: EdgeInsets.all(14.w),
                                    child: SvgPicture.asset(
                                      AppImages.email,
                                      width: 18.w,
                                      height: 18.h,
                                      colorFilter: const ColorFilter.mode(
                                        AppColors.textHint,
                                        BlendMode.srcIn,
                                      ),
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return AppStrings.pleaseEnterEmail.tr();
                                    }
                                    if (!value.contains('@')) {
                                      return AppStrings.pleaseEnterValidEmail
                                          .tr();
                                    }
                                    return null;
                                  },
                                ),

                                SizedBox(height: 24.h),

                                AppFadeSlide(
                                  delay: const Duration(milliseconds: 140),
                                  child: GradientButton(
                                    text: AppStrings.sendResetLink.tr(),
                                    isLoading: authProvider.isLoading,
                                    gradient: AppColors.signInGradient,
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.signInShadow
                                            .withOpacity(0.20),
                                        offset: Offset(0, 4.h),
                                        blurRadius: 6.r,
                                        spreadRadius: -4.r,
                                      ),
                                      BoxShadow(
                                        color: AppColors.signInShadow
                                            .withOpacity(0.20),
                                        offset: Offset(0, 10.h),
                                        blurRadius: 15.r,
                                        spreadRadius: -3.r,
                                      ),
                                    ],
                                    onPressed: () async {
                                      if (authProvider.isLoading) return;
                                      await _onResetPressed();
                                    },
                                  ),
                                ),

                                SizedBox(height: 24.h),

                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      AppStrings.rememberedYourPassword.tr(),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(),
                                      child: Text(
                                        AppStrings.signIn.tr(),
                                        style: AppTextStyles.link,
                                      ),
                                    ),
                                  ],
                                ),

                                SizedBox(height: 24.h),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
