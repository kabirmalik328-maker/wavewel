import 'package:afiawellness/features/notifications/view/widgets/health_sharing_request_dialog.dart';
import 'package:afiawellness/features/notifications/viewmodel/notification_viewmodel.dart';
import 'package:afiawellness/features/notifications/model/notification_item.dart';
import 'package:flutter/material.dart';

class NotificationController {
  final BuildContext context;
  final NotificationViewModel viewModel;

  NotificationController({required this.context, required this.viewModel});

  void handleNotificationTap(NotificationItem notification) {
    if (notification.type == NotificationType.healthSharingRequest) {
      if (notification.isRead) return;
      viewModel.onNotificationTap(notification);
      showDialog(
        context: context,
        builder: (context) => const HealthSharingRequestDialog(),
      );
      return;
    }

    if (notification.isRead) return;
    viewModel.onNotificationTap(notification);
  }

  void handleClearAll() {
    viewModel.clearAllNotifications();
  }

  void handleClose() {
    Navigator.of(context).pop();
  }
}
