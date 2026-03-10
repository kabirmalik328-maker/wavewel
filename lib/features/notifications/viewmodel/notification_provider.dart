import 'package:afiawellness/core/models/health_sharing_request.dart';
import 'package:afiawellness/core/models/notification_item.dart';
import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_icons.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:afiawellness/core/services/local_notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationProvider with ChangeNotifier {
  bool _isDisposed = false;

  @override
  void notifyListeners() {
    if (_isDisposed) return;
    super.notifyListeners();
  }

  final List<NotificationItem> _notifications = [];
  HealthSharingRequest? _selectedSharingRequest;
  final StreamController<void> _acceptController = StreamController.broadcast();
  bool _playSound = true;
  RealtimeChannel? _notifChannel;
  Timer? _pollTimer;
  StreamSubscription? _authStateSub;

  Stream<void> get acceptStream => _acceptController.stream;

  Future<void> setPlaySound(bool v) async {
    if (_isDisposed) return;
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
    unawaited(_init());
    // _loadMockNotifications(); // Commented out - show only real notifications
    try {
      _authStateSub = SupabaseService.auth.onAuthStateChange.listen((
        data,
      ) async {
        if (_isDisposed) return;
        try {
          final sid = data.session?.user.id ?? SupabaseService.currentUser?.id;
          if (sid != null) {
            await _ensureNotificationSubscription(sid.toString());
          } else {
            if (_isDisposed) return;
            try {
              if (_notifChannel != null) {
                SupabaseService.client.removeChannel(_notifChannel!);
                _notifChannel = null;
              }
            } catch (_) {}
            try {
              if (_agreementsChannel != null) {
                SupabaseService.client.removeChannel(_agreementsChannel!);
                _agreementsChannel = null;
              }
            } catch (_) {}
          }
        } catch (_) {}
      });
    } catch (_) {}
  }

  Future<void> _init() async {
    if (_isDisposed) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_isDisposed) return;
      _playSound = prefs.getBool('notification_sound') ?? true;
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to load notification preferences: $e');
    }
    try {
      await _loadRemoteNotifications();
      if (_isDisposed) return;
      try {
        final me = await SupabaseService.getProfile();
        final userId = me?['id'] ?? SupabaseService.currentUser?.id;
        if (userId != null) await _ensureNotificationSubscription(userId);
      } catch (_) {}
      try {
        _pollTimer?.cancel();
        _pollTimer = Timer.periodic(const Duration(seconds: 10), (_) async {
          try {
            if (_isDisposed) return;
            await _loadRemoteNotifications();
          } catch (_) {}
        });
      } catch (_) {}
    } catch (e) {
      if (kDebugMode) debugPrint('Remote notification load failed: $e');
    }
  }

  Future<void> _loadRemoteNotifications() async {
    if (_isDisposed) return;
    try {
      final me = await SupabaseService.getProfile();
      if (_isDisposed) return;
      final userId = me?['id'] ?? SupabaseService.currentUser?.id;
      if (userId == null) return;
      try {
        final res = await SupabaseService.client
            .from('notifications')
            .select()
            .eq('user_id', userId)
            .eq('is_read', false)
            .order('created_at', ascending: false);
        if (_isDisposed) return;
        final list = List<Map<String, dynamic>>.from(res);
        for (final row in list) {
          final nid =
              row['id']?.toString() ??
              DateTime.now().millisecondsSinceEpoch.toString();
          final data = row['data'] is Map
              ? Map<String, dynamic>.from(row['data'])
              : <String, dynamic>{};

          // Parse notification type from database
          final typeString = row['type']?.toString() ?? 'healthSharingRequest';
          NotificationType notifType;
          switch (typeString) {
            case 'healthSharingAccepted':
              notifType = NotificationType.healthSharingAccepted;
              break;
            case 'goalAchieved':
              notifType = NotificationType.goalAchieved;
              break;
            case 'healthAlert':
              notifType = NotificationType.healthAlert;
              break;
            case 'weeklyReport':
              notifType = NotificationType.weeklyReport;
              break;
            case 'deviceConnected':
              notifType = NotificationType.deviceConnected;
              break;
            default:
              notifType = NotificationType.healthSharingRequest;
          }

          final item = NotificationItem(
            id: nid,
            type: notifType,
            title: row['title']?.toString() ?? '',
            subtitle: row['body']?.toString() ?? '',
            timestamp: AppStrings.justNow,
            icon: AppIcons.healthSharing,
            iconBackgroundColor: AppColors.onboardingPink.withOpacity(0.1),
            data: data,
          );

          final exists = _notifications.any((n) => n.id == nid);
          if (!exists) {
            if (_isDisposed) return;
            addNotification(item);
            try {
              final prefs = await SharedPreferences.getInstance();
              final key = 'pending_relatives_$userId';
              final raw = prefs.getString(key);
              List pending = [];
              if (raw != null && raw.isNotEmpty) {
                final dec = jsonDecode(raw);
                if (dec is List) pending = dec;
              }
              final tempId = 'temp_$nid';
              final already = pending.any(
                (p) => (p is Map && (p['id'] == tempId || p['id'] == nid)),
              );
              if (!already) {
                final temp = {
                  'id': tempId,
                  'member_name': item.data?['requesterName']?.toString() ?? '',
                  'relationship':
                      item.data?[AppStrings.relationship.tr()]?.toString() ??
                      'Other',
                  'avatar_url': item.data?['requesterAvatar']?.toString(),
                  'is_active': false,
                  'health_status': 'warning',
                  'created_at': DateTime.now().toIso8601String(),
                };
                pending.insert(0, temp);
                await prefs.setString(key, jsonEncode(pending));
              }
            } catch (_) {}
          }
          try {
            if (item.type == NotificationType.healthSharingRequest) {
              final requesterName =
                  item.data?['requesterName']?.toString() ?? '';
              final requesterAvatar = item.data?['requesterAvatar']?.toString();
              final relationship =
                  item.data?[AppStrings.relationship.tr()]?.toString() ??
                  'Other';
              final prefs = await SharedPreferences.getInstance();
              final key = 'pending_relatives_$userId';
              final raw = prefs.getString(key);
              List pending = [];
              if (raw != null && raw.isNotEmpty) {
                final dec = jsonDecode(raw);
                if (dec is List) pending = dec;
              }
              final tempId = 'temp_$nid';
              final already = pending.any(
                (p) => (p is Map && (p['id'] == tempId || p['id'] == nid)),
              );
              if (!already) {
                final temp = {
                  'id': tempId,
                  'member_name': requesterName,
                  'relationship': relationship,
                  'avatar_url': requesterAvatar,
                  'is_active': false,
                  'health_status': 'warning',
                  'created_at': DateTime.now().toIso8601String(),
                };
                pending.insert(0, temp);
                await prefs.setString(key, jsonEncode(pending));
              }
            }
          } catch (_) {}
        }
      } on PostgrestException {
        if (kDebugMode) {
          debugPrint('notifications table not available:{e.code}');
        }
      }
      try {
        final pendingAgreements = await SupabaseService.client
            .from('user_agreements')
            .select()
            .eq('user_id', userId)
            .eq('accepted', false)
            .order('created_at', ascending: false);

        for (final agreement in pendingAgreements) {
          final agId = agreement['id']?.toString() ?? '';
          final requesterId = agreement['requester_id']?.toString();
          final alreadyExists = _notifications.any(
            (n) => n.data?['agreementId']?.toString() == agId || n.id == agId,
          );
          if (alreadyExists) continue;
          String requesterName = 'Someone';
          String requesterAfiaId = '';
          String? requesterAvatar;

          if (requesterId != null) {
            try {
              final rProfile = await SupabaseService.client
                  .from('profiles')
                  .select()
                  .eq('id', requesterId)
                  .maybeSingle();
              if (rProfile != null) {
                requesterName =
                    rProfile['full_name']?.toString() ??
                    rProfile['name']?.toString() ??
                    rProfile['display_name']?.toString() ??
                    'Someone';
                requesterAfiaId = rProfile['afia_id']?.toString() ?? '';
                requesterAvatar =
                    rProfile['avatar_url']?.toString() ??
                    rProfile['avatarUrl']?.toString() ??
                    rProfile['profile_image']?.toString();
                if (requesterAvatar != null && requesterAvatar.isNotEmpty) {
                  try {
                    final resolved = await SupabaseService.getPublicUrlForPath(
                      requesterAvatar,
                    );
                    if (resolved != null && resolved.isNotEmpty) {
                      requesterAvatar = resolved;
                    }
                  } catch (_) {}
                }
              }
            } catch (e) {
              if (kDebugMode) {
                debugPrint('Failed to fetch requester profile: $e');
              }
            }
          }

          final agRelationship =
              agreement['relationship']?.toString() ?? 'Other';

          final item = NotificationItem(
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
              AppStrings.relationship.tr(): agRelationship,
            },
          );

          _notifications.insert(0, item);
          try {
            final prefs = await SharedPreferences.getInstance();
            final key = 'pending_relatives_$userId';
            final raw = prefs.getString(key);
            List pending = [];
            if (raw != null && raw.isNotEmpty) {
              final dec = jsonDecode(raw);
              if (dec is List) pending = dec;
            }
            final tempId = 'temp_$agId';
            final already = pending.any(
              (p) => (p is Map && (p['id'] == tempId || p['id'] == agId)),
            );
            if (!already) {
              final temp = {
                'id': tempId,
                'member_name': requesterName,
                'relationship': agRelationship,
                'avatar_url': requesterAvatar,
                'is_active': false,
                'health_status': 'warning',
                'created_at': DateTime.now().toIso8601String(),
              };
              pending.insert(0, temp);
              await prefs.setString(key, jsonEncode(pending));
            }
          } catch (_) {}
        }
      } catch (e) {
        if (kDebugMode) {
          debugPrint('Failed to load pending user_agreements: $e');
        }
      }

      if (!_isDisposed) {
        notifyListeners();
      }
    } catch (e) {
      if (_isDisposed) return;
      final message = e.toString();
      if (message.contains('used after being disposed')) return;
      if (kDebugMode) debugPrint('Error loading remote notifications: $e');
    }
  }

  Future<void> refreshNotifications() async {
    if (_isDisposed) return;
    await _loadRemoteNotifications();
  }

  RealtimeChannel? _agreementsChannel;

  Future<void> _ensureNotificationSubscription(String userId) async {
    if (_isDisposed) return;
    if (_notifChannel != null) return;
    try {
      final uid = userId.toString();

      _notifChannel = SupabaseService.client.channel(
        'public:notifications_user_$userId',
      );
      _notifChannel!.onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'notifications',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'user_id',
          value: uid,
        ),
        callback: (payload) async {
          try {
            if (_isDisposed) return;
            if (kDebugMode)
              debugPrint('Notif channel payload:{payload.toString()}');
            await _loadRemoteNotifications();
          } catch (e) {
            if (kDebugMode) {
              debugPrint('Notification subscription callback error: $e');
            }
          }
        },
      );
      _notifChannel!.subscribe();
      _agreementsChannel = SupabaseService.client.channel(
        'public:user_agreements_$userId',
      );
      _agreementsChannel!.onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'user_agreements',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'user_id',
          value: uid,
        ),
        callback: (payload) async {
          try {
            if (_isDisposed) return;
            if (kDebugMode)
              debugPrint('Agreements channel payload:{payload.toString()}');
            await _loadRemoteNotifications();
          } catch (e) {
            if (kDebugMode) {
              debugPrint('Agreements subscription callback error: $e');
            }
          }
        },
      );
      _agreementsChannel!.subscribe();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Notification realtime subscription failed: $e');
      }
      _notifChannel = null;
      _agreementsChannel = null;
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    try {
      if (_notifChannel != null) {
        try {
          SupabaseService.client.removeChannel(_notifChannel!);
        } catch (_) {}
        _notifChannel = null;
      }
    } catch (_) {}
    try {
      if (_agreementsChannel != null) {
        try {
          SupabaseService.client.removeChannel(_agreementsChannel!);
        } catch (_) {}
        _agreementsChannel = null;
      }
    } catch (_) {}
    try {
      if (_authStateSub != null) {
        try {
          _authStateSub!.cancel();
        } catch (_) {}
        _authStateSub = null;
      }
    } catch (_) {}
    _pollTimer?.cancel(); // Cancel the polling timer if it exists
    try {
      _acceptController.close();
    } catch (_) {}
    super.dispose();
  }

  void addNotification(NotificationItem item) {
    if (_isDisposed) return;
    _notifications.insert(0, item);

    try {
      if (_playSound) SystemSound.play(SystemSoundType.alert);
    } catch (_) {}

    try {
      LocalNotificationService.showNotification(
        id: item.id,
        title: item.title,
        body: item.subtitle,
        payload: item.data?.map(
          (k, v) => MapEntry(k.toString(), v?.toString()),
        ),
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

  // Commented out - Mock notifications disabled, showing only real notifications
  // void _loadMockNotifications() {
  //   if (_notifications.isNotEmpty) return;

  //   _notifications = [
  //     NotificationItem(
  //       id: '1',
  //       type: NotificationType.healthSharingRequest,
  //       title: AppStrings.healthSharingRequest,
  //       subtitle: 'Sarah{AppStrings.wantsToMonitorHealth}',
  //       timestamp: AppStrings.justNow,
  //       icon: AppIcons.healthSharing,
  //       iconBackgroundColor: AppColors.onboardingPink.withOpacity(0.1),
  //       data: {
  //         'requestId': 'req_001',
  //         'requesterName': 'Sarah',
  //         'requesterAfiaId': '8829-105',
  //         AppStrings.relationship.tr(): 'Mother',
  //       },
  //     ),
  //     NotificationItem(
  //       id: '2',
  //       type: NotificationType.goalAchieved,
  //       title: AppStrings.dailyGoalAchieved,
  //       subtitle: AppStrings.greatJobSteps,
  //       timestamp: AppStrings.hoursAgo,
  //       icon: AppIcons.goalAchieved,
  //       iconBackgroundColor: AppColors.stableGreen.withOpacity(0.1),
  //       isRead: true,
  //     ),
  //     NotificationItem(
  //       id: '3',
  //       type: NotificationType.healthAlert,
  //       title: AppStrings.healthAlert,
  //       subtitle: AppStrings.brotherNeedsAttention,
  //       timestamp: AppStrings.daysAgo,
  //       icon: AppIcons.healthAlert,
  //       iconBackgroundColor: AppColors.attentionOrange.withOpacity(0.1),
  //       isRead: true,
  //     ),
  //     NotificationItem(
  //       id: '4',
  //       type: NotificationType.weeklyReport,
  //       title: AppStrings.weeklyReportReady,
  //       subtitle: AppStrings.wellnessSummaryAvailable,
  //       timestamp: '2h ago',
  //       icon: AppIcons.weeklyReport,
  //       iconBackgroundColor: AppColors.primaryBlue.withOpacity(0.1),
  //       isRead: true,
  //     ),
  //     NotificationItem(
  //       id: '5',
  //       type: NotificationType.deviceConnected,
  //       title: AppStrings.deviceConnected,
  //       subtitle: AppStrings.appleWatchSynced,
  //       timestamp: '1d ago',
  //       icon: AppIcons.deviceIcon,
  //       iconBackgroundColor: AppColors.primaryGreen.withOpacity(0.1),
  //       isRead: true,
  //     ),
  //   ];
  //   notifyListeners();
  // }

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
    } else if (notification.type == NotificationType.healthSharingAccepted) {
      // When sender receives acceptance notification, trigger family members refresh
      try {
        _acceptController.add(null);
        if (kDebugMode)
          debugPrint(
            '✅ Sharing accepted notification tapped → triggering refresh',
          );
      } catch (e) {
        if (kDebugMode) debugPrint('Failed to trigger accept event: $e');
      }
    }
  }

  void clearSharingRequest() {
    _selectedSharingRequest = null;
    notifyListeners();
  }

  Future<void> acceptSharingRequest(String requestId) async {
    _selectedSharingRequest = null;

    final idx = _notifications.indexWhere(
      (n) =>
          n.data?['agreementId'] == requestId ||
          n.data?['requestId'] == requestId ||
          n.id == requestId,
    );
    if (idx == -1) {
      notifyListeners();
      return;
    }

    final notif = _notifications[idx];

    final agreementId = notif.data?['agreementId']?.toString();
    final requesterId = notif.data?['requesterId']?.toString();
    final relationship =
        notif.data?[AppStrings.relationship.tr()]?.toString() ?? 'Other';

    if (agreementId != null) {
      try {
        await SupabaseService.client
            .from('user_agreements')
            .update({
              'accepted': true,
              'accepted_at': DateTime.now().toIso8601String(),
            })
            .eq('id', agreementId);
      } catch (_) {}
    }
    try {
      await SupabaseService.client
          .from('notifications')
          .update({'is_read': true})
          .eq('id', notif.id);
    } catch (_) {}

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
          if (rp is Map<String, dynamic>) {
            requesterProfile = Map<String, dynamic>.from(rp);
          }
        } catch (e) {
          if (kDebugMode) debugPrint('Failed to fetch requester profile: $e');
        }

        final requesterName = requesterProfile != null
            ? (requesterProfile['full_name'] ??
                  requesterProfile['name'] ??
                  requesterProfile['display_name'] ??
                  notif.data?['requesterName'])
            : notif.data?['requesterName'];

        String? requesterAvatar;
        if (requesterProfile != null) {
          final keys = [
            'avatar_url',
            'avatarUrl',
            'profile_image',
            'photo_url',
            'avatar',
            'avatar_path',
            'image_url',
          ];
          for (final k in keys) {
            final v = requesterProfile[k];
            if (v != null && v.toString().trim().isNotEmpty) {
              requesterAvatar = v.toString();
              break;
            }
          }
        }

        requesterAvatar ??=
            notif.data?['requesterAvatar'] ??
            notif.data?['avatar_url']?.toString();

        try {
          final meId = me?['id'] ?? SupabaseService.currentUser?.id;
          bool updated = false;
          if (meId != null) {
            try {
              final updatedRes = await SupabaseService.client
                  .from('family_members')
                  .update({
                    'member_name': requesterName ?? 'Relative',
                    'relationship': relationship,
                    'avatar_url': requesterAvatar,
                    'health_status': 'stable',
                    'is_active': true,
                  })
                  .eq('user_id', meId)
                  .eq('member_name', requesterName)
                  .select();
              if (updatedRes.isNotEmpty) updated = true;
            } catch (_) {}
          }

          if (!updated) {
            final insertRes =
                await SupabaseService.client.from('family_members').insert({
                  'user_id': me?['id'] ?? SupabaseService.currentUser?.id,
                  'member_name': requesterName ?? 'Relative',
                  'relationship': relationship,
                  'avatar_url': requesterAvatar,
                  'health_status': 'stable',
                  'is_active': true,
                }).select();
            if (kDebugMode) {
              debugPrint(
                '✅ Inserted family_members row for recipient: $insertRes',
              );
            }
          }
        } catch (e) {
          if (kDebugMode) {
            debugPrint('Failed to insert/update family_members: $e');
          }
        }
        try {
          String memberNameForRequester = 'Relative';
          String? meAvatar;
          try {
            if (me != null) {
              memberNameForRequester =
                  (me['full_name'] ??
                          me['name'] ??
                          me['display_name'] ??
                          memberNameForRequester)
                      .toString();
              final keys = [
                'avatar_url',
                'avatarUrl',
                'profile_image',
                'photo_url',
                'avatar',
                'avatar_path',
                'image_url',
              ];
              for (final k in keys) {
                final v = me[k];
                if (v != null && v.toString().trim().isNotEmpty) {
                  meAvatar = v.toString();
                  break;
                }
              }
            }
          } catch (_) {}

          try {
            bool updatedRequester = false;
            final updatedRes = await SupabaseService.client
                .from('family_members')
                .update({
                  'member_name': memberNameForRequester,
                  'relationship': relationship,
                  'avatar_url': meAvatar,
                  'health_status': 'stable',
                  'is_active': true,
                })
                .eq('user_id', requesterId)
                .eq('member_name', memberNameForRequester)
                .select();
            if (updatedRes.isNotEmpty) updatedRequester = true;

            if (!updatedRequester) {
              await SupabaseService.client.from('family_members').insert({
                'user_id': requesterId,
                'member_name': memberNameForRequester,
                'relationship': relationship,
                'avatar_url': meAvatar,
                'health_status': 'stable',
                'is_active': true,
              }).select();
              if (kDebugMode) {
                debugPrint(
                  '✅ Inserted family_members row for requester (sender): $requesterId',
                );
              }
            }
          } catch (e) {
            if (kDebugMode)
              debugPrint(
                'Failed to insert/update requester family_members: $e',
              );
          }
          try {
            // Notify requester that their request was accepted
            final meName =
                (me?['full_name'] ?? me?['name'] ?? me?['display_name'] ?? '')
                    .toString();
            await SupabaseService.client.from('notifications').insert({
              'user_id': requesterId,
              'title': AppStrings.healthSharingAccepted.tr(),
              'body': '$meName accepted your request',
              'is_read': false,
              'type': 'healthSharingAccepted',
              'data': {
                'requestId': requestId,
                'acceptorId': me?['id'] ?? SupabaseService.currentUser?.id,
                'acceptorName': meName,
              },
            });
          } catch (_) {}
        } catch (_) {}
      } catch (outer) {
        if (kDebugMode) debugPrint('acceptSharingRequest outer error:outer');
      }
    }
    try {
      final me = await SupabaseService.getProfile();
      final meId = me?['id'] ?? SupabaseService.currentUser?.id;
      if (meId != null) {
        final prefs = await SharedPreferences.getInstance();
        final key = 'pending_relatives_$meId';
        final raw = prefs.getString(key);
        if (raw != null && raw.isNotEmpty) {
          try {
            final decoded = jsonDecode(raw);
            if (decoded is List) {
              decoded.removeWhere((p) {
                try {
                  final pid = p is Map ? (p['id'] ?? '') : '';
                  return pid == ('temp_$agreementId') || pid == agreementId;
                } catch (_) {
                  return false;
                }
              });
              await prefs.setString(key, jsonEncode(decoded));
            }
          } catch (_) {}
        }
      }
    } catch (_) {}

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
        payload: {'requestId': requestId},
      );
    } catch (e) {
      if (kDebugMode) debugPrint('Local notification (accept) failed: $e');
    }

    try {
      _acceptController.add(null);
    } catch (_) {}
    notifyListeners();
  }

  Future<void> declineSharingRequest(String requestId) async {
    _selectedSharingRequest = null;

    final idx = _notifications.indexWhere(
      (n) =>
          n.data?['agreementId'] == requestId ||
          n.data?['requestId'] == requestId ||
          n.id == requestId,
    );
    if (idx != -1) {
      final notif = _notifications[idx];
      final agreementId = _notifications[idx].data?['agreementId']?.toString();
      if (agreementId != null) {
        try {
          SupabaseService.client
              .from('user_agreements')
              .update({'accepted': false})
              .eq('id', agreementId);
        } catch (_) {}
      }
      try {
        final nid = _notifications[idx].id;
        SupabaseService.client
            .from('notifications')
            .update({'is_read': true})
            .eq('id', nid);
      } catch (_) {}

      // Try to update reciprocal family_members rows and inform requester
      try {
        final requesterId = notif.data?['requesterId']?.toString();
        final requesterName = notif.data?['requesterName']?.toString();

        final me = await SupabaseService.getProfile();
        final myName =
            (me?['full_name'] ?? me?['name'] ?? me?['display_name'] ?? '')
                .toString();

        if (requesterId != null && requesterId.isNotEmpty) {
          try {
            await SupabaseService.client
                .from('family_members')
                .update({'is_active': false, 'health_status': 'declined'})
                .eq('user_id', requesterId)
                .eq('member_name', myName);
          } catch (_) {}

          try {
            await SupabaseService.client.from('notifications').insert({
              'user_id': requesterId,
              'title': AppStrings.healthSharingRequest.tr(),
              'body': '$myName declined your request',
              'is_read': false,
              'type': 'healthSharingDeclined',
              'data': {
                'requestId': requestId,
                'requesterId': requesterId,
                'requesterName': requesterName,
                'declinerName': myName,
              },
            });
          } catch (_) {}
        }
      } catch (_) {}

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
