import 'package:afiawellness/features/authentication/viewmodel/biometric_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/app_images.dart';

class DrawerBiometricSwitchRow extends StatelessWidget {
  final Future<void> Function() onEnableRequested;

  const DrawerBiometricSwitchRow({
    super.key,
    required this.onEnableRequested,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<BiometricProvider>(
      builder: (context, bioProvider, _) {
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
          child: Row(
            children: [
              SvgPicture.asset(
                AppImages.bio,
                width: 24.w,
                height: 24.h,
                colorFilter: const ColorFilter.mode(
                  AppColors.textPrimary,
                  BlendMode.srcIn,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  'biometric_login'.tr(),
                  style: AppTextStyles.menuItem,
                ),
              ),
              Switch(
                value: bioProvider.enabled,
                activeThumbColor: AppColors.primaryGreen,
                activeTrackColor: AppColors.primaryGreen.withOpacity(0.35),
                onChanged: bioProvider.isLoading
                    ? null
                    : (value) async {
                        if (value) {
                          await onEnableRequested();
                        } else {
                          await bioProvider.setEnabled(false);
                        }
                      },
              ),
            ],
          ),
        );
      },
    );
  }
}