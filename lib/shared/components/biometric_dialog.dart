import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:afiawellness/core/utils/app_icons.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';

enum BiometricState { scanning, success, failed }

class BiometricDialog extends StatelessWidget {
  final BiometricState state;
  final VoidCallback? onTryAgain;
  final VoidCallback? onCancel;
  final VoidCallback? onUsePassword;

  const BiometricDialog({
    super.key,
    required this.state,
    this.onTryAgain,
    this.onCancel,
    this.onUsePassword,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      child: Container(
        padding: EdgeInsets.all(32.w),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildIcon(),
            SizedBox(height: 24.h),
            _buildTitle(),
            SizedBox(height: 8.h),
            _buildDescription(),
            if (state == BiometricState.scanning) ...[
              SizedBox(height: 24.h),
              _buildProgressBar(),
            ],
            SizedBox(height: 24.h),
            _buildButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon() {
    Widget icon;
    Color backgroundColor;

    switch (state) {
      case BiometricState.scanning:
        backgroundColor = AppColors.lightBlueBackground;
        icon = Icon(
          AppIcons.fingerprint,
          size: 50.sp,
          color: AppColors.primaryBlue,
        );
        break;
      case BiometricState.success:
        backgroundColor = AppColors.lightGreenBackground;
        icon = Icon(
          AppIcons.verifiedUser,
          size: 50.sp,
          color: AppColors.primaryGreen,
        );
        break;
      case BiometricState.failed:
        backgroundColor = AppColors.lightRedBackground;
        icon = Icon(AppIcons.fingerprint, size: 50.sp, color: AppColors.error);
        break;
    }

    return Container(
      height: 100.h,
      width: 100.w,
      decoration: BoxDecoration(shape: BoxShape.circle, color: backgroundColor),
      child: Center(child: icon),
    );
  }

  Widget _buildTitle() {
    String title;
    switch (state) {
      case BiometricState.scanning:
        title = AppStrings.scanning.tr();
        break;
      case BiometricState.success:
        title = AppStrings.biometricSuccessTitle.tr();
        break;
      case BiometricState.failed:
        title = AppStrings.authenticationFailed.tr();
        break;
    }

    return Text(
      title,
      style: AppTextStyles.heading3,
      textAlign: TextAlign.center,
    );
  }

  Widget _buildDescription() {
    String description;
    switch (state) {
      case BiometricState.scanning:
        description = AppStrings.scanningDescription.tr();
        break;
      case BiometricState.success:
        description = AppStrings.biometricSuccessDescription.tr();
        break;
      case BiometricState.failed:
        description = AppStrings.authenticationFailedDescription.tr();
        break;
    }

    return Text(
      description,
      style: AppTextStyles.subtitle1,
      textAlign: TextAlign.center,
    );
  }

  Widget _buildProgressBar() {
    return SizedBox(
      width: double.infinity,
      child: LinearProgressIndicator(
        backgroundColor: AppColors.borderLight,
        valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryBlue),
        minHeight: 4.h,
      ),
    );
  }

  Widget _buildButtons(BuildContext context) {
    switch (state) {
      case BiometricState.scanning:
        return Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: onCancel,
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  side: BorderSide(color: AppColors.borderLight),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(
                  AppStrings.cancel.tr(),
                  style: AppTextStyles.bodyMedium,
                ),
              ),
            ),
            SizedBox(height: 16.h),
            TextButton(
              onPressed: onUsePassword,
              child: Text(
                AppStrings.signInWithPassword.tr(),
                style: AppTextStyles.link,
              ),
            ),
          ],
        );

      case BiometricState.failed:
        return Column(
          children: [
            Container(
              width: double.infinity,
              height: 56.h,
              decoration: BoxDecoration(
                gradient: AppColors.biometricGradient,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: ElevatedButton(
                onPressed: onTryAgain,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  backgroundBuilder: (context, states, child) {
                    return DecoratedBox(
                      decoration: const BoxDecoration(
                        gradient: AppColors.biometricGradient,
                      ),
                      child: child ?? const SizedBox.shrink(),
                    );
                  },
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                child: Text(
                  AppStrings.tryAgain.tr(),
                  style: AppTextStyles.button,
                ),
              ),
            ),
            SizedBox(height: 16.h),
            TextButton(
              onPressed: onUsePassword,
              child: Text(
                AppStrings.usePasswordInstead.tr(),
                style: AppTextStyles.link,
              ),
            ),
          ],
        );

      case BiometricState.success:
        return TextButton(
          onPressed: onUsePassword,
          child: Text(
            AppStrings.signInWithPassword.tr(),
            style: AppTextStyles.link,
          ),
        );
    }
  }

  static void show(
    BuildContext context, {
    required BiometricState state,
    VoidCallback? onTryAgain,
    VoidCallback? onCancel,
    VoidCallback? onUsePassword,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => BiometricDialog(
        state: state,
        onTryAgain: onTryAgain,
        onCancel: onCancel,
        onUsePassword: onUsePassword,
      ),
    );
  }
}
