import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:afiawellness/core/utils/app_images.dart';
import 'package:afiawellness/features/authentication/view/widgets/app_logo_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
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
  final _secureStorage = const FlutterSecureStorage();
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
                            onPressed: () =>
                                context.push(AppRoutes.forgotPassword),
                            child: Text(
                              AppStrings.forgotPassword.tr(),
                              style: AppTextStyles.link,
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 10.h),

                      Consumer<AuthProvider>(
                        builder: (context, authProvider, child) {
                          return AppFadeSlide(
                            delay: const Duration(milliseconds: 120),
                            child: GradientButton(
                              text: AppStrings.signIn.tr(),
                              isLoading: authProvider.isLoading,
                              iconTrailing: true,
                              gradient: AppColors.signInGradient,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.signInShadow.withOpacity(
                                    0.20,
                                  ),
                                  offset: Offset(0, 4.h),
                                  blurRadius: 6.r,
                                  spreadRadius: -4.r,
                                ),
                                BoxShadow(
                                  color: AppColors.signInShadow.withOpacity(
                                    0.20,
                                  ),
                                  offset: Offset(0, 10.h),
                                  blurRadius: 15.r,
                                  spreadRadius: -3.r,
                                ),
                              ],
                              onPressed: () async {
                                if (_formKey.currentState!.validate()) {
                                  final success = await authProvider
                                      .signInWithEmail(
                                        email: _emailController.text.trim(),
                                        password: _passwordController.text,
                                      );

                                  if (success && context.mounted) {
                                    context.push(AppRoutes.home);
                                  } else if (authProvider.errorMessage !=
                                          null &&
                                      context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          authProvider.errorMessage!,
                                        ),
                                        backgroundColor: AppColors.error,
                                      ),
                                    );
                                  }
                                }
                              },
                              icon: Icon(
                                AppIcons.arrowForward,
                                color: AppColors.white,
                                size: AppResponsive.getIconSize(context, 20.sp),
                              ),
                            ),
                          );
                        },
                      ),

                      // SizedBox(height: 24.h),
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
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.biometricShadow
                                        .withOpacity(0.20),
                                    offset: Offset(0, 4.h),
                                    blurRadius: 6.r,
                                    spreadRadius: -4.r,
                                  ),
                                  BoxShadow(
                                    color: AppColors.biometricShadow
                                        .withOpacity(0.20),
                                    offset: Offset(0, 10.h),
                                    blurRadius: 15.r,
                                    spreadRadius: -3.r,
                                  ),
                                ],
                              ),
                              child: biometricProvider.isLoading
                                  ? Center(
                                      child: SizedBox(
                                        height: 24.h,
                                        width: 24.w,
                                        child: CircularProgressIndicator(
                                          color: AppColors.white,
                                          strokeWidth: 2.w,
                                        ),
                                      ),
                                    )
                                  : Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          AppIcons.fingerprint,
                                          color: AppColors.white,
                                          size: 24.sp,
                                        ),
                                        SizedBox(width: 12.w),
                                        Text(
                                          AppStrings.signInWithBiometrics.tr(),
                                          style: AppTextStyles.button,
                                        ),
                                      ],
                                    ),
                            ),
                          );
                        },
                      ),
                      SizedBox(height: 24.h),

                      Row(
                        children: [
                          Expanded(
                            child: SocialButton(
                              text: '',
                              icon: AppImages.google,
                              onPressed: () async {
                                final authProvider = context
                                    .read<AuthProvider>();
                                final success = await authProvider
                                    .signInWithGoogle(
                                      intent: OAuthIntent.signin,
                                    );
                                if (!success &&
                                    context.mounted &&
                                    authProvider.errorMessage != null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(authProvider.errorMessage!),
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
                                final authProvider = context
                                    .read<AuthProvider>();
                                final success = await authProvider
                                    .signInWithApple(intent: OAuthIntent.signin);
                                if (!success &&
                                    context.mounted &&
                                    authProvider.errorMessage != null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(authProvider.errorMessage!),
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
  final biometricProvider = Provider.of<BiometricProvider>(
    context,
    listen: false,
  );
  final authProvider = Provider.of<AuthProvider>(context, listen: false);

  biometricProvider.setLoading(true);

  // Helpers to safely close dialogs
  bool dialogOpen = false;
  void safePopDialog() {
    if (dialogOpen && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
      dialogOpen = false;
    }
  }

  try {
    // 1) Show scanning dialog
    BiometricDialog.show(
      context,
      state: BiometricState.scanning,
      onCancel: () => Navigator.of(context).pop(),
      onUsePassword: () => Navigator.of(context).pop(),
    );
    dialogOpen = true;

    // 2) Real biometric auth
    final localAuth = LocalAuthentication();

    final canCheck = await localAuth.canCheckBiometrics;
    final isDeviceSupported = await localAuth.isDeviceSupported();

    if (!context.mounted) return;

    if (!canCheck || !isDeviceSupported) {
      safePopDialog();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.biometricNotAvailable.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final isSuccess = await localAuth.authenticate(
      localizedReason: AppStrings.signInWithBiometrics.tr(),
      options: const AuthenticationOptions(
        stickyAuth: true,
        biometricOnly: true,
      ),
    );

    if (!context.mounted) return;

    // close scanning dialog
    safePopDialog();

    if (!isSuccess) {
      // failed dialog
      BiometricDialog.show(
        context,
        state: BiometricState.failed,
        onTryAgain: () {
          Navigator.of(context).pop();
          _handleBiometricAuth(context);
        },
        onUsePassword: () => Navigator.of(context).pop(),
      );
      return;
    }

    // success dialog
    BiometricDialog.show(
      context,
      state: BiometricState.success,
      onUsePassword: () => Navigator.of(context).pop(),
    );
    dialogOpen = true;

    await Future.delayed(const Duration(milliseconds: 700));
    if (!context.mounted) return;

    // close success dialog
    safePopDialog();

    // ✅ IMPORTANT: if user already has session => go Home directly
    try {
      await SupabaseService.auth.refreshSession();
    } catch (_) {}

    final existingUser = SupabaseService.auth.currentUser;
    if (existingUser != null) {
      context.push(AppRoutes.home);
      return;
    }

    // Otherwise try saved credentials
    final savedEmail = await _secureStorage.read(key: 'biometric_email');
    final savedPassword = await _secureStorage.read(key: 'biometric_password');

    if (savedEmail == null || savedPassword == null) {
      // No session + no saved creds => cannot login with biometric only
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please sign in once with email & password to enable biometric login.',
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final signInSuccess = await authProvider.signInWithEmail(
      email: savedEmail,
      password: savedPassword,
    );

    if (!context.mounted) return;

    if (signInSuccess) {
      context.push(AppRoutes.home);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            authProvider.errorMessage ?? AppStrings.signInFailed.tr(),
          ),
          backgroundColor: AppColors.error,
        ),
      );
    }
  } finally {
    if (mounted) biometricProvider.setLoading(false);
  }
}
}
