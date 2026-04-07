import 'package:afiawellness/shared/services/notification_service.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/viewmodel/home_state_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import '../../../../core/utils/app_icons.dart';
import '../../viewmodel/notification_viewmodel.dart';
import 'health_sharing_request_ui.dart';
// import '../../../../features/dashboard/viewmodel/home_provider.dart';

class HealthSharingRequestDialog extends StatefulWidget {
  const HealthSharingRequestDialog({super.key});

  @override
  State<HealthSharingRequestDialog> createState() =>
      _HealthSharingRequestDialogState();
}

class _HealthSharingRequestDialogState
    extends State<HealthSharingRequestDialog> {
  final ValueNotifier<bool> _isAccepting = ValueNotifier(false);

  @override
  void dispose() {
    _isAccepting.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final parentContext = context;

    return Dialog(
      insetPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 18.h),
      backgroundColor: AppColors.transparent,
      child: Consumer<NotificationViewModel>(
        builder: (context, notificationViewModel, child) {
          final request = notificationViewModel.selectedSharingRequest;
          if (request == null) return const SizedBox.shrink();

          return ClipRRect(
            borderRadius: BorderRadius.circular(22.r),
            child: Container(
              color: AppColors.white,
              child: Stack(
                children: [
                  Container(
                    height: 190.h,
                    width: double.infinity,
                    color: AppColors.statusGreenGradientStart,
                  ),

                  SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 18.h),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(height: 26.h),

                          Container(
                            width: 64.w,
                            height: 52.h,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(30.r),

                              border: Border.all(
                                color: AppColors.white,
                                width: 3.59,
                              ),

                              gradient: const LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  HealthSharingRequestUi.shieldGradientStart,
                                  HealthSharingRequestUi.shieldGradientEnd,
                                ],
                              ),

                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.black.withOpacity(0.10),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Icon(
                                AppIcons.shieldIcon,
                                color: HealthSharingRequestUi.shieldIcon,
                                size: 34.sp,
                              ),
                            ),
                          ),

                          SizedBox(height: 18.h),

                          Text(
                            AppStrings.healthDataSharingRequest.tr(),
                            textAlign: TextAlign.center,
                            style: AppTextStyles.heading2.copyWith(
                              fontSize: 24.sp,
                              fontWeight: FontWeight.w700,
                              fontFamily: AppTextStyles.fontFamily,
                              color: AppColors.textDark,
                            ),
                          ),

                          SizedBox(height: 8.h),

                          Text(
                            AppStrings.reviewAndRespond.tr(),
                            textAlign: TextAlign.center,
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontSize: 14.sp,
                              color: AppColors.textSecondary,
                              fontFamily: AppTextStyles.fontFamily,
                              fontWeight: FontWeight.w400,
                            ),
                          ),

                          SizedBox(height: 30.h),

                          Container(
                            padding: EdgeInsets.all(14.w),
                            decoration: BoxDecoration(
                              color: AppColors.backgroundLight,
                              borderRadius: BorderRadius.circular(16.r),
                              border: Border.all(
                                color: AppColors.cardBorderGray.withOpacity(
                                  0.5,
                                ),
                                width: 1,
                              ),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 56.w,
                                      height: 56.h,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: HealthSharingRequestUi
                                            .requesterAvatarBg,
                                        border: Border.all(
                                          color: AppColors.white,
                                          width: 1.8,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppColors.black.withOpacity(
                                              0.10,
                                            ),
                                            offset: const Offset(0, 1),
                                            blurRadius: 2,
                                            spreadRadius: -1,
                                          ),
                                          BoxShadow(
                                            color: AppColors.black.withOpacity(
                                              0.10,
                                            ),
                                            offset: const Offset(0, 1),
                                            blurRadius: 3,
                                            spreadRadius: 0,
                                          ),
                                        ],
                                      ),
                                      child: Center(
                                        child: Builder(
                                          builder: (_) {
                                            final avatar =
                                                request.requesterAvatar;
                                            if (avatar != null &&
                                                avatar.trim().isNotEmpty &&
                                                (avatar.startsWith('http://') ||
                                                    avatar.startsWith(
                                                      'https://',
                                                    ))) {
                                              return ClipOval(
                                                child: Image.network(
                                                  avatar,
                                                  width: double.infinity,
                                                  height: double.infinity,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (_, __, ___) => Text(
                                                    request.requesterName
                                                        .substring(0, 1)
                                                        .toUpperCase(),
                                                    style: TextStyle(
                                                      color: HealthSharingRequestUi
                                                          .requesterAvatarText,
                                                      fontSize: 22.sp,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                                  ),
                                                ),
                                              );
                                            }
                                            return Text(
                                              request.requesterName
                                                  .substring(0, 1)
                                                  .toUpperCase(),
                                              style: TextStyle(
                                                color: HealthSharingRequestUi
                                                    .requesterAvatarText,
                                                fontSize: 22.sp,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            );
                                          },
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
                                                  color: AppColors.textDark2,
                                                ),
                                          ),
                                          SizedBox(height: 2.h),
                                          Text(
                                            '${AppStrings.afiaId.tr()}: ${request.requesterAfiaId}',
                                            style: AppTextStyles.bodySmall
                                                .copyWith(
                                                  fontSize: 14.sp,
                                                  fontFamily:
                                                      AppTextStyles.fontFamily,
                                                  color:
                                                      AppColors.textSecondary,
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
                                  color: AppColors.cardBorderGray,
                                ),

                                SizedBox(height: 12.h),

                                Row(
                                  children: [
                                    Text(
                                      AppStrings.relationship.tr(),
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w400,
                                        fontFamily: AppTextStyles.fontFamily,
                                        color: HealthSharingRequestUi.muted,
                                      ),
                                    ),
                                    SizedBox(width: 16.w),
                                    Expanded(
                                      child: Text(
                                        request.relationship.trim().isEmpty
                                            ? AppStrings.other.tr()
                                            : request.relationship,
                                        maxLines: 1,
                                        textAlign: TextAlign.right,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.bodyMedium.copyWith(
                                          fontSize: 16.sp,
                                          fontWeight: FontWeight.w600,
                                          fontFamily: AppTextStyles.fontFamily,
                                          color: HealthSharingRequestUi.darkText,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: 18.h),

                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              AppStrings.byAcceptingCanDo.tr(),
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: HealthSharingRequestUi.grayText,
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
                                    height: 22.h,
                                    decoration: BoxDecoration(
                                      color: AppColors.lightGreenBackground,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      AppIcons.checkIcon,
                                      color: AppColors.globeIconGreen,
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
                                        color: HealthSharingRequestUi.muted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          SizedBox(height: 14.h),

                          Container(
                            padding: EdgeInsets.all(12.w),
                            decoration: BoxDecoration(
                              color: AppColors.statusOrangeGradientStart
                                  .withOpacity(0.5),
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(
                                color: AppColors.statusOrangeBorder.withOpacity(
                                  0.5,
                                ),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  AppIcons.infoOutline,
                                  color: AppColors.warning,
                                  size: 18.sp,
                                ),
                                SizedBox(width: 10.w),
                                Expanded(
                                  child: Text(
                                    request.privacyNote.tr(),
                                    style: AppTextStyles.bodySmall.copyWith(
                                      fontSize: 12.sp,
                                      color: HealthSharingRequestUi.muted,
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

                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    notificationViewModel.declineSharingRequest(
                                      request.id,
                                    );
                                    Navigator.pop(context);
                                  },
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(
                                      color: AppColors.cardBorderGray,
                                      width: 1,
                                    ),
                                    backgroundColor: AppColors.white,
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
                                        color: AppColors.textSecondary,
                                        size: 18.sp,
                                      ),
                                      SizedBox(width: 8.w),
                                      Text(
                                        AppStrings.decline.tr(),
                                        style: AppTextStyles.bodyLarge.copyWith(
                                          color: AppColors.textSecondary,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(width: 12.w),

                              Expanded(
                                child: ValueListenableBuilder<bool>(
                                  valueListenable: _isAccepting,
                                  builder: (context, isAccepting, child) {
                                    return GestureDetector(
                                      onTap: isAccepting
                                          ? null
                                          : () async {
                                              _isAccepting.value = true;
                                              try {
                                                await notificationViewModel
                                                    .directAcceptRequest(
                                                      requesterId:
                                                          request.requesterId ??
                                                          '',
                                                      requesterName:
                                                          request.requesterName,
                                                      relationship:
                                                          request.relationship,
                                                      requesterAvatar: request
                                                          .requesterAvatar,
                                                      agreementId:
                                                          request.agreementId,
                                                      requestId: request.id,
                                                    );

                                                if (mounted) {
                                                  Navigator.pop(context);
                                                }

                                                try {
                                                  final homeVM =
                                                      Provider.of<HomeProvider>(
                                                        parentContext,
                                                        listen: false,
                                                      );
                                                  // Non-blocking refresh to keep accept UX responsive.
                                                  homeVM.loadFamilyMembers();
                                                } catch (_) {}

                                                try {
                                                  NotificationService.show(
                                                    parentContext,
                                                    AppStrings
                                                        .healthSharingAccepted
                                                        .tr(),
                                                    backgroundColor:
                                                        AppColors.stableGreen,
                                                  );
                                                } catch (_) {}
                                              } finally {
                                                if (mounted) {
                                                  _isAccepting.value = false;
                                                }
                                              }
                                            },
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 14.h,
                                        ),
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            14.r,
                                          ),
                                          gradient: AppColors.signInGradient,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              AppIcons.checkIcon,
                                              color: AppColors.white,
                                              size: 18.sp,
                                            ),
                                            SizedBox(width: 8.w),
                                            if (isAccepting)
                                              SizedBox(
                                                width: 18.w,
                                                height: 18.h,
                                                child:
                                                    const CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      valueColor:
                                                          AlwaysStoppedAnimation<
                                                            Color
                                                          >(AppColors.white),
                                                    ),
                                              )
                                            else
                                              Text(
                                                AppStrings.accept.tr(),
                                                style: AppTextStyles.bodyLarge
                                                    .copyWith(
                                                      color: AppColors.white,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      fontSize: 14.sp,
                                                    ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: 6.h),
                        ],
                      ),
                    ),
                  ),

                  Positioned(
                    top: 8.h,
                    right: 8.w,
                    child: IconButton(
                      icon: Icon(
                        AppIcons.close,
                        size: 22.sp,
                        color: AppColors.activityCardTextGray,
                      ),
                      onPressed: () {
                        notificationViewModel.clearSharingRequest();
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
