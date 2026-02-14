import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/app_strings.dart';
import '../../../core/utils/app_icons.dart';
import '../../../core/models/notification_item.dart';
import '../../notifications/viewmodel/notification_provider.dart';
import '../../notifications/view/widgets/health_sharing_request_dialog.dart';

class NotificationsDrawer extends StatelessWidget {
  const NotificationsDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        final width = MediaQuery.of(context).size.width;

        return Drawer(
          // open almost full-screen from the right
          width: width * 0.96,
          backgroundColor: AppColors.backgroundColor,
          child: SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Row(
                    children: [
                      Text(
                        AppStrings.notifications.tr(),
                        style: AppTextStyles.drawerTitle,
                      ),
                      const Spacer(),
                      IconButton(
                        icon: Icon(AppIcons.close, size: 24.sp),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),

                Divider(height: 1.h, color: AppColors.borderLight),

                // Notifications List
                Expanded(
                  child: Consumer<NotificationProvider>(
                    builder: (context, notificationProvider, child) {
                      if (notificationProvider.notifications.isEmpty) {
                        return Center(
                          child: Text(
                            AppStrings.noNotifications.tr(),
                            style: AppTextStyles.bodyLarge.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        );
                      }

                      return ListView.builder(
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        itemCount: notificationProvider.notifications.length,
                        itemBuilder: (context, index) {
                          final notification = notificationProvider.notifications[index];
                          return Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                            child: _buildNotificationItem(
                              context,
                              notification,
                              notificationProvider,
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),

                // Clear All Button
                Consumer<NotificationProvider>(
                  builder: (context, notificationProvider, child) {
                    if (notificationProvider.notifications.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    return Padding(
                      padding: EdgeInsets.all(16.w),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.white,
                            foregroundColor: AppColors.textPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            elevation: 0,
                          ),
                          onPressed: () {
                            notificationProvider.clearAllNotifications();
                          },
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 14.h),
                            child: Text(
                              AppStrings.clearAll.tr(),
                              style: AppTextStyles.buttonText.copyWith(color: AppColors.textSecondary),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNotificationItem(
    BuildContext context,
    NotificationItem notification,
    NotificationProvider provider,
  ) {
    return InkWell(
      onTap: () {
        provider.markAsRead(notification.id);
        provider.onNotificationTap(notification);

        // Then show dialog
        showDialog(
          context: context,
          builder: (context) => const HealthSharingRequestDialog(),
        );
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: notification.isRead ? Colors.transparent : AppColors.white,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: notification.isRead
              ? null
              : [
                  BoxShadow(
                    color: AppColors.shadowLight,
                    blurRadius: 10,
                    offset: const Offset(0, 6),
                  )
                ],
          border: Border.all(color: AppColors.cardBorderGray.withOpacity(0.5)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Container(
              width: 44.w,
              height: 44.w,
              decoration: BoxDecoration(
                color: notification.iconBackgroundColor,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Icon(
                  notification.icon,
                  color: _getIconColor(notification.type),
                  size: 20.sp,
                ),
              ),
            ),

            SizedBox(width: 12.w),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notification.title.tr(),
                          style: AppTextStyles.notificationTitle,
                        ),
                      ),
                      Text(
                        notification.timestamp.tr(),
                        style: AppTextStyles.notificationTimestamp,
                      ),
                    ],
                  ),

                  SizedBox(height: 6.h),

                  Text(
                    notification.subtitle.tr(),
                    style: AppTextStyles.notificationSubtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  if (notification.type == NotificationType.healthSharingRequest) ...[
                    SizedBox(height: 8.h),
                    Text(
                      AppStrings.tapToRespond.tr(),
                      style: AppTextStyles.notificationAction,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getIconColor(NotificationType type) {
    switch (type) {
      case NotificationType.healthSharingRequest:
        return AppColors.onboardingPink;
      case NotificationType.goalAchieved:
        return AppColors.stableGreen;
      case NotificationType.healthAlert:
        return AppColors.attentionOrange;
      case NotificationType.weeklyReport:
        return AppColors.primaryBlue;
      case NotificationType.deviceConnected:
        return AppColors.primaryGreen;
    }
  }
}
