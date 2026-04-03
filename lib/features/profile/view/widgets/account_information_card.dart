import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/app_images.dart';
import 'package:afiawellness/core/utils/app_strings.dart';

String _capitalize(String text) {
  if (text.isEmpty) return text;
  final trimmed = text.trim();
  if (trimmed.isEmpty) return text;
  return '${trimmed[0].toUpperCase()}${trimmed.substring(1)}';
}

class AccountInformationCard extends StatelessWidget {
  final String afiaId;
  final String? sahhaId;
  final String name;
  final String memberSince;

  const AccountInformationCard({
    super.key,
    required this.afiaId,
    this.sahhaId,
    required this.name,
    required this.memberSince,
  });

  String _normalizeId(String value) {
    final cleaned = value.trim();
    if (cleaned.isEmpty) return cleaned;
    final normalized = cleaned.replaceFirst(
      RegExp(r'^(user[_:\-]*)', caseSensitive: false),
      '',
    );
    return normalized;
  }

  @override
  Widget build(BuildContext context) {
    final displayAfiaId = _normalizeId(afiaId);
    final displaySahhaId = sahhaId != null ? _normalizeId(sahhaId!) : null;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12.w),
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _capitalize(AppStrings.accountInformation.tr()),
            style: AppTextStyles.heading4.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),

          SizedBox(height: 14.h),

          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 14.h),
            decoration: BoxDecoration(
              color: AppColors.lightGreenBackground.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(
                color: AppColors.primaryGreen.withValues(alpha: 0.18),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.035),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.afiaId.tr(),
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        displayAfiaId,
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),

                Container(
                  width: 50.w,
                  height: 50.w,
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12.r),
                    gradient: LinearGradient(
                      colors: [AppColors.primaryGreen, AppColors.primaryBlue],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryGreen.withValues(alpha: 0.14),
                        blurRadius: 10,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      AppImages.logo,
                      width: 26.w,
                      height: 26.h,
                      colorFilter: const ColorFilter.mode(
                        Colors.white,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // SizedBox(height: 14.h),
          SizedBox(height: 12.h),
          _InfoTile(
            label: AppStrings.profileId.tr(),
            value: (displaySahhaId != null && displaySahhaId.isNotEmpty)
                ? displaySahhaId
                : AppStrings.notSet.tr(),
          ),
          SizedBox(height: 12.h),

          _InfoTile(label: AppStrings.name.tr(), value: name),
          SizedBox(height: 12.h),
          _InfoTile(label: AppStrings.memberSince.tr(), value: memberSince),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;

  const _InfoTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: AppColors.cardBorderGray.withValues(alpha: 0.9),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            value,
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
