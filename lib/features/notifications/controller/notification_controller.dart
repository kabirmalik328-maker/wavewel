import 'package:afiawellness/features/notifications/view/widgets/health_sharing_request_dialog.dart';
import 'package:afiawellness/features/notifications/viewmodel/notification_viewmodel.dart';
import 'package:afiawellness/features/notifications/model/notification_item.dart';
import 'package:afiawellness/app/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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
    if (!context.mounted) return;

    // Notification screen can be opened either by push or by go_router route.
    // Pop only when there is a previous route; otherwise redirect to Home.
    try {
      final router = GoRouter.of(context);
      if (router.canPop()) {
        router.pop();
        return;
      }
    } catch (_) {
      // Fall through to Navigator/go fallback.
    }

    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      try {
        final currentRoute = GoRouterState.of(context).matchedLocation;
        if (currentRoute != AppRoutes.home) {
          context.go(AppRoutes.home);
        }
      } catch (_) {
        // No-op: if route state is unavailable, avoid crashing on close tap.
      }
    });
  }
}
