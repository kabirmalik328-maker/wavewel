import 'package:afiawellness/core/utils/app_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/app_strings.dart';

class AppLogoWidget extends StatelessWidget {
  final double size;
  final bool showText;

  const AppLogoWidget({
    super.key,
    this.size = 80,
    this.showText = true,
  });

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: size.h,
              width: size.w,
              padding: EdgeInsets.all(6.w),
              child: SvgPicture.asset(
                AppImages.logo,
                fit: BoxFit.contain,
                color: AppColors.primaryGreen,
              ),
            ),
            if (showText) ...[
              // SizedBox(height: 16.h),
              Text(
                AppStrings.afia.tr(),
                style: AppTextStyles.signInTitle,
              ),
              Text(
                AppStrings.beWell.tr(),
                style: AppTextStyles.bodyMedium,
              ),
              Text(
                AppStrings.yourWellnessCompanion.tr(),
                style: AppTextStyles.subtitle1,
              ),
            ],
          ],
        );
      },
    );
  }
}
