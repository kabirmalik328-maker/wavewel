import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';

import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';
import 'package:afiawellness/core/utils/app_strings.dart';

class DrawerVersionTile extends StatelessWidget {
  const DrawerVersionTile({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64.59.h,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Center(
        child: Text(
          AppStrings.afiaHealthVersion.tr(),
          style: AppTextStyles.menuVersion,
        ),
      ),
    );
  }
}