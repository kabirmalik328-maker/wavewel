import 'dart:async';
import 'dart:ui';
import 'package:afiawellness/core/services/supabase_service.dart';
import 'package:afiawellness/core/services/sahha_service.dart';
import 'package:afiawellness/core/utils/app_images.dart';
import 'package:afiawellness/features/home/model/family_member.dart';
import 'package:afiawellness/features/home/view/widgets/home_bottom_nav_bar.dart';
import 'package:afiawellness/features/home/view/widgets/top_bar.dart';
import 'package:afiawellness/features/menu/view/menu_drawer_screen.dart';
import 'package:afiawellness/features/home/viewmodel/home_provider.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:afiawellness/features/notifications/view/notification_screen.dart';
import 'package:afiawellness/features/notifications/viewmodel/notification_provider.dart';
import 'package:afiawellness/features/home/viewmodel/relatives_provider.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import '../../../core/services/notification_service.dart';
import 'package:afiawellness/features/home/view/home_screen.dart';
import 'package:afiawellness/features/profile/view/profile_screen.dart';
import 'package:afiawellness/features/exercise/view/exercise_screen.dart';

class RelativesScreen extends StatefulWidget {
  const RelativesScreen({super.key});

  @override
  State<RelativesScreen> createState() => _RelativesScreenState();
}

class _RelativesScreenState extends State<RelativesScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  List<Map<String, dynamic>> _members = [];
  bool _loading = true;
  String? _afiaId;
  String? _sahhaId;
  String? _sahhaCounts;
  bool _syncing = false;
  Timer? _refreshDebounce;
  StreamSubscription<dynamic>? _notifAcceptSub;

  @override
  void initState() {
    super.initState();
    _loadMembers();
    _loadProfileIds();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Attach only to accept events so sender UI updates when a
      // recipient accepts a sharing request, without enabling full
      // automatic refreshes that cause jank.
      try {
        final notifProv = Provider.of<NotificationProvider>(context, listen: false);
        _notifAcceptSub = notifProv.acceptStream.listen((_) {
          try {
            _loadMembers();
          } catch (_) {}
        });
      } catch (_) {}
    });
  }

  Future<void> _loadProfileIds() async {
    try {
      final profile = await SupabaseService.getProfile();
      final afia = profile?['afia_id']?.toString() ?? profile?['local_afia_id']?.toString();
      final sahha = profile?['sahha_profile_id']?.toString();
      if (mounted) {
        setState(() {
        _afiaId = afia;
        _sahhaId = sahha;
      });
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Failed to load profile ids: $e');
    }
  }

  Future<void> _syncSahha() async {
    setState(() => _syncing = true);
    try {
      // ensure Afia and Sahha profile exist and fetch recent data
      await SupabaseService.ensureAfiaId();
      await SupabaseService.ensureSahhaProfile();
      await _loadProfileIds();
      try {
        final counts = await SahhaService.getSahhaCounts();
        if (mounted) setState(() => _sahhaCounts = counts);
      } catch (e) {
        if (kDebugMode) debugPrint('Failed to get Sahha counts: $e');
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Sahha sync failed: $e');
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  @override
  void dispose() {
    try {
      final notifProv = Provider.of<NotificationProvider>(
        context,
        listen: false,
      );
      notifProv.removeListener(_onNotificationsChanged);
    } catch (_) {}
    try {
      final homeProv = Provider.of<HomeProvider>(
        context,
        listen: false,
      );
      homeProv.removeListener(_onNotificationsChanged);
    } catch (_) {}
    try {
      _notifAcceptSub?.cancel();
      _notifAcceptSub = null;
    } catch (_) {}
    super.dispose();
  }

  void _onNotificationsChanged() {
    // Auto-refresh disabled: do nothing when notifications change.
    return;
  }

  Future<void> _loadMembers() async {
    setState(() => _loading = true);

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
          
          
          .eq('is_active', true)
          .order('created_at', ascending: false);

      if (!mounted) return;

      final list = List<Map<String, dynamic>>.from(res);
      
      await Future.wait(list.map((m) async {
        try {
          final av = m['avatar_url'] ?? m['avatarUrl'] ?? m['profile_image'] ?? m['photo_url'];
          if (av != null && av.toString().trim().isNotEmpty) {
            final resolved = await SupabaseService.getPublicUrlForPath(av.toString());
            if (resolved != null && resolved.isNotEmpty) m['avatar_url'] = resolved;
          }
        } catch (e) {
          if (kDebugMode) debugPrint('Avatar resolve failed: $e');
        }
      }));
      try {
        final prefs = await SharedPreferences.getInstance();
        final key = 'pending_relatives_${user.id}';
        final raw = prefs.getString(key);
        if (raw != null && raw.isNotEmpty) {
          final decoded = jsonDecode(raw);
          if (decoded is List) {
            for (final p in decoded) {
              if (p is Map) {
                final exists = list.any((m) => (m['id'] ?? '') == (p['id'] ?? ''));
                if (!exists) list.insert(0, Map<String, dynamic>.from(p));
              }
            }
          }
        }
      } catch (e) {
        if (kDebugMode) debugPrint('Failed to merge pending relatives: $e');
      }
      try {
        final prev = jsonEncode(_members);
        final next = jsonEncode(list);
        if (prev != next) {
          if (mounted) setState(() => _members = list);
        }
      } catch (_) {
        if (mounted) setState(() => _members = list);
      }
        } catch (e, st) {
      if (kDebugMode) {
        debugPrint('Load error: $e');
        debugPrintStack(stackTrace: st);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  

  String _getInitials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return trimmed[0].toUpperCase();
  }

  String _getDisplayName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.length <= 10) return trimmed;
    return '${trimmed.substring(0, 1)}..';
  }

  String _timeAgo(String? date) {
    if (date == null) return '';
    final dt = DateTime.tryParse(date);
    if (dt == null) return '';
    final diff = DateTime.now().difference(dt);

    if (diff.inMinutes < 1) return "now";
    if (diff.inMinutes < 60) return "${diff.inMinutes}m ago";
    if (diff.inHours < 24) return "${diff.inHours}h ago";
    return "${diff.inDays}d ago";
  }

  String _getHealthStatus(Map<String, dynamic> member) {
    final score = member['health_score'] ?? member['healthScore'];
    if (score is num) {
      if (score >= 70) return AppStrings.stable.tr();
      return AppStrings.attention.tr();
    }

    final s = (member['health_status'] ?? AppStrings.stable.tr()).toString();
    if (s == 'warning' || s == 'critical') return AppStrings.attention.tr();
    return s;
  }

  

  @override
  Widget build(BuildContext context) {
    final stableMembers = _members
        .where((m) => _getHealthStatus(m) == AppStrings.stable.tr())
        .toList();
    final attentionMembers = _members
        .where((m) => _getHealthStatus(m) != AppStrings.stable.tr())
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
                // pull-to-refresh disabled: replace with no-op to prevent auto reload
                onRefresh: () async {},
                child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 92.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _linkNewRelativeButton(),
                        SizedBox(height: 12.h),
                        // _buildProfileInfo(), // Your IDs card commented out as requested
                        // SizedBox(height: 18.h),

                        if (attentionMembers.isNotEmpty) ...[
                          _sectionHeader(
                            leading: Icon(
                              Icons.error_outline,
                              size: 16.sp,
                              color: const Color(0xFFFF8A00),
                            ),
                            title: 'NEED ATTENTION',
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
                                  "No relatives linked yet",
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFF1C1D22),
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                Text(
                                  "Tap 'Link new relative' to connect\nwith family members",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    height: 1.35,
                                    color: const Color(0xFF8B91A1),
                                    fontWeight: FontWeight.w600,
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
                      MaterialPageRoute(
                        builder: (_) =>  ProfileScreen(),
                      ),
                    );
                  } else if (i == 2) {
                    Navigator.of(ctx).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => const ExerciseScreen(),
                      ),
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
                "Link new relative",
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

  Widget _buildProfileInfo() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0xFFF0F1F4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your IDs',
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w900,
              color: const Color(0xFF4B4F5C),
            ),
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Afia ID',
                      style: TextStyle(fontSize: 12.sp, color: const Color(0xFF8B91A1)),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      _afiaId ?? '-',
                      style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sahha ID',
                      style: TextStyle(fontSize: 12.sp, color: const Color(0xFF8B91A1)),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      _sahhaId ?? '-',
                      style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              ElevatedButton(
                onPressed: _syncing ? null : _syncSahha,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                ),
                child: _syncing
                    ? SizedBox(width: 16.w, height: 16.w, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text('Sync Sahha', style: TextStyle(fontWeight: FontWeight.w900)),
              ),
              SizedBox(width: 12.w),
              if (_sahhaCounts != null) Expanded(child: Text(_sahhaCounts!)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMemberCardSingle(Map<String, dynamic> member) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      child: _groupCard(child: _buildMemberRow(member)),
    );
  }

  Widget _buildMemberRow(Map<String, dynamic> member) {
    final name = (member['member_name'] ?? 'Unknown').toString();
    final relationship = (member['relationship'] ?? 'Family').toString();
    final lastActive = (member['updated_at'] ?? member['created_at'])
        ?.toString();

    final status = _getHealthStatus(member);
    final isStable = status == AppStrings.stable.tr();

    final avatarBg = isStable
        ? const Color(0xFFDDF6EB)
        : const Color(0xFFFBE8C9);
    final avatarText = isStable
        ? const Color(0xFF0B9B6B)
        : const Color(0xFFC77700);

    return Row(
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
                "Last\nupdated:\n${_timeAgo(lastActive)}",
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
        InkWell(
          onTap: () => _showDisconnectDialogImageLike(
            context,
            name,
            member['id'].toString(),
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
                  "Disconnect",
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
        idController.text.trim().isNotEmpty &&
        (selectedRelationship ?? '').trim().isNotEmpty;

    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            final enabled = isValid();

            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Form(
                key: formKey,
                child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F6F2),
                  borderRadius: BorderRadius.circular(26.r),
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(18.w, 16.h, 18.w, 18.h),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40.w,
                            height: 40.w,
                            decoration: BoxDecoration(
                              color: const Color(0xFFDDF6EB),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Center(
                              child: SvgPicture.asset(
                                AppImages.pers,
                                width: 22.sp,
                                height: 22.sp,
                                color: const Color(0xFF0B9B6B),
                              ),
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Text(
                              "Add Relative",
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

                      SizedBox(height: 14.h),
                      Container(height: 1, color: const Color(0xFFE9E7DF)),
                      SizedBox(height: 14.h),

                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Afia ID",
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
                          border: Border.all(color: const Color(0xFFE8E8EE)),
                        ),
                        child: TextFormField(
                          controller: idController,
                          keyboardType: TextInputType.text,
                          textCapitalization: TextCapitalization.characters,
                          textInputAction: TextInputAction.next,
                          onChanged: (_) => setDialogState(() {}),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter Afia ID';
                            }
                            if (value.trim().length < 3) {
                              return 'Afia ID must be at least 3 characters';
                            }
                            return null;
                          },
                          decoration: InputDecoration(
                            prefixIcon: Icon(
                              Icons.search,
                              color: const Color(0xFF8B91A1),
                              size: 20.sp,
                            ),
                              hintText: "Enter Afia ID exactly as shown (e.g., 1234567)",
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
                      SizedBox(height: 4.h),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Ask your relative for their unique Afia ID",
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: const Color(0xFF8B91A1),
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),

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
                          border: Border.all(color: const Color(0xFFE8E8EE)),
                        ),
                        padding: EdgeInsets.symmetric(horizontal: 14.w),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: selectedRelationship,
                            isExpanded: true,
                            icon: const Icon(Icons.keyboard_arrow_down_rounded),
                            hint: Text(
                              "Select relationship",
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
                              const DropdownMenuItem(
                                value: "Father",
                                child: Text("Father"),
                              ),
                              DropdownMenuItem(
                                value: AppStrings.sister.tr(),
                                child:  Text(AppStrings.sister.tr()),
                              ),
                              DropdownMenuItem(
                                value: AppStrings.brother.tr(),
                                child:  Text(AppStrings.brother.tr()),
                              ),
                              const DropdownMenuItem(
                                value: "Spouse",
                                child: Text("Spouse"),
                              ),
                              const DropdownMenuItem(
                                value: "Child",
                                child: Text("Child"),
                              ),
                              const DropdownMenuItem(
                                value: "Other",
                                child: Text("Other"),
                              ),
                            ],
                            onChanged: (v) =>
                                setDialogState(() => selectedRelationship = v),
                          ),
                        ),
                      ),

                      SizedBox(height: 14.h),

                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(14.w),
                        decoration: BoxDecoration(
                          color: AppColors.lightGreenBackground,
                          borderRadius: BorderRadius.circular(14.r),
                          border: Border.all(color: AppColors.statusGreenBorder),
                        ),
                        child: Column(
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Note:",
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primary,
                                    )),
                                SizedBox(width: 6.w),
                                Expanded(
                                  child: Text(
                                    "Your relative will receive a notification to accept or decline your request to view their health data.",
                                    softWrap: true,
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      height: 1.35,
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ),
                              ],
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
                                borderRadius: BorderRadius.circular(16.r),
                                border: Border.all(color: AppColors.borderLight),
                              ),
                              child: TextButton(
                                onPressed: () => Navigator.pop(dialogCtx),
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
                              text: "Send Request",
                              onPressed: () async {
                                final afia = idController.text.trim();
                                final relationship =
                                    (selectedRelationship ?? '').trim();
                                if (afia.isEmpty || relationship.isEmpty) {
                                  return;
                                }

                                final user =
                                    SupabaseService.client.auth.currentUser;
                                if (user == null) return;

                                
                                final tempId =
                                    'temp_${DateTime.now().millisecondsSinceEpoch}';
                                final tempRow = <String, dynamic>{
                                  'id': tempId,
                                  'user_id': user.id,
                                  'member_name': afia,
                                  'relationship': relationship,
                                  'health_status': 'pending',
                                  'is_active': true,
                                  'created_at': DateTime.now()
                                      .toIso8601String(),
                                  'updated_at': DateTime.now()
                                      .toIso8601String(),
                                };

                                Navigator.pop(dialogCtx);

                                if (!mounted) return;
                                setState(() => _members.insert(0, tempRow));

                                try {
                                  
                                    final afiaNormalized = afia.trim();
                                    Map<String, dynamic>? target;
                                    try {
                                      var t = await SupabaseService.client
                                          .from('profiles')
                                          .select()
                                          .eq('afia_id', afiaNormalized)
                                          .maybeSingle();
                                      t ??= await SupabaseService.client
                                            .from('profiles')
                                            .select()
                                            .ilike('afia_id', '%$afiaNormalized%')
                                            .maybeSingle();
                                      t ??= await SupabaseService.client
                                            .from('profiles')
                                            .select()
                                            .eq('local_afia_id', afiaNormalized)
                                            .maybeSingle();
                                      t ??= await SupabaseService.client
                                            .from('profiles')
                                            .select()
                                            .eq('afia_id', afiaNormalized.toUpperCase())
                                            .maybeSingle();
                                      if (t == null) {
                                        final noDash = afiaNormalized.replaceAll('-', '');
                                        if (noDash.isNotEmpty) {
                                          t = await SupabaseService.client
                                              .from('profiles')
                                              .select()
                                              .ilike('afia_id', '%$noDash%')
                                              .maybeSingle();
                                        }
                                      }
                                      if (t is Map<String, dynamic>) target = Map<String, dynamic>.from(t);
                                    } catch (e) {
                                      if (kDebugMode) debugPrint('Afia lookup attempts failed: $e');
                                    }

                                    if (target == null) {
                                      List<Map<String, dynamic>> candidates = [];
                                      try {
                                        final pattern = '%$afiaNormalized%';
                                        final res1 = await SupabaseService.client
                                            .from('profiles')
                                            .select('id,afia_id,local_afia_id,full_name')
                                            .ilike('afia_id', pattern)
                                            .limit(6);
                                        final res2 = await SupabaseService.client
                                            .from('profiles')
                                            .select('id,afia_id,local_afia_id,full_name')
                                            .ilike('local_afia_id', pattern)
                                            .limit(6);
                                        final rows = <dynamic>[];
                                        rows.addAll(res1);
                                        rows.addAll(res2);
                                        final seen = <String>{};
                                        for (final r in rows) {
                                          if (r is Map && r['id'] != null) {
                                            final idStr = r['id'].toString();
                                            if (!seen.contains(idStr)) {
                                              seen.add(idStr);
                                              candidates.add(Map<String, dynamic>.from(r));
                                            }
                                          }
                                        }
                                      } catch (e) {
                                        if (kDebugMode) debugPrint('Candidates lookup failed: $e');
                                      }

                                      if (mounted) {
                                        setState(() {
                                          _members.removeWhere((m) => m['id'] == tempId);
                                        });

                                        if (candidates.isNotEmpty) {
                                          showDialog(
                                            context: context,
                                            builder: (dctx) => AlertDialog(
                                              title: Text('Possible matches'),
                                              content: SizedBox(
                                                width: double.maxFinite,
                                                child: ListView(
                                                  shrinkWrap: true,
                                                  children: candidates.map((c) {
                                                    final afi = c['afia_id']?.toString() ?? c['local_afia_id']?.toString() ?? '';
                                                    final name = c['full_name']?.toString() ?? afi;
                                                    return ListTile(
                                                      title: Text(name),
                                                      subtitle: Text(
                                                        afi,
                                                        style: TextStyle(
                                                          fontSize: 14.sp,
                                                          fontWeight: FontWeight.w400,
                                                        ),
                                                      ),
                                                    );
                                                  }).toList(),
                                                ),
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed: () => Navigator.pop(dctx),
                                                  child: Text(AppStrings.cancel.tr()),
                                                ),
                                              ],
                                            ),
                                          );
                                        } else {
                                          NotificationService.show(context, AppStrings.userNotFoundAfia.tr());
                                        }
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
                                        NotificationService.show(context, AppStrings.cannotRequestSelf.tr());
                                      }
                                      return;
                                    }
                                    try {
                                      final existingNotif = await SupabaseService.client
                                          .from('notifications')
                                          .select()
                                          .eq('user_id', target['id'])
                                          .eq('type', 'healthSharingRequest')
                                          .filter('data->>requesterId', 'eq', user.id)
                                          .maybeSingle();
                                      if (existingNotif != null) {
                                        if (mounted) {
                                          setState(() {
                                            _members.removeWhere((m) => m['id'] == tempId);
                                          });
                                          NotificationService.show(context, AppStrings.requestAlreadySent.tr());
                                        }
                                        return;
                                      }
                                    } catch (e) {
                                    }
                                  
                                  final avatarUrl = target['avatar_url'] ?? target['avatarUrl'] ?? target['profile_image'] ?? target['photo_url'];
                                  final fullName = target['full_name'] ?? target['name'] ?? target['display_name'] ?? afia;
                                  String? resolvedAvatar;
                                  try {
                                    resolvedAvatar = await SupabaseService.getPublicUrlForPath(avatarUrl?.toString());
                                  } catch (e) {
                                    if (kDebugMode) debugPrint('Failed to resolve optimistic avatar: $e');
                                  }
                                  if (mounted) {
                                    setState(() {
                                      final idx = _members.indexWhere((m) => m['id'] == tempId);
                                      if (idx != -1) {
                                        _members[idx]['member_name'] = fullName;
                                        if (resolvedAvatar != null && resolvedAvatar.isNotEmpty) {
                                          _members[idx]['avatar_url'] = resolvedAvatar;
                                        } else if (avatarUrl != null) {
                                          _members[idx]['avatar_url'] = avatarUrl;
                                        }
                                      }
                                    });
                                  }

                                  
                                  final myProfile = await SupabaseService.getProfile();
                                  final requesterName = myProfile?['full_name'] ?? myProfile?['afia_id'] ?? user.email ?? 'Someone';
                                  final requesterAfia = myProfile?['afia_id'] ?? '';
                                  
                                  String? requesterAvatar;
                                  try {
                                    requesterAvatar = myProfile?['avatar_url'] ?? myProfile?['avatarUrl'] ?? myProfile?['photo_url'] ?? myProfile?['profile_image'];
                                    final resolved = await SupabaseService.getPublicUrlForPath(requesterAvatar?.toString());
                                    if (resolved != null && resolved.isNotEmpty) requesterAvatar = resolved;
                                  } catch (e) {
                                    if (kDebugMode) debugPrint('Failed to resolve requester avatar: $e');
                                  }

                                  final provider =
                                      Provider.of<NotificationProvider>(
                                        context,
                                        listen: false,
                                      );
                                  final notifId = DateTime.now().millisecondsSinceEpoch.toString();
                                  try {
                                    await SupabaseService.client.from('notifications').insert({
                                      'user_id': target['id'],
                                      'title': AppStrings.healthSharingRequest.tr(),
                                      'body': '$requesterName ${AppStrings.wantsToMonitorHealth.tr()}',
                                      'is_read': false,
                                      'type': 'healthSharingRequest',
                                      'data': {
                                        'requestId': notifId,
                                        'requesterId': user.id,
                                        'requesterAvatar': requesterAvatar,
                                        'requesterName': requesterName,
                                        'requesterAfiaId': requesterAfia,
                                        AppStrings.relationship.tr(): relationship,
                                      },
                                    });
                                  } catch (e) {
                                    if (kDebugMode) debugPrint('Failed to create server notification: $e');
                                  }
                                  try {
                                    final meId = user.id;
                                    bool updated = false;
                                    try {
                                      final updatedRes = await SupabaseService.client
                                          .from('family_members')
                                          .update({
                                            'member_name': fullName,
                                            'relationship': relationship,
                                            'avatar_url': resolvedAvatar ?? avatarUrl,
                                            'health_status': 'pending',
                                            'is_active': false,
                                          })
                                          .eq('user_id', meId)
                                          .eq('member_name', fullName)
                                          .select();
                                      if (updatedRes.isNotEmpty) updated = true;
                                    } catch (_) {}

                                    if (!updated) {
                                      try {
                                        await SupabaseService.client.from('family_members').insert({
                                          'user_id': meId,
                                          'member_name': fullName,
                                          'relationship': relationship,
                                          'avatar_url': resolvedAvatar ?? avatarUrl,
                                          'health_status': 'pending',
                                          'is_active': false,
                                        }).select();
                                      } catch (_) {}
                                    }
                                  } catch (e) {
                                    if (kDebugMode) debugPrint('Failed to insert/update sender family_members pending row: $e');
                                  }
                                  try {
                                    final prefs = await SharedPreferences.getInstance();
                                    final key = 'pending_relatives_${user.id}';
                                    final raw = prefs.getString(key);
                                    List pending = [];
                                    if (raw != null && raw.isNotEmpty) {
                                      final dec = jsonDecode(raw);
                                      if (dec is List) pending = dec;
                                    }
                                    final sentTemp = {
                                      'id': tempId,
                                      'member_name': fullName,
                                      'relationship': relationship,
                                      'avatar_url': resolvedAvatar ?? avatarUrl,
                                      'is_active': false,
                                      'health_status': 'warning',
                                      'created_at': DateTime.now().toIso8601String(),
                                    };
                                    final exists = pending.any((p) => p is Map && (p['id'] == tempId || p['member_name'] == fullName));
                                    if (!exists) {
                                      pending.insert(0, sentTemp);
                                      await prefs.setString(key, jsonEncode(pending));
                                      try {
                                        final relProv = Provider.of<RelativesProvider>(context, listen: false);
                                        relProv.insertTemp(Map<String, dynamic>.from(sentTemp));
                                      } catch (_) {}
                                      try {
                                        final homeProv = Provider.of<HomeProvider>(context, listen: false);
                                        final fam = FamilyMember.fromJson(sentTemp);
                                        homeProv.insertTempFamilyMember(fam);
                                      } catch (_) {}
                                    }
                                  } catch (_) {}
                                  
                                  await _loadMembers();

                                  if (mounted) {
                                    NotificationService.show(context, AppStrings.requestSent.tr());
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

                                  NotificationService.show(context, '${AppStrings.failedToSendRequest.tr()}: $e');
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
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
         gradient: LinearGradient(
          colors: [Color(0xFF27AE60), Color(0xFF2D9CDB)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7CC6E6).withOpacity(0.22),
            blurRadius: 16,
            offset: const Offset(0, 8),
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
    String id,
  ) async {
    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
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
                    size: 30,
                  ),
                ),
                          SizedBox(width: 12.w),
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
                          onPressed: () async {
                                try {
                                	final user = SupabaseService.client.auth.currentUser;
                                	if (id.toString().startsWith('temp_')) {
                                  try {
                                    final prefs = await SharedPreferences.getInstance();
                                    final key = 'pending_relatives_${user?.id}';
                                    final raw = prefs.getString(key);
                                    if (raw != null && raw.isNotEmpty) {
                                      try {
                                        final decoded = jsonDecode(raw);
                                        if (decoded is List) {
                                          decoded.removeWhere((p) {
                                            try {
                                              final pid = p is Map ? (p['id'] ?? '') : '';
                                              return pid == id || pid == id.toString();
                                            } catch (_) {
                                              return false;
                                            }
                                          });
                                          await prefs.setString(key, jsonEncode(decoded));
                                        }
                                      } catch (_) {}
                                    }
                                  } catch (_) {}
                                  if (mounted) {
                                    setState(() {
                                      _members.removeWhere((m) => m['id'] == id);
                                    });
                                  }
                                  Navigator.pop(ctx);
                                  return;
                                }
                                await SupabaseService.client
                                    .from('family_members')
                                    .delete()
                                    .eq('id', id)
                                    .eq('user_id', user!.id);

                                // Also attempt to remove reciprocal entry from the other user's family_members
                                try {
                                  final me = await SupabaseService.getProfile();
                                  final myName = (me?['full_name'] ?? me?['name'] ?? me?['display_name'] ?? '').toString();

                                  // Try to inspect the deleted row for hints about the other user's id
                                  try {
                                    final row = await SupabaseService.client
                                        .from('family_members')
                                        .select()
                                        .eq('id', id)
                                        .maybeSingle();
                                    if (row is Map<String, dynamic>) {
                                      final candidateIds = <String?>[
                                        row['member_user_id']?.toString(),
                                        row['member_id']?.toString(),
                                        row['profile_id']?.toString(),
                                      ];
                                      for (final cid in candidateIds) {
                                        if (cid != null && cid.isNotEmpty) {
                                          try {
                                            await SupabaseService.client
                                                .from('family_members')
                                                .delete()
                                                .eq('user_id', cid)
                                                .eq('member_name', myName);
                                          } catch (_) {}
                                        }
                                      }
                                    }
                                  } catch (_) {}

                                  // Fallback: try to find a profile matching the member name and delete any reciprocal rows
                                  try {
                                    final possible = await SupabaseService.client
                                        .from('profiles')
                                        .select('id,full_name,afia_id,local_afia_id')
                                        .ilike('full_name', name)
                                        .limit(1)
                                        .maybeSingle();
                                    if (possible is Map<String, dynamic> && possible['id'] != null) {
                                      final otherId = possible['id'].toString();
                                      await SupabaseService.client
                                          .from('family_members')
                                          .delete()
                                          .eq('user_id', otherId)
                                          .eq('member_name', myName);
                                    }
                                  } catch (_) {}
                                } catch (_) {}

                                if (!mounted) return;
                                Navigator.pop(ctx);
                                await _loadMembers();
                            } catch (e) {
                              if (!mounted) return;
                              Navigator.pop(ctx);
                              NotificationService.show(context, '${AppStrings.failedToDisconnect.tr()}: $e', backgroundColor: Colors.red);
                            }
                          },
                          child: Text(
                            "Disconnect",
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
  }
}

