import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/app_strings.dart';
import '../../../../core/utils/app_images.dart';

class PlansAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PlansAppBar({super.key});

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
          color: const Color(0xffFFFFFF).withOpacity(0.95),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.10),
              offset: const Offset(0, 1),
              blurRadius: 2,
              spreadRadius: -1,
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.10),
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
                // ✅ Back Button (Round Style)
                GestureDetector(
                  onTap: () => Navigator.maybePop(context),
                  child: Container(
                    width: 44.w,
                    height: 44.w,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xffFFFFFF).withOpacity(0.9),
                      borderRadius: BorderRadius.circular(14.r),
                      boxShadow: [
                        // Layer 1 — subtle inner/raised shadow
                        BoxShadow(
                          color: Colors.black.withOpacity(0.10),
                          offset: const Offset(0, 4),
                          blurRadius: 6,
                          spreadRadius: -4,
                        ),
                        // Layer 2 — soft, larger shadow
                        BoxShadow(
                          color: Colors.black.withOpacity(0.10),
                          offset: const Offset(0, 10),
                          blurRadius: 15,
                          spreadRadius: -3,
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.arrow_back,
                      size: 22.sp,
                      color: const Color(0xff4B5563),
                    ),
                  ),
                ),

                SizedBox(width: 12.w),

                // Title
                Expanded(
                  child: Center(
                    child: Text(
                      AppStrings.afiaPlans.tr(),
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

                // ✅ Menu (Simple Icon Only)
                Builder(
                  builder: (context) => GestureDetector(
                    onTap: () => Scaffold.of(context).openDrawer(),
                    child: Padding(
                      padding: EdgeInsets.all(10.w),
                      child: SvgPicture.asset(
                        AppImages.menu,
                        width: 22.sp,
                        height: 22.sp,
                        color: const Color(0xff4B5563),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
