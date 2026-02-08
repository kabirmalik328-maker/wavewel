import 'package:afiawellness/core/models/health_sharing_request.dart';
import 'package:afiawellness/core/models/notification_item.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_icons.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:flutter/material.dart';

class NotificationProvider with ChangeNotifier {
  List<NotificationItem> _notifications = [];
  HealthSharingRequest? _selectedSharingRequest;

  List<NotificationItem> get notifications => _notifications;
  HealthSharingRequest? get selectedSharingRequest => _selectedSharingRequest;

  NotificationProvider() {
    _loadMockNotifications();
  }

  void _loadMockNotifications() {
    _notifications = [
      NotificationItem(
        id: '1',
        type: NotificationType.healthSharingRequest,
        title: AppStrings.healthSharingRequest,
        subtitle: 'Sarah ${AppStrings.wantsToMonitorHealth}',
        timestamp: AppStrings.justNow,
        icon: AppIcons.healthSharing,
        iconBackgroundColor: AppColors.onboardingPink.withOpacity(0.1),
        data: {
          'requestId': 'req_001',
          'requesterName': 'Sarah',
          'requesterAfiaId': '8829-105',
          'relationship': 'Mother',
        },
      ),
      NotificationItem(
        id: '2',
        type: NotificationType.goalAchieved,
        title: AppStrings.dailyGoalAchieved,
        subtitle: AppStrings.greatJobSteps,
        timestamp: AppStrings.hoursAgo,
        icon: AppIcons.goalAchieved,
        iconBackgroundColor: AppColors.stableGreen.withOpacity(0.1),
        isRead: true,
      ),
      NotificationItem(
        id: '3',
        type: NotificationType.healthAlert,
        title: AppStrings.healthAlert,
        subtitle: AppStrings.brotherNeedsAttention,
        timestamp: AppStrings.daysAgo,
        icon: AppIcons.healthAlert,
        iconBackgroundColor: AppColors.attentionOrange.withOpacity(0.1),
        isRead: true,
      ),
      NotificationItem(
        id: '4',
        type: NotificationType.weeklyReport,
        title: AppStrings.weeklyReportReady,
        subtitle: AppStrings.wellnessSummaryAvailable,
        timestamp: '2h ago',
        icon: AppIcons.weeklyReport,
        iconBackgroundColor: AppColors.primaryBlue.withOpacity(0.1),
        isRead: true,
      ),
      NotificationItem(
        id: '5',
        type: NotificationType.deviceConnected,
        title: AppStrings.deviceConnected,
        subtitle: AppStrings.appleWatchSynced,
        timestamp: '1d ago',
        icon: AppIcons.deviceIcon,
        iconBackgroundColor: AppColors.primaryGreen.withOpacity(0.1),
        isRead: true,
      ),
    ];
    notifyListeners();
  }

  void onNotificationTap(NotificationItem notification) {
    if (notification.type == NotificationType.healthSharingRequest) {
      // Load the sharing request details
      _selectedSharingRequest = HealthSharingRequest(
        id: notification.data?['requestId'] ?? '',
        requesterName: notification.data?['requesterName'] ?? '',
        requesterAfiaId: notification.data?['requesterAfiaId'] ?? '',
        relationship: notification.data?['relationship'] ?? '',
        permissions: [
          AppStrings.viewHealthMetrics,
          AppStrings.seeWellnessScore,
          AppStrings.receiveAlerts,
          AppStrings.monitorDevices,
        ],
        privacyNote: AppStrings.revokeAccessAnytime,
      );
      notifyListeners();
    }
  }

  void clearSharingRequest() {
    _selectedSharingRequest = null;
    notifyListeners();
  }

  void acceptSharingRequest(String requestId) {
    // Handle accept logic
    _selectedSharingRequest = null;
    // Remove the notification
    _notifications.removeWhere((n) => n.data?['requestId'] == requestId);
    notifyListeners();
  }

  void declineSharingRequest(String requestId) {
    // Handle decline logic
    _selectedSharingRequest = null;
    // Remove the notification
    _notifications.removeWhere((n) => n.data?['requestId'] == requestId);
    notifyListeners();
  }

  void clearAllNotifications() {
    _notifications.clear();
    notifyListeners();
  }

  void markAsRead(String notificationId) {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = NotificationItem(
        id: _notifications[index].id,
        type: _notifications[index].type,
        title: _notifications[index].title,
        subtitle: _notifications[index].subtitle,
        timestamp: _notifications[index].timestamp,
        icon: _notifications[index].icon,
        iconBackgroundColor: _notifications[index].iconBackgroundColor,
        isRead: true,
        data: _notifications[index].data,
      );
      notifyListeners();
    }
  }
}
