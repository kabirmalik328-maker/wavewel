import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:afiawellness/core/utils/app_images.dart';
import 'package:afiawellness/core/utils/last_auth_route_helper.dart';
import 'package:afiawellness/features/authentication/view/widgets/app_logo_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:local_auth/local_auth.dart';
import '../../../core/services/notification_service.dart';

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
  bool _snackShown = false;
  late Future<List<dynamic>> _biometricFuture;

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => LastAuthRouteHelper.setLastAuthRoute(AppRoutes.signin),
    );
    _initBiometricFuture();
  }

  void _initBiometricFuture() {
    final bio = context.read<BiometricProvider>();
    _biometricFuture = Future.wait([
      bio.getSavedEmail(),
      bio.validateStoredCredentials(),
      LastAuthRouteHelper.getLastAuthRoute(),
    ]);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showSnack(String msg, Color color, {int seconds = 3}) {
    if (!mounted) return;
    NotificationService.show(
      context,
      msg,
      backgroundColor: color,
      duration: Duration(seconds: seconds),
    );
  }

  Future<void> _handleBiometricAuth() async {
    final bioProvider = context.read<BiometricProvider>();
    final authProvider = context.read<AuthProvider>();

    if (!bioProvider.enabled) {
      _showSnack(
        AppStrings.pleaseEnableBiometricLoginFirst.tr(),
        Colors.orange,
      );
      return;
    }

    final hasCredentials = await bioProvider.hasSavedCredentials();
    if (!hasCredentials) {
      _showSnack(AppStrings.biometricNoSavedCredentials.tr(), Colors.orange);
      return;
    }

    bioProvider.setLoading(true);

    try {
      final localAuth = LocalAuthentication();
      if (!await localAuth.canCheckBiometrics ||
          !await localAuth.isDeviceSupported()) {
        _showSnack(AppStrings.biometricNotAvailable.tr(), Colors.red);
        return;
      }
      final authenticated = await localAuth.authenticate(
        localizedReason: AppStrings.biometricAuthReason.tr(),
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
      if (!authenticated || !mounted) return;
      final ok = await authProvider.restoreSessionFromBiometric();
      if (!mounted) return;

      if (ok) {
        if (kDebugMode) debugPrint('✅ Biometric session restored → home');
        await LastAuthRouteHelper.clearLastAuthRoute();
        context.go(AppRoutes.home);
        return;
      }
      final provider = await authProvider.getSavedProviderType();
      if (kDebugMode) debugPrint('JWT expired, re-auth via ${provider.name}');

      if (provider == AuthProviderType.google) {
        _showSnack(
          AppStrings.reauthenticatingWithGoogle.tr(),
          Colors.blue,
          seconds: 3,
        );
        await _launchOAuth(isGoogle: true);
      } else if (provider == AuthProviderType.apple) {
        _showSnack(
          AppStrings.reauthenticatingWithApple.tr(),
          Colors.blue,
          seconds: 3,
        );
        await _launchOAuth(isGoogle: false);
      } else {
        await bioProvider.clearSavedCredentials();
        _showSnack(
          AppStrings.sessionExpiredPleaseSignInPassword.tr(),
          Colors.orange,
        );
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Biometric error: $e');
      _showSnack(
        '${AppStrings.errorOccurred.tr()}: ${e.toString()}',
        Colors.red,
      );
    } finally {
      if (mounted) bioProvider.setLoading(false);
    }
  }

  Future<void> _launchOAuth({required bool isGoogle}) async {
    final auth = context.read<AuthProvider>();

    final ok = isGoogle
        ? await auth.signInWithGoogle(intent: OAuthIntent.signin)
        : await auth.signInWithApple(intent: OAuthIntent.signin);

    if (!ok || !mounted) {
      if (!ok && auth.errorMessage != null) {
        _showSnack(auth.errorMessage!, Colors.red);
      }
      return;
    }

    context.go(AppRoutes.loading);
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final isIOS = defaultTargetPlatform == TargetPlatform.iOS;
    if (authProvider.errorMessage == null) {
      _snackShown = false;
    } else if (!_snackShown) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final raw = authProvider.errorMessage!;
        final msg = raw == AppStrings.pleaseSignUpFirst
            ? AppStrings.pleaseSignUpFirst.tr()
            : raw == AppStrings.invalidLoginCredentials
            ? AppStrings.invalidLoginCredentials.tr()
            : raw == AppStrings.pleaseVerifyEmail
            ? AppStrings.pleaseVerifyEmail.tr()
            : raw;
        if (msg.isNotEmpty) {
          NotificationService.show(
            context,
            msg,
            backgroundColor: AppColors.error,
          );
        }
        authProvider.clearError();
      });
      _snackShown = true;
    }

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
                        builder: (context, bio, _) => FutureBuilder<List<dynamic>>(
                          future: _biometricFuture,
                          builder: (context, snap) {
                            final savedEmail = snap.hasData
                                ? snap.data![0] as String?
                                : null;
                            final storedValid = snap.hasData
                                ? snap.data![1] as bool
                                : false;
                            final lastAuthRoute = snap.hasData
                                ? snap.data![2] as String?
                                : null;
                            // Biometric button should only appear when:
                            // 1. Biometrics have been enabled via the menu and
                            //    we have valid stored credentials, and
                            // 2. The user is on the sign‑in screen itself (not
                            //    immediately after signup or on first launch).
                            if (!bio.enabled ||
                                !storedValid ||
                                savedEmail == null ||
                                lastAuthRoute != AppRoutes.signin) {
                              return const SizedBox.shrink();
                            }
                            return GestureDetector(
                              onTap: bio.isLoading
                                  ? null
                                  : _handleBiometricAuth,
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
                                              style: AppTextStyles.button
                                                  .copyWith(fontSize: 15.sp),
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
                        onToggleVisibility: authProvider.toggleObscurePasswordSignIn,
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
                            if (!_formKey.currentState!.validate()) return;
                            final success = await authProvider.signInWithEmail(
                              email: _emailController.text.trim(),
                              password: _passwordController.text,
                            );
                            if (!mounted) return;
                            if (success) {
                              final bio = context.read<BiometricProvider>();
                              final session =
                                  SupabaseService.auth.currentSession;
                              final rt = session?.refreshToken;
                              if (bio.enabled) {
                                await bio.saveIfAvailable(
                                  email: _emailController.text.trim(),
                                  accessToken: session?.accessToken,
                                  refreshToken: rt,
                                );
                              }
                              await LastAuthRouteHelper.clearLastAuthRoute();
                              final currentUser =
                                  SupabaseService.auth.currentUser;
                              final provider =
                                  (currentUser?.appMetadata['provider']
                                              ?.toString() ??
                                          '')
                                      .toLowerCase();
                              final isEmailProvider =
                                  provider.isEmpty || provider == 'email';
                              final isVerified =
                                  currentUser?.emailConfirmedAt != null;

                              if (isEmailProvider && !isVerified) {
                                context.go(AppRoutes.emailVerification);
                              } else {
                                context.go(AppRoutes.home);
                              }
                            }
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
                                  await _launchOAuth(isGoogle: false);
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
