import 'package:afiawellness/core/models/health_sharing_request.dart';
import 'package:afiawellness/core/models/notification_item.dart';
import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_icons.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:afiawellness/core/services/local_notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationProvider with ChangeNotifier {
  List<NotificationItem> _notifications = [];
  HealthSharingRequest? _selectedSharingRequest;
  final StreamController<void> _acceptController = StreamController.broadcast();
  bool _playSound = true;

  Stream<void> get acceptStream => _acceptController.stream;
  
  
  
  Future<void> setPlaySound(bool v) async {
    _playSound = v;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('notification_sound', v);
    } catch (_) {}
    notifyListeners();
  }

  bool get playSound => _playSound;

  List<NotificationItem> get notifications => _notifications;
  HealthSharingRequest? get selectedSharingRequest => _selectedSharingRequest;

  NotificationProvider() {
    _init();
    _loadMockNotifications();
  }

  Future<void> _init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _playSound = prefs.getBool('notification_sound') ?? true;
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to load notification preferences: $e');
    }
  }

  
  void addNotification(NotificationItem item) {
    _notifications.insert(0, item);
    
    try {
      if (_playSound) SystemSound.play(SystemSoundType.alert);
    } catch (_) {}
    
    try {
      LocalNotificationService.showNotification(
        id: item.id,
        title: item.title,
        body: item.subtitle,
        payload: item.data?.map((k, v) => MapEntry(k.toString(), v?.toString())),
        playSound: _playSound,
      );
    } catch (e) {
      if (kDebugMode) debugPrint('Local notification show failed: $e');
    }
    
    try {
      Future.delayed(const Duration(milliseconds: 120), () {
        try {
          SystemSound.play(SystemSoundType.alert);
        } catch (_) {}
      });
    } catch (_) {}
    notifyListeners();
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
          AppStrings.relationship.tr(): 'Mother',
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
      
      _selectedSharingRequest = HealthSharingRequest(
        id: notification.data?['requestId'] ?? '',
        requesterName: notification.data?['requesterName'] ?? '',
        requesterAfiaId: notification.data?['requesterAfiaId'] ?? '',
        relationship: notification.data?[AppStrings.relationship.tr()] ?? '',
        permissions: [
          AppStrings.viewHealthMetrics,
          AppStrings.seeWellnessScore,
          AppStrings.receiveAlerts,
          AppStrings.monitorDevices,
        ],
        privacyNote: AppStrings.revokeAccessAnytime,
      );
      // attach optional avatar (if provided in notification data)
      final avatarFromData = notification.data?['requesterAvatar']?.toString();
      if (avatarFromData != null && avatarFromData.isNotEmpty) {
        _selectedSharingRequest = HealthSharingRequest(
          id: notification.data?['requestId'] ?? '',
          requesterName: notification.data?['requesterName'] ?? '',
          requesterAfiaId: notification.data?['requesterAfiaId'] ?? '',
          relationship: notification.data?[AppStrings.relationship.tr()] ?? '',
          permissions: [
            AppStrings.viewHealthMetrics,
            AppStrings.seeWellnessScore,
            AppStrings.receiveAlerts,
            AppStrings.monitorDevices,
          ],
          privacyNote: AppStrings.revokeAccessAnytime,
          requesterAvatar: avatarFromData,
        );
      }
      notifyListeners();
    }
  }

  void clearSharingRequest() {
    _selectedSharingRequest = null;
    notifyListeners();
  }

  Future<void> acceptSharingRequest(String requestId) async {
    _selectedSharingRequest = null;

    
    final idx = _notifications.indexWhere((n) => n.data?['agreementId'] == requestId || n.data?['requestId'] == requestId || n.id == requestId);
    if (idx == -1) {
      notifyListeners();
      return;
    }

    final notif = _notifications[idx];

    
    final agreementId = notif.data?['agreementId']?.toString();
    final requesterId = notif.data?['requesterId']?.toString();
    final relationship = notif.data?[AppStrings.relationship.tr()]?.toString() ?? 'Other';

    if (agreementId != null) {
      try {
        await SupabaseService.client
            .from('user_agreements')
            .update({'accepted': true, 'accepted_at': DateTime.now().toIso8601String()})
            .eq('id', agreementId);
      } catch (_) {}
    }

    
    if (requesterId != null) {
      try {
        final me = await SupabaseService.getProfile();

        
        Map<String, dynamic>? requesterProfile;
        try {
          final rp = await SupabaseService.client
              .from('profiles')
              .select()
              .eq('id', requesterId)
              .maybeSingle();
          if (rp is Map<String, dynamic>) requesterProfile = Map<String, dynamic>.from(rp);
        } catch (e) {
          if (kDebugMode) debugPrint('Failed to fetch requester profile: $e');
        }

        final requesterName = requesterProfile != null
            ? (requesterProfile[AppStrings.fullName.tr()] ?? requesterProfile['name'] ?? requesterProfile['display_name'] ?? notif.data?['requesterName'])
            : notif.data?['requesterName'];

        
        String? requesterAvatar;
        if (requesterProfile != null) {
          final keys = ['avatar_url', 'avatarUrl', 'profile_image', 'photo_url', 'avatar', 'avatar_path', 'image_url'];
          for (final k in keys) {
            final v = requesterProfile[k];
            if (v != null && v.toString().trim().isNotEmpty) {
              requesterAvatar = v.toString();
              break;
            }
          }
        }
        
        requesterAvatar ??= notif.data?['requesterAvatar'] ?? notif.data?['avatar_url']?.toString();

        
        try {
          final insertRes = await SupabaseService.client.from('family_members').insert({
            'user_id': me?['id'] ?? SupabaseService.currentUser?.id,
            'member_name': requesterName ?? 'Relative',
            AppStrings.relationship.tr(): relationship,
            'avatar_url': requesterAvatar,
            'health_status': AppStrings.stable.tr(),
            'is_active': true,
          }).select();
          if (kDebugMode) debugPrint('Inserted family_members row: $insertRes');
        } catch (e) {
          if (kDebugMode) debugPrint('Failed to insert family_members: $e');
          
          try {
            await SupabaseService.client.from('family_members').insert({
              'user_id': me?['id'] ?? SupabaseService.currentUser?.id,
              'member_name': requesterName ?? 'Relative',
              AppStrings.relationship.tr(): relationship,
              'health_status': AppStrings.stable.tr(),
              'is_active': true,
            });
          } catch (e2) {
            if (kDebugMode) debugPrint('Fallback insert also failed: $e2');
          }
        }
      } catch (outer) {
        if (kDebugMode) debugPrint('acceptSharingRequest outer error: $outer');
      }
    }

    
    _notifications.removeAt(idx);
    
    try {
      if (_playSound) SystemSound.play(SystemSoundType.click);
      Future.delayed(const Duration(milliseconds: 80), () {
        try {
          if (_playSound) SystemSound.play(SystemSoundType.click);
        } catch (_) {}
      });
    } catch (_) {}
    try {
      LocalNotificationService.showNotification(
        id: 'accepted_${notif.id}',
        title: 'Request accepted',
        body: '${notif.data?['requesterName'] ?? 'Request'} accepted',
        payload: {'requestId': requestId?.toString() ?? notif.id},
      );
    } catch (e) {
      if (kDebugMode) debugPrint('Local notification (accept) failed: $e');
    }
    
    try {
      _acceptController.add(null);
    } catch (_) {}
    notifyListeners();
  }

  void declineSharingRequest(String requestId) {
    _selectedSharingRequest = null;

    final idx = _notifications.indexWhere((n) => n.data?['agreementId'] == requestId || n.data?['requestId'] == requestId || n.id == requestId);
    if (idx != -1) {
      
      final agreementId = _notifications[idx].data?['agreementId']?.toString();
      if (agreementId != null) {
        try {
          SupabaseService.client
              .from('user_agreements')
              .update({'accepted': false})
              .eq('id', agreementId);
        } catch (_) {}
      }
      _notifications.removeAt(idx);
      notifyListeners();
    }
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
