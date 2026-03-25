import 'dart:async';
import 'dart:convert';
import 'dart:ui';
import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_images.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/core/utils/validation_utils.dart';
import 'package:afiawellness/features/exercise/view/exercise_screen.dart';
import 'package:afiawellness/features/home/model/family_member.dart';
import 'package:afiawellness/features/home/view/home_screen.dart';
import 'package:afiawellness/features/home/view/widgets/home_bottom_nav_bar.dart';
import 'package:afiawellness/features/home/view/widgets/top_bar.dart';
import 'package:afiawellness/features/home/viewmodel/home_provider.dart';
import 'package:afiawellness/features/home/viewmodel/relatives_provider.dart';
import 'package:afiawellness/features/menu/view/menu_drawer_screen.dart';
import 'package:afiawellness/features/notifications/view/notification_screen.dart';
import '../../notifications/viewmodel/notification_viewmodel.dart';

import 'package:afiawellness/features/profile/view/profile_screen.dart';

import 'package:dotted_border/dotted_border.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/services/notification_service.dart';

class RelativesScreen extends StatefulWidget {
  const RelativesScreen({super.key});

  @override
  State<RelativesScreen> createState() => _RelativesScreenState();
}

class _RelativesScreenState extends State<RelativesScreen>
    with WidgetsBindingObserver {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  List<Map<String, dynamic>> _members = [];
  bool _loading = true;
  RealtimeChannel? _familyChannel;
  RealtimeChannel? _agreementsChannel;
  StreamSubscription? _notifSub;


  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Refresh family members when notifications change (e.g. request accepted)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _notifSub = context.read<NotificationViewModel>().acceptStream.listen((_) {
          if (mounted) _loadMembers();
        });
      }
    });

    _loadMembers();
    _setupRealtimeSubscription();
  }



  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _notifSub?.cancel();
    _cleanupChannel();
    super.dispose();
  }


  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Refresh when app comes back to foreground
    if (state == AppLifecycleState.resumed) {
      _loadMembers();
    }
  }

  void _setupRealtimeSubscription() {
    final user = SupabaseService.client.auth.currentUser;
    if (user == null) return;

    // 1. Listen for changes in my own family_members list
    _familyChannel = SupabaseService.client.channel('relatives_${user.id}');
    _familyChannel!.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'family_members',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'user_id',
        value: user.id,
      ),
      callback: (payload) {
        if (kDebugMode) {
          debugPrint('🔄 Relatives family_members update: ${payload.eventType}');
        }
        _loadMembers();
      },
    );
    _familyChannel!.subscribe();

    // 2. Listen for when my outgoing requests are accepted (User A side sync)
    _agreementsChannel = SupabaseService.client.channel('agreements_sync_${user.id}');
    _agreementsChannel!.onPostgresChanges(
      event: PostgresChangeEvent.update,
      schema: 'public',
      table: 'user_agreements',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'requester_id',
        value: user.id,
      ),
      callback: (payload) {
        if (kDebugMode) {
          debugPrint('🔄 Relatives user_agreements update: ${payload.eventType}');
        }
        // If the agreement was marked as accepted, refresh to turn green
        if (payload.newRecord['accepted'] == true) {
          _loadMembers();
        }
      },
    );
    _agreementsChannel!.subscribe();
  }

  void _cleanupChannel() {
    if (_familyChannel != null) {
      try {
        SupabaseService.client.removeChannel(_familyChannel!);
      } catch (_) {}
      _familyChannel = null;
    }
    if (_agreementsChannel != null) {
      try {
        SupabaseService.client.removeChannel(_agreementsChannel!);
      } catch (_) {}
      _agreementsChannel = null;
    }
  }


  Future<void> _loadMembers() async {
    if (mounted) {
      setState(() => _loading = true);
    }

    final user = SupabaseService.client.auth.currentUser;
    if (user == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }

    try {
      final res = await SupabaseService.client
          .from('family_members')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      if (!mounted) return;

      final list = List<Map<String, dynamic>>.from(res);

      await Future.wait(
        list.map((m) async {
          try {
            final av =
                m['avatar_url'] ??
                m['avatarUrl'] ??
                m['profile_image'] ??
                m['photo_url'] ??
                m['member_avatar_url'];

            if (av != null && av.toString().trim().isNotEmpty) {
              final avStr = av.toString().trim();
              if (avStr.startsWith('http://') || avStr.startsWith('https://')) {
                m['avatar_url'] = avStr;
              } else {
                final resolved = await SupabaseService.getPublicUrlForPath(
                  avStr,
                );
                if (resolved != null && resolved.isNotEmpty) {
                  m['avatar_url'] = resolved;
                }
              }
            }
          } catch (e) {
            if (kDebugMode) debugPrint('Avatar resolve failed: $e');
          }
        }),
      );

      // Fetch pending requests from notifications and agreements to avoid "disappearing" data
      try {
        // 1. Fetch notifications
        final notifs = await SupabaseService.client
            .from('notifications')
            .select()
            .eq('user_id', user.id)
            .eq('is_read', false)
            .eq('type', 'healthSharingRequest');

        for (final n in List<Map<String, dynamic>>.from(notifs)) {
          final data = n['data'] is Map
              ? Map<String, dynamic>.from(n['data'])
              : {};
          final name = data['requesterName']?.toString() ?? 'Relative';
          final rId = data['requesterId']?.toString();

          final exists = list.any(
            (m) =>
                (rId != null &&
                    (m['member_user_id'] ?? '').toString() == rId) ||
                (m['member_name'] == name),
          );
          if (!exists) {
            list.add({
              'id': 'pending_notif_${n['id']}',
              'member_name': name,
              'relationship': data['relationship']?.toString() ?? 'Other',
              'health_status': 'pending',
              'member_avatar_url': data['requesterAvatar']?.toString(),
              'is_active': false,
              'member_user_id': rId,
              'requester_afia_id': data['requesterAfiaId']?.toString() ?? '',
            });

          }
        }

        // 2. Fetch user_agreements (The reliable path)
        final agreements = await SupabaseService.client
            .from('user_agreements')
            .select()
            .eq('user_id', user.id)
            .eq('accepted', false);

        if (agreements.isNotEmpty) {
          final requesterIds = agreements
              .map((ag) => ag['requester_id']?.toString())
              .whereType<String>()
              .toList();

          final profilesRes = await SupabaseService.client
              .from('profiles')
              .select()
              .inFilter('id', requesterIds);

          final profilesMap = {
            for (var p in List<Map<String, dynamic>>.from(profilesRes))
              p['id']: p
          };

          for (final ag in List<Map<String, dynamic>>.from(agreements)) {
            final requesterId = ag['requester_id']?.toString();
            if (requesterId == null) continue;

            final exists = list.any(
              (m) =>
                  (m['member_user_id'] ?? '').toString() == requesterId ||
                  m['id'] == 'pending_notif_${ag['id']}',
            );
            if (!exists) {
              String name = ag['requester_name']?.toString() ?? 'Relative';
              String? avatar;

              final prof = profilesMap[requesterId];
              if (prof != null) {
                name =
                    prof['full_name']?.toString() ??
                    prof['name'] ??
                    prof['display_name'] ??
                    name;
                avatar =
                    prof['avatar_url']?.toString() ??
                    prof['avatarUrl'] ??
                    prof['profile_image'];
              }

              list.add({
                'id': 'pending_ag_${ag['id']}',
                'member_name': name,
                'health_status': 'pending',
                'member_avatar_url': avatar,
                'is_active': false,
                'member_user_id': requesterId,
                'requester_afia_id': ag['requester_afia_id']?.toString() ?? '',
              });
            }
          }
        }
      } catch (e) {
        if (kDebugMode) debugPrint('Failed to load pending requests: $e');
      }

      // Sync accepted requests from notifications so User A updates to
      // stable immediately after User B accepts.
      try {
        final acceptedNotifs = await SupabaseService.client
            .from('notifications')
            .select()
            .eq('user_id', user.id)
            .eq('type', 'healthSharingAccepted')
            .order('created_at', ascending: false)
            .limit(20);

        for (final n in List<Map<String, dynamic>>.from(acceptedNotifs)) {
          final data =
              n['data'] is Map ? Map<String, dynamic>.from(n['data']) : {};

          final acceptorId = data['acceptorId']?.toString();
          if (acceptorId == null || acceptorId.isEmpty) continue;

          final acceptorName =
              data['acceptorName']?.toString() ?? 'Relative';
          final relationship =
              data['relationship']?.toString() ?? 'Other';

          for (int i = 0; i < list.length; i++) {
            final m = list[i];
            final memberUserId = (m['member_user_id'] ?? '').toString();
            if (memberUserId != acceptorId) continue;

            list[i] = {
              ...m,
              'member_name': (m['member_name'] ?? acceptorName),
              'relationship': relationship,
              'health_status': 'stable',
              'is_active': true,
              'updated_at': DateTime.now().toIso8601String(),
            };
          }

          // Best-effort DB upsert (for consistency with other widgets).
          try {
            await SupabaseService.client.from('family_members').upsert({
              'user_id': user.id,
              'member_user_id': acceptorId,
              'member_name': acceptorName,
              'relationship': relationship,
              'health_status': 'stable',
              'is_active': true,
              'updated_at': DateTime.now().toIso8601String(),
            }, onConflict: 'user_id,member_user_id');
          } catch (_) {}
        }
      } catch (e) {
        if (kDebugMode) debugPrint('Accepted notification sync failed: $e');
      }

      // Robust Sync: Check if User B has already accepted User A's requests
      try {
        final acceptedAgreements = await SupabaseService.client
            .from('user_agreements')
            .select('user_id')
            .eq('requester_id', user.id)
            .eq('accepted', true);

        final acceptedReceiverIds = Set<String>.from(
          List<Map<String, dynamic>>.from(acceptedAgreements)
              .map((ag) => ag['user_id']?.toString() ?? '')
              .where((id) => id.isNotEmpty),
        );

        for (int i = 0; i < list.length; i++) {
          final m = list[i];
          if (_getHealthStatus(m) == 'stable') continue;

          final memberUserId = (m['member_user_id'] ?? '').toString();
          if (memberUserId.isEmpty) continue;

          if (acceptedReceiverIds.contains(memberUserId)) {
            final stableEntry = Map<String, dynamic>.from(m);
            stableEntry['health_status'] = 'stable';
            stableEntry['is_active'] = true;
            list[i] = stableEntry;

            // Also best-effort upsert A's own family_members row to stable
            try {
              await SupabaseService.client.from('family_members').upsert({
                'user_id': user.id,
                'member_user_id': memberUserId,
                'member_name': m['member_name'],
                'relationship': m['relationship'],
                'health_status': 'stable',
                'is_active': true,
                'updated_at': DateTime.now().toIso8601String(),
              }, onConflict: 'user_id,member_user_id');
            } catch (_) {}
          }
        }

        // Merge from SharedPreferences for pending relatives
        final prefs = await SharedPreferences.getInstance();
        final key = 'pending_relatives_${user.id}';
        final raw = prefs.getString(key);

        if (raw != null && raw.isNotEmpty) {
          final decoded = jsonDecode(raw);
          if (decoded is List) {
            bool prefsChanged = false;
            final toKeep = <dynamic>[];
            for (final p in decoded) {
              if (p is! Map<String, dynamic>) continue;
              final memberUserId = (p['member_user_id'] ?? '').toString();

              final alreadyInDbIndex = list.indexWhere(
                (m) =>
                    (memberUserId.isNotEmpty &&
                    (m['member_user_id'] ?? '').toString() == memberUserId),
              );

              if (alreadyInDbIndex >= 0) {
                prefsChanged = true;
                continue;
              }

              bool acceptedNow = false;
              if (acceptedReceiverIds.contains(memberUserId)) {
                acceptedNow = true;
              } else if (memberUserId.isNotEmpty) {
                try {
                  final verifyRes = await SupabaseService.client
                      .from('family_members')
                      .select('health_status')
                      .eq('user_id', memberUserId)
                      .eq('member_user_id', user.id)
                      .maybeSingle();

                  if (verifyRes != null) {
                    final s = verifyRes['health_status']?.toString().toLowerCase();
                    if (s == 'stable' || s == 'active' || s == 'accepted' || s == 'approved') {
                      acceptedNow = true;
                    }
                  }
                } catch (_) {}
              }

              if (acceptedNow) {
                final stableEntry = Map<String, dynamic>.from(p);
                stableEntry['health_status'] = 'stable';
                stableEntry['is_active'] = true;
                list.insert(0, stableEntry);
                prefsChanged = true;

                try {
                  await SupabaseService.client.from('family_members').upsert({
                    'user_id': user.id,
                    'member_user_id': memberUserId,
                    'member_name': p['member_name'] ?? p['name'],
                    'relationship': p['relationship'],
                    'health_status': 'stable',
                    'is_active': true,
                  });
                } catch (_) {}
              } else {
                toKeep.add(p);
                list.insert(0, p);
              }
            }

            if (prefsChanged || toKeep.length != decoded.length) {
              if (toKeep.isEmpty) {
                await prefs.remove(key);
              } else {
                await prefs.setString(key, jsonEncode(toKeep));
              }
            }
          }
        }
      } catch (e) {
        if (kDebugMode) debugPrint('Failed to sync relatives: $e');
      }

      if (mounted) {
        setState(() {
          _members = list;
          _loading = false;
        });
      }
    } catch (e, st) {
      if (mounted) {
        setState(() => _loading = false);
      }
      if (kDebugMode) {
        debugPrint('Load error: $e');
        debugPrintStack(stackTrace: st);
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  String _getInitials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return trimmed[0].toUpperCase();
  }

  String _getDisplayName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.length <= 18) return trimmed;
    return '${trimmed.substring(0, 18)}...';
  }

  String _timeAgo(String? date) {
    if (date == null) return '';
    final dt = DateTime.tryParse(date);
    if (dt == null) return '';
    final diff = DateTime.now().difference(dt);

    if (diff.inMinutes < 1) return AppStrings.now.tr();
    if (diff.inMinutes < 60) {
      return AppStrings.minutesAgo.tr(args: [diff.inMinutes.toString()]);
    }
    if (diff.inHours < 24) {
      return AppStrings.hoursAgoShort.tr(args: [diff.inHours.toString()]);
    }
    return AppStrings.daysAgoShort.tr(args: [diff.inDays.toString()]);
  }

  String _getHealthStatus(Map<String, dynamic> member) {
    final statusStr =
        (member['health_status'] ??
                member['status'] ??
                member['healthStatus'] ??
                '')
            .toString()
            .toLowerCase();

    if (statusStr == 'stable' ||
        statusStr == 'accepted' ||
        statusStr == 'approved' ||
        statusStr == 'active') {
      return 'stable';
    }

    if (statusStr == 'pending') {
      return 'pending';
    }

    if (statusStr == 'needs_attention' ||
        statusStr == 'needs attention' ||
        statusStr == 'attention' ||
        statusStr == 'warning') {
      return 'pending';
    }

    if (statusStr == 'declined' || statusStr == 'rejected') {
      return 'declined';
    }

    final score = member['health_score'] ?? member['healthScore'];
    if (score is num) {
      return score >= 70 ? 'stable' : 'pending';
    }

    return 'pending';
  }

  @override
  Widget build(BuildContext context) {
    final stableMembers = _members.where((m) {
      final active =
          m['is_active'] == true || m['is_active']?.toString() == 'true';
      return _getHealthStatus(m) == 'stable' && active;
    }).toList();

    final attentionMembers = _members
        .where((m) => _getHealthStatus(m) == 'pending')
        .toList();

    final declinedMembers = _members
        .where((m) => _getHealthStatus(m) == 'declined')
        .toList();

    return SafeArea(
      child: Scaffold(
        key: _scaffoldKey,
        drawer: const MenuDrawer(),
        backgroundColor: const Color(0xFFF6F5F1),
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(72.h),
          child: Builder(
            builder: (ctx) => TopBar(
              onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
              onNotificationTap: () {
                Navigator.of(
                  ctx,
                ).push(MaterialPageRoute(builder: (_) => NotificationScreen()));
              },
            ),
          ),
        ),
        body: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: _loadMembers,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 92.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _linkNewRelativeButton(),
                        SizedBox(height: 12.h),

                        if (attentionMembers.isNotEmpty) ...[
                          _sectionHeader(
                            leading: Icon(
                              Icons.error_outline,
                              size: 16.sp,
                              color: const Color(0xFFFF8A00),
                            ),
                            title: AppStrings.needAttention.tr(),
                          ),
                          SizedBox(height: 12.h),
                          ...attentionMembers.map(_buildMemberCardSingle),
                          SizedBox(height: 18.h),
                        ],

                        if (stableMembers.isNotEmpty) ...[
                          _sectionHeader(
                            leading: Container(
                              width: 10.w,
                              height: 10.w,
                              decoration: const BoxDecoration(
                                color: Color(0xFF13B66B),
                                shape: BoxShape.circle,
                              ),
                            ),
                            title: AppStrings.stable.tr(),
                          ),
                          SizedBox(height: 12.h),
                          _groupCard(
                            child: Column(
                              children: [
                                for (
                                  int i = 0;
                                  i < stableMembers.length;
                                  i++
                                ) ...[
                                  _buildMemberRow(stableMembers[i]),
                                  if (i != stableMembers.length - 1)
                                    Divider(
                                      height: 18.h,
                                      color: const Color(0xFFF0F1F4),
                                    ),
                                ],
                              ],
                            ),
                          ),
                          SizedBox(height: 18.h),
                        ],

                        if (declinedMembers.isNotEmpty) ...[
                          _sectionHeader(
                            leading: Icon(
                              Icons.block,
                              size: 16.sp,
                              color: const Color(0xFFE23B56),
                            ),
                            title: AppStrings.declined.tr(),
                          ),
                          SizedBox(height: 12.h),
                          _groupCard(
                            child: Column(
                              children: [
                                for (
                                  int i = 0;
                                  i < declinedMembers.length;
                                  i++
                                ) ...[
                                  _buildMemberRow(
                                    declinedMembers[i],
                                    isDeclined: true,
                                  ),
                                  if (i != declinedMembers.length - 1)
                                    Divider(
                                      height: 18.h,
                                      color: const Color(0xFFF0F1F4),
                                    ),
                                ],
                              ],
                            ),
                          ),
                        ],

                        if (_members.isEmpty) ...[
                          SizedBox(height: 36.h),
                          Center(
                            child: Column(
                              children: [
                                Container(
                                  width: 84.w,
                                  height: 84.h,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16.r),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.05),
                                        blurRadius: 16,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: SvgPicture.asset(
                                      AppImages.person,
                                      width: 48.w,
                                      height: 48.w,
                                      fit: BoxFit.contain,
                                      color: const Color(0xFFA0A6B6),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 14.h),
                                Text(
                                  AppStrings.noRelativesLinkedYet.tr(),
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF1C1D22),
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  AppStrings.tapLinkNewRelativeToConnect.tr(),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    height: 1.35,
                                    color: const Color(0xFF8B91A1),
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
        ),
        bottomNavigationBar: Builder(
          builder: (ctx) {
            final appProvider = Provider.of<HomeProvider>(ctx, listen: false);

            return ChangeNotifierProvider<HomeProvider>.value(
              value: appProvider,
              child: HomeBottomNavBar(
                provider: appProvider,
                onIndexChanged: (i) {
                  if (i == 1) {
                    Navigator.of(ctx).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const HomeScreen()),
                      (r) => false,
                    );
                  } else if (i == 0) {
                    Navigator.of(ctx).pushReplacement(
                      MaterialPageRoute(builder: (_) => ProfileScreen()),
                    );
                  } else if (i == 2) {
                    Navigator.of(ctx).pushReplacement(
                      MaterialPageRoute(builder: (_) => const ExerciseScreen()),
                    );
                  }
                },
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _sectionHeader({required Widget leading, required String title}) {
    return Row(
      children: [
        leading,
        SizedBox(width: 10.w),
        Text(
          title,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF7B8190),
            letterSpacing: 1.0,
          ),
        ),
      ],
    );
  }

  Widget _groupCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: const Color(0xFFF0F1F4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _linkNewRelativeButton() {
    return InkWell(
      onTap: () => _showAddRelativeDialogImageLike(context),
      borderRadius: BorderRadius.circular(18.r),
      child: DottedBorder(
        color: const Color(0xFF16B86B),
        strokeWidth: 1.6,
        borderType: BorderType.RRect,
        radius: Radius.circular(18.r),
        dashPattern: const [7, 6],
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: 14.h),
          decoration: BoxDecoration(
            color: const Color(0xFFF6FFFB),
            borderRadius: BorderRadius.circular(18.r),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 38.w,
                height: 38.w,
                decoration: const BoxDecoration(
                  color: Color(0xFFDDF6EB),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.add,
                  size: 20.sp,
                  color: const Color(0xFF16B86B),
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                AppStrings.linkNewRelative.tr(),
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF16B86B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMemberCardSingle(Map<String, dynamic> member) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      child: _groupCard(child: _buildMemberRow(member)),
    );
  }

  Widget _buildMemberRow(
    Map<String, dynamic> member, {
    bool isDeclined = false,
  }) {
    final name = (member['member_name'] ?? AppStrings.unknown.tr()).toString();
    final relationship = (member['relationship'] ?? AppStrings.family.tr())
        .toString();
    final lastActive = (member['updated_at'] ?? member['created_at'])
        ?.toString();

    final status = _getHealthStatus(member);
    final isStable = status == 'stable';
    final isPending = status == 'pending';

    final avatarBg = isDeclined
        ? const Color(0xFFFFE6EA)
        : isStable
        ? const Color(0xFFDDF6EB)
        : const Color(0xFFFBE8C9);

    final avatarText = isDeclined
        ? const Color(0xFFE23B56)
        : isStable
        ? const Color(0xFF0B9B6B)
        : const Color(0xFFC77700);

    final statusDotColor = isDeclined
        ? const Color(0xFFE23B56)
        : isStable
        ? const Color(0xFF13B66B)
        : const Color(0xFFFF8A00);

    return Row(
      children: [
        Stack(
          children: [
            Container(
              width: 54.w,
              height: 54.w,
              decoration: BoxDecoration(
                color: avatarBg,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: (member['avatar_url'] ?? '').toString().isNotEmpty
                  ? ClipOval(
                      child: Image.network(
                        (member['avatar_url'] ?? '').toString(),
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Center(
                          child: Text(
                            _getInitials(name),
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontWeight: FontWeight.w900,
                              color: avatarText,
                            ),
                          ),
                        ),
                      ),
                    )
                  : Center(
                      child: Text(
                        _getInitials(name),
                        style: TextStyle(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w900,
                          color: avatarText,
                        ),
                      ),
                    ),
            ),
            Positioned(
              right: 2,
              bottom: 2,
              child: Container(
                width: 12.w,
                height: 12.w,
                decoration: BoxDecoration(
                  color: statusDotColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
          ],
        ),
        SizedBox(width: 14.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                text: TextSpan(
                  style: TextStyle(
                    fontSize: 15.sp,
                    color: const Color(0xFF1C1D22),
                    fontWeight: FontWeight.w900,
                  ),
                  children: [
                    TextSpan(text: _getDisplayName(name)),
                    TextSpan(
                      text: "  ($relationship)",
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: const Color(0xFF6E7483),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 7.h),
              Text(
                isDeclined
                    ? AppStrings.declined.tr()
                    : isPending
                    ? AppStrings.pending.tr()
                    : AppStrings.stable.tr(),
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                  color: statusDotColor,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                "${AppStrings.lastUpdatedLabel.tr()}\n${_timeAgo(lastActive)}",
                style: TextStyle(
                  height: 1.2,
                  fontSize: 14.sp,
                  color: const Color(0xFF8B91A1),
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: 10.w),
        if (isPending &&
            (member['id'].toString().startsWith('pending_ag_') ||
                member['id'].toString().startsWith('pending_notif_')))
          InkWell(
            onTap: () async {
              final requesterId = member['member_user_id']?.toString();
              final relationship =
                  member['relationship']?.toString() ?? 'Other';
              final agId = member['id']
                  .toString()
                  .replaceFirst('pending_ag_', '')
                  .replaceFirst('pending_notif_', '');

              if (requesterId != null) {
                final isNotif = member['id']
                    .toString()
                    .startsWith('pending_notif_');
                final isAgreement = member['id']
                    .toString()
                    .startsWith('pending_ag_');
                final nav = Navigator.of(context);
                final scaffold = ScaffoldMessenger.of(context);

                try {
                  // Show loading
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (_) =>
                        const Center(child: CircularProgressIndicator()),
                  );

                  await context
                      .read<NotificationViewModel>()
                      .directAcceptRequest(
                        agreementId: isAgreement ? agId : null,
                        requestId: isNotif ? agId : null,
                        requesterId: requesterId,
                        relationship: relationship,
                        requesterName: member['member_name']?.toString() ?? 'Relative',

                      );

                  nav.pop(); // Close loading
                  _loadMembers(); // Refresh list

                  scaffold.showSnackBar(
                    SnackBar(
                      content: Text(AppStrings.healthSharingAccepted.tr()),
                    ),
                  );
                } catch (e) {
                  nav.pop(); // Close loading
                  scaffold.showSnackBar(
                    SnackBar(content: Text('Failed to accept: $e')),
                  );
                }
              }
            },
            borderRadius: BorderRadius.circular(22.r),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 9.h),
              decoration: BoxDecoration(
                color: const Color(0xFFDDF6EB),
                borderRadius: BorderRadius.circular(22.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    size: 16.sp,
                    color: const Color(0xFF13B66B),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    AppStrings.accept.tr(),
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFF13B66B),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          InkWell(
            onTap: () => _showDisconnectDialogImageLike(
              context,
              name,
              member['id'].toString(),
              memberUserId: member['member_user_id']?.toString(),
            ),
            borderRadius: BorderRadius.circular(22.r),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 9.h),
              decoration: BoxDecoration(
                color: const Color(0xFFFFE6EA),
                borderRadius: BorderRadius.circular(22.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.link_off,
                    size: 16.sp,
                    color: const Color(0xFFE23B56),
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    isPending
                        ? AppStrings.cancel.tr()
                        : AppStrings.disconnect.tr(),
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w900,
                      color: const Color(0xFFE23B56),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _showAddRelativeDialogImageLike(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    final idController = TextEditingController();
    String? selectedRelationship;

    bool isValid() =>
        ValidationUtils.isValidAfiaId(idController.text) &&
        (selectedRelationship ?? '').trim().isNotEmpty;

    final focusNode = FocusNode();
    bool showIdError = false;
    bool focusListenerAttached = false;

    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            if (!focusListenerAttached) {
              focusListenerAttached = true;
              focusNode.addListener(() {
                if (!focusNode.hasFocus) {
                  setDialogState(() {
                    showIdError = true;
                  });
                }
              });
            }

            final idError = ValidationUtils.validateAfiaId(idController.text);
            final enabled = isValid();

            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: EdgeInsets.symmetric(horizontal: 16.w),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(26.r),
              ),
              clipBehavior: Clip.antiAlias,
              child: Form(
                key: formKey,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(26.r),
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * 0.78,
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              horizontal: 18.w,
                              vertical: 16.h,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFfefefd),
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(26.r),
                                topRight: Radius.circular(26.r),
                              ),
                              border: Border.all(
                                color: const Color(0xFFF0F1F4),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40.w,
                                  height: 40.w,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFcdfbec),
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  child: Center(
                                    child: SvgPicture.asset(
                                      AppImages.twoperson,
                                      width: 22.sp,
                                      height: 22.sp,
                                      color: const Color(0xFF16B86B),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: Text(
                                    AppStrings.addRelative.tr(),
                                    style: TextStyle(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFF1C1D22),
                                    ),
                                  ),
                                ),
                                InkWell(
                                  onTap: () => Navigator.pop(dialogCtx),
                                  child: Icon(
                                    Icons.close,
                                    size: 22.sp,
                                    color: const Color(0xFF6E7483),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 16.h,
                            ),
                            decoration: const BoxDecoration(
                              color: Color(0xfffaf9f6),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    AppStrings.afiaId.tr(),
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFF4B4F5C),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 10.h),
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14.r),
                                    border: Border.all(
                                      color: const Color(0xFFE8E8EE),
                                    ),
                                  ),
                                  child: TextFormField(
                                    focusNode: focusNode,
                                    controller: idController,
                                    keyboardType: TextInputType.text,
                                    textCapitalization:
                                        TextCapitalization.characters,
                                    textInputAction: TextInputAction.next,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.allow(
                                        RegExp(r'[A-Za-z0-9\-]'),
                                      ),
                                      UpperCaseTextFormatter(),
                                    ],
                                    onChanged: (_) => setDialogState(() {
                                      showIdError = false;
                                    }),
                                    validator: ValidationUtils.validateAfiaId,
                                    decoration: InputDecoration(
                                      prefixIcon: Icon(
                                        Icons.search,
                                        color: const Color(0xFF8B91A1),
                                        size: 20.sp,
                                      ),
                                      hintText: AppStrings.enterAfiaIdExactly
                                          .tr(),
                                      hintStyle: TextStyle(
                                        color: const Color(0xFFA0A6B6),
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w400,
                                      ),
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: 14.w,
                                        vertical: 14.h,
                                      ),
                                    ),
                                  ),
                                ),
                                if (showIdError && idError != null) ...[
                                  SizedBox(height: 6.h),
                                  Text(
                                    idError,
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontSize: 12.sp,
                                    ),
                                  ),
                                ] else ...[
                                  SizedBox(height: 6.h),
                                  Text(
                                    AppStrings.askRelativeForAfiaId.tr(),
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      color: const Color(0xFF8B91A1),
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                                SizedBox(height: 16.h),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    AppStrings.relationship.tr(),
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFF4B4F5C),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 10.h),
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14.r),
                                    border: Border.all(
                                      color: const Color(0xFFE8E8EE),
                                    ),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 14.w,
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: selectedRelationship,
                                      isExpanded: true,
                                      icon: const Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                      ),
                                      hint: Text(
                                        AppStrings.selectRelationship.tr(),
                                        style: TextStyle(
                                          color: const Color(0xFFA0A6B6),
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                      items: [
                                        DropdownMenuItem(
                                          value: AppStrings.mother.tr(),
                                          child: Text(AppStrings.mother.tr()),
                                        ),
                                        DropdownMenuItem(
                                          value: AppStrings.father.tr(),
                                          child: Text(AppStrings.father.tr()),
                                        ),
                                        DropdownMenuItem(
                                          value: AppStrings.sister.tr(),
                                          child: Text(AppStrings.sister.tr()),
                                        ),
                                        DropdownMenuItem(
                                          value: AppStrings.brother.tr(),
                                          child: Text(AppStrings.brother.tr()),
                                        ),
                                        DropdownMenuItem(
                                          value: AppStrings.spouse.tr(),
                                          child: Text(AppStrings.spouse.tr()),
                                        ),
                                        DropdownMenuItem(
                                          value: AppStrings.child.tr(),
                                          child: Text(AppStrings.child.tr()),
                                        ),
                                        DropdownMenuItem(
                                          value: AppStrings.other.tr(),
                                          child: Text(AppStrings.other.tr()),
                                        ),
                                      ],
                                      onChanged: (v) => setDialogState(
                                        () => selectedRelationship = v,
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 14.h),
                                Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.all(14.w),
                                  decoration: BoxDecoration(
                                    color: const Color(0xfff4f7fa),
                                    borderRadius: BorderRadius.circular(14.r),
                                    border: Border.all(
                                      color: const Color(0xFFE8E8EE),
                                    ),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        AppStrings.note.tr(),
                                        style: TextStyle(
                                          fontSize: 14.sp,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      SizedBox(width: 6.w),
                                      Expanded(
                                        child: Text(
                                          AppStrings.relativeNotificationNote
                                              .tr(),
                                          softWrap: true,
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            height: 1.35,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 18.h),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Container(
                                        height: 52.h,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF1F2F6),
                                          borderRadius: BorderRadius.circular(
                                            16.r,
                                          ),
                                          border: Border.all(
                                            color: AppColors.borderLight,
                                          ),
                                        ),
                                        child: TextButton(
                                          onPressed: () =>
                                              Navigator.pop(dialogCtx),
                                          child: Text(
                                            AppStrings.cancel.tr(),
                                            style: TextStyle(
                                              color: const Color(0xFF6E7483),
                                              fontWeight: FontWeight.w900,
                                              fontSize: 14.sp,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Expanded(
                                      child: _gradientButton(
                                        enabled: enabled,
                                        text: AppStrings.sendRequest.tr(),
                                        onPressed: () async {
                                          final idError =
                                              ValidationUtils.validateAfiaId(
                                                idController.text,
                                              );
                                          if (idError != null) {
                                            setDialogState(() {
                                              showIdError = true;
                                            });
                                            return;
                                          }

                                          final afia = idController.text.trim();
                                          final relationship =
                                              (selectedRelationship ?? '')
                                                  .trim();

                                          final user = SupabaseService
                                              .client
                                              .auth
                                              .currentUser;
                                          if (user == null) return;

                                          final tempId =
                                              'temp_${DateTime.now().millisecondsSinceEpoch}';

                                          final tempRow = <String, dynamic>{
                                            'id': tempId,
                                            'user_id': user.id,
                                            'member_name': afia,
                                            'relationship': relationship,
                                            'health_status': 'pending',
                                            'is_active': false,
                                            'created_at': DateTime.now()
                                                .toIso8601String(),
                                            'updated_at': DateTime.now()
                                                .toIso8601String(),
                                          };

                                          Navigator.pop(dialogCtx);

                                          if (!mounted) return;
                                          setState(
                                            () => _members.insert(0, tempRow),
                                          );

                                          try {
                                            final afiaNormalized = afia.trim();
                                            Map<String, dynamic>? target;

                                            try {
                                              var t = await SupabaseService
                                                  .client
                                                  .from('profiles')
                                                  .select()
                                                  .eq('afia_id', afiaNormalized)
                                                  .maybeSingle();

                                              t ??= await SupabaseService.client
                                                  .from('profiles')
                                                  .select()
                                                  .ilike(
                                                    'afia_id',
                                                    '%$afiaNormalized%',
                                                  )
                                                  .maybeSingle();

                                              t ??= await SupabaseService.client
                                                  .from('profiles')
                                                  .select()
                                                  .eq(
                                                    'local_afia_id',
                                                    afiaNormalized,
                                                  )
                                                  .maybeSingle();

                                              t ??= await SupabaseService.client
                                                  .from('profiles')
                                                  .select()
                                                  .eq(
                                                    'afia_id',
                                                    afiaNormalized
                                                        .toUpperCase(),
                                                  )
                                                  .maybeSingle();

                                              if (t == null) {
                                                final noDash = afiaNormalized
                                                    .replaceAll('-', '');
                                                if (noDash.isNotEmpty) {
                                                  t = await SupabaseService
                                                      .client
                                                      .from('profiles')
                                                      .select()
                                                      .ilike(
                                                        'afia_id',
                                                        '%$noDash%',
                                                      )
                                                      .maybeSingle();
                                                }
                                              }

                                              if (t is Map<String, dynamic>) {
                                                target =
                                                    Map<String, dynamic>.from(
                                                      t,
                                                    );
                                              }
                                            } catch (e) {
                                              if (kDebugMode) {
                                                debugPrint(
                                                  'Afia lookup attempts failed: $e',
                                                );
                                              }
                                            }

                                            if (target == null) {
                                              if (mounted) {
                                                setState(() {
                                                  _members.removeWhere(
                                                    (m) => m['id'] == tempId,
                                                  );
                                                });
                                                NotificationService.show(
                                                  context,
                                                  AppStrings.userNotFoundAfia
                                                      .tr(),
                                                );
                                              }
                                              return;
                                            }

                                            if (target['id'] == user.id) {
                                              if (mounted) {
                                                setState(() {
                                                  _members.removeWhere(
                                                    (m) => m['id'] == tempId,
                                                  );
                                                });
                                                NotificationService.show(
                                                  context,
                                                  AppStrings.cannotRequestSelf
                                                      .tr(),
                                                );
                                              }
                                              return;
                                            }

                                            try {
                                              final existingFamily =
                                                  await SupabaseService.client
                                                      .from('family_members')
                                                      .select()
                                                      .eq('user_id', user.id)
                                                      .eq(
                                                        'member_user_id',
                                                        target['id'],
                                                      )
                                                      .maybeSingle();

                                              if (existingFamily != null) {
                                                if (mounted) {
                                                  setState(() {
                                                    _members.removeWhere(
                                                      (m) => m['id'] == tempId,
                                                    );
                                                  });
                                                  NotificationService.show(
                                                    context,
                                                    AppStrings
                                                        .requestAlreadySent
                                                        .tr(),
                                                  );
                                                }
                                                return;
                                              }
                                            } catch (_) {}

                                            try {
                                              final existingNotif =
                                                  await SupabaseService.client
                                                      .from('notifications')
                                                      .select()
                                                      .eq(
                                                        'user_id',
                                                        target['id'],
                                                      )
                                                      .eq(
                                                        'type',
                                                        'healthSharingRequest',
                                                      )
                                                      .filter(
                                                        'data->>requesterId',
                                                        'eq',
                                                        user.id,
                                                      )
                                                      .maybeSingle();

                                              if (existingNotif != null) {
                                                if (mounted) {
                                                  setState(() {
                                                    _members.removeWhere(
                                                      (m) => m['id'] == tempId,
                                                    );
                                                  });
                                                  NotificationService.show(
                                                    context,
                                                    AppStrings
                                                        .requestAlreadySent
                                                        .tr(),
                                                  );
                                                }
                                                return;
                                              }
                                            } catch (_) {}

                                            final avatarUrl =
                                                target['avatar_url'] ??
                                                target['avatarUrl'] ??
                                                target['profile_image'] ??
                                                target['photo_url'];

                                            final fullName =
                                                target['full_name'] ??
                                                target['name'] ??
                                                target['display_name'] ??
                                                afia;

                                            String? resolvedAvatar;
                                            try {
                                              resolvedAvatar =
                                                  await SupabaseService.getPublicUrlForPath(
                                                    avatarUrl?.toString(),
                                                  );
                                            } catch (e) {
                                              if (kDebugMode) {
                                                debugPrint(
                                                  'Failed to resolve optimistic avatar: $e',
                                                );
                                              }
                                            }

                                            if (mounted) {
                                              setState(() {
                                                final idx = _members.indexWhere(
                                                  (m) => m['id'] == tempId,
                                                );
                                                if (idx != -1) {
                                                  _members[idx]['member_name'] =
                                                      fullName;
                                                  _members[idx]['member_user_id'] =
                                                      target!['id'];
                                                  if (resolvedAvatar != null &&
                                                      resolvedAvatar
                                                          .isNotEmpty) {
                                                    _members[idx]['avatar_url'] =
                                                        resolvedAvatar;
                                                  } else if (avatarUrl !=
                                                      null) {
                                                    _members[idx]['avatar_url'] =
                                                        avatarUrl;
                                                  }
                                                }
                                              });
                                            }

                                            final myProfile =
                                                await SupabaseService.getProfile();
                                            final requesterName =
                                                myProfile?['full_name'] ??
                                                myProfile?['afia_id'] ??
                                                user.email ??
                                                'Someone';

                                            String? requesterAvatar;
                                            try {
                                              requesterAvatar =
                                                  myProfile?['avatar_url'] ??
                                                  myProfile?['avatarUrl'] ??
                                                  myProfile?['photo_url'] ??
                                                  myProfile?['profile_image'];

                                              final resolved =
                                                  await SupabaseService.getPublicUrlForPath(
                                                    requesterAvatar?.toString(),
                                                  );
                                              if (resolved != null &&
                                                  resolved.isNotEmpty) {
                                                requesterAvatar = resolved;
                                              }
                                            } catch (e) {
                                              if (kDebugMode) {
                                                debugPrint(
                                                  'Failed to resolve requester avatar: $e',
                                                );
                                              }
                                            }

                                            final notifId = DateTime.now()
                                                .millisecondsSinceEpoch
                                                .toString();
                                            try {
                                              await SupabaseService.client
                                                  .from('notifications')
                                                  .insert({
                                                    'user_id': target['id'],
                                                    'title': AppStrings
                                                        .healthSharingRequest
                                                        .tr(),
                                                    'body':
                                                        '$requesterName ${AppStrings.wantsToMonitorHealth.tr()}',
                                                    'is_read': false,
                                                    'type':
                                                        'healthSharingRequest',
                                                    'data': {
                                                      'requestId': notifId,
                                                      'requesterId': user.id,
                                                      'requesterName':
                                                          requesterName,
                                                      'requesterAfiaId': myProfile?['afia_id']?.toString() ?? '',
                                                      'relationship':
                                                          relationship,
                                                      'requesterAvatar':
                                                          requesterAvatar,
                                                    },
                                                  });

                                              // 2. Also insert into user_agreements (Bypasses RLS issues for User B)
                                              await SupabaseService.client
                                                  .from('user_agreements')
                                                  .insert({
                                                    'user_id': target['id'],
                                                    'requester_id': user.id,
                                                    // user_agreements table does NOT have requester_name.
                                                    // Also: agreement_type is required.
                                                    'agreement_type':
                                                        'health_sharing_request',
                                                    'accepted': false,
                                                  });
                                            } catch (e) {
                                              if (kDebugMode) {
                                                debugPrint(
                                                  'Failed to send health sharing request: $e',
                                                );
                                              }
                                            }

                                            try {
                                              await SupabaseService.client
                                                  .from('family_members')
                                                  .upsert(
                                                    {
                                                      'user_id': user.id,
                                                      'member_user_id':
                                                          target['id'],
                                                      'member_name': fullName,
                                                      'relationship':
                                                          relationship,
                                                      'member_avatar_url':
                                                          resolvedAvatar ??
                                                          avatarUrl,
                                                      'health_status':
                                                          'pending',
                                                      'is_active': false,
                                                      'updated_at':
                                                          DateTime.now()
                                                              .toIso8601String(),
                                                    },
                                                    onConflict:
                                                        'user_id,member_user_id',
                                                  );
                                            } catch (e) {
                                              if (kDebugMode) {
                                                debugPrint(
                                                  'Failed to upsert sender pending entry: $e',
                                                );
                                              }
                                            }

                                            // NOTE: We avoid writing to the receiver's row here because
                                            // the authenticated user is not authorized to modify another
                                            // user's family_members entry under typical RLS policies.
                                            // The receiver will create their own entry when they accept.

                                            try {
                                              final prefs =
                                                  await SharedPreferences.getInstance();
                                              final key =
                                                  'pending_relatives_${user.id}';
                                              final raw = prefs.getString(key);
                                              List pending = [];

                                              if (raw != null &&
                                                  raw.isNotEmpty) {
                                                final dec = jsonDecode(raw);
                                                if (dec is List) pending = dec;
                                              }

                                              final sentTemp = {
                                                'id': tempId,
                                                'member_user_id': target['id'],
                                                'member_name': fullName,
                                                'relationship': relationship,
                                                'member_avatar_url':
                                                    resolvedAvatar ?? avatarUrl,
                                                'avatar_url':
                                                    resolvedAvatar ?? avatarUrl,
                                                'is_active': false,
                                                'health_status': 'pending',
                                                'created_at': DateTime.now()
                                                    .toIso8601String(),
                                                'updated_at': DateTime.now()
                                                    .toIso8601String(),
                                              };

                                              final exists = pending.any(
                                                (p) =>
                                                    p is Map &&
                                                    ((p['member_user_id'] !=
                                                                null &&
                                                            p['member_user_id']
                                                                    .toString() ==
                                                                target?['id']
                                                                    .toString()) ||
                                                        p['member_name'] ==
                                                            fullName),
                                              );

                                              if (!exists) {
                                                pending.insert(0, sentTemp);
                                                await prefs.setString(
                                                  key,
                                                  jsonEncode(pending),
                                                );

                                                try {
                                                  final relProv =
                                                      Provider.of<
                                                        RelativesProvider
                                                      >(context, listen: false);
                                                  relProv.insertTemp(
                                                    Map<String, dynamic>.from(
                                                      sentTemp,
                                                    ),
                                                  );
                                                } catch (_) {}

                                                try {
                                                  final homeProv =
                                                      Provider.of<HomeProvider>(
                                                        context,
                                                        listen: false,
                                                      );
                                                  final fam =
                                                      FamilyMember.fromJson(
                                                        sentTemp,
                                                      );
                                                  homeProv
                                                      .insertTempFamilyMember(
                                                        fam,
                                                      );
                                                } catch (_) {}
                                              }
                                            } catch (_) {}

                                            await _loadMembers();

                                            if (mounted) {
                                              NotificationService.show(
                                                context,
                                                AppStrings.requestSent.tr(),
                                              );
                                            }
                                          } catch (e, st) {
                                            if (kDebugMode) {
                                              debugPrint('Request failed: $e');
                                              debugPrintStack(stackTrace: st);
                                            }

                                            if (!mounted) return;

                                            setState(() {
                                              _members.removeWhere(
                                                (m) => m['id'] == tempId,
                                              );
                                            });

                                            NotificationService.show(
                                              context,
                                              '${AppStrings.failedToSendRequest.tr()}: $e',
                                            );
                                          }
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _gradientButton({
    required bool enabled,
    required String text,
    required VoidCallback onPressed,
  }) {
    return Container(
      height: 52.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        gradient: const LinearGradient(
          colors: [Color(0xFF27AE60), Color(0xFF2D9CDB)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.signInShadow.withOpacity(0.20),
            offset: Offset(0, 4.h),
            blurRadius: 6.r,
            spreadRadius: -4.r,
          ),
          BoxShadow(
            color: AppColors.signInShadow.withOpacity(0.20),
            offset: Offset(0, 10.h),
            blurRadius: 15.r,
            spreadRadius: -3.r,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Stack(
          children: [
            Positioned.fill(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  disabledBackgroundColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                ),
                onPressed: enabled ? onPressed : null,
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 14.sp,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white,
                          size: 18.sp,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (!enabled)
              Positioned.fill(
                child: IgnorePointer(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 0.6, sigmaY: 0.6),
                    child: Container(color: Colors.white.withOpacity(0.2)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showDisconnectDialogImageLike(
    BuildContext context,
    String name,
    String id, {
    String? memberUserId,
  }) async {
    bool isDisconnecting = false;

    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 18.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(26.r),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 64.w,
                      height: 64.w,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFE7EC),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.warning_rounded,
                        color: Color(0xFFE23B56),
                        size: 30.sp,
                      ),
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      AppStrings.disconnectConfirmation.tr(args: [name]),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF1C1D22),
                      ),
                    ),
                    SizedBox(height: 24.h),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 50.h,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F2F6),
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                            child: TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: Text(
                                AppStrings.cancel.tr(),
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: const Color(0xFF1C1D22),
                                  fontSize: 14.sp,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Container(
                            height: 50.h,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE80B3A),
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16.r),
                                ),
                              ),
                              onPressed: isDisconnecting
                                  ? null
                                  : () async {
                                      setDialogState(() {
                                        isDisconnecting = true;
                                      });
                                      try {
                                        final user = SupabaseService
                                            .client
                                            .auth
                                            .currentUser;

                                        if (id.toString().startsWith('temp_')) {
                                          try {
                                            final prefs =
                                                await SharedPreferences.getInstance();
                                            final key =
                                                'pending_relatives_${user?.id}';
                                            final raw = prefs.getString(key);
                                            if (raw != null && raw.isNotEmpty) {
                                              final decoded = jsonDecode(raw);
                                              if (decoded is List) {
                                                decoded.removeWhere((p) {
                                                  if (p is Map) {
                                                    return p['id']
                                                            ?.toString() ==
                                                        id;
                                                  }
                                                  return false;
                                                });
                                                await prefs.setString(
                                                  key,
                                                  jsonEncode(decoded),
                                                );
                                              }
                                            }
                                          } catch (_) {}

                                          if (mounted) {
                                            setState(() {
                                              _members.removeWhere(
                                                (m) => m['id'] == id,
                                              );
                                            });
                                          }

                                          Navigator.pop(ctx);
                                          return;
                                        }

                                        if (user == null) return;

                                        await SupabaseService.client
                                            .from('family_members')
                                            .delete()
                                            .eq('id', id)
                                            .eq('user_id', user.id);

                                        if (memberUserId != null &&
                                            memberUserId.isNotEmpty) {
                                          try {
                                            await SupabaseService.client
                                                .from('family_members')
                                                .delete()
                                                .eq('user_id', memberUserId)
                                                .eq('member_user_id', user.id);
                                          } catch (_) {}
                                        }

                                        try {
                                          final prefs =
                                              await SharedPreferences.getInstance();
                                          final key =
                                              'pending_relatives_${user.id}';
                                          final raw = prefs.getString(key);
                                          if (raw != null && raw.isNotEmpty) {
                                            final decoded = jsonDecode(raw);
                                            if (decoded is List) {
                                              final before = decoded.length;
                                              decoded.removeWhere(
                                                (p) =>
                                                    p is Map &&
                                                    (p['id']?.toString() ==
                                                            id ||
                                                        p['member_user_id']
                                                                ?.toString() ==
                                                            memberUserId),
                                              );
                                              if (decoded.length < before) {
                                                await prefs.setString(
                                                  key,
                                                  jsonEncode(decoded),
                                                );
                                              }
                                            }
                                          }
                                        } catch (_) {}

                                        if (mounted) {
                                          setState(() {
                                            _members.removeWhere(
                                              (m) => m['id'] == id,
                                            );
                                          });
                                        }

                                        if (!mounted) return;
                                        Navigator.pop(ctx);
                                      } catch (e) {
                                        if (!mounted) return;
                                        Navigator.pop(ctx);
                                        NotificationService.show(
                                          context,
                                          '${AppStrings.failedToDisconnect.tr()}: $e',
                                          backgroundColor: Colors.red,
                                        );
                                      }
                                    },
                              child: isDisconnecting
                                  ? SizedBox(
                                      width: 20.w,
                                      height: 20.w,
                                      child: const CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              Colors.white,
                                            ),
                                      ),
                                    )
                                  : Text(
                                      AppStrings.disconnect.tr(),
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 14.sp,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final upper = newValue.text.toUpperCase();
    return newValue.copyWith(
      text: upper,
      selection: newValue.selection,
      composing: TextRange.empty,
    );
  }
}
