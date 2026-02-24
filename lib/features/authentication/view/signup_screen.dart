import 'package:afiawellness/core/services/supabase_service.dart';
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
import '../../../core/components/animated_fade_slide.dart';
import '../../../core/components/responsive_scaffold.dart';
import '../viewmodel/auth_provider.dart';
import '../viewmodel/biometric_provider.dart';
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
                          'First Registration Consent',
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
                        children: const [
                          _H1('Privacy Notice & Data Processing Consent'),
                          SizedBox(height: 14),
                          _H2('Purpose & Identity'),
                          SizedBox(height: 8),
                          _P(
                            'Afia is a digital preventive health and wellness platform that helps users understand their overall health status and improve their lifestyle through analyzing behavioral and physiological data, without providing medical diagnosis.',
                          ),
                          SizedBox(height: 16),
                          _H2('Types of Personal Data'),
                          SizedBox(height: 8),
                          _P(
                            'I acknowledge and agree that Afia may collect and process my personal data, including but not limited to:',
                          ),
                          SizedBox(height: 10),
                          _Bullets([
                            'Basic identification data (such as name and email).',
                            'Wellness, activity, sleep, and physiological data received from connected wearable devices.',
                            'Application usage data.',
                          ]),
                          SizedBox(height: 18),
                          _H2('Processing & Parties'),
                          SizedBox(height: 8),
                          _P('I understand that:'),
                          SizedBox(height: 10),
                          _Bullets([
                            'Afia acts as the Data Controller.',
                            'Data is processed through approved technical systems and trusted service providers acting on behalf of Afia and strictly under its instructions.',
                            'Data processing and transfer are limited to what is necessary to deliver Afia services.',
                          ]),
                          SizedBox(height: 18),
                          _H2('Storage & Location'),
                          SizedBox(height: 8),
                          _P(
                            'I acknowledge that my data is stored and processed using secure technical infrastructure, with appropriate organizational and technical safeguards in accordance with the Personal Data Protection Law (PDPL) and National Data Management Office (NDMO) regulations.',
                          ),
                          SizedBox(height: 18),
                          _H2('Purpose Limitation'),
                          SizedBox(height: 8),
                          _P('My data is used strictly for:'),
                          SizedBox(height: 10),
                          _Bullets([
                            'Delivering and improving Afia services.',
                            'Analyzing my general wellness status within a non-diagnostic preventive scope.',
                            'Enhancing user experience and platform development.',
                          ]),
                          SizedBox(height: 10),
                          _P(
                            'My data will not be used for any other purposes.',
                          ),
                          SizedBox(height: 18),
                          _H2('Data Subject Rights'),
                          SizedBox(height: 8),
                          _P('I acknowledge my rights under PDPL, including:'),
                          SizedBox(height: 10),
                          _Bullets([
                            'The right to access my personal data.',
                            'The right to request correction or updating.',
                            'The right to request deletion or destruction when the legal purpose ceases.',
                            'The right to withdraw my consent, noting that this may affect access to Afia services.',
                          ]),
                          SizedBox(height: 18),
                          _H2('Compliance & Marketing'),
                          SizedBox(height: 8),
                          _P(
                            'Afia confirms its full compliance with all regulations issued by the National Data Management Office, including the Personal Data Protection Law.',
                          ),
                          SizedBox(height: 10),
                          _P(
                            'Afia also confirms that no personal or contact data will be used for marketing or promotional purposes.',
                          ),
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
                          'Agree',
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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.error),
    );
  }

  // ─── OAuth Launch + Wait + Navigate ──────────────────────────────────────────
  Future<void> _launchOAuth({required bool isGoogle}) async {
    final authProvider = context.read<AuthProvider>();
    final bio          = context.read<BiometricProvider>();

    final ok = isGoogle
      ? await authProvider.signInWithGoogle(intent: OAuthIntent.signup)
      : await authProvider.signInWithApple(intent: OAuthIntent.signup);

    if (!ok || !mounted) {
      if (!ok && authProvider.errorMessage != null) {
        _showError(authProvider.errorMessage!);
      }
      return;
    }

    // Navigate to the login callback route immediately so the app shows
    // the callback/loading screen instead of the SignUp screen while
    // the external OAuth flow completes and returns to the app.
    if (mounted) context.go(AppRoutes.loginCallback);

    // Poll for signed-in user
    final signedIn = await authProvider.waitForSignedInUser();
    if (!mounted) return;

    if (signedIn) {
      final session = SupabaseService.auth.currentSession;
      final user    = SupabaseService.currentUser;

      // Save credentials for next biometric use
      if (user?.email != null && session != null) {
        await bio.saveCredentials(
          email:        user!.email!,
          accessToken:  session.accessToken,
          refreshToken: session.refreshToken,
        );
      }

      if (mounted) context.go(AppRoutes.home);
    } else {
      _showError('Sign up timed out. Please try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    
    if (authProvider.isPasswordRecovery) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          authProvider.clearPasswordRecoveryFlag();
          context.push(AppRoutes.updatePassword);
        }
      });
    }
    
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
                                      'I consent to processing my personal data',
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
                                      'View Agreement',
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

                          
                          if (authProvider.isAuthenticated) {
                            context.push(AppRoutes.home);
                          } else {
                            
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
                      
                      children: [
                        GestureDetector(
                          onTap: () async {
                            // Show blocking progress so SignUp screen isn't visible while launching browser
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (_) => const Center(child: CircularProgressIndicator()),
                            );
                            try {
                              await _launchOAuth(isGoogle: true);
                            } finally {
                              if (mounted && Navigator.of(context).canPop()) Navigator.of(context).pop();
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
                            // Show blocking progress so SignUp screen isn't visible while launching browser
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (_) => const Center(child: CircularProgressIndicator()),
                            );
                            try {
                              await _launchOAuth(isGoogle: false);
                            } finally {
                              if (mounted && Navigator.of(context).canPop()) Navigator.of(context).pop();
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
