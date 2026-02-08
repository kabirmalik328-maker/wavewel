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
    return Drawer(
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
                    style: AppTextStyles.heading2.copyWith(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                    ),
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
                        'No notifications',
                        style: AppTextStyles.bodyLarge.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    );
                  }
                  
                  return ListView.builder(
                    padding: EdgeInsets.symmetric(vertical: 8.h),
                    itemCount: notificationProvider.notifications.length,
                    itemBuilder: (context, index) {
                      final notification = notificationProvider.notifications[index];
                      return _buildNotificationItem(
                        context,
                        notification,
                        notificationProvider,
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
                  child: TextButton(
                    onPressed: () {
                      notificationProvider.clearAllNotifications();
                    },
                    child: Text(
                      AppStrings.clearAll.tr(),
                      style: AppTextStyles.link.copyWith(
                        fontSize: 16.sp,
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
        
        if (notification.type == NotificationType.healthSharingRequest) {
          // Close drawer first
          Navigator.pop(context);
          
          // Then show dialog
          showDialog(
            context: context,
            builder: (context) => const HealthSharingRequestDialog(),
          );
        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: notification.isRead ? Colors.transparent : AppColors.white,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Container(
              width: 40.w,
              height: 40.w,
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
                          style: AppTextStyles.bodyLarge.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 15.sp,
                          ),
                        ),
                      ),
                      Text(
                        notification.timestamp.tr(),
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  ),
                  
                  SizedBox(height: 4.h),
                  
                  Text(
                    notification.subtitle.tr(),
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 14.sp,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  
                  if (notification.type == NotificationType.healthSharingRequest) ...[
                    SizedBox(height: 6.h),
                    Text(
                      AppStrings.tapToRespond.tr(),
                      style: AppTextStyles.link.copyWith(
                        fontSize: 13.sp,
                      ),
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
