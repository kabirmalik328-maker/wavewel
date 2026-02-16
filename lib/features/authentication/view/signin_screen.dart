import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:afiawellness/core/utils/app_images.dart';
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

  bool _consentChecked = false;
  bool _snackShown = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ----------------------------
  // Agreement dialog
  // ----------------------------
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
              color: Colors.white,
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
                          setState(() => _consentChecked = true);
                          Navigator.of(context).pop();
                        },
                        child: Text(
                          'Agree',
                          style: AppTextStyles.button.copyWith(
                            color: Colors.white,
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

  // ----------------------------
  // Biometric auth
  // ----------------------------
  Future<void> _handleBiometricAuth(BuildContext context) async {
    final bioProvider = context.read<BiometricProvider>();
    final authProvider = context.read<AuthProvider>();

    // If in-app biometric is disabled, give visible feedback instead of silently returning
    if (!bioProvider.enabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.enableFingerprintLogin.tr()),
          backgroundColor: AppColors.error,
        ),
      );
      if (kDebugMode) debugPrint('BIOMETRIC: attempt while disabled (in-app)');
      return;
    }

    bioProvider.setLoading(true);
    if (kDebugMode)
      debugPrint('BIOMETRIC: start enabled=${bioProvider.enabled}');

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

      if (kDebugMode)
        debugPrint('BIOMETRIC: canCheck=$canCheck supported=$supported');
      if (!context.mounted) return;

      if (!canCheck || !supported) {
        safePop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.biometricNotAvailable.tr()),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      final biometricOk = await localAuth.authenticate(
        localizedReason: AppStrings.signInWithBiometrics.tr(),
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );

      if (kDebugMode) debugPrint('BIOMETRIC: authenticate result=$biometricOk');
      if (!context.mounted) return;

      safePop();

      if (!biometricOk) {
        if (kDebugMode)
          debugPrint('BIOMETRIC: authentication cancelled/failed by user');
        return;
      }

      // If already signed in, go Home immediately
      if (SupabaseService.auth.currentUser != null) {
        if (kDebugMode)
          debugPrint('BIOMETRIC: already authenticated -> navigate Home');
        context.push(AppRoutes.home);
        return;
      }

      // Try saved credentials first, then pending stored creds
      String? email = await bioProvider.getSavedEmail();
      String? pass = await bioProvider.getSavedPassword();
      email ??= authProvider.pendingEmail;
      pass ??= authProvider.pendingPassword;

      if (kDebugMode)
        debugPrint(
          'BIOMETRIC: savedEmail=${email != null} pendingEmail=${authProvider.pendingEmail != null}',
        );

      if (email == null ||
          email.trim().isEmpty ||
          pass == null ||
          pass.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.biometricNoSavedCredentials.tr()),
            backgroundColor: AppColors.error,
          ),
        );
        if (kDebugMode) debugPrint('BIOMETRIC: missing credentials, aborting');
        return;
      }

      // Optional: verify the device id saved on server matches this device.
      try {
        final localDeviceId = await bioProvider.getDeviceId();
        final profile = await SupabaseService.getProfile();
        final serverDeviceId = profile?['biometric_device_id'] as String?;
        if (serverDeviceId != null &&
            localDeviceId != null &&
            serverDeviceId != localDeviceId) {
          // Device mismatch — clear saved creds and prompt user to re-authenticate
          if (kDebugMode)
            debugPrint('BIOMETRIC: device id mismatch, clearing local creds');
          await bioProvider.clearSavedCredentials();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppStrings.biometricNoSavedCredentials.tr()),
              backgroundColor: AppColors.error,
            ),
          );
          return;
        }
      } catch (_) {}

      final ok = await authProvider.signInWithEmail(
        email: email.trim(),
        password: pass,
      );

      if (kDebugMode) debugPrint('BIOMETRIC: signInWithEmail returned=$ok');
      if (!context.mounted) return;

      if (!ok) {
        if (kDebugMode)
          debugPrint(
            'BIOMETRIC: signInWithEmail failed with error: ${authProvider.errorMessage}',
          );

        // If the saved credentials are invalid, clear them so next time
        // biometric won't try the same bad creds and inform the user to
        // sign-in manually to re-save credentials.
        if (authProvider.errorMessage == AppStrings.invalidLoginCredentials) {
          final bio = context.read<BiometricProvider>();
          await bio.clearSavedCredentials();
          if (kDebugMode)
            debugPrint(
              'BIOMETRIC: cleared stored credentials due to invalid login',
            );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(AppStrings.biometricNoSavedCredentials.tr()),
              backgroundColor: AppColors.error,
            ),
          );
          return;
        }

        final String msg =
            authProvider.errorMessage == AppStrings.pleaseSignUpFirst
            ? AppStrings.pleaseSignUpFirst.tr()
            : authProvider.errorMessage == AppStrings.pleaseVerifyEmail
            ? AppStrings.pleaseVerifyEmail.tr()
            : (authProvider.errorMessage ?? AppStrings.biometricSignInFailed)
                  .toString();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: AppColors.error),
        );
        return;
      }

      if (kDebugMode)
        debugPrint('BIOMETRIC: sign-in succeeded — navigating to Home');
      if (!context.mounted) return;
      context.push(AppRoutes.home);
    } finally {
      if (context.mounted) bioProvider.setLoading(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    // snackbar once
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
            body: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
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
                          

                          // ✅ Logo section like image
                          AppFadeSlide(
                            child: const Center(
                              child: AppLogoWidget(showText: true),
                            ),
                          ),

                          SizedBox(height: 10.h),

                          // ✅ subtitle "Sign in to continue"
                          Text(
                            AppStrings.signincontinue.tr(),
                            style: AppTextStyles.subtitle.copyWith(
                              color: AppColors.textSecondary,
                            ),
                            textAlign: TextAlign.center,
                          ),

                          SizedBox(height: 10.h),

                          // ✅ Continue with biometrics button (TOP)
                          Consumer<BiometricProvider>(
                            builder: (context, biometricProvider, child) {
                              return GestureDetector(
                                onTap:
                                    (biometricProvider.isLoading ||
                                        !biometricProvider.enabled ||
                                        !biometricProvider.hasStoredCredentials)
                                    ? null
                                    : () => _handleBiometricAuth(context),
                                child: Opacity(
                                  opacity:
                                      (biometricProvider.enabled &&
                                          biometricProvider
                                              .hasStoredCredentials)
                                      ? 1.0
                                      : 0.5,
                                  child: Container(
                                    height: 52.h,
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      gradient: AppColors.biometricGradient,
                                      borderRadius: BorderRadius.circular(12.r),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors
                                              .biometricGradientStart
                                              .withOpacity(0.20),
                                          offset: Offset(0, 4.h),
                                          blurRadius: 6.r,
                                          spreadRadius: -4.r,
                                        ),
                                        BoxShadow(
                                          color: AppColors
                                              .biometricGradientStart
                                              .withOpacity(0.20),
                                          offset: Offset(0, 10.h),
                                          blurRadius: 15.r,
                                          spreadRadius: -3.r,
                                        ),
                                      ],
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
                                                  'Continue with Biometrics',
                                                  style: AppTextStyles.button
                                                      .copyWith(
                                                        fontSize: 15.sp,
                                                      ),
                                                ),
                                              ],
                                            ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),

                          SizedBox(height: 14.h),

                          // ✅ OR divider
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

                          // ✅ Email label then field (like image)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              AppStrings.email.tr(),
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          // SizedBox(height: 8.h),
                          CustomTextField(
                            label: '',
                            hint: AppStrings.email.tr(),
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

                          SizedBox(height: 14.h),

                          // ✅ Password label then field (like image)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              AppStrings.password.tr(),
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          SizedBox(height: 4.h),
                          CustomTextField(
                            label: '',
                            hint: AppStrings.password.tr(),
                            controller: _passwordController,
                            obscureText: authProvider.obscurePasswordSignIn,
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
                            suffixIcon: IconButton(
                              icon: Icon(
                                authProvider.obscurePasswordSignIn
                                    ? AppIcons.visibilityOutlined
                                    : AppIcons.visibilityOffOutlined,
                                color: AppColors.textHint,
                              ),
                              onPressed:
                                  authProvider.toggleObscurePasswordSignIn,
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return AppStrings.pleaseEnterPassword.tr();
                              }
                              return null;
                            },
                          ),

                          SizedBox(height: 0.h),

                          // ✅ Forgot password right aligned (under password)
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

                          // ✅ Consent box (below forgot)
                          Container(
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
                                        value: _consentChecked,
                                        onChanged: (v) => setState(
                                          () => _consentChecked = v ?? false,
                                        ),
                                        activeColor: AppColors.primaryGreen,
                                        checkColor: Colors.white,
                                        side: const BorderSide(
                                          color:
                                              AppColors.consentDialogTextGray,
                                          width: 1.2,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            3.r,
                                          ),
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
                                          style: AppTextStyles.bodyMedium
                                              .copyWith(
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
                                          style: AppTextStyles.bodyMedium
                                              .copyWith(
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

                          SizedBox(height: 14.h),

                          // ✅ Sign in button (below consent)
                          AppFadeSlide(
                            delay: const Duration(milliseconds: 120),
                            child: GradientButton(
                              text: AppStrings.signIn.tr(),
                              isLoading: authProvider.isLoading,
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
                                if (!_formKey.currentState!.validate()) return;

                                if (!_consentChecked) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Please consent first.'),
                                      backgroundColor: AppColors.error,
                                    ),
                                  );
                                  return;
                                }

                                final success = await authProvider
                                    .signInWithEmail(
                                      email: _emailController.text.trim(),
                                      password: _passwordController.text,
                                    );

                                if (!context.mounted) return;

                                if (success) {
                                  final bio = context.read<BiometricProvider>();
                                  await bio.saveCredentials(
                                    email: _emailController.text.trim(),
                                    password: _passwordController.text,
                                  );
                                  context.push(AppRoutes.home);
                                } else if (authProvider.errorMessage != null) {
                                  final String msg =
                                      authProvider.errorMessage ==
                                          AppStrings.pleaseSignUpFirst
                                      ? AppStrings.pleaseSignUpFirst.tr()
                                      : authProvider.errorMessage ==
                                            AppStrings.invalidLoginCredentials
                                      ? AppStrings.invalidLoginCredentials.tr()
                                      : authProvider.errorMessage ==
                                            AppStrings.pleaseVerifyEmail
                                      ? AppStrings.pleaseVerifyEmail.tr()
                                      : authProvider.errorMessage!;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(msg),
                                      backgroundColor: AppColors.error,
                                    ),
                                  );
                                }
                              },
                            ),
                          ),

                          SizedBox(height: 14.h),

                          Text(
                            'Sign in using your account',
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
                                  final auth = context.read<AuthProvider>();
                                  final success = await auth.signInWithGoogle(
                                    intent: OAuthIntent.signin,
                                  );
                                  if (!success &&
                                      context.mounted &&
                                      auth.errorMessage != null) {
                                    final String msg =
                                        auth.errorMessage ==
                                            AppStrings.pleaseSignUpFirst
                                        ? AppStrings.pleaseSignUpFirst.tr()
                                        : auth.errorMessage ==
                                              AppStrings.invalidLoginCredentials
                                        ? AppStrings.invalidLoginCredentials
                                              .tr()
                                        : auth.errorMessage ==
                                              AppStrings.pleaseVerifyEmail
                                        ? AppStrings.pleaseVerifyEmail.tr()
                                        : auth.errorMessage!;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(msg),
                                        backgroundColor: AppColors.error,
                                      ),
                                    );
                                  }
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
                                  final auth = context.read<AuthProvider>();
                                  final success = await auth.signInWithApple(
                                    intent: OAuthIntent.signin,
                                  );
                                  if (!success &&
                                      context.mounted &&
                                      auth.errorMessage != null) {
                                    final String msg =
                                        auth.errorMessage ==
                                            AppStrings.pleaseSignUpFirst
                                        ? AppStrings.pleaseSignUpFirst.tr()
                                        : auth.errorMessage ==
                                              AppStrings.invalidLoginCredentials
                                        ? AppStrings.invalidLoginCredentials
                                              .tr()
                                        : auth.errorMessage ==
                                              AppStrings.pleaseVerifyEmail
                                        ? AppStrings.pleaseVerifyEmail.tr()
                                        : auth.errorMessage!;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(msg),
                                        backgroundColor: AppColors.error,
                                      ),
                                    );
                                  }
                                },
                                child: Container(
                                  height: 56.h,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 14.w,
                                  ),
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
                );
              },
            ),
          ),
        );
      },
    );
  }
}

// ----------------------------
// Helpers (outside State class)
// ----------------------------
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
