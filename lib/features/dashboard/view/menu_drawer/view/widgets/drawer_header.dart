import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/core/utils/app_icons.dart';
import 'package:afiawellness/core/utils/app_images.dart';

class DrawerHeaderBar extends StatelessWidget {
  final VoidCallback onClose;
  final VoidCallback? onLogoTap;

  const DrawerHeaderBar({super.key, required this.onClose, this.onLogoTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Row(
        children: [
          GestureDetector(
            onTap: onLogoTap,
            child: SvgPicture.asset(
              AppImages.logo,
              height: 32.h,
              width: 32.w,
              color: AppColors.primaryGreen,
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              AppStrings.afia.tr().toUpperCase(),
              style: AppTextStyles.drawerTitle,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          IconButton(
            icon: Icon(AppIcons.close, size: 24.sp),
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}
