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

  @override
  void initState() {
    super.initState();
    // Remember last auth route so returning users land on SignIn after loading
    Future.microtask(
      () => LastAuthRouteHelper.setLastAuthRoute(AppRoutes.signin),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ─── Snack Helper ─────────────────────────────────────────────────────────────
  void _showSnack(String msg, Color color, {int seconds = 3}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        duration: Duration(seconds: seconds),
      ),
    );
  }

  // ─── Biometric Auth ───────────────────────────────────────────────────────────
  Future<void> _handleBiometricAuth() async {
    final bioProvider = context.read<BiometricProvider>();
    final authProvider = context.read<AuthProvider>();

    if (!bioProvider.enabled) {
      _showSnack(
        'Please enable biometric login first from settings',
        Colors.orange,
      );
      return;
    }

    final hasCredentials = await bioProvider.hasSavedCredentials();
    if (!hasCredentials) {
      _showSnack(
        'No saved credentials. Please sign in normally first.',
        Colors.orange,
      );
      return;
    }

    bioProvider.setLoading(true);

    try {
      // Step 1: Hardware check
      final localAuth = LocalAuthentication();
      if (!await localAuth.canCheckBiometrics ||
          !await localAuth.isDeviceSupported()) {
        _showSnack('Biometric not available on this device', Colors.red);
        return;
      }

      // Step 2: Prompt biometric
      final authenticated = await localAuth.authenticate(
        localizedReason: 'Authenticate to sign in',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
      if (!authenticated || !mounted) return;

      // Step 3: Try to restore session silently
      // - Email user:  real refresh token → setSession() → done ✅
      // - OAuth user (session alive):  already in memory → done ✅
      // - OAuth user (JWT still valid): setSession(jwt, jwt) → done ✅
      // - OAuth user (JWT expired >1hr): returns false → trigger fresh OAuth
      final ok = await authProvider.restoreSessionFromBiometric();
      if (!mounted) return;

      if (ok) {
        if (kDebugMode) debugPrint('✅ Biometric session restored → home');
        context.go(AppRoutes.home);
        return;
      }

      // Step 4: JWT expired → fresh OAuth (transparent to user)
      final provider = await authProvider.getSavedProviderType();
      if (kDebugMode) debugPrint('JWT expired, re-auth via ${provider.name}');

      if (provider == AuthProviderType.google) {
        _showSnack('Re-authenticating with Google…', Colors.blue, seconds: 3);
        await _launchOAuth(isGoogle: true);
      } else if (provider == AuthProviderType.apple) {
        _showSnack('Re-authenticating with Apple…', Colors.blue, seconds: 3);
        await _launchOAuth(isGoogle: false);
      } else {
        // Email user with expired token — should not happen normally
        await bioProvider.clearSavedCredentials();
        _showSnack(
          'Session expired. Please sign in with your password.',
          Colors.orange,
        );
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Biometric error: $e');
      _showSnack('Error: ${e.toString()}', Colors.red);
    } finally {
      if (mounted) bioProvider.setLoading(false);
    }
  }

  // ─── OAuth Launch + Wait + Navigate ──────────────────────────────────────────
  Future<void> _launchOAuth({required bool isGoogle}) async {
    final auth = context.read<AuthProvider>();
    final bio = context.read<BiometricProvider>();

    final ok = isGoogle
        ? await auth.signInWithGoogle(intent: OAuthIntent.signin)
        : await auth.signInWithApple(intent: OAuthIntent.signin);

    if (!ok || !mounted) return;

    // Navigate to the login callback route immediately so the app shows
    // the callback/loading screen instead of the SignIn screen while
    // the external OAuth flow completes and returns to the app.
    if (mounted) context.go(AppRoutes.loginCallback);

    // Poll for signed-in user (NOT for long refresh token — Google always gives 12 chars)
    final signedIn = await auth.waitForSignedInUser();
    if (!mounted) return;

    if (signedIn) {
      final session = SupabaseService.auth.currentSession;
      final user = SupabaseService.currentUser;

      // Save credentials for next biometric use
      if (user?.email != null && session != null) {
        await bio.saveCredentials(
          email: user!.email!,
          accessToken: session.accessToken,
          refreshToken:
              session.refreshToken, // 12 chars for Google — stored anyway
        );
      }

      if (kDebugMode) debugPrint('✅ OAuth complete → home');
      if (mounted) context.go(AppRoutes.home);
    } else {
      _showSnack('Sign in timed out. Please try again.', Colors.red);
    }
  }

  // ─── Build ────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    // Error snack — show once per error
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
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg), backgroundColor: AppColors.error),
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
                      // ── Logo ────────────────────────────────────────────────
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

                      // ── Biometric Button ─────────────────────────────────────
                      Consumer<BiometricProvider>(
                        builder: (context, bio, _) => GestureDetector(
                          onTap: bio.isLoading ? null : _handleBiometricAuth,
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
                                          colorFilter: const ColorFilter.mode(
                                            Colors.white,
                                            BlendMode.srcIn,
                                          ),
                                        ),
                                        SizedBox(width: 10.w),
                                        Text(
                                          'Continue with Biometrics',
                                          style: AppTextStyles.button.copyWith(
                                            fontSize: 15.sp,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 14.h),

                      // ── OR Divider ───────────────────────────────────────────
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

                      // ── Email Label + Field ──────────────────────────────────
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
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return AppStrings.pleaseEnterEmail.tr();
                          }
                          if (!v.contains('@')) {
                            return AppStrings.pleaseEnterValidEmail.tr();
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 14.h),

                      // ── Password Label + Field ───────────────────────────────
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
                          onPressed: authProvider.toggleObscurePasswordSignIn,
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return AppStrings.pleaseEnterPassword.tr();
                          }
                          return null;
                        },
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

                      // ── Sign In Button ───────────────────────────────────────
                      AppFadeSlide(
                        delay: const Duration(milliseconds: 120),
                        child: GradientButton(
                          text: AppStrings.signIn.tr(),
                          isLoading: authProvider.isLoading,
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
                              // Email users get real long refresh tokens (>50 chars)
                              if (rt != null && rt.length > 50) {
                                await bio.saveCredentials(
                                  email: _emailController.text.trim(),
                                  accessToken: session?.accessToken,
                                  refreshToken: rt,
                                );
                              }
                              context.go(AppRoutes.home);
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

                      // ── Social Buttons ───────────────────────────────────────
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Google
                          GestureDetector(
                            onTap: () async {
                              // Show blocking progress so SignIn screen isn't visible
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

                          SizedBox(width: 16.w),

                          // Apple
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
            ),
          ),
        ),
      ),
    );
  }
}
