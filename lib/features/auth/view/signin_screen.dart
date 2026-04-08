import 'package:afiawellness/core/utils/app_images.dart';
import 'package:afiawellness/features/auth/view/widgets/app_logo_widget.dart';
import 'package:afiawellness/features/auth/viewmodel/auth_action_result.dart';
import 'package:afiawellness/features/auth/viewmodel/auth_provider.dart';
import 'package:afiawellness/features/auth/viewmodel/auth_view_model.dart';
import 'package:afiawellness/features/auth/viewmodel/biometric_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_text_styles.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/utils/validation_utils.dart';
import '../../../app/routes/app_routes.dart';
import '../../../shared/components/afia_text_field.dart';
import '../../../shared/components/afia_button.dart';
import '../../../shared/components/animated_fade_slide.dart';
import '../../../shared/components/responsive_scaffold.dart';
import '../../../shared/services/notification_service.dart';
import 'widgets/auth_footer_widget.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  late final AuthViewModel _authViewModel;

  @override
  void initState() {
    super.initState();
    context.read<BiometricProvider>().reload();
    _authViewModel = AuthViewModel(
      authProvider: context.read<AuthProvider>(),
      biometricProvider: context.read<BiometricProvider>(),
    );
  }

  @override
  void dispose() {
    _authViewModel.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showFeedback(String message) {
    NotificationService.showInfo(context, message.tr());
  }

  void _handleResult(AuthActionResult result) {
    if (result.message?.isNotEmpty == true) {
      _showFeedback(result.message!);
    }
    if (result.navigateTo != null) {
      context.go(result.navigateTo!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isIOS = defaultTargetPlatform == TargetPlatform.iOS;

    return ChangeNotifierProvider<AuthViewModel>.value(
      value: _authViewModel,
      child: Consumer2<AuthProvider, AuthViewModel>(
        builder: (context, authProvider, viewModel, _) {
          return OrientationBuilder(
            builder: (context, _) => SafeArea(
              child: ResponsiveScaffold(
                backgroundColor: AppColors.backgroundColor,
                body: LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    padding: AppResponsive.getResponsivePadding(context),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            AppFadeSlide(
                              child: const Center(
                                child: AppLogoWidget(showText: true),
                              ),
                            ),
                            SizedBox(height: 10.h),

                            Text(
                              AppStrings.signincontinue.tr(),
                              style: AppTextStyles.subtitle.copyWith(
                                color: AppColors.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 10.h),

                            Consumer<BiometricProvider>(
                              builder: (context, bio, _) {
                                final canShowBiometric =
                                    bio.enabled && bio.hasStoredCredentials;
                                if (!canShowBiometric) {
                                  return const SizedBox.shrink();
                                }

                                return GestureDetector(
                                  onTap: bio.isLoading
                                      ? null
                                      : () async {
                                          final result = await viewModel
                                              .handleBiometricSignIn();
                                          _handleResult(result);
                                        },
                                  child: Container(
                                    height: 52.h,
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      gradient: AppColors.biometricGradient,
                                      borderRadius: BorderRadius.circular(12.r),
                                      boxShadow: [
                                        BoxShadow(
                                          color:
                                              AppColors.biometricGradientStart,
                                          offset: Offset(0, 4.h),
                                          blurRadius: 6.r,
                                          spreadRadius: -4.r,
                                        ),
                                        BoxShadow(
                                          color: AppColors
                                              .biometricGradientStart
                                              .withValues(alpha: 0.20),
                                          offset: Offset(0, 10.h),
                                          blurRadius: 15.r,
                                          spreadRadius: -3.r,
                                        ),
                                      ],
                                    ),
                                    child: Center(
                                      child: bio.isLoading
                                          ? const CircularProgressIndicator(
                                              color: Colors.white,
                                            )
                                          : Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                SvgPicture.asset(
                                                  AppImages.bio,
                                                  width: 18.w,
                                                  height: 18.h,
                                                  colorFilter:
                                                      const ColorFilter.mode(
                                                        Colors.white,
                                                        BlendMode.srcIn,
                                                      ),
                                                ),
                                                SizedBox(width: 10.w),
                                                Text(
                                                  AppStrings
                                                      .signInWithBiometrics
                                                      .tr(),
                                                  style: AppTextStyles.button
                                                      .copyWith(
                                                        fontSize: 15.sp,
                                                      ),
                                                ),
                                              ],
                                            ),
                                    ),
                                  ),
                                );
                              },
                            ),

                            SizedBox(height: 14.h),
                            Row(
                              children: [
                                Expanded(
                                  child: Divider(
                                    color: AppColors.borderLight,
                                    thickness: 1.h,
                                  ),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12.w,
                                  ),
                                  child: Text(
                                    AppStrings.or.tr(),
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
                            SizedBox(height: 10.h),
                            AfiaTextField(
                              label: AppStrings.email.tr(),
                              hint: AppStrings.enterYourEmail.tr(),
                              controller: _emailController,
                              errorText: viewModel.emailFieldError,
                              keyboardType: TextInputType.emailAddress,
                              validator: ValidationUtils.validateEmail,
                              onChanged: (_) => viewModel.clearEmailFieldError(),
                              prefixIcon: Padding(
                                padding: EdgeInsets.all(12.w),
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
                            ),
                            SizedBox(height: 14.h),
                            AfiaTextField(
                              label: AppStrings.password.tr(),
                              hint: AppStrings.enterYourPassword.tr(),
                              controller: _passwordController,
                              errorText: viewModel.passwordFieldError,
                              isPassword: true,
                              obscureText: authProvider.obscurePasswordSignIn,
                              onToggleVisibility:
                                  authProvider.toggleObscurePasswordSignIn,
                              validator: ValidationUtils.validatePassword,
                              onChanged:
                                  (_) => viewModel.clearPasswordFieldError(),
                              prefixIcon: Padding(
                                padding: EdgeInsets.all(12.w),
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
                            ),

                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () =>
                                    context.push(AppRoutes.forgotPassword),
                                child: Text(
                                  AppStrings.forgotPassword.tr(),
                                  style: AppTextStyles.link.copyWith(
                                    fontSize: 16.sp,
                                    color: AppColors.signInGradientEnd,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 14.h),
                            AppFadeSlide(
                              delay: const Duration(milliseconds: 120),
                              child: AfiaButton(
                                text: AppStrings.signIn.tr(),
                                isLoading: authProvider.isLoading,
                                gradient: AppColors.signInGradient,
                                onPressed: () async {
                                  viewModel.clearFieldErrors();
                                  if (!_formKey.currentState!.validate()) {
                                    return;
                                  }
                                  final result = await viewModel
                                      .handleEmailSignIn(
                                        email: _emailController.text,
                                        password: _passwordController.text,
                                      );
                                  if (viewModel.applySignInFieldError(
                                    result.message,
                                  )) {
                                    return;
                                  }
                                  _handleResult(result);
                                },
                              ),
                            ),
                            SizedBox(height: 14.h),

                            Text(
                              AppStrings.signInUsingYourAccount.tr(),
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w400,
                                fontSize: 16.sp,
                              ),
                            ),
                            SizedBox(height: 12.h),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                GestureDetector(
                                  onTap: () async {
                                    final navigator = Navigator.of(context);
                                    showDialog(
                                      context: context,
                                      barrierDismissible: false,
                                      builder: (_) => const Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    );
                                    late final AuthActionResult result;
                                    try {
                                      result = await viewModel.handleOAuth(
                                        isGoogle: true,
                                      );
                                    } finally {
                                      if (navigator.canPop()) {
                                        navigator.pop();
                                      }
                                    }

                                    if (!mounted) return;
                                    _handleResult(result);
                                  },
                                  child: Container(
                                    height: 56.h,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 14.w,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.white,
                                      borderRadius: BorderRadius.circular(16.r),
                                      border: Border.all(
                                        color: AppColors.socialButtonBorder,
                                        width: 0.6.w,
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

                                if (isIOS) ...[
                                  SizedBox(width: 16.w),
                                  GestureDetector(
                                    onTap: () async {
                                      final navigator = Navigator.of(context);
                                      showDialog(
                                        context: context,
                                        barrierDismissible: false,
                                        builder: (_) => const Center(
                                          child: CircularProgressIndicator(),
                                        ),
                                      );
                                      late final AuthActionResult result;
                                      try {
                                        result = await viewModel.handleOAuth(
                                          isGoogle: false,
                                        );
                                      } finally {
                                        if (navigator.canPop()) {
                                          navigator.pop();
                                        }
                                      }

                                      if (!mounted) return;
                                      _handleResult(result);
                                    },
                                    child: Container(
                                      height: 56.h,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 14.w,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.black,
                                        borderRadius: BorderRadius.circular(
                                          16.r,
                                        ),
                                      ),
                                      child: Center(
                                        child: Icon(
                                          Icons.apple,
                                          color: Colors.white,
                                          size: AppResponsive.getIconSize(
                                            context,
                                            26.sp,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),

                            SizedBox(height: 8.h),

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
              ),
            ),
          );
        },
      ),
    );
  }
}
