import 'package:flutter/material.dart';

enum NotificationType {
  healthSharingRequest,
  healthSharingAccepted,
  healthSharingDisconnected,
  goalAchieved,
  healthAlert,
  weeklyReport,
  deviceConnected,
  healthSharingDeclined,
}

class NotificationItem {
  final String id;
  final NotificationType type;
  final String title;
  final String subtitle;
  final String timestamp;
  final IconData icon;
  final Color iconBackgroundColor;
  final bool isRead;
  final Map<String, dynamic>? data;

  NotificationItem({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.timestamp,
    required this.icon,
    required this.iconBackgroundColor,
    this.isRead = false,
    this.data,
  });
}
