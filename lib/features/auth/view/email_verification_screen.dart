import 'package:afiawellness/features/auth/controller/email_verification_controller.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

// import '../view/viewmodel/email_verification_controller.dart';
import '../viewmodel/auth_provider.dart';
import '../viewmodel/email_verification_provider.dart';

import '../../../shared/components/animated_fade_slide.dart';
import '../../../shared/components/gradient_button.dart';
import '../../../shared/components/responsive_scaffold.dart';
import '../../../app/routes/app_routes.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_icons.dart';
import '../../../core/utils/app_responsive.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import '../../../core/utils/app_text_styles.dart';
import 'widgets/email_icon_widget.dart';

class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({super.key});

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  late final EmailVerificationController _controller;

  @override
  void initState() {
    super.initState();

    final authProvider = context.read<AuthProvider>();
    final verificationProvider = context.read<EmailVerificationProvider>();

    _controller = EmailVerificationController(
      context: context,
      authProvider: authProvider,
      verificationProvider: verificationProvider,
    );

    _controller.initAuthListener();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        return Consumer<AuthProvider>(
          builder: (context, authProvider, child) {
            return ResponsiveScaffold(
              backgroundColor: AppColors.backgroundColor,
              appBar: AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                leading: IconButton(
                  icon: Icon(
                    AppIcons.arrowBack,
                    color: AppColors.textPrimary,
                    size: 24.sp,
                  ),
                  onPressed: () => context.push(AppRoutes.signup),
                ),
              ),
              body: SafeArea(
                child: SingleChildScrollView(
                  padding: AppResponsive.getResponsivePadding(context),
                  child: AppFadeSlide(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(
                          height: AppResponsive.getResponsiveHeight(
                            context,
                            40.h,
                          ),
                        ),
                        const EmailIconWidget(icon: AppIcons.emailOutlined),
                        SizedBox(height: 32.h),

                        Text(
                          AppStrings.checkYourEmail.tr(),
                          style: AppTextStyles.heading2,
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 16.h),

                        Text(
                          AppStrings.verificationEmailSent.tr(),
                          style: AppTextStyles.bodyLarge,
                          textAlign: TextAlign.center,
                        ),

                        SizedBox(height: 48.h),

                        TextButton(
                          onPressed: () async {
                            await _controller.resendVerificationEmail();
                          },
                          child: Consumer<EmailVerificationProvider>(
                            builder: (context, verificationProvider, child) {
                              return Text(
                                verificationProvider.isResending
                                    ? AppStrings.sending.tr()
                                    : '${AppStrings.didntReceiveEmail.tr()} ${AppStrings.resendEmail.tr()}',
                                style: AppTextStyles.link,
                                textAlign: TextAlign.center,
                              );
                            },
                          ),
                        ),

                        SizedBox(height: 48.h),

                        GradientButton(
                          text: AppStrings.emailVerified.tr(),
                          isLoading: authProvider.isLoading,
                          onPressed: () async {
                            await _controller.checkVerification(
                              forceSnackIfNotVerified: true,
                            );
                          },
                          icon: Icon(
                            AppIcons.checkCircle,
                            color: AppColors.white,
                            size: 20.sp,
                          ),
                        ),

                        SizedBox(height: 24.h),

                        Text(
                          AppStrings.emailVerificationNote.tr(),
                          style: AppTextStyles.bodySmall,
                          textAlign: TextAlign.center,
                        ),

                        SizedBox(height: 32.h),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
