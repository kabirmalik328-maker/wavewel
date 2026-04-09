import 'dart:async';
import 'dart:convert';
import 'package:afiawellness/features/notifications/model/health_sharing_request.dart';
import 'package:afiawellness/features/notifications/model/notification_item.dart';
import 'package:afiawellness/shared/services/supabase_service.dart';
import 'package:afiawellness/shared/services/local_notification_service.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_icons.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/core/utils/family_shared_prefs_cache_helper.dart';
import 'package:afiawellness/features/notifications/repository/notification_repository.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NotificationViewModel with ChangeNotifier {
  static const _notificationPollInterval = Duration(seconds: 10);

  final NotificationRepository repository;
  bool _isDisposed = false;

  VoidCallback? onFamilyMemberAccepted;

  /// Callback when someone accepts MY health sharing request (User B accepts User A)
  VoidCallback? onMyRequestAccepted;

  final List<NotificationItem> _notifications = [];
  final Set<String> _seenNotificationIds = {};
  final Set<String> _seenNotificationEventKeys = {};
  static const String _seenNotificationsKey = 'seen_notification_ids';
  static const String _seenNotificationEventKeysKey =
      'seen_notification_event_keys';
  HealthSharingRequest? _selectedSharingRequest;
  final StreamController<void> _acceptController = StreamController.broadcast();

  bool _playSound = true;
  RealtimeChannel? _notifChannel;
  RealtimeChannel? _agreementsChannel;
  RealtimeChannel? _requesterAgreementsChannel;
  String? _subscribedUserId;
  Timer? _pollTimer;
  StreamSubscription? _authStateSub;
  bool _isLoadingNotifications = false;
  bool _reloadRequested = false;
  bool _hasCompletedInitialLoad = false;
  final Set<String> _processedSyntheticAcceptedAgreementIds = {};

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

      final seenEventKeys =
          prefs.getStringList(_seenNotificationEventKeysKey) ?? [];
      _seenNotificationEventKeys
        ..clear()
        ..addAll(seenEventKeys);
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

    _pollTimer = Timer.periodic(_notificationPollInterval, (_) {
      loadNotifications();
    });
  }

  Future<void> loadNotifications() async {
    if (_isDisposed) return;
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return;

    // Prevent overlapping heavy refreshes (timer + realtime + manual loads)
    // which can cause UI stalls during accept/decline flows.
    if (_isLoadingNotifications) {
      _reloadRequested = true;
      return;
    }

    _isLoadingNotifications = true;

    try {
      var remoteNotifs = await repository.fetchNotifications(userId);
      final agreements = await repository.fetchUserAgreements(userId);

      // Accepted/declined request notifications can be marked read during
      // action handling. Keep them out of request feed on subsequent loads.
      remoteNotifs = remoteNotifs
          .where((row) {
            final type = row['type']?.toString() ?? '';
            final isRead =
                row['is_read'] == true ||
                row['is_read']?.toString().toLowerCase() == 'true';
            if (type == 'healthSharingRequest' && isRead) {
              return false;
            }
            return true;
          })
          .toList(growable: false);

      // Keep disconnection notifications in the feed and process them during
      // the notification parsing stage. This ensures the user sees the alert
      // and we also synchronize family member removals.

      // Deduplicate pending health sharing request notifications by requester.
      // Keep the newest request per requester so old stale request rows do not
      // keep resurfacing on the receiver side.
      final Map<String, Map<String, dynamic>> dedupedByRequester = {};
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
          final data = _normalizeNotificationData(row['data']);
          final requesterId =
              data['requesterId']?.toString() ??
              data['requester_id']?.toString() ??
              '';
          final dedupeKey = requesterId.isNotEmpty
              ? 'requester:$requesterId'
              : 'notification:${row['id']?.toString() ?? ''}';

          if (dedupeKey.isNotEmpty) {
            final existing = dedupedByRequester[dedupeKey];
            if (existing == null) {
              dedupedByRequester[dedupeKey] = row;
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
                dedupedByRequester[dedupeKey] = row;
              }
            }
            continue;
          }
        }

        others.add(row);
      }

      remoteNotifs = [...dedupedByRequester.values, ...others];

      // Prevent duplicate health-sharing request/accepted entries between
      // notifications and user_agreements query paths.
      final knownRequestKeys = <String>{}; // requesterId|requestId
      final knownRequesters = <String>{}; // requesterId

      for (final row in remoteNotifs) {
        final type = row['type']?.toString() ?? '';
        final data = _normalizeNotificationData(row['data']);

        if (type == 'healthSharingRequest') {
          final requesterId =
              data['requesterId']?.toString() ??
              data['requester_id']?.toString() ??
              '';
          final requestId =
              data['requestId']?.toString() ??
              data['request_id']?.toString() ??
              data['agreementId']?.toString() ??
              data['agreement_id']?.toString() ??
              row['id']?.toString() ??
              '';

          if (requesterId.isNotEmpty) {
            knownRequesters.add(requesterId);
          }

          if (requesterId.isNotEmpty && requestId.isNotEmpty) {
            knownRequestKeys.add('$requesterId|$requestId');
          }
        }
      }

      // **FIX: Check user_agreements table for accepted requests where I am the requester**
      final recentAcceptedAgreements = await repository
          .fetchRecentlyAcceptedAgreements(userId);

      bool shouldRefreshFamily = false;

      // Process accepted agreements directly (without creating synthetic
      // notification feed items), so accepted alerts do not reappear after
      // user clears notifications.
      for (final ag in recentAcceptedAgreements) {
        final agreementId = ag['id']?.toString() ?? '';
        if (agreementId.isEmpty) continue;
        if (_processedSyntheticAcceptedAgreementIds.contains(agreementId)) {
          continue;
        }

        final acceptorId = ag['user_id']?.toString();
        if (acceptorId == null || acceptorId.isEmpty) continue;
        if (acceptorId == userId) continue;

        String acceptorName = 'Relative';
        String relationship = 'Other';

        try {
          final profile = await repository.fetchProfile(acceptorId);
          if (profile != null) {
            acceptorName =
                profile['full_name']?.toString() ??
                profile['name']?.toString() ??
                profile['display_name']?.toString() ??
                acceptorName;
            relationship = profile['relationship']?.toString() ?? 'Other';
          }
        } catch (_) {}

        await _handleAcceptedFamilyMember(
          userId,
          acceptorId,
          acceptorName,
          relationship,
        );
        await _markPendingRelativeAsAccepted(
          acceptorName,
          acceptorId: acceptorId,
        );

        _processedSyntheticAcceptedAgreementIds.add(agreementId);
        shouldRefreshFamily = true;
      }

      final newNotifications = <NotificationItem>[];
      final oldSeenEventKeys = Set<String>.from(_seenNotificationEventKeys);

      for (final row in remoteNotifs) {
        final item = _parseNotificationRow(row);
        final itemEventKey = _notificationEventKey(item);
        final isNewNotification = !oldSeenEventKeys.contains(itemEventKey);

        if (item.type == NotificationType.healthSharingDisconnected) {
          if (isNewNotification && !item.isRead) {
            final disconnectedMemberId =
                item.data?['memberId']?.toString() ??
                item.data?['disconnectorId']?.toString() ??
                item.data?['acceptorId']?.toString() ??
                item.data?['requesterId']?.toString() ??
                '';
            final disconnectedMemberName =
                item.data?['memberName']?.toString() ??
                item.data?['disconnectorName']?.toString() ??
                item.data?['acceptorName']?.toString() ??
                item.data?['requesterName']?.toString() ??
                '';

            await _processDisconnectedFamilyMember(
              userId,
              disconnectedMemberId,
              item.id,
              memberName: disconnectedMemberName,
            );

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

          if (isNewNotification && !item.isRead) {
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

            shouldRefreshFamily = true;
          }

          newNotifications.add(item);
          continue;
        }

        if (item.type == NotificationType.healthSharingDeclined) {
          if (isNewNotification && !item.isRead) {
            final declinerId = item.data?['declinerId']?.toString();
            final declinerName =
                item.data?['declinerName']?.toString() ?? 'Relative';
            final relationship =
                item.data?['relationship']?.toString() ?? 'Other';

            if (declinerId != null && declinerId.isNotEmpty && userId.isNotEmpty) {
              try {
                await repository.updateFamilyMemberStatus(
                  userId,
                  declinerId,
                  'declined',
                  false,
                );
              } catch (_) {}

              try {
                await repository.upsertFamilyMember({
                  'user_id': userId,
                  'member_user_id': declinerId,
                  'member_name': declinerName,
                  'relationship': relationship,
                  'health_status': 'declined',
                  'is_active': false,
                  'updated_at': DateTime.now().toIso8601String(),
                });
              } catch (_) {}
            }
            await _markPendingRelativeAsDeclined(
              declinerName,
              declinerId: declinerId,
            );

            shouldRefreshFamily = true;
          }

          newNotifications.add(item);
          continue;
        }

        // Keep regular notifications (including healthSharingRequest) visible
        // until user explicitly clears all.
        newNotifications.add(item);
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
        if (requesterId.isNotEmpty && knownRequesters.contains(requesterId)) {
          // Prefer real notifications over agreement-derived fallback entries.
          continue;
        }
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
          if (requesterId.isNotEmpty) {
            knownRequesters.add(requesterId);
          }
        }
      }

      final dedupedNotifications = <NotificationItem>[];
      final dedupeKeys = <String>{};
      for (final item in newNotifications) {
        final eventKey = _notificationEventKey(item);
        if (!dedupeKeys.add(eventKey)) {
          continue;
        }
        dedupedNotifications.add(item);
      }

      if (_playSound && _hasCompletedInitialLoad) {
        for (final item in dedupedNotifications) {
          if (item.isRead) continue;
          final eventKey = _notificationEventKey(item);
          if (!oldSeenEventKeys.contains(eventKey)) {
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
        ..addAll(dedupedNotifications.map((e) => e.id));

      // Keep historical event keys so the same logical request doesn't fire
      // repeated alerts when source rows fluctuate across refresh cycles.
      _seenNotificationEventKeys.addAll(
        dedupedNotifications.map(_notificationEventKey),
      );

      if (_seenNotificationEventKeys.length > 1000) {
        final trimmed = _seenNotificationEventKeys
            .toList(growable: false)
            .sublist(_seenNotificationEventKeys.length - 800);
        _seenNotificationEventKeys
          ..clear()
          ..addAll(trimmed);
      }

      await _persistSeenNotificationIds();

      _notifications
        ..clear()
        ..addAll(dedupedNotifications);

      _hasCompletedInitialLoad = true;

      notifyListeners();
    } catch (e) {
      if (kDebugMode) debugPrint('Error loading notifications: $e');
    } finally {
      _isLoadingNotifications = false;
      if (_reloadRequested && !_isDisposed) {
        _reloadRequested = false;
        unawaited(loadNotifications());
      }
    }
  }

  NotificationItem _parseNotificationRow(Map<String, dynamic> row) {
    // Use the actual database ID (UUID) - don't fallback to timestamp
    final nid = row['id']?.toString() ?? '';

    final typeString = row['type']?.toString() ?? 'healthSharingRequest';
    final notifType = _typeFromString(typeString);
    final rawTitle = row['title']?.toString() ?? '';

    final isRead =
        row['is_read'] == true ||
        row['is_read']?.toString().toLowerCase() == 'true';

    final data = _normalizeNotificationData(row['data']);

    return NotificationItem(
      id: nid,
      type: notifType,
      title: _localizedTitleForType(notifType, rawTitle),
      subtitle: row['body']?.toString() ?? '',
      timestamp: AppStrings.justNow,
      icon: AppIcons.healthSharing,
      iconBackgroundColor: AppColors.onboardingPink.withOpacity(0.1),
      data: data,
      isRead: isRead,
    );
  }

  Map<String, dynamic> _normalizeNotificationData(dynamic rawData) {
    final data = rawData is Map
        ? Map<String, dynamic>.from(rawData)
        : <String, dynamic>{};

    String? pick(List<String> keys) {
      for (final key in keys) {
        final value = data[key];
        if (value != null && value.toString().trim().isNotEmpty) {
          return value.toString();
        }
      }
      return null;
    }

    void normalizeKey(String key, List<String> aliases) {
      final value = pick([key, ...aliases]);
      if (value != null) {
        data[key] = value;
      }
    }

    normalizeKey('requesterId', ['requester_id']);
    normalizeKey('requestId', ['request_id']);
    normalizeKey('agreementId', ['agreement_id']);
    normalizeKey('requesterName', ['requester_name']);
    normalizeKey('requesterAfiaId', ['requester_afia_id']);
    normalizeKey('requesterAvatar', ['requester_avatar']);
    normalizeKey('acceptorId', ['acceptor_id']);
    normalizeKey('acceptorName', ['acceptor_name']);
    normalizeKey('declinerId', ['decliner_id']);
    normalizeKey('declinerName', ['decliner_name']);
    normalizeKey('memberId', ['member_id', 'member_user_id']);
    normalizeKey('memberName', ['member_name']);
    normalizeKey('disconnectorId', ['disconnector_id']);
    normalizeKey('disconnectorName', ['disconnector_name']);

    return data;
  }

  String _notificationEventKey(NotificationItem notification) {
    final data = _normalizeNotificationData(notification.data);
    final requestId =
        data['requestId']?.toString().trim() ??
        data['agreementId']?.toString().trim() ??
        '';
    final requesterId = data['requesterId']?.toString().trim() ?? '';
    final acceptorId = data['acceptorId']?.toString().trim() ?? '';
    final declinerId = data['declinerId']?.toString().trim() ?? '';
    final memberId =
        data['memberId']?.toString().trim() ??
        data['disconnectorId']?.toString().trim() ??
        '';

    switch (notification.type) {
      case NotificationType.healthSharingRequest:
        if (requesterId.isNotEmpty) {
          return 'healthSharingRequest:requester:$requesterId';
        }
        if (requestId.isNotEmpty) {
          return 'healthSharingRequest:$requestId';
        }
        break;
      case NotificationType.healthSharingAccepted:
        if (requestId.isNotEmpty || acceptorId.isNotEmpty) {
          return 'healthSharingAccepted:$requestId:$acceptorId';
        }
        break;
      case NotificationType.healthSharingDeclined:
        if (requestId.isNotEmpty || declinerId.isNotEmpty) {
          return 'healthSharingDeclined:$requestId:$declinerId';
        }
        break;
      case NotificationType.healthSharingDisconnected:
        if (requestId.isNotEmpty || memberId.isNotEmpty) {
          return 'healthSharingDisconnected:$requestId:$memberId';
        }
        break;
      case NotificationType.goalAchieved:
      case NotificationType.healthAlert:
      case NotificationType.weeklyReport:
      case NotificationType.deviceConnected:
        break;
    }

    return '${notification.type.name}:${notification.id}';
  }

  String _localizedTitleForType(NotificationType type, String fallback) {
    switch (type) {
      case NotificationType.healthSharingRequest:
        return AppStrings.healthSharingRequest.tr();
      case NotificationType.healthSharingAccepted:
        return AppStrings.healthSharingAccepted.tr();
      case NotificationType.healthSharingDisconnected:
        return AppStrings.requestDisconnected.tr();
      case NotificationType.healthSharingDeclined:
        return AppStrings.requestDeclined.tr();
      default:
        return fallback;
    }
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

    final relationship =
        agreement['relationship']?.toString().trim().isNotEmpty == true
        ? agreement['relationship'].toString().trim()
        : 'Other';

    String requesterName =
        agreement['requester_name']?.toString().trim().isNotEmpty == true
        ? agreement['requester_name'].toString().trim()
        : 'Someone';
    String requesterAfiaId =
        agreement['requester_afia_id']?.toString().trim().isNotEmpty == true
        ? agreement['requester_afia_id'].toString().trim()
        : '';
    String? requesterAvatar =
        agreement['requester_avatar']?.toString().trim().isNotEmpty == true
        ? agreement['requester_avatar'].toString().trim()
        : null;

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
      title: AppStrings.healthSharingRequest.tr(),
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
        'relationship': relationship,
      },
      isRead:
          false, // Mark as unread since this is a pending request from user_agreements
    );
  }

  Future<void> _ensureNotificationSubscription(String userId) async {
    if (_subscribedUserId == userId && _notifChannel != null) return;

    _cleanupChannels();
    _subscribedUserId = userId;
    _hasCompletedInitialLoad = false;
    _processedSyntheticAcceptedAgreementIds.clear();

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
      final data = _normalizeNotificationData(notification.data);
      final requesterId = data['requesterId']?.toString();
      final agreementId = data['agreementId']?.toString();
      final relationship = await _resolveEffectiveRelationship(
        currentRelationship: data['relationship']?.toString() ?? '',
        agreementId: agreementId,
        requesterId: requesterId,
      );
      _selectedSharingRequest = HealthSharingRequest(
        id:
            data['requestId']?.toString() ??
            data['agreementId']?.toString() ??
            notification.id,
        requesterName: data['requesterName']?.toString() ?? '',
        requesterAfiaId: data['requesterAfiaId']?.toString() ?? '',
        relationship: relationship,
        requesterId: requesterId,
        agreementId: agreementId,
        permissions: [
          AppStrings.viewHealthMetrics,
          AppStrings.seeWellnessScore,
          AppStrings.receiveAlerts,
          AppStrings.monitorDevices,
        ],
        privacyNote: AppStrings.revokeAccessAnytime,
        requesterAvatar: data['requesterAvatar']?.toString(),
      );
      notifyListeners();
    } else if (notification.type ==
        NotificationType.healthSharingDisconnected) {
      final data = _normalizeNotificationData(notification.data);
      final memberId =
          data['memberId']?.toString() ??
          data['disconnectorId']?.toString() ??
          data['acceptorId']?.toString() ??
          data['requesterId']?.toString() ??
          '';
      final memberName =
          data['memberName']?.toString() ??
          data['disconnectorName']?.toString() ??
          data['acceptorName']?.toString() ??
          data['requesterName']?.toString() ??
          '';
      final userId = SupabaseService.currentUser?.id;
      if (userId != null) {
        await _processDisconnectedFamilyMember(
          userId,
          memberId,
          notification.id,
          memberName: memberName,
        );
      }
      onFamilyMemberAccepted?.call();
    } else if (notification.type == NotificationType.healthSharingAccepted) {
      final data = _normalizeNotificationData(notification.data);
      _acceptController.add(null);
      _markPendingRelativeAsAccepted(
        data['acceptorName']?.toString(),
        acceptorId: data['acceptorId']?.toString(),
      );
      onMyRequestAccepted?.call();
    } else if (notification.type == NotificationType.healthSharingDeclined) {
      final data = _normalizeNotificationData(notification.data);
      _markPendingRelativeAsDeclined(
        data['declinerName']?.toString(),
        declinerId: data['declinerId']?.toString(),
      );
      onMyRequestAccepted?.call();
    }
  }

  Future<void> markAsRead(String id) async {
    await repository.markAsRead(id);
    _seenNotificationIds.add(id);

    for (final notification in _notifications) {
      if (notification.id == id) {
        _seenNotificationEventKeys.add(_notificationEventKey(notification));
        break;
      }
    }

    await _persistSeenNotificationIds();
    unawaited(loadNotifications());
  }

  Future<void> _persistSeenNotificationIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(
        _seenNotificationsKey,
        _seenNotificationIds.toList(growable: false),
      );
      await prefs.setStringList(
        _seenNotificationEventKeysKey,
        _seenNotificationEventKeys.toList(growable: false),
      );
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to persist seen notification IDs: $e');
    }
  }

  bool _isMatchingHealthSharingRequest(
    NotificationItem notification, {
    String? requesterId,
    String? requestId,
    String? agreementId,
  }) {
    if (notification.type != NotificationType.healthSharingRequest) {
      return false;
    }

    final data = _normalizeNotificationData(notification.data);
    final normalizedRequester = requesterId?.trim() ?? '';
    final normalizedRequest = requestId?.trim() ?? '';
    final normalizedAgreement = agreementId?.trim() ?? '';

    final notifRequester = data['requesterId']?.toString() ?? '';
    final notifRequest =
        data['requestId']?.toString() ??
        data['agreementId']?.toString() ??
        notification.id;
    final notifAgreement = data['agreementId']?.toString() ?? '';

    if (normalizedRequester.isNotEmpty &&
        notifRequester == normalizedRequester) {
      return true;
    }
    if (normalizedRequest.isNotEmpty && notifRequest == normalizedRequest) {
      return true;
    }
    if (normalizedAgreement.isNotEmpty &&
        (notifAgreement == normalizedAgreement ||
            notifRequest == normalizedAgreement)) {
      return true;
    }

    return false;
  }

  Future<void> _clearRequestNotificationsForCurrentUser({
    String? requesterId,
    String? requestId,
    String? agreementId,
  }) async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return;

    await repository.deleteHealthSharingRequestNotifications(
      userId: userId,
      requesterId: requesterId,
      requestId: requestId,
      agreementId: agreementId,
    );

    final removedIds = <String>[];
    _notifications.removeWhere((notification) {
      final shouldRemove = _isMatchingHealthSharingRequest(
        notification,
        requesterId: requesterId,
        requestId: requestId,
        agreementId: agreementId,
      );
      if (shouldRemove) {
        removedIds.add(notification.id);
      }
      return shouldRemove;
    });

    if (removedIds.isNotEmpty) {
      final removedSet = removedIds.toSet();
      _seenNotificationIds.removeWhere((id) => removedSet.contains(id));

      final normalizedRequester = requesterId?.trim() ?? '';
      final normalizedRequest = requestId?.trim() ?? '';
      final normalizedAgreement = agreementId?.trim() ?? '';

      if (normalizedRequester.isNotEmpty) {
        _seenNotificationEventKeys.remove(
          'healthSharingRequest:requester:$normalizedRequester',
        );
      }
      if (normalizedRequest.isNotEmpty) {
        _seenNotificationEventKeys.remove(
          'healthSharingRequest:$normalizedRequest',
        );
      }
      if (normalizedAgreement.isNotEmpty) {
        _seenNotificationEventKeys.remove(
          'healthSharingRequest:$normalizedAgreement',
        );
      }

      await _persistSeenNotificationIds();
    }
  }

  Future<void> _processDisconnectedFamilyMember(
    String userId,
    String memberId,
    String notificationId,
    {
    String? memberName,
  }) async {
    try {
      if (memberId.isNotEmpty) {
        await repository.deleteFamilyMember(userId, memberId);
      }
    } catch (_) {}

    await _clearPendingRelativeCacheForUser(
      userId: userId,
    );

    // Keep notification visible until user clears all notifications manually.
  }

  Future<void> _clearPendingRelativeCacheForUser({
    required String userId,
  }) async {
    try {
      await FamilySharedPrefsCacheHelper.clearAllPendingRelativesCache();
    } catch (_) {}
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

  Future<void> _markPendingRelativeAsDeclined(
    String? declinerName, {
    String? declinerId,
  }) async {
    final normalizedDeclinerName = declinerName?.trim().toLowerCase() ?? '';
    final normalizedDeclinerId = declinerId?.trim() ?? '';

    if (normalizedDeclinerName.isEmpty && normalizedDeclinerId.isEmpty) {
      return;
    }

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
        if (entry is Map) {
          final entryMemberUserId =
              entry['member_user_id']?.toString().trim() ?? '';
          final entryMemberName =
              entry['member_name']?.toString().trim().toLowerCase() ?? '';

          final matchesById =
              normalizedDeclinerId.isNotEmpty &&
              entryMemberUserId == normalizedDeclinerId;
          final matchesByName =
              normalizedDeclinerName.isNotEmpty &&
              entryMemberName == normalizedDeclinerName;

          if (matchesById || matchesByName) {
            return {
              ...entry,
              'health_status': 'declined',
              'is_active': false,
              'updated_at': DateTime.now().toIso8601String(),
            };
          }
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

  Future<String?> _resolvePendingAgreementId({
    required String requesterId,
    String? agreementId,
  }) async {
    final explicitAgreementId = agreementId?.trim();
    if (explicitAgreementId != null && explicitAgreementId.isNotEmpty) {
      return explicitAgreementId;
    }

    final userId = SupabaseService.currentUser?.id;
    final normalizedRequesterId = requesterId.trim();
    if (userId == null || normalizedRequesterId.isEmpty) {
      return null;
    }

    try {
      final row = await SupabaseService.client
          .from('user_agreements')
          .select('id')
          .eq('user_id', userId)
          .eq('requester_id', normalizedRequesterId)
          .eq('accepted', false)
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();

      final resolved = row?['id']?.toString();
      if (resolved != null && resolved.isNotEmpty) {
        return resolved;
      }
    } catch (_) {
      // Compatibility fallback for environments with strict boolean filtering.
      try {
        final rows = await SupabaseService.client
            .from('user_agreements')
            .select('id, accepted, created_at')
            .eq('user_id', userId)
            .eq('requester_id', normalizedRequesterId);

        final pending = List<Map<String, dynamic>>.from(rows).where((row) {
          final accepted = row['accepted'];
          if (accepted == true) return false;
          if (accepted is String && accepted.toLowerCase() == 'true') {
            return false;
          }
          return true;
        }).toList();

        pending.sort((a, b) {
          final aTs =
              DateTime.tryParse(
                a['created_at']?.toString() ?? '',
              )?.millisecondsSinceEpoch ??
              0;
          final bTs =
              DateTime.tryParse(
                b['created_at']?.toString() ?? '',
              )?.millisecondsSinceEpoch ??
              0;
          return bTs.compareTo(aTs);
        });

        if (pending.isNotEmpty) {
          final resolved = pending.first['id']?.toString();
          if (resolved != null && resolved.isNotEmpty) {
            return resolved;
          }
        }
      } catch (_) {}
    }

    return null;
  }

  Future<void> clearAllNotifications() async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return;
    await repository.clearAll(userId);
    _notifications.clear();
    _seenNotificationIds.clear();
    _seenNotificationEventKeys.clear();
    await _persistSeenNotificationIds();
    notifyListeners();
  }

  Future<void> acceptSharingRequest(String requestId) async {
    final idx = _notifications.indexWhere((n) {
      final data = _normalizeNotificationData(n.data);
      return n.id == requestId ||
          data['agreementId']?.toString() == requestId ||
          data['requestId']?.toString() == requestId;
    });
    if (idx == -1) return;

    final notif = _notifications[idx];
    final notifData = _normalizeNotificationData(notif.data);
    final agreementId = notifData['agreementId']?.toString();
    final requesterId = notifData['requesterId']?.toString();
    final resolvedAgreementId = await _resolvePendingAgreementId(
      requesterId: requesterId ?? '',
      agreementId: agreementId,
    );

    if (resolvedAgreementId != null && resolvedAgreementId.isNotEmpty) {
      try {
        await repository.updateAgreement(resolvedAgreementId, true);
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
          notifData['requesterName']?.toString() ?? 'Relative';
      final requesterAvatar = notifData['requesterAvatar']?.toString();
      final relationship = notifData['relationship']?.toString() ?? 'Other';
      final effectiveRelationship = await _resolveEffectiveRelationship(
        currentRelationship: relationship,
        agreementId: resolvedAgreementId,
        requesterId: requesterId,
      );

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
            'requestId': requestId.isNotEmpty
                ? requestId
                : (resolvedAgreementId ?? ''),
            'acceptorId': myId,
            'acceptorName': myName,
            'acceptorAfiaId': acceptorAfiaId,
            if (acceptorAvatar.isNotEmpty) 'acceptorAvatar': acceptorAvatar,
            'relationship': effectiveRelationship,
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
          'relationship': effectiveRelationship,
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
          'relationship': effectiveRelationship,
          'health_status': 'stable',
          'is_active': true,
          'updated_at': DateTime.now().toIso8601String(),
        }, onConflict: 'user_id,member_user_id');
      } catch (e) {
        if (kDebugMode) debugPrint('acceptSharingRequest A->B failed: $e');
      }

      onFamilyMemberAccepted?.call();
    }

    await _clearRequestNotificationsForCurrentUser(
      requesterId: requesterId,
      requestId: requestId,
      agreementId: resolvedAgreementId,
    );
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
    var normalizedRequesterId = requesterId.trim();
    final normalizedRequestId = requestId?.trim();

    if (normalizedRequesterId.isEmpty &&
        agreementId != null &&
        agreementId.isNotEmpty) {
      try {
        final agreement = await SupabaseService.client
            .from('user_agreements')
            .select('requester_id')
            .eq('id', agreementId)
            .maybeSingle();
        normalizedRequesterId = agreement?['requester_id']?.toString() ?? '';
      } catch (_) {}
    }

    final resolvedAgreementId = await _resolvePendingAgreementId(
      requesterId: normalizedRequesterId,
      agreementId: agreementId,
    );

    final me = await SupabaseService.getProfile();
    final myId = SupabaseService.currentUser?.id;
    if (myId == null) return;

    final myName =
        me?['full_name']?.toString() ??
        me?['name']?.toString() ??
        me?['display_name']?.toString() ??
        'Relative';
    final effectiveRelationship = await _resolveEffectiveRelationship(
      currentRelationship: relationship,
      agreementId: resolvedAgreementId,
      requesterId: normalizedRequesterId,
    );

    // 1. Mark the agreement as accepted
    if (resolvedAgreementId != null && resolvedAgreementId.isNotEmpty) {
      try {
        await repository.updateAgreement(resolvedAgreementId, true);
      } catch (_) {}
    }

    // 2. Remove all matching request notifications for the receiver.
    await _clearRequestNotificationsForCurrentUser(
      requesterId: normalizedRequesterId,
      requestId: normalizedRequestId,
      agreementId: resolvedAgreementId,
    );

    if (normalizedRequesterId.isEmpty) {
      _selectedSharingRequest = null;
      _acceptController.add(null);
      notifyListeners();
      return;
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
        'user_id': normalizedRequesterId,
        'title': AppStrings.healthSharingAccepted.tr(),
        'body':
            '$myName${acceptorAfiaId.isNotEmpty ? ' ($acceptorAfiaId)' : ''} ${AppStrings.acceptedYourRequest.tr()}',
        'is_read': false,
        'type': 'healthSharingAccepted',
        'data': {
          'requestId': normalizedRequestId ?? resolvedAgreementId ?? '',
          'acceptorId': myId,
          'acceptorName': myName,
          'acceptorAfiaId': acceptorAfiaId,
          if (acceptorAvatar.isNotEmpty) 'acceptorAvatar': acceptorAvatar,
          'relationship': effectiveRelationship,
        },
      });
    } catch (e) {
      if (kDebugMode) debugPrint('directAcceptRequest sendNotif error: $e');
    }

    // 4. Upsert into family_members for BOTH directions
    try {
      await repository.upsertFamilyMember({
        'user_id': myId,
        'member_user_id': normalizedRequesterId,
        'member_name': requesterName,
        'relationship': effectiveRelationship,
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
        'user_id': normalizedRequesterId,
        'member_user_id': myId,
        'member_name': myName,
        'relationship': effectiveRelationship,
        'health_status': 'stable',
        'is_active': true,
        'updated_at': DateTime.now().toIso8601String(),
      }, onConflict: 'user_id,member_user_id');
    } catch (e) {
      if (kDebugMode) debugPrint('Cross-update A->B failed: $e');
    }

    // 5. Update local selection state and notify listeners.
    _selectedSharingRequest = null;
    _acceptController.add(null);
    onFamilyMemberAccepted?.call();
    notifyListeners();
  }

  Future<String> _resolveEffectiveRelationship({
    required String currentRelationship,
    String? agreementId,
    String? requesterId,
  }) async {
    final normalized = currentRelationship.trim();
    if (normalized.isNotEmpty && normalized.toLowerCase() != 'other') {
      return normalized;
    }

    final currentUserId = SupabaseService.currentUser?.id;
    if (currentUserId == null) {
      return normalized.isEmpty ? 'Other' : normalized;
    }

    try {
      Map<String, dynamic>? agreement;

      if (agreementId != null && agreementId.isNotEmpty) {
        final row = await SupabaseService.client
            .from('user_agreements')
            .select('relationship')
            .eq('id', agreementId)
            .maybeSingle();
        if (row != null) agreement = Map<String, dynamic>.from(row);
      }

      if ((agreement == null || agreement.isEmpty) &&
          requesterId != null &&
          requesterId.isNotEmpty) {
        final row = await SupabaseService.client
            .from('user_agreements')
            .select('relationship')
            .eq('user_id', currentUserId)
            .eq('requester_id', requesterId)
            .order('created_at', ascending: false)
            .limit(1)
            .maybeSingle();
        if (row != null) agreement = Map<String, dynamic>.from(row);
      }

      final resolved = agreement?['relationship']?.toString().trim();
      if (resolved != null && resolved.isNotEmpty) {
        return resolved;
      }
    } catch (_) {}

    return normalized.isEmpty ? 'Other' : normalized;
  }

  Future<void> declineSharingRequest(String requestId) async {
    final idx = _notifications.indexWhere((n) {
      final data = _normalizeNotificationData(n.data);
      return n.id == requestId ||
          data['agreementId']?.toString() == requestId ||
          data['requestId']?.toString() == requestId;
    });
    if (idx == -1) return;

    final notif = _notifications[idx];
    final notifData = _normalizeNotificationData(notif.data);
    final requesterId = notifData['requesterId']?.toString();
    final agreementId = notifData['agreementId']?.toString();
    final resolvedAgreementId = await _resolvePendingAgreementId(
      requesterId: requesterId ?? '',
      agreementId: agreementId,
    );

    if (resolvedAgreementId != null && resolvedAgreementId.isNotEmpty) {
      try {
        await repository.deleteAgreement(resolvedAgreementId);
      } catch (e) {
        if (kDebugMode) debugPrint('Failed to delete declined agreement: $e');
      }
    }

    await _clearRequestNotificationsForCurrentUser(
      requesterId: requesterId,
      requestId: requestId,
      agreementId: resolvedAgreementId ?? agreementId,
    );

    if (requesterId != null && requesterId.isNotEmpty) {
      final me = await SupabaseService.getProfile();
      final myId = SupabaseService.currentUser!.id;

      final myName =
          me?['full_name']?.toString() ??
          me?['name']?.toString() ??
          me?['display_name']?.toString() ??
          'User';

      final requesterName =
          notifData['requesterName']?.toString() ?? 'Relative';
      final requesterAvatar = notifData['requesterAvatar']?.toString();
      final relationship = notifData['relationship']?.toString() ?? 'Other';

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

      try {
        await repository.sendNotification({
          'user_id': requesterId,
          'title': AppStrings.requestDeclined.tr(),
          'body': '$myName ${AppStrings.declinedYourRequest.tr()}',
          'is_read': false,
          'type': 'healthSharingDeclined',
          'data': {
            'requestId': requestId,
            'declinerId': myId,
            'declinerName': myName,
            'relationship': relationship,
          },
        });
      } catch (e) {
        if (kDebugMode) {
          debugPrint('Failed to send declined notification: $e');
        }
      }
    }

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
