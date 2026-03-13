import 'package:afiawellness/core/utils/app_images.dart';
import 'package:afiawellness/features/authentication/controllers/sign_in_controller.dart';
import 'package:afiawellness/features/authentication/view/widgets/app_logo_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/app_strings.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/config/app_routes.dart';
import '../../../core/components/afia_text_field.dart';
import '../../../core/components/afia_button.dart';
import '../../../core/components/animated_fade_slide.dart';
import '../../../core/components/responsive_scaffold.dart';
import '../viewmodel/auth_provider.dart';
import '../viewmodel/biometric_provider.dart';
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
  late final SignInController _controller;

  @override
  void initState() {
    super.initState();
    final authProvider = context.read<AuthProvider>();
    final biometricProvider = context.read<BiometricProvider>();

    // Ensure biometric state is up to date when showing sign-in.
    biometricProvider.reload();

    _controller = SignInController(
      context: context,
      authProvider: authProvider,
      biometricProvider: biometricProvider,
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final isIOS = defaultTargetPlatform == TargetPlatform.iOS;

    return OrientationBuilder(
      builder: (context, _) => SafeArea(
        child: ResponsiveScaffold(
          backgroundColor: AppColors.backgroundColor,
          body: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: AppResponsive.getResponsivePadding(context),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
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
                        builder: (context, bio, _) => FutureBuilder<bool>(
                          future: _controller.canShowBiometricButton(),
                          builder: (context, snapshot) {
                            if (snapshot.data != true) {
                              return const SizedBox.shrink();
                            }
                            return GestureDetector(
                              onTap: bio.isLoading
                                  ? null
                                  : _controller.handleBiometricAuth,
                              child: Container(
                                height: 52.h,
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  gradient: AppColors.biometricGradient,
                                  borderRadius: BorderRadius.circular(12.r),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.biometricGradientStart,
                                      offset: Offset(0, 4.h),
                                      blurRadius: 6.r,
                                      spreadRadius: -4.r,
                                    ),
                                    BoxShadow(
                                      color: AppColors.biometricGradientStart
                                          .withOpacity(0.20),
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
                                              AppStrings.signInWithBiometrics
                                                  .tr(),
                                              style: AppTextStyles.button.copyWith(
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
                            padding: EdgeInsets.symmetric(horizontal: 12.w),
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
                        keyboardType: TextInputType.emailAddress,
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
                        isPassword: true,
                        obscureText: authProvider.obscurePasswordSignIn,
                        onToggleVisibility:
                            authProvider.toggleObscurePasswordSignIn,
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
                          onPressed: () => context.push(AppRoutes.forgotPassword),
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
                            if (!_formKey.currentState!.validate()) return;
                            await _controller.handleEmailSignIn(
                              email: _emailController.text,
                              password: _passwordController.text,
                            );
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
                              showDialog(
                                context: context,
                                barrierDismissible: false,
                                builder: (_) => const Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                              try {
                                await _controller.launchOAuth(isGoogle: true);
                              } finally {
                                if (mounted && Navigator.of(context).canPop()) {
                                  Navigator.of(context).pop();
                                }
                              }
                            },
                            child: Container(
                              height: 56.h,
                              padding: EdgeInsets.symmetric(horizontal: 14.w),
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
                                showDialog(
                                  context: context,
                                  barrierDismissible: false,
                                  builder: (_) => const Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                );
                                try {
                                  await _controller.launchOAuth(isGoogle: false);
                                } finally {
                                  if (mounted &&
                                      Navigator.of(context).canPop()) {
                                    Navigator.of(context).pop();
                                  }
                                }
                              },
                              child: Container(
                                height: 56.h,
                                padding: EdgeInsets.symmetric(horizontal: 14.w),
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
  }
}
