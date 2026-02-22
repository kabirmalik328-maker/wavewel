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
              Container(
                width: 44.w,
                height: 44.w,
                decoration: BoxDecoration(
                  color: const Color(0xffF1F5F9),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Center(
                  child: SvgPicture.asset(
                    AppImages.bio,
                    width: 20.w,
                    height: 20.h,
                    colorFilter: const ColorFilter.mode(
                      Color(0xff2D2D2D),
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  'Biometrics for Sign in',
                  style: AppTextStyles.menuItem,
                ),
              ),
              Switch(
                value: bioProvider.enabled,
                // user requested white thumb and green track when enabled
                activeThumbColor: Colors.white,
                activeTrackColor: AppColors.primaryGreen,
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