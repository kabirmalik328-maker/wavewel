import 'dart:async';
import 'dart:convert';
import 'package:afiawellness/features/notifications/model/health_sharing_request.dart';
import 'package:afiawellness/features/notifications/model/notification_item.dart';
import 'package:afiawellness/shared/services/supabase_service.dart';
import 'package:afiawellness/shared/services/local_notification_service.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_icons.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/features/notifications/repository/notification_repository.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NotificationViewModel with ChangeNotifier {
  final NotificationRepository repository;
  bool _isDisposed = false;

  VoidCallback? onFamilyMemberAccepted;

  /// Callback when someone accepts MY health sharing request (User B accepts User A)
  VoidCallback? onMyRequestAccepted;

  final List<NotificationItem> _notifications = [];
  final Set<String> _seenNotificationIds = {};
  static const String _seenNotificationsKey = 'seen_notification_ids';
  HealthSharingRequest? _selectedSharingRequest;
  final StreamController<void> _acceptController = StreamController.broadcast();

  bool _playSound = true;
  RealtimeChannel? _notifChannel;
  RealtimeChannel? _agreementsChannel;
  RealtimeChannel? _requesterAgreementsChannel;
  String? _subscribedUserId;
  Timer? _pollTimer;
  StreamSubscription? _authStateSub;

  NotificationViewModel({
    required this.repository,
    this.onFamilyMemberAccepted,
    this.onMyRequestAccepted,
  }) {
    unawaited(_init());
    _setupAuthStateListener();
  }

  List<NotificationItem> get notifications => _notifications;
  HealthSharingRequest? get selectedSharingRequest => _selectedSharingRequest;
  Stream<void> get acceptStream => _acceptController.stream;
  bool get playSound => _playSound;

  @override
  void notifyListeners() {
    if (_isDisposed) return;
    super.notifyListeners();
  }

  void _setupAuthStateListener() {
    _authStateSub = SupabaseService.auth.onAuthStateChange.listen((data) async {
      if (_isDisposed) return;
      final userId = data.session?.user.id ?? SupabaseService.currentUser?.id;
      if (userId != null) {
        await _ensureNotificationSubscription(userId.toString());
      } else {
        _cleanupChannels();
      }
    });
  }

  Future<void> _init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _playSound = prefs.getBool('notification_sound') ?? true;

      final seen = prefs.getStringList(_seenNotificationsKey) ?? [];
      _seenNotificationIds.clear();
      _seenNotificationIds.addAll(seen);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to load notification preferences: $e');
      }
    }

    await loadNotifications();

    final userId = SupabaseService.currentUser?.id;
    if (userId != null) {
      await _ensureNotificationSubscription(userId);
    }

    _pollTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => loadNotifications(),
    );
  }

  Future<void> loadNotifications() async {
    if (_isDisposed) return;
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return;

    try {
      var remoteNotifs = await repository.fetchNotifications(userId);
      final agreements = await repository.fetchUserAgreements(userId);

      // Keep disconnection notifications in the feed and process them during
      // the notification parsing stage. This ensures the user sees the alert
      // and we also synchronize family member removals.

      // Deduplicate pending health sharing request notifications by requester+request.
      // Keep newest request when duplicates arrive (first stale won't show).
      final Map<String, Map<String, dynamic>> dedupedByRequest = {};
      final List<Map<String, dynamic>> others = [];

      String requestKey(String requesterId, String requestId) {
        final normalizedRequester = requesterId.trim();
        final normalizedRequest = requestId.trim().isNotEmpty
            ? requestId.trim()
            : normalizedRequester;
        return '$normalizedRequester|$normalizedRequest';
      }

      for (final row in remoteNotifs) {
        final type = row['type']?.toString() ?? '';

        if (type == 'healthSharingRequest') {
          final data = row['data'] is Map<String, dynamic>
              ? Map<String, dynamic>.from(row['data'])
              : <String, dynamic>{};
          final requesterId = data['requesterId']?.toString() ?? '';
          final requestId =
              data['requestId']?.toString() ?? row['id']?.toString() ?? '';

          if (requesterId.isNotEmpty) {
            final key = requestKey(requesterId, requestId);
            final existing = dedupedByRequest[key];
            if (existing == null) {
              dedupedByRequest[key] = row;
            } else {
              final existingTs =
                  DateTime.tryParse(
                    existing['created_at']?.toString() ?? '',
                  )?.millisecondsSinceEpoch ??
                  0;
              final newTs =
                  DateTime.tryParse(
                    row['created_at']?.toString() ?? '',
                  )?.millisecondsSinceEpoch ??
                  0;
              if (newTs > existingTs) {
                dedupedByRequest[key] = row;
              }
            }
            continue;
          }
        }

        others.add(row);
      }

      remoteNotifs = [...dedupedByRequest.values, ...others];

      // Prevent duplicate health-sharing request/accepted entries between
      // notifications and user_agreements query paths.
      final knownRequestKeys = <String>{}; // requesterId|requestId
      final knownAcceptedKeys = <String>{}; // acceptorId

      for (final row in remoteNotifs) {
        final type = row['type']?.toString() ?? '';
        final data = row['data'] is Map<String, dynamic>
            ? Map<String, dynamic>.from(row['data'])
            : <String, dynamic>{};

        if (type == 'healthSharingRequest') {
          final requesterId = data['requesterId']?.toString() ?? '';
          final requestId =
              data['requestId']?.toString() ??
              data['agreementId']?.toString() ??
              row['id']?.toString() ??
              '';

          if (requesterId.isNotEmpty && requestId.isNotEmpty) {
            knownRequestKeys.add('$requesterId|$requestId');
          }
        }

        if (type == 'healthSharingAccepted') {
          final acceptorId = data['acceptorId']?.toString() ?? '';
          if (acceptorId.isNotEmpty) knownAcceptedKeys.add(acceptorId);
        }
      }

      // **FIX: Check user_agreements table for accepted requests where I am the requester**
      final recentAcceptedAgreements = await repository
          .fetchRecentlyAcceptedAgreements(userId);

      // Convert recently accepted agreements into fake "accepted" notifications
      // so User A will process them and turn the family circle green,
      // completely bypassing the RLS block on the notifications table.
      for (final ag in recentAcceptedAgreements) {
        final acceptorId = ag['user_id']?.toString();
        if (acceptorId == null || acceptorId.isEmpty) continue;
        if (acceptorId == userId) continue;
        if (knownAcceptedKeys.contains(acceptorId)) continue;

        knownAcceptedKeys.add(acceptorId);

        final fakeId = 'ag_accepted_${ag['id']}';
        final existing = remoteNotifs.any((n) => n['id']?.toString() == fakeId);
        if (existing) continue;

        String acceptorName = 'Relative';
        String acceptorAfiaId = '';
        String relationship = 'Other';
        String? acceptorAvatar;

        try {
          final profile = await repository.fetchProfile(acceptorId);
          if (profile != null) {
            acceptorName =
                profile['full_name']?.toString() ??
                profile['name']?.toString() ??
                profile['display_name']?.toString() ??
                acceptorName;
            acceptorAfiaId = profile['afia_id']?.toString() ?? '';
            relationship = profile['relationship']?.toString() ?? 'Other';
            acceptorAvatar =
                profile['avatar_url']?.toString() ??
                profile['avatarUrl']?.toString() ??
                profile['profile_image']?.toString() ??
                profile['photo_url']?.toString();
          }
        } catch (_) {}

        remoteNotifs.add({
          'id': fakeId,
          'user_id': userId,
          'type': 'healthSharingAccepted',
          'title': AppStrings.healthSharingAccepted.tr(),
          'body':
              '$acceptorName${acceptorAfiaId.isNotEmpty ? ' ($acceptorAfiaId)' : ''} ${AppStrings.acceptedYourRequest.tr()}',
          'is_read': true,
          'created_at': ag['accepted_at'] ?? DateTime.now().toIso8601String(),
          'data': {
            'agreementId': ag['id'],
            'acceptorId': acceptorId,
            'acceptorName': acceptorName,
            'acceptorAfiaId': acceptorAfiaId,
            'acceptorAvatar': acceptorAvatar,
            'relationship': relationship,
          },
        });
      }

      final newNotifications = <NotificationItem>[];
      final oldSeen = Set<String>.from(_seenNotificationIds);

      bool shouldRefreshFamily = false;

      for (final row in remoteNotifs) {
        final item = _parseNotificationRow(row);

        // Skip already read notifications (including synthetic fallbacks).
        if (item.isRead) continue;

        if (item.type == NotificationType.healthSharingDisconnected) {
          final disconnectedMemberId =
              item.data?['memberId']?.toString() ??
              item.data?['acceptorId']?.toString() ??
              item.data?['requesterId']?.toString() ??
              '';

          await _processDisconnectedFamilyMember(
            userId,
            disconnectedMemberId,
            item.id,
          );

          if (!oldSeen.contains(item.id)) {
            shouldRefreshFamily = true;
            onFamilyMemberAccepted?.call();
          }

          newNotifications.add(item);
          continue;
        }

        if (item.type == NotificationType.healthSharingAccepted) {
          if (kDebugMode) {
            debugPrint('ðŸŸ¢ UserA received healthSharingAccepted: ${item.id}');
          }
          final acceptorId = item.data?['acceptorId']?.toString();
          final acceptorName =
              item.data?['acceptorName']?.toString() ?? 'Relative';

          if (kDebugMode) {
            debugPrint('ðŸŸ¢ Acceptor ID: $acceptorId, Name: $acceptorName');
          }

          if (acceptorId != null && userId.isNotEmpty) {
            await _handleAcceptedFamilyMember(
              userId,
              acceptorId,
              acceptorName,
              item.data?['relationship']?.toString() ?? 'Other',
            );
          }

          await _markPendingRelativeAsAccepted(
            acceptorName,
            acceptorId: acceptorId,
          );

          if (!oldSeen.contains(item.id)) {
            shouldRefreshFamily = true;
          }

          newNotifications.add(item);
          continue;
        }

        if (item.type == NotificationType.healthSharingDeclined) {
          final declinerId = item.data?['declinerId']?.toString();
          if (declinerId != null && userId.isNotEmpty) {
            try {
              await repository.updateFamilyMemberStatus(
                userId,
                declinerId,
                'declined',
                false,
              );
            } catch (_) {}
          }
          await _markPendingRelativeAsDeclined(
            item.data?['declinerName']?.toString(),
          );
          if (!oldSeen.contains(item.id)) {
            shouldRefreshFamily = true;
          }

          newNotifications.add(item);
          continue;
        }
      }

      if (shouldRefreshFamily) {
        if (kDebugMode) {
          debugPrint('ðŸŸ¢ Triggering refresh callback for UserA');
        }
        onMyRequestAccepted?.call();
        _acceptController.add(null); // ALSO trigger stream for all listeners
      }

      for (final agreement in agreements) {
        final item = await _parseAgreementRow(agreement);
        if (item == null) continue;

        final requesterId = item.data?['requesterId']?.toString() ?? '';
        final requestId =
            item.data?['requestId']?.toString() ??
            item.data?['agreementId']?.toString() ??
            '';

        final agreementKey = requesterId.isNotEmpty
            ? requestKey(requesterId, requestId)
            : '';

        if (agreementKey.isNotEmpty &&
            knownRequestKeys.contains(agreementKey)) {
          continue;
        }

        if (agreementKey.isNotEmpty) {
          knownRequestKeys.add(agreementKey);
        }

        final alreadyExists = newNotifications.any(
          (n) =>
              n.data?['agreementId']?.toString() ==
              item.data?['agreementId']?.toString(),
        );
        if (!alreadyExists) {
          newNotifications.add(item);
        }
      }

      newNotifications.sort((a, b) {
        final aId = int.tryParse(a.id) ?? 0;
        final bId = int.tryParse(b.id) ?? 0;
        return bId.compareTo(aId);
      });

      if (_playSound) {
        for (final item in newNotifications) {
          if (!_seenNotificationIds.contains(item.id)) {
            await LocalNotificationService.showNotification(
              id: item.id,
              title: item.title,
              body: item.subtitle,
            );
          }
        }
      }

      _seenNotificationIds
        ..clear()
        ..addAll(newNotifications.map((e) => e.id));

      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList(
          _seenNotificationsKey,
          _seenNotificationIds.toList(growable: false),
        );
      } catch (e) {
        if (kDebugMode) {
          debugPrint('Failed to persist seen notification IDs: $e');
        }
      }

      _notifications
        ..clear()
        ..addAll(newNotifications);

      notifyListeners();
    } catch (e) {
      if (kDebugMode) debugPrint('Error loading notifications: $e');
    }
  }

  NotificationItem _parseNotificationRow(Map<String, dynamic> row) {
    // Use the actual database ID (UUID) - don't fallback to timestamp
    final nid = row['id']?.toString() ?? '';

    final typeString = row['type']?.toString() ?? 'healthSharingRequest';
    final notifType = _typeFromString(typeString);

    final isRead =
        row['is_read'] == true ||
        row['is_read']?.toString().toLowerCase() == 'true';

    return NotificationItem(
      id: nid,
      type: notifType,
      title: row['title']?.toString() ?? '',
      subtitle: row['body']?.toString() ?? '',
      timestamp: AppStrings.justNow,
      icon: AppIcons.healthSharing,
      iconBackgroundColor: AppColors.onboardingPink.withOpacity(0.1),
      data: row['data'] is Map ? Map<String, dynamic>.from(row['data']) : {},
      isRead: isRead,
    );
  }

  NotificationType _typeFromString(String type) {
    switch (type) {
      case 'healthSharingAccepted':
        return NotificationType.healthSharingAccepted;
      case 'healthSharingDisconnected':
        return NotificationType.healthSharingDisconnected;
      case 'healthSharingDeclined':
        return NotificationType.healthSharingDeclined;
      case 'goalAchieved':
        return NotificationType.goalAchieved;
      case 'healthAlert':
        return NotificationType.healthAlert;
      case 'weeklyReport':
        return NotificationType.weeklyReport;
      case 'deviceConnected':
        return NotificationType.deviceConnected;
      default:
        return NotificationType.healthSharingRequest;
    }
  }

  Future<NotificationItem?> _parseAgreementRow(
    Map<String, dynamic> agreement,
  ) async {
    final agId = agreement['id']?.toString() ?? '';
    final requesterId = agreement['requester_id']?.toString();
    if (requesterId == null || requesterId.isEmpty) return null;

    String requesterName = 'Someone';
    String requesterAfiaId = '';
    String? requesterAvatar;

    try {
      final profile = await repository.fetchProfile(requesterId);
      if (profile != null) {
        requesterName =
            profile['full_name']?.toString() ??
            profile['name']?.toString() ??
            'Someone';
        requesterAfiaId = profile['afia_id']?.toString() ?? '';
        requesterAvatar =
            profile['avatar_url']?.toString() ??
            profile['avatarUrl']?.toString() ??
            profile['profile_image']?.toString() ??
            profile['photo_url']?.toString();
      }
    } catch (_) {}

    return NotificationItem(
      id: agId,
      type: NotificationType.healthSharingRequest,
      title: AppStrings.healthSharingRequest,
      subtitle: '$requesterName ${AppStrings.wantsToMonitorHealth.tr()}',
      timestamp: AppStrings.justNow,
      icon: AppIcons.healthSharing,
      iconBackgroundColor: AppColors.onboardingPink.withOpacity(0.1),
      data: {
        'agreementId': agId,
        'requestId': agId, // Use same ID to prevent duplicate detection issues
        'requesterId': requesterId,
        'requesterAvatar': requesterAvatar,
        'requesterName': requesterName,
        'requesterAfiaId': requesterAfiaId,
        'relationship': 'Other',
      },
      isRead:
          false, // Mark as unread since this is a pending request from user_agreements
    );
  }

  Future<void> _ensureNotificationSubscription(String userId) async {
    if (_subscribedUserId == userId && _notifChannel != null) return;

    _cleanupChannels();
    _subscribedUserId = userId;

    _notifChannel = repository.createNotificationChannel(
      userId,
      (_) => loadNotifications(),
    );
    _notifChannel?.subscribe();

    _agreementsChannel = repository.createAgreementsChannel(
      userId,
      (_) => loadNotifications(),
    );
    _agreementsChannel?.subscribe();

    _requesterAgreementsChannel = repository.createRequesterAgreementsChannel(
      userId,
      (_) => loadNotifications(),
    );
    _requesterAgreementsChannel?.subscribe();
  }

  void _cleanupChannels() {
    if (_notifChannel != null) {
      try {
        SupabaseService.client.removeChannel(_notifChannel!);
      } catch (_) {}
      _notifChannel = null;
    }

    if (_agreementsChannel != null) {
      try {
        SupabaseService.client.removeChannel(_agreementsChannel!);
      } catch (_) {}
      _agreementsChannel = null;
    }

    if (_requesterAgreementsChannel != null) {
      try {
        SupabaseService.client.removeChannel(_requesterAgreementsChannel!);
      } catch (_) {}
      _requesterAgreementsChannel = null;
    }
  }

  Future<void> setPlaySound(bool v) async {
    _playSound = v;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notification_sound', v);
    notifyListeners();
  }

  Future<void> onNotificationTap(NotificationItem notification) async {
    if (notification.type == NotificationType.healthSharingRequest) {
      _selectedSharingRequest = HealthSharingRequest(
        id: notification.data?['requestId']?.toString() ?? '',
        requesterName: notification.data?['requesterName']?.toString() ?? '',
        requesterAfiaId:
            notification.data?['requesterAfiaId']?.toString() ?? '',
        relationship: notification.data?['relationship']?.toString() ?? '',
        requesterId: notification.data?['requesterId']?.toString(),
        agreementId: notification.data?['agreementId']?.toString(),
        permissions: [
          AppStrings.viewHealthMetrics,
          AppStrings.seeWellnessScore,
          AppStrings.receiveAlerts,
          AppStrings.monitorDevices,
        ],
        privacyNote: AppStrings.revokeAccessAnytime,
        requesterAvatar: notification.data?['requesterAvatar']?.toString(),
      );
      notifyListeners();
    } else if (notification.type ==
        NotificationType.healthSharingDisconnected) {
      final memberId =
          notification.data?['memberId']?.toString() ??
          notification.data?['acceptorId']?.toString() ??
          notification.data?['requesterId']?.toString();
      final userId = SupabaseService.currentUser?.id;
      if (userId != null && memberId != null && memberId.isNotEmpty) {
        try {
          await repository.deleteFamilyMember(userId, memberId);
        } catch (_) {}
      }
      onFamilyMemberAccepted?.call();
    } else if (notification.type == NotificationType.healthSharingAccepted) {
      _acceptController.add(null);
      _markPendingRelativeAsAccepted(
        notification.data?['acceptorName']?.toString(),
        acceptorId: notification.data?['acceptorId']?.toString(),
      );
      onMyRequestAccepted?.call();
    } else if (notification.type == NotificationType.healthSharingDeclined) {
      _markPendingRelativeAsDeclined(
        notification.data?['declinerName']?.toString(),
      );
      onMyRequestAccepted?.call();
    }
  }

  Future<void> markAsRead(String id) async {
    await repository.markAsRead(id);
    _notifications.removeWhere((n) => n.id == id);
    _seenNotificationIds.add(id);
    await _persistSeenNotificationIds();
    notifyListeners();
  }

  Future<void> _persistSeenNotificationIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _seenNotificationsKey,
        _seenNotificationIds.toList(growable: false),
      );
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to persist seen notification IDs: $e');
    }
  }

  Future<void> _ensureNotificationIsRead(String notificationId) async {
    if (notificationId.isEmpty) return;
    try {
      await repository.markAsRead(notificationId);
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to mark notification as read: $e');
    }
  }

  Future<void> _processDisconnectedFamilyMember(
    String userId,
    String memberId,
    String notificationId,
  ) async {
    if (memberId.isEmpty) return;

    try {
      await repository.deleteFamilyMember(userId, memberId);
    } catch (_) {}

    if (notificationId.isNotEmpty) {
      try {
        await repository.markAsRead(notificationId);
      } catch (_) {}
    }
  }

  Future<void> _handleAcceptedFamilyMember(
    String userId,
    String acceptorId,
    String acceptorName,
    String relationship,
  ) async {
    try {
      String finalAcceptorName = acceptorName;
      String? acceptorAvatar;

      try {
        final profile = await repository.fetchProfile(acceptorId);
        acceptorAvatar =
            profile?['avatar_url']?.toString() ??
            profile?['avatarUrl']?.toString() ??
            profile?['profile_image']?.toString();

        if (finalAcceptorName == 'Relative') {
          finalAcceptorName =
              profile?['full_name']?.toString() ??
              profile?['name']?.toString() ??
              'Relative';
        }
      } catch (_) {}

      await repository.upsertFamilyMember({
        'user_id': userId,
        'member_user_id': acceptorId,
        'member_name': finalAcceptorName,
        'relationship': relationship,
        if (acceptorAvatar != null && acceptorAvatar.isNotEmpty)
          'member_avatar_url': acceptorAvatar,
        'health_status': 'stable',
        'is_active': true,
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      if (kDebugMode) debugPrint('UserA upsert stable error: $e');
    }
  }

  Future<void> _markPendingRelativeAsAccepted(
    String? acceptorName, {
    String? acceptorId,
  }) async {
    if (acceptorName == null && acceptorId == null) return;

    try {
      final userId = SupabaseService.currentUser?.id;
      if (userId == null) return;

      // 1. Update the DB row from 'pending' â†’ 'stable'
      try {
        var query = SupabaseService.client
            .from('family_members')
            .update({
              'health_status': 'stable',
              'is_active': true,
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('user_id', userId);

        if (acceptorId != null && acceptorId.isNotEmpty) {
          query = query.eq('member_user_id', acceptorId);
        } else if (acceptorName != null && acceptorName.isNotEmpty) {
          query = query.eq('member_name', acceptorName);
        }

        await query;
      } catch (e) {
        if (kDebugMode) debugPrint('DB update stable failed: $e');
      }

      // 2. Remove the stale local cache entry
      try {
        final prefs = await SharedPreferences.getInstance();
        final key = 'pending_relatives_$userId';
        final raw = prefs.getString(key);
        if (raw != null && raw.isNotEmpty) {
          final decoded = jsonDecode(raw);
          if (decoded is List) {
            decoded.removeWhere(
              (e) =>
                  e is Map &&
                  (e['member_user_id'] == acceptorId ||
                      e['member_name'] == acceptorName),
            );
            await prefs.setString(key, jsonEncode(decoded));
          }
        }
      } catch (_) {}
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to mark pending relative as accepted: $e');
      }
    }
  }

  Future<void> _markPendingRelativeAsDeclined(String? declinerName) async {
    if (declinerName == null || declinerName.trim().isEmpty) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = SupabaseService.currentUser?.id;
      if (userId == null) return;

      final key = 'pending_relatives_$userId';
      final raw = prefs.getString(key);
      if (raw == null || raw.isEmpty) return;

      final decoded = jsonDecode(raw);
      if (decoded is! List) return;

      final updated = decoded.map((entry) {
        if (entry is Map && entry['member_name'] == declinerName) {
          return {
            ...entry,
            'health_status': 'declined',
            'is_active': false,
            'updated_at': DateTime.now().toIso8601String(),
          };
        }
        return entry;
      }).toList();

      await prefs.setString(key, jsonEncode(updated));
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Failed to update pending relative on declined: $e');
      }
    }
  }

  Future<void> clearAllNotifications() async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return;
    await repository.clearAll(userId);
    _notifications.clear();
    _seenNotificationIds.clear();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_seenNotificationsKey);
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to clear seen notification IDs: $e');
    }
    notifyListeners();
  }

  Future<void> acceptSharingRequest(String requestId) async {
    final idx = _notifications.indexWhere(
      (n) =>
          n.id == requestId ||
          n.data?['agreementId']?.toString() == requestId ||
          n.data?['requestId']?.toString() == requestId,
    );
    if (idx == -1) return;

    final notif = _notifications[idx];
    final agreementId = notif.data?['agreementId']?.toString();
    final requesterId = notif.data?['requesterId']?.toString();

    if (agreementId != null && agreementId.isNotEmpty) {
      try {
        await repository.updateAgreement(agreementId, true);
      } catch (e) {
        if (kDebugMode) debugPrint('Failed to update agreement accepted: $e');
      }
    }

    // Only mark as read if the notification ID is a valid UUID
    if (notif.id.isNotEmpty && notif.id.length > 10) {
      try {
        await repository.markAsRead(notif.id);
      } catch (e) {
        if (kDebugMode) debugPrint('Failed to mark notification as read: $e');
      }
    }

    if (requesterId != null && requesterId.isNotEmpty) {
      final me = await SupabaseService.getProfile();
      final myId = SupabaseService.currentUser!.id;

      final myName =
          me?['full_name']?.toString() ??
          me?['name']?.toString() ??
          me?['display_name']?.toString() ??
          'Relative';

      final requesterName =
          notif.data?['requesterName']?.toString() ?? 'Relative';
      final requesterAvatar = notif.data?['requesterAvatar']?.toString();
      final relationship = notif.data?['relationship']?.toString() ?? 'Other';

      // Notify User A first, then update relationship state.
      try {
        final acceptorAfiaId = me?['afia_id']?.toString() ?? '';
        final acceptorAvatar =
            me?['avatar_url']?.toString() ??
            me?['avatarUrl']?.toString() ??
            me?['profile_image']?.toString() ??
            me?['photo_url']?.toString() ??
            '';
        await repository.sendNotification({
          'user_id': requesterId,
          'title': AppStrings.healthSharingAccepted.tr(),
          'body':
              '$myName${acceptorAfiaId.isNotEmpty ? ' ($acceptorAfiaId)' : ''} ${AppStrings.acceptedYourRequest.tr()}',
          'is_read': false,
          'type': 'healthSharingAccepted',
          'data': {
            'requestId': requestId ?? agreementId ?? '',
            'acceptorId': myId,
            'acceptorName': myName,
            'acceptorAfiaId': acceptorAfiaId,
            if (acceptorAvatar.isNotEmpty) 'acceptorAvatar': acceptorAvatar,
            'relationship': relationship,
          },
        });
      } catch (e) {
        if (kDebugMode) debugPrint('Failed to send accepted notification: $e');
      }

      // Upsert into family_members for BOTH directions
      try {
        await repository.upsertFamilyMember({
          'user_id': myId,
          'member_user_id': requesterId,
          'member_name': requesterName,
          'relationship': relationship,
          if (requesterAvatar != null && requesterAvatar.isNotEmpty)
            'member_avatar_url': requesterAvatar,
          'health_status': 'stable',
          'is_active': true,
          'updated_at': DateTime.now().toIso8601String(),
        });
      } catch (e) {
        if (kDebugMode) debugPrint('acceptSharingRequest B->A failed: $e');
      }

      try {
        await SupabaseService.client.from('family_members').upsert({
          'user_id': requesterId,
          'member_user_id': myId,
          'member_name': myName,
          'health_status': 'stable',
          'is_active': true,
          'updated_at': DateTime.now().toIso8601String(),
        }, onConflict: 'user_id,member_user_id');
      } catch (e) {
        if (kDebugMode) debugPrint('acceptSharingRequest A->B failed: $e');
      }

      onFamilyMemberAccepted?.call();
    }

    _notifications.removeAt(idx);
    _selectedSharingRequest = null;
    _acceptController.add(null);
    notifyListeners();
  }

  Future<void> directAcceptRequest({
    required String requesterId,
    required String requesterName,
    required String relationship,
    String? requesterAvatar,
    String? agreementId,
    String? requestId,
  }) async {
    final me = await SupabaseService.getProfile();
    final myId = SupabaseService.currentUser?.id;
    if (myId == null) return;

    final myName =
        me?['full_name']?.toString() ??
        me?['name']?.toString() ??
        me?['display_name']?.toString() ??
        'Relative';

    // 1. Mark the agreement as accepted
    if (agreementId != null && agreementId.isNotEmpty) {
      try {
        await repository.updateAgreement(agreementId, true);
      } catch (_) {}
    }

    // 2. Mark all matching notifications as read
    try {
      final currentUserId = myId;

      if (requestId != null) {
        await repository.markAsRead(requestId);
      }

      if (requesterId.isNotEmpty) {
        await repository.markHealthSharingRequestsRead(
          userId: currentUserId,
          requesterId: requesterId,
        );
      }

      // A backup if we still have agreementId as a raw notification ID (older behavior)
      if (agreementId != null && agreementId != requestId) {
        await repository.markAsRead(agreementId);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to mark notification(s) read: $e');
    }

    // 3. Notify User A first before local family member update
    try {
      final acceptorAfiaId = me?['afia_id']?.toString() ?? '';
      final acceptorAvatar =
          me?['avatar_url']?.toString() ??
          me?['avatarUrl']?.toString() ??
          me?['profile_image']?.toString() ??
          me?['photo_url']?.toString() ??
          '';
      await repository.sendNotification({
        'user_id': requesterId,
        'title': AppStrings.healthSharingAccepted.tr(),
        'body':
            '$myName${acceptorAfiaId.isNotEmpty ? ' ($acceptorAfiaId)' : ''} ${AppStrings.acceptedYourRequest.tr()}',
        'is_read': false,
        'type': 'healthSharingAccepted',
        'data': {
          'requestId': requestId ?? agreementId ?? '',
          'acceptorId': myId,
          'acceptorName': myName,
          'acceptorAfiaId': acceptorAfiaId,
          if (acceptorAvatar.isNotEmpty) 'acceptorAvatar': acceptorAvatar,
          'relationship': relationship,
        },
      });
    } catch (e) {
      if (kDebugMode) debugPrint('directAcceptRequest sendNotif error: $e');
    }

    // 4. Upsert into family_members for BOTH directions
    try {
      await repository.upsertFamilyMember({
        'user_id': myId,
        'member_user_id': requesterId,
        'member_name': requesterName,
        'relationship': relationship,
        if (requesterAvatar != null && requesterAvatar.isNotEmpty)
          'member_avatar_url': requesterAvatar,
        'health_status': 'stable',
        'is_active': true,
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      if (kDebugMode) debugPrint('Upsert B->A failed: $e');
    }

    try {
      await SupabaseService.client.from('family_members').upsert({
        'user_id': requesterId,
        'member_user_id': myId,
        'member_name': myName,
        'health_status': 'stable',
        'is_active': true,
        'updated_at': DateTime.now().toIso8601String(),
      }, onConflict: 'user_id,member_user_id');
    } catch (e) {
      if (kDebugMode) debugPrint('Cross-update A->B failed: $e');
    }

    // 5. Update local notification list and trigger UI refresh
    _notifications.removeWhere(
      (n) =>
          n.id == requestId ||
          n.id == agreementId ||
          n.data?['agreementId']?.toString() == agreementId ||
          n.data?['requestId']?.toString() == requestId,
    );
    _selectedSharingRequest = null;
    _acceptController.add(null);
    onFamilyMemberAccepted?.call();
    notifyListeners();
  }

  Future<void> declineSharingRequest(String requestId) async {
    final idx = _notifications.indexWhere(
      (n) =>
          n.id == requestId ||
          n.data?['agreementId']?.toString() == requestId ||
          n.data?['requestId']?.toString() == requestId,
    );
    if (idx == -1) return;

    final notif = _notifications[idx];
    final agreementId = notif.data?['agreementId']?.toString();
    final requesterId = notif.data?['requesterId']?.toString();

    if (agreementId != null && agreementId.isNotEmpty) {
      try {
        await repository.updateAgreement(agreementId, false);
      } catch (e) {
        if (kDebugMode) debugPrint('Failed to update agreement declined: $e');
      }
    }

    try {
      await repository.markAsRead(notif.id);
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to mark notification as read: $e');
    }

    if (requesterId != null && requesterId.isNotEmpty) {
      final me = await SupabaseService.getProfile();
      final myId = SupabaseService.currentUser!.id;

      final myName =
          me?['full_name']?.toString() ??
          me?['name']?.toString() ??
          me?['display_name']?.toString() ??
          'User';

      final requesterName =
          notif.data?['requesterName']?.toString() ?? 'Relative';
      final requesterAvatar = notif.data?['requesterAvatar']?.toString();
      final relationship = notif.data?['relationship']?.toString() ?? 'Other';

      try {
        await repository.upsertFamilyMember({
          'user_id': myId,
          'member_user_id': requesterId,
          'member_name': requesterName,
          'relationship': relationship,
          if (requesterAvatar != null && requesterAvatar.isNotEmpty)
            'member_avatar_url': requesterAvatar,
          'health_status': 'declined',
          'is_active': false,
          'updated_at': DateTime.now().toIso8601String(),
        });
      } catch (e) {
        if (kDebugMode) {
          debugPrint('Failed to update receiver family member declined: $e');
        }
      }

      final declineNotifId = DateTime.now().millisecondsSinceEpoch.toString();
      try {
        await repository.sendNotification({
          'id': declineNotifId,
          'user_id': requesterId,
          'title': AppStrings.requestDeclined.tr(),
          'body': '$myName ${AppStrings.declinedYourRequest.tr()}',
          'is_read': false,
          'type': 'healthSharingDeclined',
          'data': {
            'requestId': requestId,
            'declinerId': myId,
            'declinerName': myName,
          },
        });
      } catch (e) {
        if (kDebugMode) {
          debugPrint('Failed to send declined notification: $e');
        }
      }
    }

    _notifications.removeAt(idx);
    _selectedSharingRequest = null;
    notifyListeners();
  }

  void clearSharingRequest() {
    _selectedSharingRequest = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _cleanupChannels();
    _authStateSub?.cancel();
    _pollTimer?.cancel();
    _acceptController.close();
    super.dispose();
  }
}
