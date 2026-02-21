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
  final String? afiaId;
  final String? avatarUrl;
  final VoidCallback? onCompletePressed;
  final VoidCallback? onBack;

  const ProfileHeader({
    super.key,
    required this.name,
    required this.email,
    this.afiaId,
    this.avatarUrl,
    this.onCompletePressed,
    this.onBack, 
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,

      // ✅ same height feel
      padding: EdgeInsets.only(top: 18.h, bottom: 28.h),

      // ✅ screenshot style background
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0x1A27AE60), // #27AE60 10% (1A)
            Color(0x1A2D9CDB), // #2D9CDB 10% (1A)
            Color(0x00000000), // transparent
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
                // child: InkWell(
                //   borderRadius: BorderRadius.circular(14.r),
                //   onTap: onBack ?? () => Navigator.maybePop(context),
                //   child: Container(
                //     width: 46.w,
                //     height: 46.w,
                //     decoration: BoxDecoration(
                //       color: Colors.white,
                //       borderRadius: BorderRadius.circular(14.r),
                //       boxShadow: const [
                //         BoxShadow(
                //           color: Color(0x1A000000), // 10% black
                //           offset: Offset(0, 4),
                //           blurRadius: 6,
                //           spreadRadius: -4,
                //         ),
                //         BoxShadow(
                //           color: Color(0x1A000000), // 10% black
                //           offset: Offset(0, 10),
                //           blurRadius: 15,
                //           spreadRadius: -3,
                //         ),
                //       ],
                //     ),
                //     child: Icon(
                //       Icons.arrow_back,
                //       size: 22.sp,
                //       color: const Color(0xFF4B5563),
                //     ),
                //   ),
                // ),
              ),
            ),
          ),

          SizedBox(height: 26.h),

          /// Avatar + Badge + Text
          Column(
            children: [
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  /// ✅ soft glow behind avatar (exact)
                  // Container(
                  //   width: 240.w,
                  //   height: 240.w,
                  //   decoration: BoxDecoration(
                  //     shape: BoxShape.circle,
                  //     gradient: RadialGradient(
                  //       radius: 0.52,
                  //       colors: [
                  //         AppColors.primaryGreen.withOpacity(0.22),
                  //         Colors.transparent,
                  //       ],
                  //     ),
                  //   ),
                  // ),

                  /// ✅ white avatar
                  Container(
                    width: 127.99.w,
                    height: 127.99.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFEAF6F2), Color(0xFFF8FAFB)],
                      ),
                      border: Border.all(
                        color: const Color(0xFFFFFFFF),
                        width: 3.45,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x40000000),
                          offset: Offset(0, 25),
                          blurRadius: 50,
                          spreadRadius: -12,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Builder(builder: (_) {
                        final url = avatarUrl?.trim();
                        if (url != null && url.isNotEmpty) {
                          return ClipOval(
                            child: Image.network(
                              url,
                              width: 120.w,
                              height: 120.w,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => SvgPicture.asset(
                                AppImages.pers,
                                width: 62.w,
                                height: 62.w,
                                colorFilter: ColorFilter.mode(
                                  AppColors.primaryGreen,
                                  BlendMode.srcIn,
                                ),
                              ),
                            ),
                          );
                        }
                        return SvgPicture.asset(
                          AppImages.pers,
                          width: 62.w,
                          height: 62.w,
                          colorFilter: ColorFilter.mode(
                            AppColors.primaryGreen,
                            BlendMode.srcIn,
                          ),
                        );
                      }),
                    ),
                  ),

                  /// ✅ badge bottom-right (exact)
                  Positioned(
                    right: -10.w,
                    bottom: -12.w,
                    child: Container(
                      width: 54.w,
                      height: 54.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.primaryGreen,
                            AppColors.primaryBlue,
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryGreen.withOpacity(0.25),
                            blurRadius: 22,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Center(
                        child: SvgPicture.asset(
                          AppImages.logo,
                          width: 22.w,
                          height: 22.w,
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

              /// Name
              Text(
                name,
                textAlign: TextAlign.center,
                style: AppTextStyles.heading2.copyWith(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF2B2B2B),
                  fontSize: 26.sp,
                ),
              ),

              SizedBox(height: 6.h),

              /// Email
              Text(
                email,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: const Color(0xFF6B7280),
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),

              if (afiaId != null) ...[
                SizedBox(height: 6.h),
                Text(
                  afiaId!,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: const Color(0xFF6B7280),
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],

              SizedBox(height: 16.h),

              /// Complete Profile Button
              Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(40.r),
                  onTap: onCompletePressed,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 18.w,
                      vertical: 10.h,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(40.r),
                      border: Border.all(
                        color: const Color(0xFFFEE685),
                        width: 0.57,
                      ),
                      color: const Color(0xFFFFFBEB),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SvgPicture.asset(
                          AppImages.pencil,
                          width: 14.w,
                          height: 14.h,
                          colorFilter: const ColorFilter.mode(
                            Color(0xFFE17100),
                            BlendMode.srcIn,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          AppStrings.completeYourProfile.tr(),
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: const Color(0xFFE17100),
                            fontSize: 13.5.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              SizedBox(height: 10.h),
            ],
          ),
        ],
      ),
    );
  }
}
