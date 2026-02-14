import 'package:afiawellness/core/utils/app_images.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/app_strings.dart';

class ProfileHeader extends StatelessWidget {
  final String name;
  final String email;
  final VoidCallback? onCompletePressed;
  final VoidCallback? onBack;

  const ProfileHeader({
    super.key,
    required this.name,
    required this.email,
    this.onCompletePressed,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(top: 14.h, bottom: 28.h),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.profileHeaderStart,
            AppColors.profileHeaderEnd,
          ],
        ),
      ),
      child: Column(
        children: [
          /// Back button
          Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(14.r),
                  onTap: onBack ?? () => Navigator.pop(context),
                  child: Container(
                    width: 46.w,
                    height: 46.w,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 18,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.arrow_back),
                  ),
                ),
              ),
            ),
          ),

          SizedBox(height: 22.h),

          /// Avatar + Badge
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              /// Glow (reduced: smaller radius + lower opacity)
              Container(
                width: 200.w,
                height: 200.h,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    radius: 0.40,
                    colors: [
                      AppColors.primaryGreen.withOpacity(0.08),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),

              /// White avatar
              Container(
                width: 155.w,
                height: 155.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.10),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Center(
                  child: SvgPicture.asset(
                    AppImages.pers,
                    width: 62.w,
                    height: 62.h,
                    colorFilter: ColorFilter.mode(
                      AppColors.primaryGreen,
                      BlendMode.srcIn,
                    ),
                  ),
                ),
              ),

              /// Badge
              Positioned(
                right: 18.w,
                bottom: 18.w,
                child: Container(
                  width: 54.w,
                  height: 54.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primaryGreen,
                        AppColors.primaryBlue,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryGreen.withOpacity(0.30),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      AppImages.logo,
                      width: 22.w,
                      height: 22.h,
                      colorFilter: const ColorFilter.mode(
                        Colors.white,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 18.h),

          Text(
            name,
            style: AppTextStyles.heading2.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
              fontSize: 24.sp,
            ),
          ),

          SizedBox(height: 6.h),

          Text(
            email,
            style: AppTextStyles.emailText,
          ),

          SizedBox(height: 16.h),

          /// Button
          InkWell(
            borderRadius: BorderRadius.circular(30.r),
            onTap: onCompletePressed,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 10.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30.r),
                border: Border.all(
                  color: AppColors.accentAmber,
                  width: 1.4,
                ),
                color: AppColors.accentAmberBg,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.edit_outlined,
                      size: 18.sp, color: AppColors.accentAmber),
                  SizedBox(width: 8.w),
                  Text(
                    AppStrings.completeYourProfile.tr(),
                    style: AppTextStyles.buttonSmall.copyWith(
                      color: AppColors.accentAmber,
                      fontSize: 13.5.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
