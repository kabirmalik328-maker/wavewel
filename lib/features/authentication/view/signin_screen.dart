import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:afiawellness/core/utils/app_images.dart';
import 'package:afiawellness/features/authentication/view/forgot_password_screen.dart';
import 'package:afiawellness/features/authentication/view/widgets/app_logo_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:local_auth/local_auth.dart';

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
import '../../../core/components/biometric_dialog.dart';
import '../../../core/components/responsive_scaffold.dart';
import '../viewmodel/auth_provider.dart';
import '../viewmodel/biometric_provider.dart';
import 'widgets/auth_header_widget.dart';
import 'widgets/auth_footer_widget.dart';
import 'widgets/remember_me_widget.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _snackShown = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    // ✅ Handle password recovery event
    if (authProvider.isPasswordRecovery) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          authProvider.clearPasswordRecoveryFlag();
          context.go(AppRoutes.updatePassword);
        }
      });
    }
    // ✅ Handle OAuth authentication
    else if (authProvider.isAuthenticated && authProvider.user != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go(AppRoutes.home);
      });
    }

    if (authProvider.errorMessage == null) {
      _snackShown = false;
    } else if (!_snackShown) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        final message =
            authProvider.errorMessage == AppStrings.pleaseSignUpFirst
            ? AppStrings.pleaseSignUpFirst.tr()
            : authProvider.errorMessage == AppStrings.invalidLoginCredentials
            ? AppStrings.invalidLoginCredentials.tr()
            : authProvider.errorMessage == AppStrings.pleaseVerifyEmail
            ? AppStrings.pleaseVerifyEmail.tr()
            : authProvider.errorMessage!;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: AppColors.error),
        );

        authProvider.clearError();
      });
      _snackShown = true;
    }

    return OrientationBuilder(
      builder: (context, orientation) {
        return SafeArea(
          child: ResponsiveScaffold(
            backgroundColor: AppColors.backgroundColor,
            body: SafeArea(
              child: SingleChildScrollView(
                padding: AppResponsive.getResponsivePadding(context),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        height: AppResponsive.getResponsiveHeight(context, 0.h),
                      ),
                      AppFadeSlide(
                        child: const Center(
                          child: AppLogoWidget(showText: true),
                        ),
                      ),
                      SizedBox(height: 32.h),

                      AuthHeaderWidget(
                        title: AppStrings.welcomeToYourWellness,
                        subtitle: AppStrings.signInToContinueWellness,
                      ),

                      SizedBox(height: 32.h),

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
                        hint: AppStrings.enterYourPassword.tr(),
                        controller: _passwordController,
                        obscureText: authProvider.obscurePasswordSignIn,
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
                            authProvider.obscurePasswordSignIn
                                ? AppIcons.visibilityOutlined
                                : AppIcons.visibilityOffOutlined,
                            color: AppColors.textHint,
                          ),
                          onPressed: authProvider.toggleObscurePasswordSignIn,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return AppStrings.pleaseEnterPassword.tr();
                          }
                          return null;
                        },
                      ),

                      SizedBox(height: 8.h),

                      Row(
                        children: [
                          RememberMeWidget(
                            isChecked: authProvider.rememberMe,
                            onChanged: (value) {
                              authProvider.setRememberMe(value ?? false);
                            },
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () => GoRouter.of(
                              context,
                            ).push(AppRoutes.forgotPassword),
                            child: Text(
                              AppStrings.forgotPassword.tr(),
                              style: AppTextStyles.link,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 10.h),

                      // ✅ Email/password sign in
                      AppFadeSlide(
                        delay: const Duration(milliseconds: 120),
                        child: GradientButton(
                          text: AppStrings.signIn.tr(),
                          isLoading: authProvider.isLoading,
                          iconTrailing: true,
                          gradient: AppColors.signInGradient,
                          onPressed: () async {
                            if (!_formKey.currentState!.validate()) return;

                            final success = await authProvider.signInWithEmail(
                              email: _emailController.text.trim(),
                              password: _passwordController.text,
                            );

                            if (!context.mounted) return;

                            if (success) {
                              // ✅ IMPORTANT: always save creds so biometric can work
                              final bio = context.read<BiometricProvider>();
                              await bio.saveCredentials(
                                email: _emailController.text.trim(),
                                password: _passwordController.text,
                              );

                              // ✅ verify (debug)
                              final e = await bio.getSavedEmail();
                              final p = await bio.getSavedPassword();
                              debugPrint(
                                "AFTER EMAIL LOGIN savedEmail=$e savedPassword=${p != null ? '***' : null}",
                              );

                              context.go(AppRoutes.home);
                            } else if (authProvider.errorMessage != null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(authProvider.errorMessage!),
                                  backgroundColor: AppColors.error,
                                ),
                              );
                            }
                          },
                          icon: Icon(
                            AppIcons.arrowForward,
                            color: AppColors.white,
                            size: AppResponsive.getIconSize(context, 20.sp),
                          ),
                        ),
                      ),

                      SizedBox(height: 20.h),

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
                              AppStrings.orContinueWith.tr(),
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

                      SizedBox(height: 20.h),

                      // ✅ Biometric
                      Consumer<BiometricProvider>(
                        builder: (context, biometricProvider, child) {
                          return GestureDetector(
                            onTap: biometricProvider.isLoading
                                ? null
                                : () => _handleBiometricAuth(context),
                            child: Container(
                              height: 56.h,
                              decoration: BoxDecoration(
                                gradient: AppColors.biometricGradient,
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Center(
                                child: biometricProvider.isLoading
                                      ? const CircularProgressIndicator(
                                          color: Colors.white,
                                        )
                                      : Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            SvgPicture.asset(
                                              AppImages.bio,
                                              width: 20.w,
                                              height: 20.h,
                                              colorFilter: const ColorFilter.mode(
                                                Colors.white,
                                                BlendMode.srcIn,
                                              ),
                                            ),
                                            SizedBox(width: 8.w),
                                            Text(
                                              AppStrings.signInWithBiometrics.tr(),
                                              style: AppTextStyles.button,
                                            ),
                                          ],
                                        ),
                              ),
                            ),
                          );
                        },
                      ),

                      SizedBox(height: 24.h),

                      // Social (keep as your original)
                      Row(
                        children: [
                          Expanded(
                            child: SocialButton(
                              text: '',
                              icon: AppImages.google,
                              onPressed: () async {
                                final auth = context.read<AuthProvider>();
                                final success = await auth.signInWithGoogle(
                                  intent: OAuthIntent.signin,
                                );
                                if (!success &&
                                    context.mounted &&
                                    auth.errorMessage != null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(auth.errorMessage!),
                                      backgroundColor: AppColors.error,
                                    ),
                                  );
                                }
                              },
                            ),
                          ),
                          SizedBox(width: 16.w),
                          Expanded(
                            child: GestureDetector(
                              onTap: () async {
                                final auth = context.read<AuthProvider>();
                                final success = await auth.signInWithApple(
                                  intent: OAuthIntent.signin,
                                );
                                if (!success &&
                                    context.mounted &&
                                    auth.errorMessage != null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(auth.errorMessage!),
                                      backgroundColor: AppColors.error,
                                    ),
                                  );
                                }
                              },
                              child: Container(
                                height: 49.17.h,
                                width: 190.43.w,
                                decoration: BoxDecoration(
                                  color: Colors.black,
                                  borderRadius: BorderRadius.circular(16.r),
                                ),
                                child: Center(
                                  child: Icon(
                                    Icons.apple,
                                    color: Colors.white,
                                    size: AppResponsive.getIconSize(
                                      context,
                                      28.sp,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 24.h),

                      AuthFooterWidget(
                        questionText: AppStrings.dontHaveAccount,
                        actionText: AppStrings.signUp,
                        onActionTap: () => context.push(AppRoutes.signup),
                      ),

                      SizedBox(height: 24.h),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _handleBiometricAuth(BuildContext context) async {
    final bioProvider = context.read<BiometricProvider>();
    final authProvider = context.read<AuthProvider>();

    if (!bioProvider.enabled) return;

    bioProvider.setLoading(true);

    bool dialogOpen = false;
    void safePop() {
      if (dialogOpen && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
        dialogOpen = false;
      }
    }

    try {
      BiometricDialog.show(
        context,
        state: BiometricState.scanning,
        onCancel: () => Navigator.of(context).pop(),
        onUsePassword: () => Navigator.of(context).pop(),
      );
      dialogOpen = true;

      final localAuth = LocalAuthentication();
      final canCheck = await localAuth.canCheckBiometrics;
      final supported = await localAuth.isDeviceSupported();

      if (!context.mounted) return;

      if (!canCheck || !supported) {
        safePop();
        return;
      }

      final biometricOk = await localAuth.authenticate(
        localizedReason: AppStrings.signInWithBiometrics.tr(),
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );

      if (!context.mounted) return;

      safePop();

      if (!biometricOk) return;

      // If already logged in, go home
      if (SupabaseService.auth.currentUser != null) {
        context.go(AppRoutes.home);
        return;
      }

      // ✅ get saved creds
      String? email = await bioProvider.getSavedEmail();
      String? pass = await bioProvider.getSavedPassword();

      // ✅ fallback to pending creds
      email ??= authProvider.pendingEmail;
      pass ??= authProvider.pendingPassword;

      if (email == null ||
          email.trim().isEmpty ||
          pass == null ||
          pass.isEmpty) {
        // Nothing to sign-in with
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.biometricNoSavedCredentials.tr()),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      final ok = await authProvider.signInWithEmail(
        email: email.trim(),
        password: pass,
      );

      if (!context.mounted) return;

      if (!ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              authProvider.errorMessage ?? 'Biometric sign-in failed',
            ),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      // ✅ now user should NOT be null
      if (SupabaseService.auth.currentUser == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.loginSucceededNoSession.tr()),
          ),
        );
        return;
      }

      context.go(AppRoutes.home);
    } finally {
      if (context.mounted) bioProvider.setLoading(false);
    }
  }
}
