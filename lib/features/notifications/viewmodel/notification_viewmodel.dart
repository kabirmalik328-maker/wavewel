import 'dart:async';
import 'dart:convert';
import 'package:afiawellness/core/models/health_sharing_request.dart';
import 'package:afiawellness/core/models/notification_item.dart';
import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:afiawellness/core/services/local_notification_service.dart';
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
  VoidCallback? onMyRequestAccepted;

  final List<NotificationItem> _notifications = [];
  final Set<String> _seenNotificationIds = {};
  HealthSharingRequest? _selectedSharingRequest;
  final StreamController<void> _acceptController = StreamController.broadcast();

  bool _playSound = true;
  RealtimeChannel? _notifChannel;
  RealtimeChannel? _agreementsChannel;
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
      final remoteNotifs = await repository.fetchNotifications(userId);
      final agreements = await repository.fetchUserAgreements(userId);
      final recentAcceptedAgreements = await repository
          .fetchRecentlyAcceptedAgreements(userId);

      // Convert recently accepted agreements into fake "accepted" notifications
      // so User A will process them and turn the family circle green,
      // completely bypassing the RLS block on the notifications table.
      for (final ag in recentAcceptedAgreements) {
        final acceptorId = ag['user_id']?.toString();
        if (acceptorId != null && acceptorId != userId) {
          remoteNotifs.add({
            'id': 'ag_accepted_${ag['id']}',
            'user_id': userId,
            'type': 'healthSharingAccepted',
            'is_read': true, // Don't show in the bell icon list
            'created_at': ag['accepted_at'] ?? DateTime.now().toIso8601String(),
            'data': {'agreementId': ag['id'], 'acceptorId': acceptorId},
          });
        }
      }

      final newNotifications = <NotificationItem>[];
      final oldSeen = Set<String>.from(_seenNotificationIds);

      for (final row in remoteNotifs) {
        final item = _parseNotificationRow(row);
        newNotifications.add(item);

        if (item.type == NotificationType.healthSharingAccepted) {
          if (kDebugMode)
            debugPrint('🟢 UserA received healthSharingAccepted: ${item.id}');
          final acceptorId = item.data?['acceptorId']?.toString();
          final acceptorName =
              item.data?['acceptorName']?.toString() ?? 'Relative';
          if (kDebugMode)
            debugPrint('🟢 Acceptor ID: $acceptorId, Name: $acceptorName');
          if (acceptorId != null && userId.isNotEmpty) {
            // Use full upsert so the row is created-or-updated regardless of
            // whether the original pending insert succeeded.
            try {
              String? acceptorAvatar;
              String finalAcceptorName = acceptorName;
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

              if (kDebugMode)
                debugPrint(
                  '🟢 UserA upserting family member: $acceptorId ($finalAcceptorName)',
                );
              await repository.upsertFamilyMember({
                'user_id': userId,
                'member_user_id': acceptorId,
                'member_name': finalAcceptorName,
                'relationship': 'Other',
                if (acceptorAvatar != null && acceptorAvatar.isNotEmpty)
                  'member_avatar_url': acceptorAvatar,
                'health_status': 'stable',
                'is_active': true,
                'updated_at': DateTime.now().toIso8601String(),
              });
            } catch (e) {
              if (kDebugMode) debugPrint('UserA upsert stable error: $e');
            }
          } else {
            if (kDebugMode)
              debugPrint('🔴 acceptorId is null, cannot upsert DB for UserA');
          }
          await _markPendingRelativeAsAccepted(
            acceptorName,
            acceptorId: acceptorId,
          );
          if (!oldSeen.contains(item.id)) {
            if (kDebugMode)
              debugPrint('🟢 Triggering onMyRequestAccepted for UserA');
            onMyRequestAccepted?.call();
          }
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
            onMyRequestAccepted?.call();
          }
        }
      }

      for (final agreement in agreements) {
        final item = await _parseAgreementRow(agreement);
        if (item != null) {
          final alreadyExists = newNotifications.any(
            (n) =>
                n.data?['agreementId']?.toString() ==
                item.data?['agreementId']?.toString(),
          );
          if (!alreadyExists) {
            newNotifications.add(item);
          }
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

      _notifications
        ..clear()
        ..addAll(newNotifications);

      notifyListeners();
    } catch (e) {
      if (kDebugMode) debugPrint('Error loading notifications: $e');
    }
  }

  NotificationItem _parseNotificationRow(Map<String, dynamic> row) {
    final nid =
        row['id']?.toString() ??
        DateTime.now().millisecondsSinceEpoch.toString();

    final typeString = row['type']?.toString() ?? 'healthSharingRequest';
    final notifType = _typeFromString(typeString);

    return NotificationItem(
      id: nid,
      type: notifType,
      title: row['title']?.toString() ?? '',
      subtitle: row['body']?.toString() ?? '',
      timestamp: AppStrings.justNow,
      icon: AppIcons.healthSharing,
      iconBackgroundColor: AppColors.onboardingPink.withOpacity(0.1),
      data: row['data'] is Map ? Map<String, dynamic>.from(row['data']) : {},
    );
  }

  NotificationType _typeFromString(String type) {
    switch (type) {
      case 'healthSharingAccepted':
        return NotificationType.healthSharingAccepted;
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
        'requestId': agId,
        'requesterId': requesterId,
        'requesterAvatar': requesterAvatar,
        'requesterName': requesterName,
        'requesterAfiaId': requesterAfiaId,
        'relationship': agreement['relationship']?.toString() ?? 'Other',
      },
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
  }

  Future<void> setPlaySound(bool v) async {
    _playSound = v;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notification_sound', v);
    notifyListeners();
  }

  void onNotificationTap(NotificationItem notification) {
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
    notifyListeners();
  }

  Future<void> _markPendingRelativeAsAccepted(
    String? acceptorName, {
    String? acceptorId,
  }) async {
    if (acceptorName == null && acceptorId == null) return;

    try {
      final userId = SupabaseService.currentUser?.id;
      if (userId == null) return;

      // 1. Update the DB row from 'pending' → 'stable' so that on any reload
      //    HomeProvider.loadFamilyMembers() finds the correct status.
      //    Use member_user_id for matching if available (more reliable than name)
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
          // Prefer matching by member_user_id (more reliable)
          query = query.eq('member_user_id', acceptorId);
        } else if (acceptorName != null && acceptorName.isNotEmpty) {
          // Fallback to name-based matching
          query = query.eq('member_name', acceptorName);
        }

        await query;
      } catch (e) {
        if (kDebugMode) debugPrint('DB update stable failed: $e');
      }

      // 2. Remove the stale local cache entry so it no longer shadows the DB row.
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
      if (kDebugMode)
        debugPrint('Failed to mark pending relative as accepted: $e');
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
      if (kDebugMode)
        debugPrint('Failed to update pending relative on declined: $e');
    }
  }

  Future<void> clearAllNotifications() async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return;
    await repository.clearAll(userId);
    _notifications.clear();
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
          'Relative';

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
          'health_status': 'stable',
          'is_active': true,
          'updated_at': DateTime.now().toIso8601String(),
        });
      } catch (e) {
        if (kDebugMode) {
          debugPrint('Failed to update receiver family member stable: $e');
        }
      }

      // Removed requester cross-update to enforce RLS

      onFamilyMemberAccepted?.call();

      final acceptNotifId = DateTime.now().millisecondsSinceEpoch.toString();
      try {
        await repository.sendNotification({
          'id': acceptNotifId,
          'user_id': requesterId,
          'title': AppStrings.healthSharingAccepted.tr(),
          'body': '$myName ${AppStrings.acceptedYourRequest.tr()}',
          'is_read': false,
          'type': 'healthSharingAccepted',
          'data': {
            'requestId': requestId,
            'acceptorId': myId,
            'acceptorName': myName,
          },
        });
      } catch (e) {
        if (kDebugMode) {
          debugPrint('Failed to send accepted notification: $e');
        }
      }

      try {
        final prefs = await SharedPreferences.getInstance();
        final key = 'pending_relatives_$requesterId';
        final raw = prefs.getString(key);
        if (raw != null && raw.isNotEmpty) {
          final decoded = raw;
          await prefs.setString(key, decoded);
        }
      } catch (_) {}
    }

    _notifications.removeAt(idx);
    _selectedSharingRequest = null;
    _acceptController.add(null);
    notifyListeners();
  }

  /// Direct accept path — does NOT depend on finding the notification in the
  /// in-memory list. Call this from the dialog with the HealthSharingRequest
  /// data so it always works even if the notification was already marked-read.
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

    // 1. Mark the agreement as accepted (best-effort)
    if (agreementId != null && agreementId.isNotEmpty) {
      try {
        await repository.updateAgreement(agreementId, true);
      } catch (_) {}
    }

    // 2. Mark all matching notifications as read (best-effort)
    try {
      if (requestId != null) await repository.markAsRead(requestId);
      if (agreementId != null && agreementId != requestId)
        await repository.markAsRead(agreementId);
    } catch (_) {}

    // 3. Save User B's own family_members row → stable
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
      if (kDebugMode) debugPrint('directAcceptRequest upsert error: $e');
    }

    // 3.5 Attempt to update User A's row directly (bypass RLS reliance on notifications)
    // First try by member_user_id (preferred), then fallback to name-based matching
    try {
      // Try with member_user_id first (requires the field to be set during request creation)
      // Check if there's already a row with member_user_id
      final existingByMemberId = await SupabaseService.client
          .from('family_members')
          .select('id')
          .eq('user_id', requesterId)
          .eq('member_user_id', myId)
          .maybeSingle();

      if (existingByMemberId != null) {
        // Update existing row
        await SupabaseService.client
            .from('family_members')
            .update({
              'health_status': 'stable',
              'is_active': true,
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('user_id', requesterId)
            .eq('member_user_id', myId);
      } else {
        // Fallback: try name-based matching for older entries without member_user_id
        await SupabaseService.client
            .from('family_members')
            .update({
              'health_status': 'stable',
              'is_active': true,
              'member_user_id': myId, // Now set it for future reference
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('user_id', requesterId)
            .eq('member_name', myName);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Cross-update User A failed (RLS?): $e');
    }

    // 4. Notify User A that their request was accepted
    try {
      await repository.sendNotification({
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'user_id': requesterId,
        'title': AppStrings.healthSharingAccepted.tr(),
        'body': '$myName ${AppStrings.acceptedYourRequest.tr()}',
        'is_read': false,
        'type': 'healthSharingAccepted',
        'data': {
          'requestId': requestId ?? agreementId ?? '',
          'acceptorId': myId,
          'acceptorName': myName,
        },
      });
    } catch (e) {
      if (kDebugMode) debugPrint('directAcceptRequest sendNotif error: $e');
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

      // Removed requester cross-update to enforce RLS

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
