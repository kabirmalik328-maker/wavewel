import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/features/dashboard/view/relatives/view/widgets/relatives_ui.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RelativesMemberRow extends StatelessWidget {
  final Map<String, dynamic> member;
  final bool isDeclined;
  final String status; // 'stable' | 'pending' | 'declined'
  final String displayName;
  final String relationship;
  final String lastUpdatedText;
  final String initials;
  final String avatarUrl;

  final VoidCallback? onAccept;
  final VoidCallback onDisconnect;

  const RelativesMemberRow({
    super.key,
    required this.member,
    required this.isDeclined,
    required this.status,
    required this.displayName,
    required this.relationship,
    required this.lastUpdatedText,
    required this.initials,
    required this.avatarUrl,
    required this.onDisconnect,
    this.onAccept,
  });

  @override
  Widget build(BuildContext context) {
    final isStable = status == 'stable';
    final isPending = status == 'pending';

    final avatarBg = isDeclined
        ? RelativesUi.avatarDeclinedBg
        : isStable
        ? RelativesUi.avatarStableBg
        : RelativesUi.avatarPendingBg;

    final avatarText = isDeclined
        ? RelativesUi.avatarDeclinedText
        : isStable
        ? RelativesUi.avatarStableText
        : RelativesUi.avatarPendingText;

    final showAccept = onAccept != null && isPending;

    Widget buildAvatar() {
      return Container(
        width: 54.w,
        height: 54.h,
        decoration: BoxDecoration(
          color: avatarBg,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: avatarUrl.isNotEmpty
            ? ClipOval(
                child: Image.network(
                  avatarUrl,
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Center(
                    child: Text(
                      initials,
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w700,
                        color: avatarText,
                      ),
                    ),
                  ),
                ),
              )
            : Center(
                child: Text(
                  initials,
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w700,
                    color: avatarText,
                  ),
                ),
              ),
      );
    }

    Widget buildActionButton() {
      if (showAccept) {
        return InkWell(
          onTap: onAccept,
          borderRadius: BorderRadius.circular(22.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 9.h),
            decoration: BoxDecoration(
              color: RelativesUi.acceptBg,
              borderRadius: BorderRadius.circular(22.r),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.check_circle_outline,
                  size: 16.sp,
                  color: RelativesUi.acceptFg,
                ),
                SizedBox(width: 8.w),
                Flexible(
                  child: Text(
                    AppStrings.accept.tr(),
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w900,
                      color: RelativesUi.acceptFg,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }

      return InkWell(
        onTap: onDisconnect,
        borderRadius: BorderRadius.circular(22.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: RelativesUi.disconnectBg,
            borderRadius: BorderRadius.circular(22.r),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.link_off,
                size: 16.sp,
                color: RelativesUi.disconnectFg,
              ),
              SizedBox(width: 8.w),
              Flexible(
                child: Text(
                  isPending
                      ? AppStrings.cancel.tr()
                      : AppStrings.disconnect.tr(),
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: RelativesUi.disconnectFg,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    Widget buildDetails() {
      final normalizedRelationship = relationship.trim();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            text: TextSpan(
              style: TextStyle(
                fontSize: 15.sp,
                color: RelativesUi.titleText,
                fontWeight: FontWeight.w700,
              ),
              children: [
                TextSpan(text: displayName),
                if (normalizedRelationship.isNotEmpty)
                  TextSpan(
                    text: '  (${normalizedRelationship})',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: RelativesUi.nameMuted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: 7.h),
          Text(
            lastUpdatedText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              height: 1.2,
              fontSize: 13.sp,
              color: RelativesUi.bodyMuted,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        buildAvatar(),
        SizedBox(width: 14.w),
        Expanded(child: buildDetails()),
        SizedBox(width: 10.w),
        buildActionButton(),
      ],
    );
  }
}
