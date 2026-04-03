import 'dart:async';
import 'dart:convert';

import 'package:afiawellness/shared/services/supabase_service.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_images.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/core/utils/validation_utils.dart';
import 'package:afiawellness/features/dashboard/model/family_member.dart';
import 'package:afiawellness/features/dashboard/view/widgets/app_bottom_navigation.dart';
import 'package:afiawellness/features/dashboard/view/widgets/top_bar.dart';
import 'package:afiawellness/features/dashboard/viewmodel/home_provider.dart';
import 'package:afiawellness/features/dashboard/viewmodel/relatives_provider.dart';
import 'package:afiawellness/features/dashboard/view/menu_drawer_screen.dart';
import 'package:afiawellness/features/notifications/view/notification_screen.dart';
import '../../notifications/viewmodel/notification_viewmodel.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../shared/services/notification_service.dart';
import 'widgets/relatives/relatives_group_card.dart';
import 'widgets/relatives/relatives_gradient_button.dart';
import 'widgets/relatives/relatives_link_new_button.dart';
import 'widgets/relatives/relatives_member_row.dart';
import 'widgets/relatives/relatives_section_header.dart';
import 'widgets/relatives/relatives_ui.dart';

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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _relativesProvider.init();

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

  @override
  Widget build(BuildContext context) {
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
                                    height: 10.w,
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
                                          Divider(
                                            height: 18.h,
                                            color: RelativesUi.borderLight,
                                          ),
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
                                          Divider(
                                            height: 18.h,
                                            color: RelativesUi.borderLight,
                                          ),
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
    final relationship = (member['relationship'] ?? AppStrings.family.tr())
        .toString();
    final lastActive = (member['updated_at'] ?? member['created_at'])
        ?.toString();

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

        try {
          final prefs = await SharedPreferences.getInstance();
          final key =
              'pending_relatives_${SupabaseService.client.auth.currentUser?.id ?? ''}';
          final raw = prefs.getString(key);
          if (raw != null && raw.isNotEmpty) {
            final decoded = jsonDecode(raw);
            if (decoded is List) {
              decoded.removeWhere((p) {
                if (p is Map<String, dynamic>) {
                  return p['member_user_id']?.toString() == requesterId ||
                      p['id']?.toString() == idStr;
                }
                return false;
              });
              await prefs.setString(key, jsonEncode(decoded));
            }
          }
        } catch (_) {}

        if (!mounted) return;
        nav.pop();
        _loadMembers();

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
      lastUpdatedText:
          "${AppStrings.lastUpdatedLabel.tr()}\n${_timeAgo(lastActive)}",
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
    final homeProvider = context.read<HomeProvider>();
    final formKey = GlobalKey<FormState>();
    final idController = TextEditingController();
    final selectedRelationship = ValueNotifier<String?>(null);
    final showIdError = ValueNotifier<bool>(false);
    final refreshDialog = ValueNotifier<int>(0);
    final focusNode = FocusNode();

    focusNode.addListener(() {
      if (!focusNode.hasFocus) {
        showIdError.value = true;
      }
    });

    try {
      await showDialog(
        context: context,
        barrierDismissible: true,
        builder: (dialogCtx) {
          return ValueListenableBuilder<int>(
            valueListenable: refreshDialog,
            builder: (context, _, ___) {
              return ValueListenableBuilder<String?>(
                valueListenable: selectedRelationship,
                builder: (context, selectedRelationshipValue, _) {
                  return ValueListenableBuilder<bool>(
                    valueListenable: showIdError,
                    builder: (context, showIdErrorValue, __) {
                      final idError = ValidationUtils.validateAfiaId(
                        idController.text,
                      );
                      final enabled =
                          idError == null &&
                          (selectedRelationshipValue ?? '').trim().isNotEmpty;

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
                                            height: 40.w,
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFcdfbec),
                                              borderRadius:
                                                  BorderRadius.circular(12.r),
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
                                              focusNode: focusNode,
                                              controller: idController,
                                              keyboardType: TextInputType.text,
                                              textCapitalization:
                                                  TextCapitalization.characters,
                                              textInputAction:
                                                  TextInputAction.next,
                                              inputFormatters: [
                                                FilteringTextInputFormatter.allow(
                                                  RegExp(r'[A-Za-z0-9\-]'),
                                                ),
                                                UpperCaseTextFormatter(),
                                              ],
                                              onChanged: (_) {
                                                showIdError.value = false;
                                                refreshDialog.value++;
                                              },
                                              validator: ValidationUtils
                                                  .validateAfiaId,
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
                                                  refreshDialog.value++;
                                                },
                                              ),
                                            ),
                                          ),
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
                                                child: RelativesGradientButton(
                                                  enabled: enabled,
                                                  text: AppStrings.sendRequest
                                                      .tr(),
                                                  onPressed: () async {
                                                    final idError =
                                                        ValidationUtils.validateAfiaId(
                                                          idController.text,
                                                        );
                                                    if (idError != null) {
                                                      showIdError.value = true;
                                                      refreshDialog.value++;
                                                      return;
                                                    }

                                                    final afia = idController
                                                        .text
                                                        .trim();
                                                    final relationship =
                                                        (selectedRelationshipValue ??
                                                                '')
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
                                                    };

                                                    Navigator.pop(dialogCtx);

                                                    if (!mounted) return;
                                                    relativesProvider
                                                        .insertTemp(
                                                          Map<
                                                            String,
                                                            dynamic
                                                          >.from(tempRow),
                                                        );

                                                    try {
                                                      final afiaNormalized =
                                                          afia.trim();
                                                      Map<String, dynamic>?
                                                      target;

                                                      try {
                                                        var t =
                                                            await SupabaseService
                                                                .client
                                                                .from(
                                                                  'profiles',
                                                                )
                                                                .select()
                                                                .eq(
                                                                  'afia_id',
                                                                  afiaNormalized,
                                                                )
                                                                .maybeSingle();

                                                        t ??= await SupabaseService
                                                            .client
                                                            .from('profiles')
                                                            .select()
                                                            .ilike(
                                                              'afia_id',
                                                              '%$afiaNormalized%',
                                                            )
                                                            .maybeSingle();

                                                        t ??= await SupabaseService
                                                            .client
                                                            .from('profiles')
                                                            .select()
                                                            .eq(
                                                              'local_afia_id',
                                                              afiaNormalized,
                                                            )
                                                            .maybeSingle();

                                                        t ??= await SupabaseService
                                                            .client
                                                            .from('profiles')
                                                            .select()
                                                            .eq(
                                                              'afia_id',
                                                              afiaNormalized
                                                                  .toUpperCase(),
                                                            )
                                                            .maybeSingle();

                                                        if (t == null) {
                                                          final noDash =
                                                              afiaNormalized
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
                                                            'Afia lookup attempts failed: $e',
                                                          );
                                                        }
                                                      }

                                                      if (target == null) {
                                                        if (mounted) {
                                                          relativesProvider
                                                              .removeWhere(
                                                                (m) =>
                                                                    m['id'] ==
                                                                    tempId,
                                                              );
                                                          NotificationService.show(
                                                            context,
                                                            AppStrings
                                                                .userNotFoundAfia
                                                                .tr(),
                                                          );
                                                        }
                                                        return;
                                                      }

                                                      if (target['id'] ==
                                                          user.id) {
                                                        if (mounted) {
                                                          relativesProvider
                                                              .removeWhere(
                                                                (m) =>
                                                                    m['id'] ==
                                                                    tempId,
                                                              );
                                                          NotificationService.show(
                                                            context,
                                                            AppStrings
                                                                .cannotRequestSelf
                                                                .tr(),
                                                          );
                                                        }
                                                        return;
                                                      }

                                                      try {
                                                        final existingFamily =
                                                            await SupabaseService
                                                                .client
                                                                .from(
                                                                  'family_members',
                                                                )
                                                                .select()
                                                                .eq(
                                                                  'user_id',
                                                                  user.id,
                                                                )
                                                                .eq(
                                                                  'member_user_id',
                                                                  target['id'],
                                                                )
                                                                .maybeSingle();

                                                        if (existingFamily !=
                                                            null) {
                                                          if (mounted) {
                                                            relativesProvider
                                                                .removeWhere(
                                                                  (m) =>
                                                                      m['id'] ==
                                                                      tempId,
                                                                );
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
                                                            await SupabaseService
                                                                .client
                                                                .from(
                                                                  'notifications',
                                                                )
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

                                                        if (existingNotif !=
                                                            null) {
                                                          if (mounted) {
                                                            relativesProvider
                                                                .removeWhere(
                                                                  (m) =>
                                                                      m['id'] ==
                                                                      tempId,
                                                                );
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
                                                              avatarUrl
                                                                  ?.toString(),
                                                            );
                                                      } catch (e) {
                                                        if (kDebugMode) {
                                                          debugPrint(
                                                            'Failed to resolve optimistic avatar: $e',
                                                          );
                                                        }
                                                      }

                                                      if (mounted) {
                                                        relativesProvider.updateMemberById(
                                                          tempId,
                                                          (m) {
                                                            m['member_name'] =
                                                                fullName;
                                                            m['member_user_id'] =
                                                                target!['id'];
                                                            if (resolvedAvatar !=
                                                                    null &&
                                                                resolvedAvatar
                                                                    .isNotEmpty) {
                                                              m['avatar_url'] =
                                                                  resolvedAvatar;
                                                            } else if (avatarUrl !=
                                                                null) {
                                                              m['avatar_url'] =
                                                                  avatarUrl;
                                                            }
                                                          },
                                                        );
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
                                                              requesterAvatar
                                                                  ?.toString(),
                                                            );
                                                        if (resolved != null &&
                                                            resolved
                                                                .isNotEmpty) {
                                                          requesterAvatar =
                                                              resolved;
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
                                                      final agreementPayloadBase = {
                                                        'user_id': target['id'],
                                                        'requester_id': user.id,
                                                        'agreement_type':
                                                            'health_sharing_request',
                                                        'accepted': false,
                                                      };
                                                      final agreementPayload = {
                                                        ...agreementPayloadBase,
                                                        'requester_name':
                                                            requesterName,
                                                        'requester_afia_id':
                                                            myProfile?['afia_id']
                                                                ?.toString() ??
                                                            '',
                                                        'relationship':
                                                            relationship,
                                                      };

                                                      try {
                                                        await SupabaseService
                                                            .client
                                                            .from(
                                                              'user_agreements',
                                                            )
                                                            .insert(
                                                              agreementPayload,
                                                            );
                                                      } catch (e) {
                                                        final lower = e
                                                            .toString()
                                                            .toLowerCase();
                                                        final duplicateAgreement =
                                                            lower.contains(
                                                              '23505',
                                                            ) ||
                                                            lower.contains(
                                                              'duplicate key',
                                                            ) ||
                                                            lower.contains(
                                                              'unique_user_requester_pair',
                                                            );
                                                        final missingExtendedColumns =
                                                            lower.contains(
                                                              '42703',
                                                            ) ||
                                                            lower.contains(
                                                                  'column',
                                                                ) &&
                                                                (lower.contains(
                                                                      'requester_name',
                                                                    ) ||
                                                                    lower.contains(
                                                                      'requester_afia_id',
                                                                    ) ||
                                                                    lower.contains(
                                                                      'relationship',
                                                                    ));

                                                        if (duplicateAgreement) {
                                                          if (mounted) {
                                                            relativesProvider
                                                                .removeWhere(
                                                                  (m) =>
                                                                      m['id'] ==
                                                                      tempId,
                                                                );
                                                            NotificationService.show(
                                                              context,
                                                              AppStrings
                                                                  .requestAlreadySent
                                                                  .tr(),
                                                            );
                                                          }
                                                          return;
                                                        }

                                                        if (missingExtendedColumns) {
                                                          try {
                                                            await SupabaseService
                                                                .client
                                                                .from(
                                                                  'user_agreements',
                                                                )
                                                                .insert(
                                                                  agreementPayloadBase,
                                                                );
                                                          } catch (
                                                            fallbackError
                                                          ) {
                                                            final fallbackLower =
                                                                fallbackError
                                                                    .toString()
                                                                    .toLowerCase();
                                                            final duplicateFallback =
                                                                fallbackLower
                                                                    .contains(
                                                                      '23505',
                                                                    ) ||
                                                                fallbackLower
                                                                    .contains(
                                                                      'duplicate key',
                                                                    ) ||
                                                                fallbackLower
                                                                    .contains(
                                                                      'unique_user_requester_pair',
                                                                    );

                                                            if (duplicateFallback) {
                                                              if (mounted) {
                                                                relativesProvider
                                                                    .removeWhere(
                                                                      (m) =>
                                                                          m['id'] ==
                                                                          tempId,
                                                                    );
                                                                NotificationService.show(
                                                                  context,
                                                                  AppStrings
                                                                      .requestAlreadySent
                                                                      .tr(),
                                                                );
                                                              }
                                                              return;
                                                            }

                                                            rethrow;
                                                          }

                                                          // Fallback insert succeeded, continue with the flow.
                                                        } else {
                                                          rethrow;
                                                        }
                                                      }

                                                      try {
                                                        await SupabaseService
                                                            .client
                                                            .from(
                                                              'notifications',
                                                            )
                                                            .insert({
                                                              'user_id':
                                                                  target['id'],
                                                              'title': AppStrings
                                                                  .healthSharingRequest
                                                                  .tr(),
                                                              'body':
                                                                  '$requesterName ${AppStrings.wantsToMonitorHealth.tr()}',
                                                              'is_read': false,
                                                              'type':
                                                                  'healthSharingRequest',
                                                              'data': {
                                                                'requestId':
                                                                    notifId,
                                                                'requesterId':
                                                                    user.id,
                                                                'requesterName':
                                                                    requesterName,
                                                                'requesterAfiaId':
                                                                    myProfile?['afia_id']
                                                                        ?.toString() ??
                                                                    '',
                                                                'relationship':
                                                                    relationship,
                                                                'requesterAvatar':
                                                                    requesterAvatar,
                                                              },
                                                            });
                                                      } catch (e) {
                                                        if (kDebugMode) {
                                                          debugPrint(
                                                            'Notifications insert failed for request (agreement row exists): $e',
                                                          );
                                                        }

                                                        try {
                                                          await SupabaseService
                                                              .client
                                                              .from(
                                                                'notifications',
                                                              )
                                                              .update({
                                                                'title': AppStrings
                                                                    .healthSharingRequest
                                                                    .tr(),
                                                                'body':
                                                                    '$requesterName ${AppStrings.wantsToMonitorHealth.tr()}',
                                                                'is_read':
                                                                    false,
                                                                'data': {
                                                                  'requestId':
                                                                      notifId,
                                                                  'requesterId':
                                                                      user.id,
                                                                  'requesterName':
                                                                      requesterName,
                                                                  'requesterAfiaId':
                                                                      myProfile?['afia_id']
                                                                          ?.toString() ??
                                                                      '',
                                                                  'relationship':
                                                                      relationship,
                                                                  'requesterAvatar':
                                                                      requesterAvatar,
                                                                },
                                                                'updated_at':
                                                                    DateTime.now()
                                                                        .toIso8601String(),
                                                              })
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
                                                              );
                                                        } catch (_) {}
                                                      }

                                                      try {
                                                        await SupabaseService
                                                            .client
                                                            .from(
                                                              'family_members',
                                                            )
                                                            .upsert(
                                                              {
                                                                'user_id':
                                                                    user.id,
                                                                'member_user_id':
                                                                    target['id'],
                                                                'member_name':
                                                                    fullName,
                                                                'relationship':
                                                                    relationship,
                                                                'member_avatar_url':
                                                                    resolvedAvatar ??
                                                                    avatarUrl,
                                                                'health_status':
                                                                    'pending',
                                                                'is_active':
                                                                    false,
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

                                                      try {
                                                        final prefs =
                                                            await SharedPreferences.getInstance();
                                                        final key =
                                                            'pending_relatives_${user.id}';
                                                        final raw = prefs
                                                            .getString(key);
                                                        List pending = [];

                                                        if (raw != null &&
                                                            raw.isNotEmpty) {
                                                          final dec =
                                                              jsonDecode(raw);
                                                          if (dec is List) {
                                                            pending = dec;
                                                          }
                                                        }

                                                        final sentTemp = {
                                                          'id': tempId,
                                                          'member_user_id':
                                                              target['id'],
                                                          'member_name':
                                                              fullName,
                                                          'relationship':
                                                              relationship,
                                                          'member_avatar_url':
                                                              resolvedAvatar ??
                                                              avatarUrl,
                                                          'avatar_url':
                                                              resolvedAvatar ??
                                                              avatarUrl,
                                                          'is_active': false,
                                                          'health_status':
                                                              'pending',
                                                          'created_at':
                                                              DateTime.now()
                                                                  .toIso8601String(),
                                                          'updated_at':
                                                              DateTime.now()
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
                                                          pending.insert(
                                                            0,
                                                            sentTemp,
                                                          );
                                                          await prefs.setString(
                                                            key,
                                                            jsonEncode(pending),
                                                          );

                                                          try {
                                                            relativesProvider
                                                                .insertTemp(
                                                                  Map<
                                                                    String,
                                                                    dynamic
                                                                  >.from(
                                                                    sentTemp,
                                                                  ),
                                                                );
                                                          } catch (_) {}

                                                          try {
                                                            final fam =
                                                                FamilyMember.fromJson(
                                                                  sentTemp,
                                                                );
                                                            homeProvider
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
                                                          AppStrings.requestSent
                                                              .tr(),
                                                        );
                                                      }
                                                    } catch (e, st) {
                                                      if (kDebugMode) {
                                                        debugPrint(
                                                          'Request failed: $e',
                                                        );
                                                        debugPrintStack(
                                                          stackTrace: st,
                                                        );
                                                      }

                                                      if (!mounted) return;

                                                      relativesProvider
                                                          .removeWhere(
                                                            (m) =>
                                                                m['id'] ==
                                                                tempId,
                                                          );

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
            },
          );
        },
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error showing add relative dialog: $e');
      }
    } finally {
      selectedRelationship.dispose();
      showIdError.dispose();
      refreshDialog.dispose();
      focusNode.dispose();
      idController.dispose();
    }
  }

  Future<void> _showDisconnectDialogImageLike(
    BuildContext context,
    String name,
    String id, {
    String? memberUserId,
  }) async {
    final relativesProvider = _relativesProvider;
    final isDisconnecting = ValueNotifier<bool>(false);

    try {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) {
          return ValueListenableBuilder<bool>(
            valueListenable: isDisconnecting,
            builder: (ctx, isDisconnectingValue, child) {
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
                                onPressed: isDisconnectingValue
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
                                onPressed: isDisconnectingValue
                                    ? null
                                    : () async {
                                        isDisconnecting.value = true;
                                        try {
                                          final user = SupabaseService
                                              .client
                                              .auth
                                              .currentUser;

                                          if (id.toString().startsWith(
                                            'temp_',
                                          )) {
                                            try {
                                              final prefs =
                                                  await SharedPreferences.getInstance();
                                              final key =
                                                  'pending_relatives_${user?.id}';
                                              final raw = prefs.getString(key);
                                              if (raw != null &&
                                                  raw.isNotEmpty) {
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
                                              relativesProvider.removeWhere(
                                                (m) => m['id'] == id,
                                              );

                                              try {
                                                final homeProvider = context
                                                    .read<HomeProvider>();
                                                final nextMembers = homeProvider
                                                    .familyMembers
                                                    .where((m) {
                                                      final sameId = m.id == id;
                                                      final sameMemberUser =
                                                          memberUserId !=
                                                              null &&
                                                          memberUserId
                                                              .isNotEmpty &&
                                                          m.memberUserId ==
                                                              memberUserId;
                                                      return !sameId &&
                                                          !sameMemberUser;
                                                    })
                                                    .toList();

                                                if (nextMembers.length !=
                                                    homeProvider
                                                        .familyMembers
                                                        .length) {
                                                  homeProvider.setFamilyMembers(
                                                    nextMembers,
                                                  );
                                                }
                                              } catch (_) {}

                                              try {
                                                await context
                                                    .read<HomeProvider>()
                                                    .loadFamilyMembers();
                                              } catch (e) {
                                                if (kDebugMode) {
                                                  debugPrint(
                                                    'Non-critical home family refresh failed after temp disconnect: $e',
                                                  );
                                                }
                                              }
                                            }

                                            Navigator.pop(ctx);
                                            return;
                                          }

                                          if (user == null) {
                                            Navigator.pop(ctx);
                                            return;
                                          }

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
                                                  .eq(
                                                    'member_user_id',
                                                    user.id,
                                                  );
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
                                                    'requester_id':
                                                        memberUserId,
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
                                                final memberId =
                                                    data['memberId']
                                                        ?.toString();

                                                final isRelated =
                                                    requesterId ==
                                                        memberUserId ||
                                                    acceptorId ==
                                                        memberUserId ||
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
                                            relativesProvider.removeWhere(
                                              (m) => m['id'] == id,
                                            );

                                            try {
                                              final homeProvider = context
                                                  .read<HomeProvider>();
                                              final nextMembers = homeProvider
                                                  .familyMembers
                                                  .where((m) {
                                                    final sameId = m.id == id;
                                                    final sameMemberUser =
                                                        memberUserId != null &&
                                                        memberUserId
                                                            .isNotEmpty &&
                                                        m.memberUserId ==
                                                            memberUserId;
                                                    return !sameId &&
                                                        !sameMemberUser;
                                                  })
                                                  .toList();

                                              if (nextMembers.length !=
                                                  homeProvider
                                                      .familyMembers
                                                      .length) {
                                                homeProvider.setFamilyMembers(
                                                  nextMembers,
                                                );
                                              }
                                            } catch (_) {}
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

                                            try {
                                              await context
                                                  .read<HomeProvider>()
                                                  .loadFamilyMembers();
                                            } catch (e) {
                                              if (kDebugMode) {
                                                debugPrint(
                                                  'Non-critical home family refresh failed after disconnect: $e',
                                                );
                                              }
                                            }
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
                                child: isDisconnectingValue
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
    } finally {
      isDisconnecting.dispose();
    }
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
