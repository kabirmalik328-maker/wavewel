import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../../core/models/notification_item.dart';
import '../../../core/utils/app_images.dart';
import '../viewmodel/notification_provider.dart';
import 'widgets/health_sharing_request_dialog.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> with TickerProviderStateMixin {
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  List<NotificationItem> _notifications = [];
  bool _animationsStarted = false;
  bool _showClearButton = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final provider = Provider.of<NotificationProvider>(context);
    if (!_animationsStarted && provider.notifications.isNotEmpty) {
      _notifications = List.from(provider.notifications);
      _startStaggeredAnimation();
      _animationsStarted = true;
    }
  }

  void _startStaggeredAnimation() async {
    for (int i = 0; i < _notifications.length; i++) {
      await Future.delayed(const Duration(milliseconds: 260)); // slower animation
      _listKey.currentState?.insertItem(i);
    }
    // Animate in the Clear All button after all notifications
    await Future.delayed(const Duration(milliseconds: 260));
    setState(() {
      _showClearButton = true;
    });
    _listKey.currentState?.insertItem(_notifications.length);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFfaf9f6),
        body: Column(
          children: [
            // Header
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0x80E2E8F0), width: 0.6),
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.10),
                    offset: const Offset(0, 1),
                    blurRadius: 2,
                    spreadRadius: -1,
                  ),
                  BoxShadow(
                    color: Colors.black.withOpacity(0.10),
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
                      'Notifications',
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

            Divider(height: 1.h, color: const Color(0xFFE6E8EC)),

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
                          color: const Color(0xFFB1B5C3),
                        ),
                      ),
                    );
                  }

                  return AnimatedList(
                    key: _listKey,
                    padding: EdgeInsets.only(top: 8.h, bottom: 24.h),
                    initialItemCount: 0,
                    itemBuilder: (context, index, animation) {
                      // Animate notification cards
                      if (index < _notifications.length) {
                        final notification = _notifications[index];
                        return Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 4.h,
                          ),
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(1, 1), // right-bottom
                              end: Offset.zero, // top-left (normal)
                            ).animate(CurvedAnimation(
                              parent: animation,
                              curve: Curves.easeOutBack,
                            )),
                            child: _buildNotificationItem(
                              context,
                              notification,
                              notificationProvider,
                            ),
                          ),
                        );
                      }
                      // Animate Clear All button
                      if (_showClearButton && index == _notifications.length) {
                        return Padding(
                          padding: EdgeInsets.fromLTRB(16.w, 30.h, 16.w, 24.h),
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(1, 1),
                              end: Offset.zero,
                            ).animate(CurvedAnimation(
                              parent: animation,
                              curve: Curves.easeOutBack,
                            )),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14.r),
                                border: Border.all(
                                  color: const Color(0x80E2E8F0),
                                  width: 1,
                                ),
                              ),
                              child: SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: const Color(0xFF777E90),
                                    padding: EdgeInsets.symmetric(vertical: 14.h),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14.r),
                                      side: BorderSide(
                                        color: const Color(0xffE2E8F0).withOpacity(0.8),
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
                                      color: const Color(0xFF777E90),
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16.sp,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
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

// ------------------------------------------
// Notification Item Widget
// ------------------------------------------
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
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE6E8EC), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.10),
            offset: const Offset(0, 1),
            blurRadius: 2,
            spreadRadius: -1,
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.10),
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
              child: svgAsset != null
                  ? SvgPicture.asset(
                      svgAsset,
                      width: 20.w,
                      height: 20.w,
                      color: iconColor,
                    )
                  : const SizedBox.shrink(),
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
                          color: Color(0xff2D2D2D),
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      notification.timestamp.tr(),
                      style: TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 12.sp,
                        color: const Color(0xFF9CA3AF),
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
                    color: const Color(0xFF6B7280),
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
