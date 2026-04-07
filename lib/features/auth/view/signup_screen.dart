import 'package:afiawellness/core/utils/app_images.dart';
import 'package:afiawellness/features/auth/controller/sign_up_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_text_styles.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import '../../../core/utils/app_icons.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/utils/validation_utils.dart';
import '../../../app/routes/app_routes.dart';
import '../../../shared/components/afia_text_field.dart';
import '../../../shared/components/afia_button.dart';
import '../../../shared/components/animated_fade_slide.dart';
import '../../../shared/components/responsive_scaffold.dart';
import '../viewmodel/auth_provider.dart';
import 'widgets/app_logo_widget.dart';
import 'widgets/auth_header_widget.dart';
import 'widgets/back_button_widget.dart';
import 'widgets/auth_footer_widget.dart';
import 'widgets/signup_agreement_dialog.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  late final SignUpController _controller;

  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final authProvider = context.read<AuthProvider>();
    _controller = SignUpController(
      context: context,
      authProvider: authProvider,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _controller.handlePasswordRecoveryRedirect();
      }
    });
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _showAgreementDialog() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => SignUpAgreementDialog(
        onAgree: () => context.read<AuthProvider>().setAcceptedTerms(true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final isIOS = defaultTargetPlatform == TargetPlatform.iOS;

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
                          context.go(AppRoutes.signin);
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

                    AfiaTextField(
                      label: AppStrings.fullName.tr(),
                      hint: AppStrings.enterYourFullName.tr(),
                      controller: _fullNameController,
                      validator: ValidationUtils.validateFullName,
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
                    ),

                    SizedBox(height: 20.h),

                    AfiaTextField(
                      label: AppStrings.emailAddress.tr(),
                      hint: AppStrings.enterYourEmail.tr(),
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      validator: ValidationUtils.validateEmail,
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
                    ),

                    SizedBox(height: 20.h),

                    AfiaTextField(
                      label: AppStrings.password.tr(),
                      hint: AppStrings.createPassword.tr(),
                      controller: _passwordController,
                      validator: ValidationUtils.validatePassword,
                      isPassword: true,
                      obscureText: authProvider.obscurePasswordSignUp,
                      onToggleVisibility:
                          authProvider.toggleObscurePasswordSignUp,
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
                    ),

                    SizedBox(height: 8.h),
                    Text(
                      AppStrings.passwordRequirement.tr(),
                      style: AppTextStyles.caption,
                    ),
                    SizedBox(height: 24.h),

                    Consumer<AuthProvider>(
                      builder: (context, authProvider, _) => Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 14.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.consentCheckboxBg,
                          borderRadius: BorderRadius.circular(14.r),
                          border: Border.all(
                            color: AppColors.consentCheckmarkColor,
                            width: 1.2,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 22.w,
                                  height: 22.h,
                                  child: Checkbox(
                                    value: authProvider.acceptedTerms,
                                    onChanged: (v) => authProvider
                                        .setAcceptedTerms(v ?? false),
                                    activeColor: AppColors.primaryGreen,
                                    checkColor: AppColors.white,
                                    side: const BorderSide(
                                      color: AppColors.consentDialogTextGray,
                                      width: 1.2,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(3.r),
                                    ),
                                    materialTapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    visualDensity: const VisualDensity(
                                      horizontal: -4,
                                      vertical: -4,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 10.w),
                                Expanded(
                                  child: Padding(
                                    padding: EdgeInsets.only(top: 2.h),
                                    child: Text(
                                      AppStrings
                                          .iConsentProcessingMyPersonalData
                                          .tr(),
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.w600,
                                        height: 1.25,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 10.h),
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: _showAgreementDialog,
                              child: Padding(
                                padding: EdgeInsets.only(left: 32.w),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SvgPicture.asset(
                                      AppImages.doc,
                                      width: 18.w,
                                      height: 18.h,
                                      colorFilter: const ColorFilter.mode(
                                        AppColors.primaryGreen,
                                        BlendMode.srcIn,
                                      ),
                                    ),
                                    SizedBox(width: 8.w),
                                    Text(
                                      AppStrings.viewAgreement.tr(),
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        color: AppColors.primaryGreen,
                                        fontWeight: FontWeight.w600,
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

                    SizedBox(height: 24.h),

                    AppFadeSlide(
                      delay: const Duration(milliseconds: 140),
                      child: AfiaButton(
                        text: AppStrings.createAccount.tr(),
                        isLoading: authProvider.isLoading,
                        iconTrailing: true,
                        gradient: AppColors.signInGradient,
                        icon: Icon(
                          AppIcons.arrowForward,
                          color: AppColors.white,
                          size: AppResponsive.getIconSize(context, 20.sp),
                        ),
                        onPressed: () async {
                          if (!_formKey.currentState!.validate()) return;

                          await _controller.handleSignUp(
                            email: _emailController.text,
                            password: _passwordController.text,
                            fullName: _fullNameController.text,
                          );
                        },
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
                            try {
                              await _controller.launchOAuth(isGoogle: true);
                            } finally {
                              if (navigator.canPop()) {
                                navigator.pop();
                              }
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
                              try {
                                await _controller.launchOAuth(isGoogle: false);
                              } finally {
                                if (navigator.canPop()) {
                                  navigator.pop();
                                }
                              }
                            },
                            child: Container(
                              height: 56.h,
                              padding: EdgeInsets.symmetric(horizontal: 14.w),
                              decoration: BoxDecoration(
                                color: AppColors.black,
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.apple,
                                  color: AppColors.white,
                                  size: AppResponsive.getIconSize(
                                    context,
                                    28.sp,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),

                    SizedBox(height: 24.h),

                    AuthFooterWidget(
                      questionText: AppStrings.alreadyHaveAccount,
                      actionText: AppStrings.signIn,
                      onActionTap: () => context.go(AppRoutes.signin),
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