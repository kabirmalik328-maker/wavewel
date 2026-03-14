import 'package:afiawellness/features/home/controllers/relatives_controller.dart';
import 'package:afiawellness/features/home/model/family_member.dart';
import 'package:afiawellness/features/home/repository/home_repository.dart';
import 'package:afiawellness/features/home/viewmodel/relatives_viewmodel.dart';
import 'package:afiawellness/features/home/viewmodel/home_viewmodel.dart';
import 'package:afiawellness/features/home/view/widgets/home_bottom_nav_bar.dart';
import 'package:afiawellness/features/home/view/widgets/top_bar.dart';
import 'package:afiawellness/features/menu/view/menu_drawer_screen.dart';
import 'package:afiawellness/features/notifications/view/notification_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_strings.dart';
import 'package:dotted_border/dotted_border.dart';

class RelativesScreen extends StatelessWidget {
  const RelativesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => RelativesViewModel(repository: ctx.read<HomeRepository>()),
      child: const _RelativesScreenContent(),
    );
  }
}

class _RelativesScreenContent extends StatefulWidget {
  const _RelativesScreenContent();

  @override
  State<_RelativesScreenContent> createState() => _RelativesScreenContentState();
}

class _RelativesScreenContentState extends State<_RelativesScreenContent> {
  late RelativesController _controller;

  @override
  void initState() {
    super.initState();
    _controller = RelativesController(
      context: context,
      viewModel: context.read<RelativesViewModel>(),
      repository: context.read<HomeRepository>(),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.loadMembers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<RelativesViewModel>(
      builder: (context, viewModel, child) {
        return SafeArea(
          child: Scaffold(
            drawer: const MenuDrawer(),
            backgroundColor: const Color(0xFFF6F5F1),
            appBar: PreferredSize(
              preferredSize: Size.fromHeight(72.h),
              child: TopBar(
                onMenuTap: () => Scaffold.of(context).openDrawer(),
                onNotificationTap: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => NotificationScreen()));
                },
              ),
            ),
            body: viewModel.loading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: () => _controller.loadMembers(),
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(18.w, 18.h, 18.w, 92.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _linkNewRelativeButton(),
                          SizedBox(height: 12.h),
                          ...viewModel.members.map((member) => _buildMemberCard(context, member)).toList(),
                        ],
                      ),
                    ),
                  ),
            bottomNavigationBar: HomeBottomNavBar(provider: context.read<HomeViewModel>()),
          ),
        );
      },
    );
  }

  Widget _buildMemberCard(BuildContext context, FamilyMember member) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24.r,
            backgroundImage: member.avatarUrl != null ? NetworkImage(member.avatarUrl!) : null,
            child: member.avatarUrl == null ? Icon(Icons.person, size: 24.sp) : null,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.name,
                  style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w700),
                ),
                Text(
                  member.relationship,
                  style: TextStyle(fontSize: 14.sp, color: Colors.grey),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.link_off, color: Colors.red),
            onPressed: () => _controller.handleDisconnectMember(member.id, member.name),
          ),
        ],
      ),
    );
  }

  Widget _linkNewRelativeButton() {
    return InkWell(
      onTap: () => _showAddRelativeDialog(),
      child: DottedBorder(
        color: const Color(0xFF16B86B),
        strokeWidth: 1.5,
        dashPattern: const [6, 4],
        borderType: BorderType.RRect,
        radius: Radius.circular(20.r),
        child: Container(
          width: double.infinity,
          height: 58.h,
          decoration: BoxDecoration(
            color: const Color(0xFFF1FBF5),
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 32.w,
                height: 32.w,
                decoration: const BoxDecoration(
                  color: Color(0xFFE2F6EA),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.add,
                  size: 18.sp,
                  color: const Color(0xFF16B86B),
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                AppStrings.linkNewRelative.tr(),
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF16B86B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddRelativeDialog() {
    final idController = TextEditingController();
    String? selectedRelationship;

    showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final enabled = idController.text.trim().isNotEmpty && selectedRelationship != null;
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Container(
                padding: EdgeInsets.all(20.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28.r),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(AppStrings.linkNewRelative.tr(), style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w800)),
                    SizedBox(height: 20.h),
                    TextField(
                      controller: idController,
                      decoration: InputDecoration(hintText: AppStrings.pleaseEnterAfiaId.tr()),
                      onChanged: (_) => setDialogState(() {}),
                    ),
                    SizedBox(height: 16.h),
                    DropdownButtonFormField<String>(
                      value: selectedRelationship,
                      isExpanded: true,
                      decoration: InputDecoration(
                        hintText: AppStrings.relationship.tr(),
                      ),
                      items: [
                        AppStrings.mother.tr(),
                        AppStrings.father.tr(),
                        AppStrings.sister.tr(),
                        AppStrings.brother.tr(),
                        AppStrings.spouse.tr(),
                        AppStrings.child.tr(),
                        AppStrings.other.tr(),
                      ].map((rel) => DropdownMenuItem(value: rel, child: Text(rel))).toList(),
                      onChanged: (val) => setDialogState(() => selectedRelationship = val),
                    ),
                    SizedBox(height: 24.h),
                    _gradientButton(
                      enabled: enabled,
                      text: AppStrings.sendRequest.tr(),
                      onPressed: () async {
                        Navigator.pop(dialogCtx);
                        await _controller.handleAddRelative(idController.text.trim(), selectedRelationship!);
                      },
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
            color: const Color(0xFF7CC6E6).withOpacity(0.22),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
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
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  text,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 14.sp,
                  ),
                ),
                SizedBox(width: 10.w),
                Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18.sp),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

