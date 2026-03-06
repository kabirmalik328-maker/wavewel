import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/models/notification_item.dart';
import '../../../core/utils/app_images.dart';
import '../viewmodel/notification_provider.dart';
import 'widgets/health_sharing_request_dialog.dart';
import 'package:afiawellness/core/utils/app_strings.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> with TickerProviderStateMixin {
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  final ValueNotifier<bool> _showClearNotifier = ValueNotifier(false);
  RealtimeChannel? _notifChannel;
  RealtimeChannel? _agreementsChannel;
  bool _realtimeSubscribed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ensureRealtimeSubscriptions();
  }

  void _ensureRealtimeSubscriptions() {
    if (_realtimeSubscribed) return;
    _realtimeSubscribed = true;

    try {
      final user = SupabaseService.client.auth.currentUser;
      if (user == null) return;
      final uid = user.id;

      final notificationProvider = Provider.of<NotificationProvider>(context, listen: false);

      _notifChannel = SupabaseService.client.channel('public:notifications_user_$uid');
      _notifChannel!.onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'notifications',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'user_id',
          value: uid.toString(),
        ),
        callback: (payload) async {
          try {
            if (kDebugMode) debugPrint('NotificationScreen notif payload:{payload.toString()}');
            await notificationProvider.refreshNotifications();
          } catch (_) {}
        },
      );
      _notifChannel!.subscribe();

      _agreementsChannel = SupabaseService.client.channel('public:user_agreements_$uid');
      _agreementsChannel!.onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'user_agreements',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'user_id',
          value: uid.toString(),
        ),
        callback: (payload) async {
          try {
            if (kDebugMode) debugPrint('NotificationScreen agreements payload:{payload.toString()}');
            await notificationProvider.refreshNotifications();
          } catch (_) {}
        },
      );
      _agreementsChannel!.subscribe();
    } catch (e) {
      if (kDebugMode) debugPrint('NotificationScreen realtime subscribe failed: $e');
    }
  }

  @override
  void dispose() {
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
    _showClearNotifier.dispose();
    super.dispose();
  }

  void _startStaggeredAnimation() async {
    final notificationProvider = Provider.of<NotificationProvider>(context, listen: false);
    final notifications = notificationProvider.notifications;
    for (int i = 0; i < notifications.length; i++) {
      await Future.delayed(const Duration(milliseconds: 260)); 
      _listKey.currentState?.insertItem(i);
    }
    
    await Future.delayed(const Duration(milliseconds: 260));
    _showClearNotifier.value = true;
    _listKey.currentState?.insertItem(notifications.length);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: Column(
          children: [
            
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.cardBorderGray.withOpacity(0.5), width: 0.6),
                color: AppColors.white,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.black.withOpacity(0.10),
                    offset: const Offset(0, 1),
                    blurRadius: 2,
                    spreadRadius: -1,
                  ),
                  BoxShadow(
                    color: AppColors.black.withOpacity(0.10),
                    offset: const Offset(0, 1),
                    blurRadius: 3,
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(20.w, 30.h, 20.w, 30.h),
                child: Row(
                  children: [
                    Text(
                      AppStrings.notifications.tr(),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 20.sp,
                        color: Colors.black,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Icon(
                        Icons.close,
                        size: 22.sp,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Divider(height: 1.h, color: AppColors.cardBorderGray),

            Expanded(
              child: Consumer<NotificationProvider>(
                builder: (context, notificationProvider, child) {
                  if (notificationProvider.notifications.isEmpty) {
                    return Center(
                      child: Text(
                        'No notifications',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 16.sp,
                          color: AppColors.activityCardTextGray,
                        ),
                      ),
                    );
                  }

                  
                  return ListView.separated(
                    padding: EdgeInsets.only(top: 8.h, bottom: 24.h),
                    itemCount: notificationProvider.notifications.length + 1,
                    separatorBuilder: (_, __) => SizedBox(height: 6.h),
                    itemBuilder: (context, index) {
                      if (index < notificationProvider.notifications.length) {
                        final notification = notificationProvider.notifications[index];
                        return Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12.w),
                          child: _buildNotificationItem(
                            context,
                            notification,
                            notificationProvider,
                          ),
                        );
                      }

                      
                      return Padding(
                        padding: EdgeInsets.fromLTRB(16.w, 30.h, 16.w, 24.h),
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(14.r),
                            border: Border.all(
                              color: AppColors.cardBorderGray.withOpacity(0.5),
                              width: 1,
                            ),
                          ),
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.white,
                                foregroundColor: AppColors.textSecondary,
                                padding: EdgeInsets.symmetric(vertical: 14.h),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14.r),
                                  side: BorderSide(
                                    color: AppColors.cardBorderGray.withOpacity(0.8),
                                    width: 1,
                                  ),
                                ),
                                elevation: 0,
                              ),
                              onPressed: () {
                                notificationProvider.clearAllNotifications();
                              },
                              child: Text(
                                'Clear All',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16.sp,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}




Widget _buildNotificationItem(
  BuildContext context,
  NotificationItem notification,
  NotificationProvider provider,
) {
  String? svgAsset;
  Color? iconColor;
  Color? iconBg;

  switch (notification.type) {
    case NotificationType.healthSharingRequest:
      svgAsset = AppImages.like;
      iconColor = const Color(0xFF9757D7);
      iconBg = const Color(0xFFF4EEFC);
      break;
    case NotificationType.healthSharingAccepted:
      svgAsset = AppImages.check;
      iconColor = const Color(0xFF009966);
      iconBg = const Color(0xFFD0FAE5);
      break;
    case NotificationType.goalAchieved:
      svgAsset = AppImages.check;
      iconColor = const Color(0xFF009966);
      iconBg = const Color(0xFFD0FAE5);
      break;
    case NotificationType.healthAlert:
      svgAsset = AppImages.invalid;
      iconColor = const Color(0xFFE17100);
      iconBg = const Color(0xFFFEF3C6);
      break;
    case NotificationType.weeklyReport:
      svgAsset = AppImages.flow;
      iconColor = const Color(0xFF155DFC);
      iconBg = const Color(0xFFDBEAFE);
      break;
    case NotificationType.deviceConnected:
      svgAsset = AppImages.device;
      iconColor = const Color(0xFFEC003F);
      iconBg = const Color(0xFFFFE4E6);
      break;
  }

  return InkWell(
    borderRadius: BorderRadius.circular(16.r),
    onTap: () {
      provider.markAsRead(notification.id);
      provider.onNotificationTap(notification);

      if (notification.type == NotificationType.healthSharingRequest) {
        showDialog(
          context: context,
          builder: (context) => const HealthSharingRequestDialog(),
        );
      }
    },
    child: Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE6E8EC), width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withOpacity(0.10),
            offset: const Offset(0, 1),
            blurRadius: 2,
            spreadRadius: -1,
          ),
          BoxShadow(
            color: AppColors.black.withOpacity(0.10),
            offset: const Offset(0, 1),
            blurRadius: 3,
            spreadRadius: 0,
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36.w,
            height: 36.w,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Center(
              child: SvgPicture.asset(
                      svgAsset,
                      width: 20.w,
                      height: 20.w,
                      color: iconColor,
                    ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        notification.title.tr(),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15.sp,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      notification.timestamp.tr(),
                        style: TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 12.sp,
                        color: AppColors.activityCardTextGray,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4.h),
                Text(
                  notification.subtitle.tr(),
                  style: TextStyle(
                    fontWeight: FontWeight.w400,
                    fontSize: 14.sp,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (notification.type ==
                    NotificationType.healthSharingRequest) ...[
                  SizedBox(height: 6.h),
                  Row(
                    children: [
                      Text(
                        'Tap to respond',
                          style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13.sp,
                          color: const Color(0xFF9757D7),
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Icon(
                        Icons.arrow_forward,
                        size: 16.sp,
                        color: const Color(0xFF9757D7),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

