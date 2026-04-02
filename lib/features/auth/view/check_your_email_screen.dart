import 'package:afiawellness/shared/components/animated_fade_slide.dart';
import 'package:afiawellness/shared/components/gradient_button.dart';
import 'package:afiawellness/shared/components/responsive_scaffold.dart';
import 'package:afiawellness/shared/services/notification_service.dart';
import 'package:afiawellness/features/auth/view/widgets/back_button_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_text_styles.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import '../../../core/utils/app_icons.dart';
// import '../view/viewmodel/check_your_email_controller.dart';
import '../viewmodel/auth_provider.dart';
import '../viewmodel/check_your_email_viewmodel.dart';
import 'widgets/email_icon_widget.dart';

class CheckYourEmailScreen extends StatefulWidget {
  final String email;

  const CheckYourEmailScreen({super.key, required this.email});

  @override
  State<CheckYourEmailScreen> createState() => _CheckYourEmailScreenState();
}

class _CheckYourEmailScreenState extends State<CheckYourEmailScreen> {
  late final CheckYourEmailViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = CheckYourEmailViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<CheckYourEmailViewModel>.value(
      value: _viewModel,
      child: Consumer<CheckYourEmailViewModel>(
        builder: (context, vm, _) {
          return SafeArea(
            child: OrientationBuilder(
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
                            child: Padding(
                              padding: EdgeInsets.only(top: 24.h),
                              child: ConstrainedBox(
                                constraints: BoxConstraints(maxWidth: 360.w),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                              Align(
                                alignment: Alignment.centerLeft,
                                child: BackButtonWidget(
                                  text: AppStrings.backToSignIn,
                                  onTap: () => Navigator.of(context).pop(),
                                ),
                              ),

                              SizedBox(height: 160.h),

                              EmailIconWidget(icon: Icons.check, size: 96),

                              SizedBox(height: 32.h),

                              Text(
                                AppStrings.checkYourEmail.tr(),
                                style: AppTextStyles.heading2.copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontFamily: AppTextStyles.fontFamily,
                                  color: AppColors.textPrimary,
                                ),
                                textAlign: TextAlign.center,
                              ),

                              SizedBox(height: 16.h),

                              Text(
                                AppStrings.verificationEmailSent.tr(),
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.textSecondary,
                                  fontFamily: AppTextStyles.fontFamily,
                                  fontWeight: FontWeight.w400,
                                ),
                                textAlign: TextAlign.center,
                              ),

                              SizedBox(height: 12.h),

                              Text(
                                widget.email,
                                style: AppTextStyles.emailText.copyWith(
                                  color: AppColors.primaryGreen,
                                  fontWeight: FontWeight.w600,
                                ),
                                textAlign: TextAlign.center,
                              ),

                              SizedBox(height: 32.h),

                              Text(
                                AppStrings.emailVerificationNote.tr(),
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                                textAlign: TextAlign.center,
                              ),

                              SizedBox(height: 24.h),

                              AppFadeSlide(
                                delay: const Duration(milliseconds: 140),
                                child: GradientButton(
                                  text: AppStrings.openEmailApp.tr(),
                                  isLoading: false,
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
                                  icon: Icon(
                                    AppIcons.emailOutlined,
                                    color: AppColors.white,
                                    size: 20.sp,
                                  ),
                                  onPressed: () {
                                    NotificationService.show(
                                      context,
                                      AppStrings.openEmailApp.tr(),
                                      backgroundColor: AppColors.primaryGreen,
                                    );
                                  },
                                ),
                              ),

                              SizedBox(height: 10.h),

                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    AppStrings.didntReceiveEmail.tr(),
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      color: AppColors.textSecondary,
                                      fontFamily: AppTextStyles.fontFamily,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: vm.canResend
                                        ? () async {
                                            final authProvider =
                                                context.read<AuthProvider>();
                                            await vm.resendPasswordResetEmail(
                                              widget.email,
                                              authProvider,
                                              context,
                                            );
                                          }
                                        : null,
                                    child: Text(
                                      vm.resendButtonText,
                                      style: AppTextStyles.link.copyWith(
                                        color: vm.resendButtonColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              SizedBox(height: 24.h),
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
      ),
    );
   } ));
  }}


