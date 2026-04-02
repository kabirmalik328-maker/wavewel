import 'package:afiawellness/shared/components/animated_fade_slide.dart';
import 'package:afiawellness/shared/components/custom_text_field.dart';
import 'package:afiawellness/shared/components/gradient_button.dart';
import 'package:afiawellness/shared/components/responsive_scaffold.dart';
import 'package:afiawellness/shared/services/supabase_service.dart';
import 'package:afiawellness/core/utils/app_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../shared/services/notification_service.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import '../../../core/utils/app_icons.dart';
import '../viewmodel/auth_provider.dart';
import 'widgets/app_logo_widget.dart';
import 'widgets/auth_header_widget.dart';

class UpdatePasswordScreen extends StatefulWidget {
  const UpdatePasswordScreen({super.key});

  @override
  State<UpdatePasswordScreen> createState() => _UpdatePasswordScreenState();
}

class _UpdatePasswordScreenState extends State<UpdatePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pass1 = TextEditingController();
  final _pass2 = TextEditingController();

  @override
  void dispose() {
    _pass1.dispose();
    _pass2.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {Color? bgColor}) {
    NotificationService.show(
      context,
      message,
      backgroundColor: bgColor ?? AppColors.error,
    );
  }

  Future<void> _onUpdatePressed() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final authProvider = context.read<AuthProvider>();

    final ok = await authProvider.updatePassword(_pass1.text);

    if (!context.mounted) return;

    if (ok) {
      _showSnackBar(
        AppStrings.passwordUpdated.tr(),
        bgColor: AppColors.primaryGreen,
      );

      await Future.delayed(const Duration(seconds: 1));

      if (!context.mounted) return;

      await SupabaseService.signOut();

      if (!context.mounted) return;

      context.go(AppRoutes.signin);
    } else {
      _showSnackBar(authProvider.errorMessage ?? AppStrings.failed.tr());
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return OrientationBuilder(
      builder: (context, orientation) {
        return SafeArea(
          child: ResponsiveScaffold(
            backgroundColor: AppColors.backgroundColor,
            body: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: 360.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppFadeSlide(
                              child: const AppLogoWidget(showText: true),
                            ),

                            SizedBox(height: 32.h),

                            AuthHeaderWidget(
                              title: AppStrings.updatePasswordTitle,
                              subtitle: AppStrings.updatePasswordSubtitle,
                            ),

                            SizedBox(height: 32.h),

                            Form(
                              key: _formKey,
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
                              child: Column(
                                children: [
                                  CustomTextField(
                                    label: AppStrings.newPassword.tr(),
                                    hint: AppStrings.enterPassword.tr(),
                                    controller: _pass1,
                                    obscureText:
                                        authProvider.obscurePasswordSignUp,
                                    keyboardType: TextInputType.visiblePassword,
                                    textInputAction: TextInputAction.next,
                                    autofillHints: const [
                                      AutofillHints.newPassword,
                                    ],
                                    prefixIcon: Padding(
                                      padding: EdgeInsets.all(14.w),
                                      child: SvgPicture.asset(
                                        AppImages.lock,
                                        width: 18.w,
                                        height: 18.h,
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
                                      onPressed: authProvider
                                          .toggleObscurePasswordSignUp,
                                    ),
                                    validator: (v) {
                                      if (v == null || v.trim().isEmpty) {
                                        return AppStrings.pleaseEnterPassword
                                            .tr();
                                      }
                                      if (v.length < 8) {
                                        return AppStrings.minEightCharacters
                                            .tr();
                                      }
                                      return null;
                                    },
                                  ),

                                  SizedBox(height: 16.h),

                                  CustomTextField(
                                    label: AppStrings.confirmPassword.tr(),
                                    hint: AppStrings.confirmPassword.tr(),
                                    controller: _pass2,
                                    obscureText: true,
                                    keyboardType: TextInputType.visiblePassword,
                                    textInputAction: TextInputAction.done,
                                    autofillHints: const [
                                      AutofillHints.newPassword,
                                    ],
                                    onFieldSubmitted: (_) async {
                                      if (authProvider.isLoading) return;
                                      await _onUpdatePressed();
                                    },
                                    prefixIcon: Padding(
                                      padding: EdgeInsets.all(14.w),
                                      child: SvgPicture.asset(
                                        AppImages.lock,
                                        width: 18.w,
                                        height: 18.h,
                                        colorFilter: const ColorFilter.mode(
                                          AppColors.textHint,
                                          BlendMode.srcIn,
                                        ),
                                      ),
                                    ),
                                    validator: (v) {
                                      if (v == null || v.trim().isEmpty) {
                                        return AppStrings.confirmPassword.tr();
                                      }
                                      if (v != _pass1.text) {
                                        return AppStrings.passwordsDoNotMatch
                                            .tr();
                                      }
                                      return null;
                                    },
                                  ),

                                  SizedBox(height: 24.h),

                                  AppFadeSlide(
                                    delay: const Duration(milliseconds: 140),
                                    child: GradientButton(
                                      text: AppStrings.updatePassword.tr(),
                                      isLoading: authProvider.isLoading,
                                      gradient: AppColors.signInGradient,
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.signInShadow
                                              .withOpacity(0.20),
                                          offset: Offset(0, 4.h),
                                          blurRadius: 6.r,
                                          spreadRadius: -4.r,
                                        ),
                                        BoxShadow(
                                          color: AppColors.signInShadow
                                              .withOpacity(0.20),
                                          offset: Offset(0, 10.h),
                                          blurRadius: 15.r,
                                          spreadRadius: -3.r,
                                        ),
                                      ],
                                      onPressed: () async {
                                        if (authProvider.isLoading) return;
                                        await _onUpdatePressed();
                                      },
                                    ),
                                  ),
                                ],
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
          ),
        );
      },
    );
  }
}
