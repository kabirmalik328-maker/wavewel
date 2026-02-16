import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/app_strings.dart';
import '../../../../core/utils/app_icons.dart';
import '../../viewmodel/notification_provider.dart';

class HealthSharingRequestDialog extends StatelessWidget {
  const HealthSharingRequestDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final parentContext = context;

    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 18.h),
      backgroundColor: Colors.transparent,
      child: Consumer<NotificationProvider>(
        builder: (context, notificationProvider, child) {
          final request = notificationProvider.selectedSharingRequest;
          if (request == null) return const SizedBox.shrink();

          return ClipRRect(
            borderRadius: BorderRadius.circular(22.r),
            child: Container(
              color: Colors.white,
              child: Stack(
                children: [
                  // ================== TOP MINT HEADER ==================
                  Container(
                    height: 190.h,
                    width: double.infinity,
                    color: const Color(0xFFEFFBF6),
                  ),

                  // ================== MAIN CONTENT ==================
                  SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 18.h),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(height: 26.h),

                          // Shield Icon (white circle with shadow)
                          Container(
                            width: 64.w,
                            height: 52.w,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(30.w),

                              // ✅ white ring
                              border: Border.all(
                                color: Colors.white,
                                width: 3.59,
                              ),

                              // ✅ gradient background
                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Color(0xFFED0FAE5), Color(0xFFCBFBF1)],
                              ),

                              // ✅ soft shadow (same as image)
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.10),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Icon(
                                AppIcons.shieldIcon,
                                color: const Color(0xFF009966), // stable green
                                size: 34.sp,
                              ),
                            ),
                          ),

                          SizedBox(height: 18.h),

                          // Title
                          Text(
                            AppStrings.healthDataSharingRequest.tr(),
                            textAlign: TextAlign.center,
                            style: AppTextStyles.heading2.copyWith(
                              fontSize: 24.sp,
                              fontWeight: FontWeight.w700,
                              fontFamily: AppTextStyles.fontFamily,
                              color: const Color(0xFF2D2D2D),
                            ),
                          ),

                          SizedBox(height: 8.h),

                          // Subtitle
                          Text(
                            AppStrings.reviewAndRespond.tr(),
                            textAlign: TextAlign.center,
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontSize: 14.sp,
                              color: const Color(0xFF6B7280),
                              fontFamily: AppTextStyles.fontFamily,
                              fontWeight: FontWeight.w400,
                            ),
                          ),

                          SizedBox(height: 30.h),

                          // ================== USER CARD ==================
                          Container(
                            padding: EdgeInsets.all(14.w),
                            decoration: BoxDecoration(
                              color: Color(0xffF8FAFC),
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(
                                color: const Color(0xFFE2E8F0).withOpacity(0.5),
                                width: 1,
                              ),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    // Avatar
                                    Container(
                                      width: 56.w,
                                      height: 56.w,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: const Color(
                                          0xFFDCE9FF,
                                        ), // light blue bg
                                        border: Border.all(
                                          color: Colors.white, // white ring
                                          width: 1.8,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(
                                              0.10,
                                            ),
                                            offset: const Offset(0, 1),
                                            blurRadius: 2,
                                            spreadRadius: -1,
                                          ),
                                          BoxShadow(
                                            color: Colors.black.withOpacity(
                                              0.10,
                                            ),
                                            offset: const Offset(0, 1),
                                            blurRadius: 3,
                                            spreadRadius: 0,
                                          ),
                                        ],
                                      ),
                                      child: Center(
                                        child: Text(
                                          request.requesterName
                                              .substring(0, 1)
                                              .toUpperCase(),
                                          style: TextStyle(
                                            color: const Color(
                                              0xFF1D4ED8,
                                            ), // deep blue text
                                            fontSize: 22.sp,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ),

                                    SizedBox(width: 12.w),

                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            request.requesterName,
                                            style: AppTextStyles.bodyLarge
                                                .copyWith(
                                                  fontSize: 18.sp,
                                                  fontWeight: FontWeight.w700,
                                                  fontFamily:
                                                      AppTextStyles.fontFamily,
                                                  color: const Color(
                                                    0xFF111827,
                                                  ),
                                                ),
                                          ),
                                          SizedBox(height: 2.h),
                                          Text(
                                            '${AppStrings.afiaId.tr()} ${request.requesterAfiaId}',
                                            style: AppTextStyles.bodySmall
                                                .copyWith(
                                                  fontSize: 14.sp,
                                                  fontFamily:
                                                      AppTextStyles.fontFamily,

                                                  color: const Color(
                                                    0xFF6B7280,
                                                  ),
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),

                                SizedBox(height: 14.h),

                                Divider(
                                  height: 1,
                                  thickness: 1,
                                  color: const Color(0xFFE5E7EB),
                                ),

                                SizedBox(height: 12.h),

                                // Relationship row inside card
                                Row(
                                  children: [
                                    Text(
                                      AppStrings.relationship.tr(),
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w400,
                                        fontFamily: AppTextStyles.fontFamily,
                                        color: const Color(0xFF6B7280),
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      request.relationship,
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w600,
                                        fontFamily: AppTextStyles.fontFamily,
                                        color: const Color(0xFF2D2D2D),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: 18.h),

                          // ================== PERMISSIONS ==================
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              AppStrings.byAcceptingCanDo.tr(),
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF4B5563),
                                fontFamily: AppTextStyles.fontFamily,
                              ),
                            ),
                          ),

                          SizedBox(height: 12.h),

                          ...request.permissions.map(
                            (permission) => Padding(
                              padding: EdgeInsets.only(bottom: 10.h),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 22.w,
                                    height: 22.w,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFD0FAE5),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      AppIcons.checkIcon,
                                      color: Color(0xff009966),
                                      size: 16.sp,
                                    ),
                                  ),
                                  SizedBox(width: 10.w),
                                  Expanded(
                                    child: Text(
                                      permission.tr(),
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        fontSize: 14.sp,
                                        fontFamily: AppTextStyles.fontFamily,
                                        fontWeight: FontWeight.w400,
                                        color: const Color(0xFF6B7280),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          SizedBox(height: 14.h),

                          // ================== PRIVACY NOTE ==================
                          Container(
                            padding: EdgeInsets.all(12.w),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFFBEB).withOpacity(0.5),
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(
                                color: const Color(0xFFFEE685).withOpacity(0.5),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  AppIcons.infoOutline,
                                  color: const Color(0xFFF59E0B),
                                  size: 18.sp,
                                ),
                                SizedBox(width: 10.w),
                                Expanded(
                                  child: Text(
                                    request.privacyNote.tr(),
                                    style: AppTextStyles.bodySmall.copyWith(
                                      fontSize: 12.sp,
                                      color: const Color(0xFF6B7280),
                                      height: 1.3,
                                      fontFamily: AppTextStyles.fontFamily,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: 18.h),

                          // ================== BUTTONS ==================
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    notificationProvider.declineSharingRequest(
                                      request.id,
                                    );
                                    Navigator.pop(context);
                                  },
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(
                                      color: Color(0xFFE2E8F0),
                                      width: 1,
                                    ),
                                    backgroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14.r),
                                    ),
                                    padding: EdgeInsets.symmetric(
                                      vertical: 14.h,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        AppIcons.close,
                                        color: const Color(0xFF6B7280),
                                        size: 18.sp,
                                      ),
                                      SizedBox(width: 8.w),
                                      Text(
                                        AppStrings.decline.tr(),
                                        style: AppTextStyles.bodyLarge.copyWith(
                                          color: const Color(0xFF6B7280),
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(width: 12.w),

                              // Gradient Accept Button
                              Expanded(
                                child: GestureDetector(
                                  onTap: () {
                                    notificationProvider.acceptSharingRequest(
                                      request.id,
                                    );
                                    Navigator.pop(context);

                                    ScaffoldMessenger.of(
                                      parentContext,
                                    ).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          AppStrings.healthSharingAccepted.tr(),
                                        ),
                                        backgroundColor: AppColors.stableGreen,
                                      ),
                                    );
                                  },
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 14.h,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(14.r),
                                      gradient: const LinearGradient(
                                        begin: Alignment.centerLeft,
                                        end: Alignment.centerRight,
                                        colors: [
                                          Color(0xFF27AE60),
                                          Color(0xFF2D9CDB),
                                        ],
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          AppIcons.checkIcon,
                                          color: Colors.white,
                                          size: 18.sp,
                                        ),
                                        SizedBox(width: 8.w),
                                        Text(
                                          AppStrings.accept.tr(),
                                          style: AppTextStyles.bodyLarge
                                              .copyWith(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w800,
                                                fontSize: 14.sp,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: 6.h),
                        ],
                      ),
                    ),
                  ),

                  // ================== CLOSE ICON TOP RIGHT ==================
                  Positioned(
                    top: 8.h,
                    right: 8.w,
                    child: IconButton(
                      icon: Icon(
                        AppIcons.close,
                        size: 22.sp,
                        color: const Color(0xFF9CA3AF),
                      ),
                      onPressed: () {
                        notificationProvider.clearSharingRequest();
                        Navigator.pop(context);
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
