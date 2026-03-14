import 'dart:async';
import 'package:afiawellness/core/models/health_sharing_request.dart';
import 'package:afiawellness/core/models/notification_item.dart';
import 'package:afiawellness/core/services/supabase_service.dart';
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

  final List<NotificationItem> _notifications = [];
  HealthSharingRequest? _selectedSharingRequest;
  final StreamController<void> _acceptController = StreamController.broadcast();
  bool _playSound = true;
  RealtimeChannel? _notifChannel;
  RealtimeChannel? _agreementsChannel;
  Timer? _pollTimer;
  StreamSubscription? _authStateSub;

  NotificationViewModel({required this.repository}) {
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
      if (kDebugMode) debugPrint('Failed to load notification preferences: $e');
    }

    await loadNotifications();
    
    _pollTimer = Timer.periodic(const Duration(seconds: 30), (_) => loadNotifications());
  }

  Future<void> loadNotifications() async {
    if (_isDisposed) return;
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return;

    try {
      final remoteNotifs = await repository.fetchNotifications(userId);
      final agreements = await repository.fetchUserAgreements(userId);

      _notifications.clear();

      // Process remote notifications
      for (final row in remoteNotifs) {
        final item = _parseNotificationRow(row);
        _notifications.add(item);
      }

      // Process agreements
      for (final agreement in agreements) {
        final item = await _parseAgreementRow(agreement);
        if (item != null) _notifications.add(item);
      }

      _notifications.sort((a, b) => b.id.compareTo(a.id)); // Simple sort, may need real timestamp sort
      notifyListeners();
    } catch (e) {
      if (kDebugMode) debugPrint('Error loading notifications: $e');
    }
  }

  NotificationItem _parseNotificationRow(Map<String, dynamic> row) {
    final nid = row['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString();
    final typeString = row['type']?.toString() ?? 'healthSharingRequest';
    
    NotificationType notifType = _typeFromString(typeString);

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
      case 'healthSharingAccepted': return NotificationType.healthSharingAccepted;
      case 'goalAchieved': return NotificationType.goalAchieved;
      case 'healthAlert': return NotificationType.healthAlert;
      case 'weeklyReport': return NotificationType.weeklyReport;
      case 'deviceConnected': return NotificationType.deviceConnected;
      default: return NotificationType.healthSharingRequest;
    }
  }

  Future<NotificationItem?> _parseAgreementRow(Map<String, dynamic> agreement) async {
    final agId = agreement['id']?.toString() ?? '';
    final requesterId = agreement['requester_id']?.toString();
    
    String requesterName = 'Someone';
    String requesterAfiaId = '';
    String? requesterAvatar;

    if (requesterId != null) {
      final profile = await repository.fetchProfile(requesterId);
      if (profile != null) {
        requesterName = profile['full_name']?.toString() ?? profile['name']?.toString() ?? 'Someone';
        requesterAfiaId = profile['afia_id']?.toString() ?? '';
        requesterAvatar = profile['avatar_url']?.toString();
      }
    }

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
        AppStrings.relationship.tr(): agreement['relationship']?.toString() ?? 'Other',
      },
    );
  }

  Future<void> _ensureNotificationSubscription(String userId) async {
    if (_notifChannel != null) return;

    _notifChannel = repository.createNotificationChannel(userId, (_) => loadNotifications());
    _notifChannel!.subscribe();

    _agreementsChannel = repository.createAgreementsChannel(userId, (_) => loadNotifications());
    _agreementsChannel!.subscribe();
  }

  void _cleanupChannels() {
    if (_notifChannel != null) {
      SupabaseService.client.removeChannel(_notifChannel!);
      _notifChannel = null;
    }
    if (_agreementsChannel != null) {
      SupabaseService.client.removeChannel(_agreementsChannel!);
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
        requesterAvatar: notification.data?['requesterAvatar']?.toString(),
      );
      notifyListeners();
    } else if (notification.type == NotificationType.healthSharingAccepted) {
      _acceptController.add(null);
    }
  }

  Future<void> markAsRead(String id) async {
    await repository.markAsRead(id);
    _notifications.removeWhere((n) => n.id == id);
    notifyListeners();
  }

  Future<void> clearAllNotifications() async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return;
    await repository.clearAll(userId);
    _notifications.clear();
    notifyListeners();
  }

  Future<void> acceptSharingRequest(String requestId) async {
    final idx = _notifications.indexWhere((n) => n.id == requestId || n.data?['agreementId'] == requestId);
    if (idx == -1) return;

    final notif = _notifications[idx];
    final agreementId = notif.data?['agreementId']?.toString();
    final requesterId = notif.data?['requesterId']?.toString();

    if (agreementId != null) {
      await repository.updateAgreement(agreementId, true);
    }
    await repository.markAsRead(notif.id);

    if (requesterId != null) {
       // Logic to update family members
       final me = await SupabaseService.getProfile();
       final myName = me?['full_name'] ?? 'Relative';
       
       await repository.upsertFamilyMember({
         'user_id': SupabaseService.currentUser?.id,
         'member_name': notif.data?['requesterName'] ?? 'Relative',
         'relationship': notif.data?[AppStrings.relationship.tr()] ?? 'Other',
         'avatar_url': notif.data?['requesterAvatar'],
         'health_status': 'stable',
         'is_active': true,
       });

       await repository.sendNotification({
         'user_id': requesterId,
         'title': AppStrings.healthSharingAccepted.tr(),
         'body': '$myName accepted your request',
         'is_read': false,
         'type': 'healthSharingAccepted',
         'data': {
           'requestId': requestId,
           'acceptorId': SupabaseService.currentUser?.id,
           'acceptorName': myName,
         },
       });
    }

    _notifications.removeAt(idx);
    _selectedSharingRequest = null;
    _acceptController.add(null);
    notifyListeners();
  }

  Future<void> declineSharingRequest(String requestId) async {
    final idx = _notifications.indexWhere((n) => n.id == requestId || n.data?['agreementId'] == requestId);
    if (idx == -1) return;

    final notif = _notifications[idx];
    final agreementId = notif.data?['agreementId']?.toString();
    
    if (agreementId != null) {
      await repository.updateAgreement(agreementId, false);
    }
    await repository.markAsRead(notif.id);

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
