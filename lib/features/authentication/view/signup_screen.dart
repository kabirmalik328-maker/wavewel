import 'package:afiawellness/core/utils/app_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/app_strings.dart';
import '../../../core/utils/app_icons.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/config/app_routes.dart';
import '../../../core/components/custom_text_field.dart';
import '../../../core/components/gradient_button.dart';
import '../../../core/components/social_button.dart';
import '../../../core/components/animated_fade_slide.dart';
import '../../../core/components/responsive_scaffold.dart';
import '../viewmodel/auth_provider.dart';
import 'widgets/app_logo_widget.dart';
import 'widgets/auth_header_widget.dart';
import 'widgets/back_button_widget.dart';
import 'widgets/auth_footer_widget.dart';
import 'widgets/terms_checkbox_widget.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    final String msg = message == AppStrings.pleaseSignUpFirst
        ? AppStrings.pleaseSignUpFirst.tr()
        : message == AppStrings.invalidLoginCredentials
            ? AppStrings.invalidLoginCredentials.tr()
            : message == AppStrings.pleaseVerifyEmail
                ? AppStrings.pleaseVerifyEmail.tr()
                : message;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    // ✅ Handle password recovery event
    if (authProvider.isPasswordRecovery) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          authProvider.clearPasswordRecoveryFlag();
          context.push(AppRoutes.updatePassword);
        }
      });
    }
    // ✅ Handle OAuth authentication
    else if (authProvider.isAuthenticated && authProvider.user != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.push(AppRoutes.home);
      });
    }

    return OrientationBuilder(
      builder: (context, orientation) {
        return SafeArea(
          child: ResponsiveScaffold(
            backgroundColor: AppColors.backgroundColor,
            body: SingleChildScrollView(
              padding: AppResponsive.getResponsivePadding(context),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 0.h),

                    BackButtonWidget(
                      text: AppStrings.backToSignIn,
                      onTap: () {
                        if (Navigator.of(context).canPop()) {
                          context.pop();
                        } else {
                          context.push(AppRoutes.signin);
                        }
                      },
                    ),

                    SizedBox(height: 32.h),

                    AppFadeSlide(
                      child: const Center(child: AppLogoWidget(showText: true)),
                    ),

                    SizedBox(height: 32.h),

                    AuthHeaderWidget(
                      title: AppStrings.createAccount,
                      subtitle: AppStrings.joinAfiaWellness,
                    ),

                    SizedBox(height: 32.h),

                    CustomTextField(
                      label: AppStrings.fullName.tr(),
                      hint: AppStrings.enterYourFullName.tr(),
                      controller: _fullNameController,
                      prefixIcon: Padding(
                        padding: EdgeInsets.all(14.w),
                        child: SvgPicture.asset(
                          AppImages.pers,
                          width: 18.w,
                          height: 18.h,
                          fit: BoxFit.contain,
                          colorFilter: const ColorFilter.mode(
                            AppColors.textHint,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return AppStrings.pleaseEnterFullName.tr();
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: 20.h),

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
                          fit: BoxFit.contain,
                          colorFilter: const ColorFilter.mode(
                            AppColors.textHint,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return AppStrings.pleaseEnterEmail.tr();
                        }
                        if (!value.contains('@')) {
                          return AppStrings.pleaseEnterValidEmail.tr();
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: 20.h),

                    CustomTextField(
                      label: AppStrings.password.tr(),
                      hint: AppStrings.createPassword.tr(),
                      controller: _passwordController,
                      obscureText: authProvider.obscurePasswordSignUp,
                      prefixIcon: Padding(
                        padding: EdgeInsets.all(14.w),
                        child: SvgPicture.asset(
                          AppImages.lock,
                          width: 18.w,
                          height: 18.h,
                          fit: BoxFit.contain,
                          colorFilter: const ColorFilter.mode(
                            AppColors.textHint,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          authProvider.obscurePasswordSignUp
                              ? AppIcons.visibilityOutlined
                              : AppIcons.visibilityOffOutlined,
                          color: AppColors.textHint,
                        ),
                        onPressed: authProvider.toggleObscurePasswordSignUp,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return AppStrings.pleaseEnterPassword.tr();
                        }
                        if (value.length < 8) {
                          return AppStrings.passwordRequirement.tr();
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: 8.h),
                    Text(
                      AppStrings.passwordRequirement.tr(),
                      style: AppTextStyles.caption,
                    ),
                    SizedBox(height: 24.h),

                    TermsCheckboxWidget(
                      isChecked: authProvider.acceptedTerms,
                      onChanged: (value) =>
                          authProvider.setAcceptedTerms(value ?? false),
                    ),

                    SizedBox(height: 24.h),

                    AppFadeSlide(
                      delay: const Duration(milliseconds: 140),
                      child: GradientButton(
                        text: AppStrings.createAccount.tr(),
                        isLoading: authProvider.isLoading,
                        iconTrailing: true,
                        gradient: AppColors.signInGradient,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.signInShadow.withOpacity(0.20),
                            offset: Offset(0, 4.h),
                            blurRadius: 6.r,
                            spreadRadius: -4.r,
                          ),
                          BoxShadow(
                            color: AppColors.signInShadow.withOpacity(0.20),
                            offset: Offset(0, 10.h),
                            blurRadius: 15.r,
                            spreadRadius: -3.r,
                          ),
                        ],

                        // ✅ UPDATED onPressed (as you requested)
                        onPressed: () async {
                          if (!_formKey.currentState!.validate()) return;

                          if (!authProvider.acceptedTerms) {
                            _showError(AppStrings.pleaseAgreeToTerms.tr());
                            return;
                          }

                          final ok = await authProvider.signUpWithEmail(
                            email: _emailController.text.trim(),
                            password: _passwordController.text,
                            fullName: _fullNameController.text.trim(),
                          );

                          if (!context.mounted) return;

                          if (!ok) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  authProvider.errorMessage ??
                                      AppStrings.failed.tr(),
                                ),
                                backgroundColor: AppColors.error,
                              ),
                            );
                            return;
                          }

                          // ✅ If session returned -> HOME
                          if (authProvider.isAuthenticated) {
                            context.push(AppRoutes.home);
                          } else {
                            // ✅ Otherwise user must verify email
                            context.push(AppRoutes.emailVerification);
                          }
                        },

                        icon: Icon(
                          AppIcons.arrowForward,
                          color: AppColors.white,
                          size: AppResponsive.getIconSize(context, 20.sp),
                        ),
                      ),
                    ),

                    SizedBox(height: 24.h),

                    Row(
                      children: [
                        Expanded(
                          child: Divider(
                            color: AppColors.borderLight,
                            thickness: 1.h,
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12.w),
                          child: Text(
                            AppStrings.orSignUpWith.tr(),
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Divider(
                            color: AppColors.borderLight,
                            thickness: 1.h,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 24.h),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      // mainAxisSize: MainAxisSize.min,
                      children: [
                        GestureDetector(
                          onTap: () async {
                            final success = await authProvider.signInWithGoogle(
                              intent: OAuthIntent.signup,
                            );
                            if (!success && authProvider.errorMessage != null) {
                              _showError(authProvider.errorMessage!);
                            }
                          },
                          child: Container(
                            height: 56.h,
                            padding: EdgeInsets.symmetric(horizontal: 14.w),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(
                                color: AppColors.borderLight,
                                width: 1.w,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.shadowColor,
                                  offset: Offset(0, 1.h),
                                  blurRadius: 2.r,
                                  spreadRadius: -1.r,
                                ),
                                BoxShadow(
                                  color: AppColors.shadowColor,
                                  offset: Offset(0, 1.h),
                                  blurRadius: 3.r,
                                  spreadRadius: 0,
                                ),
                              ],
                            ),
                            child: Center(
                              child: Image.asset(
                                AppImages.google,
                                height: 24.h,
                                width: 24.w,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 16.w),
                        GestureDetector(
                          onTap: () async {
                            final success = await authProvider.signInWithApple(
                              intent: OAuthIntent.signup,
                            );
                            if (!success && authProvider.errorMessage != null) {
                              _showError(authProvider.errorMessage!);
                            }
                          },
                          child: Container(
                            height: 56.h,
                            padding: EdgeInsets.symmetric(horizontal: 14.w),
                            decoration: BoxDecoration(
                              color: Colors.black,
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Center(
                              child: Icon(
                                Icons.apple,
                                color: Colors.white,
                                size: AppResponsive.getIconSize(context, 28.sp),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 24.h),

                    AuthFooterWidget(
                      questionText: AppStrings.alreadyHaveAccount,
                      actionText: AppStrings.signIn,
                      onActionTap: () => context.push(AppRoutes.signin),
                    ),

                    SizedBox(height: 24.h),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}