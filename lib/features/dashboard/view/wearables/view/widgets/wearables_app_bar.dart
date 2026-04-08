import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_images.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:afiawellness/core/utils/app_strings.dart';

class WearablesAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onBack;
  final bool showMenu;
  final bool showBackButton;

  const WearablesAppBar({
    super.key,
    this.onBack,
    this.showMenu = true,
    this.showBackButton = true,
  });

  @override
  Size get preferredSize => Size.fromHeight(80.h);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        height: preferredSize.height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.white.withOpacity(0.95),
          boxShadow: [
            BoxShadow(
              color: AppColors.black.withOpacity(0.10),
              offset: const Offset(0, 1),
              blurRadius: 2,
              spreadRadius: -1,
            ),
            BoxShadow(
              color: AppColors.black.withOpacity(0.10),
              offset: const Offset(0, 1),
              blurRadius: 3,
              spreadRadius: 0,
            ),
          ],
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: Row(
              children: [
                if (showBackButton)
                  GestureDetector(
                    onTap: onBack ?? () => Navigator.maybePop(context),
                    child: Container(
                      width: 44.w,
                      height: 44.h,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.white.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(14.r),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.black.withOpacity(0.10),
                            offset: const Offset(0, 4),
                            blurRadius: 6,
                            spreadRadius: -4,
                          ),
                          BoxShadow(
                            color: AppColors.black.withOpacity(0.10),
                            offset: const Offset(0, 10),
                            blurRadius: 15,
                            spreadRadius: -3,
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.arrow_back,
                        size: 22.sp,
                        color: AppColors.textGray,
                      ),
                    ),
                  )
                else
                  SizedBox(width: 44.w, height: 44.h),
                SizedBox(width: 12.w),
                Expanded(
                  child: Center(
                    child: Text(
                      AppStrings.Wearables.tr(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.heading3.copyWith(
                        fontWeight: FontWeight.w700,
                        fontFamily: AppTextStyles.fontFamily,
                        color: AppColors.textPrimary,
                        fontSize: 20.sp,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                if (showMenu)
                  Builder(
                    builder: (context) => GestureDetector(
                      onTap: () => Scaffold.of(context).openDrawer(),
                      child: Padding(
                        padding: EdgeInsets.all(10.w),
                        child: SvgPicture.asset(
                          AppImages.menu,
                          width: 22.w,
                          height: 22.h,
                          color: AppColors.textGray,
                        ),
                      ),
                    ),
                  )
                else
                  SizedBox(width: 42.w, height: 42.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}