import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../../features/notifications/model/notification_item.dart';
import '../../../core/utils/app_icons.dart';
import '../../../core/utils/app_images.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/view/widgets/app_bottom_navigation.dart';
import '../controller/notification_controller.dart';
import '../viewmodel/notification_viewmodel.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  late NotificationController _controller;

  @override
  void initState() {
    super.initState();
    final viewModel = context.read<NotificationViewModel>();
    _controller = NotificationController(
      context: context,
      viewModel: viewModel,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      viewModel.loadNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: Column(
          children: [
            _buildAppBar(),
            Divider(height: 1.h, color: AppColors.cardBorderGray),
            Expanded(
              child: Consumer<NotificationViewModel>(
                builder: (context, viewModel, child) {
                  if (viewModel.notifications.isEmpty) {
                    return _buildEmptyState();
                  }

                  return ListView.separated(
                    padding: EdgeInsets.only(top: 8.h, bottom: 24.h),
                    itemCount: viewModel.notifications.length + 1,
                    separatorBuilder: (_, __) => SizedBox(height: 6.h),
                    itemBuilder: (context, index) {
                      if (index < viewModel.notifications.length) {
                        final notification = viewModel.notifications[index];
                        return Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12.w),
                          child: _NotificationItemTile(
                            notification: notification,
                            onTap: () =>
                                _controller.handleNotificationTap(notification),
                          ),
                        );
                      }
                      return _buildClearAllButton();
                    },
                  );
                },
              ),
            ),
          ],
        ),
        bottomNavigationBar: const AppBottomNavigation(
          currentIndex: 1,
          closeCurrentRouteBeforeGo: true,
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: AppColors.cardBorderGray.withOpacity(0.5),
          width: 0.6,
        ),
        color: AppColors.white,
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
      child: Padding(
        padding: EdgeInsets.fromLTRB(20.w, 30.h, 20.w, 30.h),
        child: Row(
          children: [
            Text(
              AppStrings.notifications.tr(),
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 20.sp,
                color: AppColors.black,
              ),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () => _controller.handleClose(),
              child: Icon(AppIcons.close, size: 22.sp, color: AppColors.black),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Text(
        AppStrings.noNotifications.tr(),
        style: TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 16.sp,
          color: AppColors.activityCardTextGray,
        ),
      ),
    );
  }

  Widget _buildClearAllButton() {
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 30.h, 16.w, 24.h),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: AppColors.cardBorderGray.withOpacity(0.5),
            width: 1,
          ),
        ),
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.white,
              foregroundColor: AppColors.textSecondary,
              padding: EdgeInsets.symmetric(vertical: 14.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14.r),
                side: BorderSide(
                  color: AppColors.cardBorderGray.withOpacity(0.8),
                  width: 1,
                ),
              ),
              elevation: 0,
            ),
            onPressed: () => _controller.handleClearAll(),
            child: Text(
              AppStrings.clearAll.tr(),
              style: TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
                fontSize: 16.sp,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationItemTile extends StatelessWidget {
  final NotificationItem notification;
  final VoidCallback onTap;

  const _NotificationItemTile({
    required this.notification,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    String? svgAsset;
    Color? iconColor;
    Color? iconBg;

    switch (notification.type) {
      case NotificationType.healthSharingRequest:
        svgAsset = AppImages.like;
        iconColor = AppColors.purpleAccent;
        iconBg = AppColors.purpleLightBg;
        break;
      case NotificationType.healthSharingAccepted:
        svgAsset = AppImages.check;
        iconColor = AppColors.globeIconGreen;
        iconBg = AppColors.greenSuccessBg;
        break;
      case NotificationType.healthSharingDisconnected:
        svgAsset = AppImages.invalid;
        iconColor = AppColors.errorDark;
        iconBg = AppColors.redLightBg;
        break;
      case NotificationType.goalAchieved:
        svgAsset = AppImages.check;
        iconColor = AppColors.globeIconGreen;
        iconBg = AppColors.greenSuccessBg;
        break;
      case NotificationType.healthAlert:
        svgAsset = AppImages.invalid;
        iconColor = AppColors.amberAccent;
        iconBg = AppColors.orangeWarningBg;
        break;
      case NotificationType.weeklyReport:
        svgAsset = AppImages.flow;
        iconColor = AppColors.bluePrimary;
        iconBg = AppColors.blueLightBg;
        break;
      case NotificationType.deviceConnected:
        svgAsset = AppImages.device;
        iconColor = AppColors.redError;
        iconBg = AppColors.lightRedBg;
        break;
      case NotificationType.healthSharingDeclined:
        svgAsset = AppImages.invalid;
        iconColor = AppColors.errorDark;
        iconBg = AppColors.redLightBg;
        break;
    }

    return InkWell(
      borderRadius: BorderRadius.circular(16.r),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColors.wearableBorderLight, width: 1),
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
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36.w,
              height: 36.h,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Center(
                child: SvgPicture.asset(
                  svgAsset,
                  width: 20.w,
                  height: 20.h,
                  colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          notification.title,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15.sp,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        notification.timestamp.tr(),
                        style: TextStyle(
                          fontWeight: FontWeight.w400,
                          fontSize: 12.sp,
                          color: AppColors.activityCardTextGray,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    notification.subtitle,
                    style: TextStyle(
                      fontWeight: FontWeight.w400,
                      fontSize: 14.sp,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (notification.type ==
                      NotificationType.healthSharingRequest) ...[
                    SizedBox(height: 6.h),
                    _TapToRespondRow(),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TapToRespondRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isRtl = context.locale.languageCode.toLowerCase() == 'ar';

    return Row(
      children: [
        Text(
          AppStrings.tapToRespond.tr(),
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13.sp,
            color: AppColors.purpleAccent,
          ),
        ),
        SizedBox(width: 4.w),
        Icon(
          isRtl ? AppIcons.arrowBack : AppIcons.arrowForward,
          size: 18.sp,
          color: AppColors.purpleAccent,
        ),
      ],
    );
  }
}
