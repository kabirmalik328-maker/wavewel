import 'package:afiawellness/core/utils/app_images.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/notification_service.dart';

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/app_strings.dart';
import '../../../core/utils/app_icons.dart';
import '../../../core/utils/app_responsive.dart';
import '../../../core/config/app_routes.dart';
import '../../../core/components/afia_text_field.dart';
import '../../../core/components/afia_button.dart';
import '../../../core/components/animated_fade_slide.dart';
import '../../../core/components/responsive_scaffold.dart';
import '../viewmodel/auth_provider.dart';
import 'widgets/app_logo_widget.dart';
import 'widgets/auth_header_widget.dart';
import 'widgets/back_button_widget.dart';
import 'widgets/auth_footer_widget.dart';
import 'package:afiawellness/core/utils/last_auth_route_helper.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      await LastAuthRouteHelper.setLastAuthRoute(AppRoutes.signup);
    });
  }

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

  Future<void> _showAgreementDialog() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        final scrollController = ScrollController();

        return Dialog(
          insetPadding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 18.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22.r),
          ),
          child: Container(
            width: double.infinity,
            constraints: BoxConstraints(maxWidth: 760.w, maxHeight: 0.85.sh),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(22.r),
            ),
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(18.w, 16.h, 10.w, 12.h),
                  child: Row(
                    children: [
                      Container(
                        width: 44.w,
                        height: 44.w,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.signInGradientStart.withOpacity(0.1),
                              AppColors.signInGradientEnd.withOpacity(0.1),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(14.r),
                        ),
                        child: Center(
                          child: SvgPicture.asset(
                            AppImages.docs,
                            width: 18.w,
                            height: 18.h,
                            colorFilter: const ColorFilter.mode(
                              AppColors.primaryGreen,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          AppStrings.firstRegistrationConsent.tr(),
                          style: AppTextStyles.heading3.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(
                          Icons.close,
                          color: AppColors.textSecondary,
                          size: 22.sp,
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(height: 1, thickness: 1, color: AppColors.borderLight),
                Expanded(
                  child: Scrollbar(
                    controller: scrollController,
                    thumbVisibility: true,
                    thickness: 6.w,
                    radius: Radius.circular(12.r),
                    child: SingleChildScrollView(
                      controller: scrollController,
                      padding: EdgeInsets.fromLTRB(18.w, 16.h, 18.w, 16.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _H1(AppStrings.privacy_notice_title.tr()),
                          SizedBox(height: 14),
                          _H2(AppStrings.privacy_purpose_identity.tr()),
                          SizedBox(height: 8),
                          _P(AppStrings.privacy_paragraph_intro.tr()),
                          SizedBox(height: 16),
                          _H2(AppStrings.privacy_types_of_personal_data.tr()),
                          SizedBox(height: 8),
                          _P(
                            AppStrings.privacy_acknowledge_processing_intro
                                .tr(),
                          ),
                          SizedBox(height: 10),
                          _Bullets([
                            AppStrings.privacy_bullet_basic_id.tr(),
                            AppStrings.privacy_bullet_wellness_data.tr(),
                            AppStrings.privacy_bullet_usage_data.tr(),
                          ]),
                          SizedBox(height: 18),
                          _H2(AppStrings.privacy_processing_and_parties.tr()),
                          SizedBox(height: 8),
                          _P(
                            AppStrings.privacy_processing_i_understand_intro
                                .tr(),
                          ),
                          SizedBox(height: 10),
                          _Bullets([
                            AppStrings.privacy_processing_bullet1.tr(),
                            AppStrings.privacy_processing_bullet2.tr(),
                            AppStrings.privacy_processing_bullet3.tr(),
                          ]),
                          SizedBox(height: 18),
                          _H2(AppStrings.privacy_storage_location.tr()),
                          SizedBox(height: 8),
                          _P(AppStrings.privacy_storage_paragraph.tr()),
                          SizedBox(height: 18),
                          _H2(AppStrings.privacy_purpose_limitation.tr()),
                          SizedBox(height: 8),
                          _P(AppStrings.privacy_purpose_used_for.tr()),
                          SizedBox(height: 10),
                          _Bullets([
                            AppStrings.privacy_purpose_bullet1.tr(),
                            AppStrings.privacy_purpose_bullet2.tr(),
                            AppStrings.privacy_purpose_bullet3.tr(),
                          ]),
                          SizedBox(height: 10),
                          _P(AppStrings.privacy_data_will_not_be_used.tr()),
                          SizedBox(height: 18),
                          _H2(AppStrings.privacy_data_subject_rights.tr()),
                          SizedBox(height: 8),
                          _P(AppStrings.privacy_rights_intro.tr()),
                          SizedBox(height: 10),
                          _Bullets([
                            AppStrings.privacy_rights_bullet1.tr(),
                            AppStrings.privacy_rights_bullet2.tr(),
                            AppStrings.privacy_rights_bullet3.tr(),
                            AppStrings.privacy_rights_bullet4.tr(),
                          ]),
                          SizedBox(height: 18),
                          _H2(AppStrings.privacy_compliance_marketing.tr()),
                          SizedBox(height: 8),
                          _P(AppStrings.privacy_compliance_paragraph1.tr()),
                          SizedBox(height: 10),
                          _P(AppStrings.privacy_compliance_paragraph2.tr()),
                          SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ),
                Divider(height: 1, thickness: 1, color: AppColors.borderLight),
                Padding(
                  padding: EdgeInsets.fromLTRB(18.w, 16.h, 18.w, 18.h),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56.h,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: AppColors.signInGradient,
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                        ),
                        onPressed: () {
                          context.read<AuthProvider>().setAcceptedTerms(true);
                          Navigator.of(context).pop();
                        },
                        child: Text(
                          AppStrings.agree.tr(),
                          style: AppTextStyles.button.copyWith(
                            color: AppColors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showError(String message) {
    final String msg = message == AppStrings.pleaseSignUpFirst
        ? AppStrings.pleaseSignUpFirst.tr()
        : message == AppStrings.invalidLoginCredentials
        ? AppStrings.invalidLoginCredentials.tr()
        : message == AppStrings.pleaseVerifyEmail
        ? AppStrings.pleaseVerifyEmail.tr()
        : message;
    NotificationService.show(
      context,
      msg,
      backgroundColor: AppColors.error,
    );
  }

  Future<void> _launchOAuth({required bool isGoogle}) async {
    final authProvider = context.read<AuthProvider>();

    final ok = isGoogle
        ? await authProvider.signInWithGoogle(intent: OAuthIntent.signup)
        : await authProvider.signInWithApple(intent: OAuthIntent.signup);

    if (!ok || !mounted) {
      if (!ok && authProvider.errorMessage != null) {
        _showError(authProvider.errorMessage!);
      }
      return;
    }

    if (mounted) {
      context.go(AppRoutes.loading);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final isIOS = defaultTargetPlatform == TargetPlatform.iOS;

    if (authProvider.isPasswordRecovery) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          authProvider.clearPasswordRecoveryFlag();
          context.push(AppRoutes.updatePassword);
        }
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
                      isPassword: true,
                      obscureText: authProvider.obscurePasswordSignUp,
                      onToggleVisibility: authProvider.toggleObscurePasswordSignUp,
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
                                  height: 22.w,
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
                              NotificationService.show(
                                context,
                                authProvider.errorMessage ?? AppStrings.failed.tr(),
                                backgroundColor: AppColors.error,
                              );
                              return;
                            }

                            if (authProvider.isAuthenticated) {
                              await LastAuthRouteHelper.clearLastAuthRoute();
                              context.push(AppRoutes.home);
                            } else {
                              await LastAuthRouteHelper.clearLastAuthRoute();
                              context.push(AppRoutes.emailVerification);
                            }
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
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (_) => const Center(
                                child: CircularProgressIndicator(),
                              ),
                            );
                            try {
                              await _launchOAuth(isGoogle: true);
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
                              showDialog(
                                context: context,
                                barrierDismissible: false,
                                builder: (_) => const Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                              try {
                                await _launchOAuth(isGoogle: false);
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

class _H1 extends StatelessWidget {
  final String text;
  const _H1(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextStyles.sectionHeader.copyWith(
        fontWeight: FontWeight.w700,
        fontSize: 20.sp,
        color: AppColors.textPrimary,
      ),
    );
  }
}

class _H2 extends StatelessWidget {
  final String text;
  const _H2(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextStyles.sectionHeader.copyWith(
        fontWeight: FontWeight.w700,
        fontSize: 18.sp,
        color: AppColors.textPrimary,
      ),
    );
  }
}

class _P extends StatelessWidget {
  final String text;
  const _P(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextStyles.bodySmall.copyWith(
        color: AppColors.textSecondary,
        fontFamily: AppTextStyles.fontFamily,
        fontSize: 14.sp,
        fontWeight: FontWeight.w400,
        height: 1.7,
      ),
    );
  }
}

class _Bullets extends StatelessWidget {
  final List<String> items;
  const _Bullets(this.items);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: items
          .map(
            (t) => Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 6.h),
                    child: Container(
                      width: 6.w,
                      height: 6.w,
                      decoration: BoxDecoration(
                        color: AppColors.textSecondary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      t,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                        fontFamily: AppTextStyles.fontFamily,
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w400,
                        height: 1.7,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}
