import 'package:afiawellness/shared/services/supabase_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';
import 'package:afiawellness/features/dashboard/view/relatives/model/family_member.dart';


class FamilyMemberCard extends StatefulWidget {
  final FamilyMember member;

  const FamilyMemberCard({super.key, required this.member});

  @override
  State<FamilyMemberCard> createState() => _FamilyMemberCardState();
}

class _FamilyMemberCardState extends State<FamilyMemberCard> {
  Future<String?>? _resolvedAvatar;

  @override
  void initState() {
    super.initState();
    _resolveAvatarIfNeeded();
  }

  void _resolveAvatarIfNeeded() {
    final av = widget.member.avatarUrl;
    if (av == null || av.trim().isEmpty) return;
    if (av.startsWith('http://') || av.startsWith('https://')) return;
    _resolvedAvatar = SupabaseService.getPublicUrlForPath(av);
  }

  @override
  Widget build(BuildContext context) {
    final member = widget.member;
    final Color statusColor = member.status == HealthStatus.stable
        ? AppColors.stableGreen
        : (member.status == HealthStatus.needsAttention ||
              member.status == HealthStatus.pending)
        ? (member.status == HealthStatus.pending
              ? AppColors.error
              : AppColors.needsAttentionOrange)
        : AppColors.error;

    Widget avatarWidget() {
      final av = member.avatarUrl;
      if (av != null &&
          av.trim().isNotEmpty &&
          (av.startsWith('http://') || av.startsWith('https://'))) {
        return ClipOval(
          child: Image.network(
            av,
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _initialWidget(member),
          ),
        );
      }

      if (_resolvedAvatar != null) {
        return FutureBuilder<String?>(
          future: _resolvedAvatar,
          builder: (context, snap) {
            if (snap.connectionState == ConnectionState.waiting) {
              return Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2.0,
                  color: AppColors.primaryGreen,
                ),
              );
            }
            final url = snap.data;
            if (url != null && url.isNotEmpty) {
              return ClipOval(
                child: Image.network(
                  url,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => _initialWidget(member),
                ),
              );
            }
            return _initialWidget(member);
          },
        );
      }

      return _initialWidget(member);
    }

    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 56.w,
              height: 56.h,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.familyCardGradientStart,
                    AppColors.familyCardGradientEnd,
                  ],
                ),
                shape: BoxShape.circle,
                border: Border.all(
                  color: member.status == HealthStatus.needsAttention
                      ? statusColor
                      : AppColors.white,
                  width: 2.w,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.10),
                    offset: Offset(0, 2.h),
                    blurRadius: 4.r,
                    spreadRadius: -2.r,
                  ),
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    offset: Offset(0, 6.h),
                    blurRadius: 6.r,
                    spreadRadius: -1.r,
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: avatarWidget(),
            ),
            Positioned(
              bottom: -2.h,
              right: -2.w,
              child: Container(
                width: 16.w,
                height: 16.h,
                decoration: BoxDecoration(
                  color: statusColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white, width: 2.w),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.10),
                      offset: Offset(0, 2.h),
                      blurRadius: 4.r,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        Text(member.relation, style: AppTextStyles.familyMemberName),
      ],
    );
  }

  Widget _initialWidget(FamilyMember member) {
    return Text(
      member.initial,
      style: AppTextStyles.heading3.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}