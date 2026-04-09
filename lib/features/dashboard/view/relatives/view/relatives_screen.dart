import 'dart:async';
import 'dart:convert';

import 'package:afiawellness/features/dashboard/view/dashboard/view/widgets/top_bar.dart';
import 'package:afiawellness/shared/services/supabase_service.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_images.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/core/utils/family_shared_prefs_cache_helper.dart';
import 'package:afiawellness/core/utils/validation_utils.dart';
import 'package:afiawellness/features/dashboard/view/relatives/model/family_member.dart';
import 'package:afiawellness/features/dashboard/view/widgets/app_bottom_navigation.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/repository/home_repository.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/viewmodel/home_state_viewmodel.dart';
import 'package:afiawellness/features/dashboard/view/relatives/viewmodel/relatives_state_viewmodel.dart';
import 'package:afiawellness/features/dashboard/view/menu_drawer/view/menu_drawer_screen.dart';
import 'package:afiawellness/features/notifications/view/notification_screen.dart';
import 'package:afiawellness/features/notifications/viewmodel/notification_viewmodel.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:afiawellness/shared/services/notification_service.dart';
import 'widgets/relatives_group_card.dart';
import 'widgets/relatives_gradient_button.dart';
import 'widgets/relatives_link_new_button.dart';
import 'widgets/relatives_member_row.dart';
import 'widgets/relatives_section_header.dart';
import 'widgets/relatives_ui.dart';

class RelativesScreen extends StatefulWidget {
  const RelativesScreen({super.key});

  @override
  State<RelativesScreen> createState() => _RelativesScreenState();
}

class _RelativesScreenState extends State<RelativesScreen>
    with WidgetsBindingObserver {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final RelativesProvider _relativesProvider = RelativesProvider();
  StreamSubscription? _notifSub;
  Timer? _liveTimeTicker;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _relativesProvider.init();
    _liveTimeTicker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!mounted) return;
      _relativesProvider.notifyLiveTick();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _notifSub = context.read<NotificationViewModel>().acceptStream.listen((
          _,
        ) {
          if (mounted) {
            _relativesProvider.refresh();
          }
        });
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _notifSub?.cancel();
    _liveTimeTicker?.cancel();
    _relativesProvider.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadMembers();
    }
  }

  Future<void> _loadMembers() async {
    return _relativesProvider.refresh();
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

    if (diff.inMinutes < 1) return AppStrings.live.tr();
    if (diff.inMinutes < 60) {
      return AppStrings.minutesAgo.tr(args: [diff.inMinutes.toString()]);
    }
    if (diff.inHours < 24) {
      return AppStrings.hoursAgoShort.tr(args: [diff.inHours.toString()]);
    }
    return AppStrings.daysAgoShort.tr(args: [diff.inDays.toString()]);
  }

  String _normalizeRelationshipForStorage(
    BuildContext context,
    String selectedRelationship,
  ) {
    final selected = selectedRelationship.trim();
    if (selected.isEmpty) return selected;

    final normalized = selected.toLowerCase();
    final localizedToCanonical = <String, String>{
      AppStrings.mother.tr().trim().toLowerCase(): 'mother',
      AppStrings.father.tr().trim().toLowerCase(): 'father',
      AppStrings.sister.tr().trim().toLowerCase(): 'sister',
      AppStrings.brother.tr().trim().toLowerCase(): 'brother',
      AppStrings.spouse.tr().trim().toLowerCase(): 'spouse',
      AppStrings.child.tr().trim().toLowerCase(): 'child',
      AppStrings.other.tr().trim().toLowerCase(): 'other',
      'mother': 'mother',
      'father': 'father',
      'sister': 'sister',
      'brother': 'brother',
      'spouse': 'spouse',
      'child': 'child',
      'other': 'other',
    };

    return localizedToCanonical[normalized] ?? selected;
  }

  String _localizedRelationship(BuildContext context, String value) {
    final normalized = value.trim().toLowerCase();
    final isArabic = context.locale.languageCode == 'ar';

    switch (normalized) {
      case 'mother':
      case 'mom':
      case 'ÃƒËœÃ‚Â§Ãƒâ„¢Ã¢â‚¬Å¾ÃƒËœÃ‚Â£Ãƒâ„¢Ã¢â‚¬Â¦':
        return isArabic
            ? 'ÃƒËœÃ‚Â§Ãƒâ„¢Ã¢â‚¬Å¾ÃƒËœÃ‚Â£Ãƒâ„¢Ã¢â‚¬Â¦'
            : AppStrings.mother.tr();
      case 'father':
      case 'dad':
      case 'ÃƒËœÃ‚Â§Ãƒâ„¢Ã¢â‚¬Å¾ÃƒËœÃ‚Â£ÃƒËœÃ‚Â¨':
        return isArabic
            ? 'ÃƒËœÃ‚Â§Ãƒâ„¢Ã¢â‚¬Å¾ÃƒËœÃ‚Â£ÃƒËœÃ‚Â¨'
            : AppStrings.father.tr();
      case 'sister':
      case 'ÃƒËœÃ‚Â§Ãƒâ„¢Ã¢â‚¬Å¾ÃƒËœÃ‚Â£ÃƒËœÃ‚Â®ÃƒËœÃ‚Âª':
        return isArabic
            ? 'ÃƒËœÃ‚Â§Ãƒâ„¢Ã¢â‚¬Å¾ÃƒËœÃ‚Â£ÃƒËœÃ‚Â®ÃƒËœÃ‚Âª'
            : AppStrings.sister.tr();
      case 'brother':
      case 'ÃƒËœÃ‚Â§Ãƒâ„¢Ã¢â‚¬Å¾ÃƒËœÃ‚Â£ÃƒËœÃ‚Â®':
        return isArabic
            ? 'ÃƒËœÃ‚Â§Ãƒâ„¢Ã¢â‚¬Å¾ÃƒËœÃ‚Â£ÃƒËœÃ‚Â®'
            : AppStrings.brother.tr();
      case 'son':
      case 'ÃƒËœÃ‚Â§Ãƒâ„¢Ã¢â‚¬Å¾ÃƒËœÃ‚Â§ÃƒËœÃ‚Â¨Ãƒâ„¢Ã¢â‚¬Â ':
        return isArabic
            ? 'ÃƒËœÃ‚Â§Ãƒâ„¢Ã¢â‚¬Å¾ÃƒËœÃ‚Â§ÃƒËœÃ‚Â¨Ãƒâ„¢Ã¢â‚¬Â '
            : AppStrings.son.tr();
      case 'daughter':
      case 'ÃƒËœÃ‚Â§Ãƒâ„¢Ã¢â‚¬Å¾ÃƒËœÃ‚Â§ÃƒËœÃ‚Â¨Ãƒâ„¢Ã¢â‚¬Â ÃƒËœÃ‚Â©':
        return isArabic
            ? 'ÃƒËœÃ‚Â§Ãƒâ„¢Ã¢â‚¬Å¾ÃƒËœÃ‚Â§ÃƒËœÃ‚Â¨Ãƒâ„¢Ã¢â‚¬Â ÃƒËœÃ‚Â©'
            : AppStrings.daughter.tr();
      case 'spouse':
      case 'wife':
      case 'husband':
      case 'ÃƒËœÃ‚Â§Ãƒâ„¢Ã¢â‚¬Å¾ÃƒËœÃ‚Â²Ãƒâ„¢Ã‹â€ ÃƒËœÃ‚Â¬':
      case 'ÃƒËœÃ‚Â§Ãƒâ„¢Ã¢â‚¬Å¾ÃƒËœÃ‚Â²Ãƒâ„¢Ã‹â€ ÃƒËœÃ‚Â¬ÃƒËœÃ‚Â©':
        return AppStrings.spouse.tr();
      case 'child':
        return AppStrings.child.tr();
      case 'other':
      case 'ÃƒËœÃ‚Â¢ÃƒËœÃ‚Â®ÃƒËœÃ‚Â±':
        return AppStrings.other.tr();
      default:
        return value;
    }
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

  String _memberIdentityKey(Map<String, dynamic> member) {
    final memberUserId = (member['member_user_id'] ?? '').toString().trim();
    if (memberUserId.isNotEmpty) {
      return 'id:$memberUserId';
    }

    final name = (member['member_name'] ?? '').toString().trim().toLowerCase();
    if (name.isNotEmpty) {
      return 'name:$name';
    }

    final rawId = (member['id'] ?? '').toString().trim();
    return rawId.isNotEmpty ? 'row:$rawId' : 'row:${member.hashCode}';
  }

  Future<void> _upsertPendingRelativeCache(
    Map<String, dynamic> pendingRelative,
  ) async {
    final userId = SupabaseService.client.auth.currentUser?.id;
    if (userId == null) return;

    final prefs = await SharedPreferences.getInstance();
    final key = 'pending_relatives_$userId';
    final raw = prefs.getString(key);

    final existing = <Map<String, dynamic>>[];
    if (raw != null && raw.isNotEmpty) {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        for (final entry in decoded) {
          if (entry is Map) {
            existing.add(Map<String, dynamic>.from(entry));
          }
        }
      }
    }

    final normalized = Map<String, dynamic>.from(pendingRelative);
    final identityKey = _memberIdentityKey(normalized);
    final existingIndex = existing.indexWhere(
      (entry) => _memberIdentityKey(entry) == identityKey,
    );

    if (existingIndex == -1) {
      existing.insert(0, normalized);
    } else {
      existing[existingIndex] = {
        ...existing[existingIndex],
        ...normalized,
      };
    }

    await prefs.setString(key, jsonEncode(existing));
  }

  Future<void> _removePendingRelativeCache({
    String? id,
    String? memberUserId,
    String? memberName,
  }) async {
    final userId = SupabaseService.client.auth.currentUser?.id;
    if (userId == null) return;

    final prefs = await SharedPreferences.getInstance();
    final key = 'pending_relatives_$userId';
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return;

    final decoded = jsonDecode(raw);
    if (decoded is! List) return;

    final updated = <Map<String, dynamic>>[];
    var changed = false;

    final normalizedId = id?.trim() ?? '';
    final normalizedMemberUserId = memberUserId?.trim() ?? '';
    final normalizedMemberName = memberName?.trim().toLowerCase() ?? '';

    for (final entry in decoded) {
      if (entry is! Map) {
        changed = true;
        continue;
      }

      final pendingMember = Map<String, dynamic>.from(entry);
      final pendingId = pendingMember['id']?.toString().trim() ?? '';
      final pendingMemberUserId =
          pendingMember['member_user_id']?.toString().trim() ?? '';
      final pendingMemberName =
          pendingMember['member_name']?.toString().trim().toLowerCase() ?? '';

      final sameId =
          normalizedId.isNotEmpty && pendingId.isNotEmpty && pendingId == normalizedId;
      final sameMemberUserId =
          normalizedMemberUserId.isNotEmpty &&
          pendingMemberUserId.isNotEmpty &&
          pendingMemberUserId == normalizedMemberUserId;
      final sameMemberName =
          normalizedMemberName.isNotEmpty &&
          pendingMemberName.isNotEmpty &&
          pendingMemberName == normalizedMemberName;

      if (sameId || sameMemberUserId || sameMemberName) {
        changed = true;
        continue;
      }

      updated.add(pendingMember);
    }

    if (!changed) return;
    if (updated.isEmpty) {
      await prefs.remove(key);
    } else {
      await prefs.setString(key, jsonEncode(updated));
    }
  }

  HomeProvider? _tryReadHomeProvider(BuildContext context) {
    try {
      return Provider.of<HomeProvider>(context, listen: false);
    } catch (_) {
      return null;
    }
  }

  Future<void> _refreshHomeProviderAfterRemoval(
    BuildContext context, {
    required String id,
    String? memberUserId,
    String? memberName,
  }) async {
    final homeProvider = _tryReadHomeProvider(context);
    if (homeProvider == null) return;

    final normalizedName = (memberName ?? '').trim().toLowerCase();

    final nextMembers = homeProvider.familyMembers.where((member) {
      final sameId = member.id == id;
      final sameMemberUser =
          memberUserId != null &&
          memberUserId.isNotEmpty &&
          member.memberUserId == memberUserId;
      final sameName =
          normalizedName.isNotEmpty &&
          member.name.trim().toLowerCase() == normalizedName;
      return !sameId && !sameMemberUser && !sameName;
    }).toList();

    if (nextMembers.length != homeProvider.familyMembers.length) {
      homeProvider.setFamilyMembers(nextMembers);
    }

    try {
      await homeProvider.loadFamilyMembers();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Non-critical home family refresh failed: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    return ChangeNotifierProvider<RelativesProvider>.value(
      value: _relativesProvider,
      child: Consumer<RelativesProvider>(
        builder: (context, relativesProv, child) {
          final stableMembers = relativesProv.members.where((m) {
            final active =
                m['is_active'] == true || m['is_active']?.toString() == 'true';
            return _getHealthStatus(m) == 'stable' && active;
          }).toList();

          final stableIdentityKeys = stableMembers
              .map(_memberIdentityKey)
              .toSet();

          final attentionMembers = relativesProv.members.where((m) {
            if (_getHealthStatus(m) != 'pending') {
              return false;
            }

            // Do not show a member in Attention if the same member already
            // exists in Stable.
            return !stableIdentityKeys.contains(_memberIdentityKey(m));
          }).toList();

          final declinedMembers = relativesProv.members
              .where((m) => _getHealthStatus(m) == 'declined')
              .toList();

          return SafeArea(
            child: Scaffold(
              key: _scaffoldKey,
              drawer: const MenuDrawer(),
              backgroundColor: RelativesUi.screenBg,
              appBar: PreferredSize(
                preferredSize: Size.fromHeight(72.h),
                child: Builder(
                  builder: (ctx) => TopBar(
                    onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
                    onNotificationTap: () {
                      Navigator.of(ctx).push(
                        MaterialPageRoute(builder: (_) => NotificationScreen()),
                      );
                    },
                  ),
                ),
              ),
              body: SafeArea(
                child: relativesProv.loading
                    ? const Center(child: CircularProgressIndicator())
                    : RefreshIndicator(
                        color: AppColors.primary,
                        onRefresh: relativesProv.refresh,
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 92.h),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              RelativesLinkNewButton(
                                onTap: () =>
                                    _showAddRelativeDialogImageLike(context),
                              ),
                              SizedBox(height: 12.h),

                              if (attentionMembers.isNotEmpty) ...[
                                RelativesSectionHeader(
                                  leading: Icon(
                                    Icons.error_outline,
                                    size: 16.sp,
                                    color: RelativesUi.pending,
                                  ),
                                  title: AppStrings.needAttention.tr(),
                                ),
                                SizedBox(height: 12.h),
                                ...attentionMembers.map(_buildMemberCardSingle),
                                SizedBox(height: 18.h),
                              ],

                              if (stableMembers.isNotEmpty) ...[
                                RelativesSectionHeader(
                                  leading: Container(
                                    width: 10.w,
                                    height: 10.h,
                                    decoration: const BoxDecoration(
                                      color: RelativesUi.stable,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  title: AppStrings.stable.tr(),
                                ),
                                SizedBox(height: 12.h),
                                RelativesGroupCard(
                                  child: Column(
                                    children: [
                                      for (
                                        int i = 0;
                                        i < stableMembers.length;
                                        i++
                                      ) ...[
                                        _buildMemberRow(stableMembers[i]),
                                        if (i != stableMembers.length - 1)
                                          SizedBox(height: 18.h),
                                      ],
                                    ],
                                  ),
                                ),
                                SizedBox(height: 18.h),
                              ],

                              if (declinedMembers.isNotEmpty) ...[
                                RelativesSectionHeader(
                                  leading: Icon(
                                    Icons.block,
                                    size: 16.sp,
                                    color: RelativesUi.declined,
                                  ),
                                  title: AppStrings.declined.tr(),
                                ),
                                SizedBox(height: 12.h),
                                RelativesGroupCard(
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
                                          SizedBox(height: 18.h),
                                      ],
                                    ],
                                  ),
                                ),
                              ],

                              if (relativesProv.members.isEmpty) ...[
                                SizedBox(height: 36.h),
                                Center(
                                  child: Column(
                                    children: [
                                      Container(
                                        width: 84.w,
                                        height: 84.h,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            16.r,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(
                                                0.05,
                                              ),
                                              blurRadius: 16,
                                              offset: const Offset(0, 6),
                                            ),
                                          ],
                                        ),
                                        child: Center(
                                          child: SvgPicture.asset(
                                            AppImages.person,
                                            width: 48.w,
                                            height: 48.h,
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
                                        AppStrings.tapLinkNewRelativeToConnect
                                            .tr(),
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
              bottomNavigationBar: const AppBottomNavigation(currentIndex: 1),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMemberCardSingle(Map<String, dynamic> member) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      child: RelativesGroupCard(child: _buildMemberRow(member)),
    );
  }

  Widget _buildMemberRow(
    Map<String, dynamic> member, {
    bool isDeclined = false,
  }) {
    final name = (member['member_name'] ?? AppStrings.unknown.tr()).toString();
    final relationshipRaw = (member['relationship'] ?? AppStrings.family.tr())
        .toString();
    final relationship = _localizedRelationship(context, relationshipRaw);
    final lastActive = (member['updated_at'] ?? member['created_at'])
        ?.toString();
    final timeAgoText = _timeAgo(lastActive);

    final status = _getHealthStatus(member);
    final isPending = status == 'pending';
    final idStr = member['id']?.toString() ?? '';
    final canAccept =
        isPending &&
        (idStr.startsWith('pending_ag_') || idStr.startsWith('pending_notif_'));

    Future<void> accept() async {
      final requesterId = member['member_user_id']?.toString();
      final relationship = member['relationship']?.toString() ?? 'Other';
      final agId = idStr
          .replaceFirst('pending_ag_', '')
          .replaceFirst('pending_notif_', '');

      if (requesterId == null) return;

      final isNotif = idStr.startsWith('pending_notif_');
      final isAgreement = idStr.startsWith('pending_ag_');
      final nav = Navigator.of(context);

      try {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => const Center(child: CircularProgressIndicator()),
        );

        await context.read<NotificationViewModel>().directAcceptRequest(
          agreementId: isAgreement ? agId : null,
          requestId: isNotif ? agId : null,
          requesterId: requesterId,
          relationship: relationship,
          requesterName: member['member_name']?.toString() ?? 'Relative',
        );

        await _removePendingRelativeCache(
          id: idStr,
          memberUserId: requesterId,
          memberName: member['member_name']?.toString(),
        );

        if (!mounted) return;
        nav.pop();
        await _loadMembers();

        NotificationService.showSuccess(
          context,
          AppStrings.healthSharingAccepted.tr(),
        );
      } catch (e) {
        if (!mounted) return;
        nav.pop();
        NotificationService.showError(context, '${AppStrings.failed.tr()}: $e');
      }
    }

    return RelativesMemberRow(
      member: member,
      isDeclined: isDeclined,
      status: status,
      displayName: _getDisplayName(name),
      relationship: relationship,
      lastUpdatedText: timeAgoText.isEmpty
          ? AppStrings.lastUpdatedLabel.tr()
          : "${AppStrings.lastUpdatedLabel.tr()} $timeAgoText",
      initials: _getInitials(name),
      avatarUrl: (member['avatar_url'] ?? '').toString(),
      onAccept: canAccept ? accept : null,
      onDisconnect: () => _showDisconnectDialogImageLike(
        context,
        name,
        idStr,
        memberUserId: member['member_user_id']?.toString(),
      ),
    );
  }

  Future<void> _showAddRelativeDialogImageLike(BuildContext context) async {
    final relativesProvider = context.read<RelativesProvider>();

    try {
      await showDialog(
        context: context,
        barrierDismissible: true,
        builder: (dialogCtx) {
          return _AddRelativeDialogStateScope(
            builder:
                (
                  context,
                  formKey,
                  idController,
                  selectedRelationship,
                  showIdError,
                  showRelationshipError,
                  refreshDialog,
                  isSendingRequest,
                ) {
                  return ValueListenableBuilder<int>(
                    valueListenable: refreshDialog,
                    builder: (context, _, ___) {
                      final selectedRelationshipValue =
                          selectedRelationship.value;
                      final showIdErrorValue = showIdError.value;
                      final showRelationshipErrorValue =
                          showRelationshipError.value;
                      final normalizedAfiaId =
                          ValidationUtils.normalizeAfiaIdInput(
                            idController.text,
                          );
                      final idError = normalizedAfiaId.trim().isEmpty
                          ? AppStrings.pleaseEnterAfiaId.tr()
                          : null;
                      final relationshipError =
                          (selectedRelationshipValue ?? '').trim().isEmpty
                          ? AppStrings.selectRelationship.tr()
                          : null;
                      final enabled =
                          idError == null && relationshipError == null;

                      return Dialog(
                        backgroundColor: Colors.transparent,
                        insetPadding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: Form(
                          key: formKey,
                          child: Container(
                            width: double.infinity,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(26.r),
                            ),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxHeight:
                                    MediaQuery.of(context).size.height * 0.78,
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
                                            height: 40.h,
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFcdfbec),
                                              borderRadius:
                                                  BorderRadius.circular(12.r),
                                            ),
                                            child: Center(
                                              child: SvgPicture.asset(
                                                AppImages.twoperson,
                                                width: 22.w,
                                                height: 22.h,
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
                                            onTap: () =>
                                                Navigator.pop(dialogCtx),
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
                                      decoration: BoxDecoration(
                                        color: const Color(0xfffaf9f6),
                                        borderRadius: BorderRadius.only(
                                          bottomLeft: Radius.circular(26.r),
                                          bottomRight: Radius.circular(26.r),
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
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
                                              borderRadius:
                                                  BorderRadius.circular(14.r),
                                              border: Border.all(
                                                color: const Color(0xFFE8E8EE),
                                              ),
                                            ),
                                            child: TextFormField(
                                              controller: idController,
                                              keyboardType: TextInputType.text,
                                              textCapitalization:
                                                  TextCapitalization.characters,
                                              textInputAction:
                                                  TextInputAction.next,
                                              onTapOutside: (_) {
                                                FocusManager
                                                    .instance
                                                    .primaryFocus
                                                    ?.unfocus();
                                                showIdError.value = true;
                                                refreshDialog.value++;
                                              },
                                              inputFormatters: [
                                                FilteringTextInputFormatter.allow(
                                                  RegExp(r'[A-Za-z0-9]'),
                                                ),
                                                LengthLimitingTextInputFormatter(
                                                  8,
                                                ),
                                                UpperCaseTextFormatter(),
                                              ],
                                              onChanged: (_) {
                                                final normalized =
                                                    ValidationUtils.normalizeAfiaIdInput(
                                                      idController.text,
                                                    );
                                                if (normalized !=
                                                    idController.text) {
                                                  idController
                                                      .value = TextEditingValue(
                                                    text: normalized,
                                                    selection:
                                                        TextSelection.collapsed(
                                                          offset:
                                                              normalized.length,
                                                        ),
                                                  );
                                                }
                                                showIdError.value = false;
                                                refreshDialog.value++;
                                              },
                                              validator: (value) {
                                                if (value == null ||
                                                    value.trim().isEmpty) {
                                                  return AppStrings
                                                      .pleaseEnterAfiaId
                                                      .tr();
                                                }
                                                return null;
                                              },
                                              decoration: InputDecoration(
                                                prefixIcon: Icon(
                                                  Icons.search,
                                                  color: const Color(
                                                    0xFF8B91A1,
                                                  ),
                                                  size: 20.sp,
                                                ),
                                                hintText: AppStrings
                                                    .enterAfiaIdExactly
                                                    .tr(),
                                                hintStyle: TextStyle(
                                                  color: const Color(
                                                    0xFFA0A6B6,
                                                  ),
                                                  fontSize: 14.sp,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                                border: InputBorder.none,
                                                contentPadding:
                                                    EdgeInsets.symmetric(
                                                      horizontal: 14.w,
                                                      vertical: 14.h,
                                                    ),
                                              ),
                                            ),
                                          ),
                                          if (showIdErrorValue &&
                                              idError != null) ...[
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
                                              AppStrings.askRelativeForAfiaId
                                                  .tr(),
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
                                              borderRadius:
                                                  BorderRadius.circular(14.r),
                                              border: Border.all(
                                                color: const Color(0xFFE8E8EE),
                                              ),
                                            ),
                                            padding: EdgeInsets.symmetric(
                                              horizontal: 14.w,
                                            ),
                                            child: DropdownButtonHideUnderline(
                                              child: DropdownButton<String>(
                                                value:
                                                    selectedRelationshipValue,
                                                isExpanded: true,
                                                icon: const Icon(
                                                  Icons
                                                      .keyboard_arrow_down_rounded,
                                                ),
                                                hint: Text(
                                                  AppStrings.selectRelationship
                                                      .tr(),
                                                  style: TextStyle(
                                                    color: const Color(
                                                      0xFFA0A6B6,
                                                    ),
                                                    fontSize: 14.sp,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                ),
                                                items:
                                                    [
                                                          AppStrings.mother
                                                              .tr(),
                                                          AppStrings.father
                                                              .tr(),
                                                          AppStrings.sister
                                                              .tr(),
                                                          AppStrings.brother
                                                              .tr(),
                                                          AppStrings.spouse
                                                              .tr(),
                                                          AppStrings.child.tr(),
                                                          AppStrings.other.tr(),
                                                        ]
                                                        .map(
                                                          (label) =>
                                                              DropdownMenuItem(
                                                                value: label,
                                                                child: Text(
                                                                  label,
                                                                ),
                                                              ),
                                                        )
                                                        .toList(),
                                                onChanged: (v) {
                                                  selectedRelationship.value =
                                                      v;
                                                  showRelationshipError.value =
                                                      false;
                                                  refreshDialog.value++;
                                                },
                                              ),
                                            ),
                                          ),
                                          if (showRelationshipErrorValue &&
                                              relationshipError != null) ...[
                                            SizedBox(height: 6.h),
                                            Text(
                                              relationshipError,
                                              style: TextStyle(
                                                color: Colors.red,
                                                fontSize: 12.sp,
                                              ),
                                            ),
                                          ],
                                          SizedBox(height: 14.h),
                                          Container(
                                            width: double.infinity,
                                            padding: EdgeInsets.all(14.w),
                                            decoration: BoxDecoration(
                                              color: const Color(0xfff4f7fa),
                                              borderRadius:
                                                  BorderRadius.circular(14.r),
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
                                                    AppStrings
                                                        .relativeNotificationNote
                                                        .tr(),
                                                    softWrap: true,
                                                    style: TextStyle(
                                                      fontSize: 14.sp,
                                                      height: 1.35,
                                                      fontWeight:
                                                          FontWeight.w400,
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
                                                    color: const Color(
                                                      0xFFF1F2F6,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          16.r,
                                                        ),
                                                    border: Border.all(
                                                      color:
                                                          AppColors.borderLight,
                                                    ),
                                                  ),
                                                  child: TextButton(
                                                    onPressed: () =>
                                                        Navigator.pop(
                                                          dialogCtx,
                                                        ),
                                                    child: Text(
                                                      AppStrings.cancel.tr(),
                                                      style: TextStyle(
                                                        color: const Color(
                                                          0xFF6E7483,
                                                        ),
                                                        fontWeight:
                                                            FontWeight.w900,
                                                        fontSize: 14.sp,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              SizedBox(width: 12.w),
                                              Expanded(
                                                child: ValueListenableBuilder<bool>(
                                                  valueListenable:
                                                      isSendingRequest,
                                                  builder: (context, isSending, _) {
                                                    return RelativesGradientButton(
                                                      enabled: enabled,
                                                      isLoading: isSending,
                                                      text: AppStrings
                                                          .sendRequest
                                                          .tr(),
                                                      onPressed: () async {
                                                        isSendingRequest.value =
                                                            true;
                                                        try {
                                                          final normalizedAfiaId =
                                                              ValidationUtils.normalizeAfiaIdInput(
                                                                idController
                                                                    .text,
                                                              );
                                                          if (normalizedAfiaId
                                                              .trim()
                                                              .isEmpty) {
                                                            showIdError.value =
                                                                true;
                                                            refreshDialog
                                                                .value++;
                                                            return;
                                                          }

                                                          final selectedRelationshipText =
                                                              (selectedRelationshipValue ??
                                                                      '')
                                                                  .trim();
                                                          if (selectedRelationshipText
                                                              .isEmpty) {
                                                            showRelationshipError
                                                                    .value =
                                                                true;
                                                            refreshDialog
                                                                .value++;
                                                            return;
                                                          }

                                                          final afia =
                                                              normalizedAfiaId;
                                                          final relationship =
                                                              _normalizeRelationshipForStorage(
                                                                context,
                                                                selectedRelationshipText,
                                                              );

                                                          final user =
                                                              SupabaseService
                                                                  .client
                                                                  .auth
                                                                  .currentUser;
                                                          if (user == null) {
                                                            return;
                                                          }

                                                          Map<String, dynamic>?
                                                          target;
                                                          try {
                                                            var t = await SupabaseService
                                                                .client
                                                                .from(
                                                                  'profiles',
                                                                )
                                                                .select()
                                                                .eq(
                                                                  'afia_id',
                                                                  afia,
                                                                )
                                                                .maybeSingle();

                                                            t ??= await SupabaseService
                                                                .client
                                                                .from(
                                                                  'profiles',
                                                                )
                                                                .select()
                                                                .ilike(
                                                                  'afia_id',
                                                                  '%$afia%',
                                                                )
                                                                .maybeSingle();

                                                            t ??= await SupabaseService
                                                                .client
                                                                .from(
                                                                  'profiles',
                                                                )
                                                                .select()
                                                                .eq(
                                                                  'local_afia_id',
                                                                  afia,
                                                                )
                                                                .maybeSingle();

                                                            t ??= await SupabaseService
                                                                .client
                                                                .from(
                                                                  'profiles',
                                                                )
                                                                .select()
                                                                .eq(
                                                                  'afia_id',
                                                                  afia.toUpperCase(),
                                                                )
                                                                .maybeSingle();

                                                            if (t == null) {
                                                              final noDash = afia
                                                                  .replaceAll(
                                                                    '-',
                                                                    '',
                                                                  );
                                                              if (noDash
                                                                  .isNotEmpty) {
                                                                t = await SupabaseService
                                                                    .client
                                                                    .from(
                                                                      'profiles',
                                                                    )
                                                                    .select()
                                                                    .ilike(
                                                                      'afia_id',
                                                                      '%$noDash%',
                                                                    )
                                                                    .maybeSingle();
                                                              }
                                                            }

                                                            if (t
                                                                is Map<
                                                                  String,
                                                                  dynamic
                                                                >) {
                                                              target =
                                                                  Map<
                                                                    String,
                                                                    dynamic
                                                                  >.from(t);
                                                            }
                                                          } catch (e) {
                                                            if (kDebugMode) {
                                                              debugPrint(
                                                                'Error checking Afia ID: $e',
                                                              );
                                                            }
                                                          }

                                                          if (target == null) {
                                                            showIdError.value =
                                                                true;
                                                            refreshDialog
                                                                .value++;
                                                            NotificationService.showError(
                                                              context,
                                                              AppStrings
                                                                  .userNotFoundAfia
                                                                  .tr(),
                                                            );
                                                            return;
                                                          }

                                                          if (target['id'] == user.id) {
                                                            NotificationService.showError(
                                                              context,
                                                              AppStrings.cannotRequestSelf.tr(),
                                                            );
                                                            return;
                                                          }

                                                          final tempId =
                                                              'temp_${DateTime.now().millisecondsSinceEpoch}';

                                                          final targetName =
                                                              target['full_name']
                                                                          ?.toString()
                                                                          .trim()
                                                                          .isNotEmpty ==
                                                                      true
                                                                ? target['full_name']
                                                                        .toString()
                                                                        .trim()
                                                                  : afia;
                                                          final targetAvatar =
                                                              target['avatar_url']
                                                                  ?.toString() ??
                                                              target['avatarUrl']
                                                                  ?.toString() ??
                                                              target['profile_image']
                                                                  ?.toString() ??
                                                              target['photo_url']
                                                                  ?.toString();

                                                          final tempRow = <String, dynamic>{
                                                            'id': tempId,
                                                            'user_id': user.id,
                                                            'member_user_id':
                                                              target['id']
                                                                    ?.toString(),
                                                            'member_name':
                                                                targetName,
                                                            'relationship':
                                                                relationship,
                                                            'health_status':
                                                                'pending',
                                                            'is_active': false,
                                                            'created_at':
                                                                DateTime.now()
                                                                    .toIso8601String(),
                                                            'updated_at':
                                                                DateTime.now()
                                                                    .toIso8601String(),
                                                            if (targetAvatar !=
                                                                    null &&
                                                                targetAvatar
                                                                    .trim()
                                                                    .isNotEmpty)
                                                              'avatar_url':
                                                                  targetAvatar
                                                                      .trim(),
                                                          };

                                                          final targetUserId =
                                                              tempRow['member_user_id']
                                                                      ?.toString() ??
                                                              '';
                                                          final homeProvider =
                                                              _tryReadHomeProvider(
                                                                context,
                                                              );

                                                          if (!mounted) {
                                                            return;
                                                          }
                                                          relativesProvider
                                                              .insertTemp(
                                                                Map<
                                                                  String,
                                                                  dynamic
                                                                >.from(tempRow),
                                                              );

                                                          await _upsertPendingRelativeCache(
                                                            tempRow,
                                                          );

                                                          if (homeProvider !=
                                                                  null &&
                                                              targetUserId
                                                                  .isNotEmpty) {
                                                            final existsInHome =
                                                                homeProvider
                                                                    .familyMembers
                                                                    .any(
                                                                      (member) =>
                                                                          member.memberUserId ==
                                                                          targetUserId,
                                                                    );

                                                            if (!existsInHome) {
                                                              final pendingMember =
                                                                  FamilyMember(
                                                                    id: tempId,
                                                                    name:
                                                                        targetName,
                                                                    relationship:
                                                                        relationship,
                                                                    status:
                                                                        HealthStatus
                                                                            .pending,
                                                                    avatarUrl:
                                                                        targetAvatar,
                                                                    isActive:
                                                                        false,
                                                                    memberUserId:
                                                                        targetUserId,
                                                                  );

                                                              homeProvider
                                                                  .setFamilyMembers([
                                                                    pendingMember,
                                                                    ...homeProvider
                                                                        .familyMembers,
                                                                  ]);
                                                            }
                                                          }

                                                          try {
                                                            // Use the proper health sharing request flow
                                                            final homeRepository = HomeRepository();
                                                            await homeRepository.sendHealthSharingRequest(
                                                              targetUserId:
                                                                  targetUserId,
                                                              relationship: relationship,
                                                              afiaId: afia,
                                                              targetFullName: targetName,
                                                              targetAvatarUrl:
                                                                  targetAvatar,
                                                            );

                                                            await relativesProvider.refresh();

                                                            if (homeProvider !=
                                                                null) {
                                                              await homeProvider
                                                                  .loadFamilyMembers();
                                                            }

                                                            if (!mounted) {
                                                              return;
                                                            }

                                                            if (Navigator.of(
                                                              dialogCtx,
                                                            ).canPop()) {
                                                              Navigator.of(
                                                                dialogCtx,
                                                              ).pop();
                                                            }

                                                            NotificationService.showSuccess(
                                                              context,
                                                              AppStrings
                                                                  .requestSent
                                                                  .tr(),
                                                            );
                                                          } catch (e) {
                                                            await _removePendingRelativeCache(
                                                              id: tempId,
                                                              memberUserId:
                                                                target['id']
                                                                      ?.toString(),
                                                              memberName:
                                                                  targetName,
                                                            );

                                                            relativesProvider
                                                                .removeWhere(
                                                                  (member) =>
                                                                      member['id']
                                                                          ?.toString() ==
                                                                      tempId,
                                                                );

                                                            if (homeProvider !=
                                                                null) {
                                                              final updatedHomeMembers =
                                                                  homeProvider
                                                                      .familyMembers
                                                                      .where(
                                                                        (member) =>
                                                                            member.id !=
                                                                            tempId,
                                                                      )
                                                                      .toList();
                                                              if (updatedHomeMembers
                                                                      .length !=
                                                                  homeProvider
                                                                      .familyMembers
                                                                      .length) {
                                                                homeProvider
                                                                    .setFamilyMembers(
                                                                      updatedHomeMembers,
                                                                    );
                                                              }
                                                            }

                                                            if (!mounted) {
                                                              return;
                                                            }
                                                            NotificationService.showError(
                                                              context,
                                                              '${AppStrings.failed.tr()}: $e',
                                                            );
                                                          }
                                                        } finally {
                                                          isSendingRequest
                                                                  .value =
                                                              false;
                                                        }
                                                      },
                                                    );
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
        },
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error showing add relative dialog: $e');
      }
    }
  }

  Future<void> _showDisconnectDialogImageLike(
    BuildContext context,
    String name,
    String id, {
    String? memberUserId,
  }) async {
    final relativesProvider = _relativesProvider;
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        var isDisconnecting = false;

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
                      height: 64.h,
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
                    Builder(
                      builder: (_) {
                        final confirmationText = AppStrings
                            .disconnectConfirmation
                            .tr(namedArgs: {'name': name});
                        final highlightedName = name.trim();
                        final nameIndex = highlightedName.isEmpty
                            ? -1
                            : confirmationText.indexOf(highlightedName);

                        final baseStyle = TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w400,

                          color: const Color(0xFF1C1D22),
                        );

                        if (nameIndex < 0) {
                          return Text(
                            confirmationText,
                            textAlign: TextAlign.center,
                            style: baseStyle,
                          );
                        }

                        final beforeText = confirmationText.substring(
                          0,
                          nameIndex,
                        );
                        final afterText = confirmationText.substring(
                          nameIndex + highlightedName.length,
                        );

                        return Text.rich(
                          TextSpan(
                            style: baseStyle,
                            children: [
                              TextSpan(text: beforeText),
                              TextSpan(
                                text: highlightedName,
                                style: baseStyle.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              TextSpan(text: afterText),
                            ],
                          ),
                          textAlign: TextAlign.center,
                        );
                      },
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
                              onPressed: isDisconnecting
                                  ? null
                                  : () => Navigator.pop(ctx),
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
                                          await FamilySharedPrefsCacheHelper
                                              .clearAllPendingRelativesCache();

                                          if (mounted) {
                                            relativesProvider.removeWhere(
                                              (m) =>
                                                  m['id']?.toString() == id ||
                                                  (memberUserId != null &&
                                                      memberUserId.isNotEmpty &&
                                                      m['member_user_id']
                                                              ?.toString() ==
                                                          memberUserId),
                                            );

                                            await _refreshHomeProviderAfterRemoval(
                                              context,
                                              id: id,
                                              memberUserId: memberUserId,
                                              memberName: name,
                                            );
                                          }

                                          Navigator.pop(ctx);
                                          return;
                                        }

                                        if (user == null) {
                                          Navigator.pop(ctx);
                                          return;
                                        }

                                        if (memberUserId != null &&
                                            memberUserId.isNotEmpty) {
                                          await SupabaseService.client
                                              .from('family_members')
                                              .delete()
                                              .eq('user_id', user.id)
                                              .eq('member_user_id', memberUserId);
                                        } else {
                                          await SupabaseService.client
                                              .from('family_members')
                                              .delete()
                                              .eq('id', id)
                                              .eq('user_id', user.id);
                                        }

                                        if (memberUserId != null &&
                                            memberUserId.isNotEmpty) {
                                          try {
                                            await SupabaseService.client
                                                .from('family_members')
                                                .delete()
                                                .eq('user_id', memberUserId)
                                                .eq('member_user_id', user.id);
                                          } catch (_) {}

                                          try {
                                            final myProfile =
                                                await SupabaseService.getProfile();
                                            final disconnectorName =
                                                myProfile?['full_name']
                                                    ?.toString() ??
                                                myProfile?['name']
                                                    ?.toString() ??
                                                myProfile?['display_name']
                                                    ?.toString() ??
                                                user.email ??
                                                'Relative';

                                            await SupabaseService.client
                                                .from('notifications')
                                                .insert({
                                                  'user_id': memberUserId,
                                                  'title': AppStrings
                                                      .requestDisconnected
                                                      .tr(),
                                                  'body':
                                                      '$disconnectorName ${AppStrings.disconnectedYou.tr()}',
                                                  'is_read': false,
                                                  'type':
                                                      'healthSharingDisconnected',
                                                  'data': {
                                                    'memberId': user.id,
                                                    'memberName':
                                                        disconnectorName,
                                                    'disconnectorId': user.id,
                                                    'disconnectorName':
                                                        disconnectorName,
                                                  },
                                                });
                                          } catch (_) {}

                                          try {
                                            await SupabaseService.client
                                                .from('user_agreements')
                                                .delete()
                                                .match({
                                                  'user_id': user.id,
                                                  'requester_id': memberUserId,
                                                });
                                          } catch (_) {}
                                          try {
                                            await SupabaseService.client
                                                .from('user_agreements')
                                                .delete()
                                                .match({
                                                  'user_id': memberUserId,
                                                  'requester_id': user.id,
                                                });
                                          } catch (_) {}

                                          try {
                                            final mine = await SupabaseService
                                                .client
                                                .from('notifications')
                                                .select('id,data')
                                                .eq('user_id', user.id)
                                                .inFilter('type', [
                                                  'healthSharingRequest',
                                                  'healthSharingAccepted',
                                                  'healthSharingDeclined',
                                                ]);

                                            for (final n
                                                in List<
                                                  Map<String, dynamic>
                                                >.from(mine)) {
                                              final data = n['data'] is Map
                                                  ? Map<String, dynamic>.from(
                                                      n['data'],
                                                    )
                                                  : <String, dynamic>{};
                                              final requesterId =
                                                  data['requesterId']
                                                      ?.toString();
                                              final acceptorId =
                                                  data['acceptorId']
                                                      ?.toString();
                                              final memberId = data['memberId']
                                                  ?.toString();

                                              final isRelated =
                                                  requesterId == memberUserId ||
                                                  acceptorId == memberUserId ||
                                                  memberId == memberUserId;

                                              if (!isRelated) continue;

                                              try {
                                                await SupabaseService.client
                                                    .from('notifications')
                                                    .delete()
                                                    .eq('id', n['id']);
                                              } catch (_) {}
                                            }
                                          } catch (_) {}
                                        }

                                        await FamilySharedPrefsCacheHelper
                                            .clearAllPendingRelativesCache();

                                        if (mounted) {
                                          relativesProvider.removeWhere(
                                            (m) =>
                                                m['id']?.toString() == id ||
                                                (memberUserId != null &&
                                                    memberUserId.isNotEmpty &&
                                                    m['member_user_id']
                                                            ?.toString() ==
                                                        memberUserId),
                                          );
                                        }

                                        if (mounted) {
                                          try {
                                            await _loadMembers();
                                          } catch (e) {
                                            if (kDebugMode) {
                                              debugPrint(
                                                'Non-critical relatives refresh failed after disconnect: $e',
                                              );
                                            }
                                          }

                                          await _refreshHomeProviderAfterRemoval(
                                            context,
                                            id: id,
                                            memberUserId: memberUserId,
                                            memberName: name,
                                          );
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
                                      height: 20.h,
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

class _AddRelativeDialogStateScope extends StatefulWidget {
  const _AddRelativeDialogStateScope({required this.builder});

  final Widget Function(
    BuildContext context,
    GlobalKey<FormState> formKey,
    TextEditingController idController,
    ValueNotifier<String?> selectedRelationship,
    ValueNotifier<bool> showIdError,
    ValueNotifier<bool> showRelationshipError,
    ValueNotifier<int> refreshDialog,
    ValueNotifier<bool> isSendingRequest,
  )
  builder;

  @override
  State<_AddRelativeDialogStateScope> createState() =>
      _AddRelativeDialogStateScopeState();
}

class _AddRelativeDialogStateScopeState
    extends State<_AddRelativeDialogStateScope> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _idController;
  late final ValueNotifier<String?> _selectedRelationship;
  late final ValueNotifier<bool> _showIdError;
  late final ValueNotifier<bool> _showRelationshipError;
  late final ValueNotifier<int> _refreshDialog;
  late final ValueNotifier<bool> _isSendingRequest;

  @override
  void initState() {
    super.initState();
    _idController = TextEditingController();
    _selectedRelationship = ValueNotifier<String?>(null);
    _showIdError = ValueNotifier<bool>(false);
    _showRelationshipError = ValueNotifier<bool>(false);
    _refreshDialog = ValueNotifier<int>(0);
    _isSendingRequest = ValueNotifier<bool>(false);
  }

  @override
  void dispose() {
    _selectedRelationship.dispose();
    _showIdError.dispose();
    _showRelationshipError.dispose();
    _refreshDialog.dispose();
    _isSendingRequest.dispose();
    _idController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(
      context,
      _formKey,
      _idController,
      _selectedRelationship,
      _showIdError,
      _showRelationshipError,
      _refreshDialog,
      _isSendingRequest,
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
