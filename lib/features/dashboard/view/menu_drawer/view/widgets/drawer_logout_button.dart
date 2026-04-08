import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';

import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/core/utils/app_icons.dart';

class DrawerLogoutButton extends StatelessWidget {
  final Future<void> Function() onLogout;

  const DrawerLogoutButton({super.key, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 16.h),
      child: TextButton(
        onPressed: onLogout,
        child: Row(
          children: [
            Container(
              height: 35.98.h,
              width: 35.98.w,
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Center(
                child: Icon(
                  AppIcons.logout,
                  color: AppColors.error,
                  size: 24.sp,
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Text(
              AppStrings.logout.tr(),
              style: AppTextStyles.menuItem.copyWith(
                color: AppColors.error,
                fontSize: 16.sp,
                fontFamily: AppTextStyles.menuItem.fontFamily,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}