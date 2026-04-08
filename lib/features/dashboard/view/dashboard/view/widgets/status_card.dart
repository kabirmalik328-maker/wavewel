import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';

class StatusCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String? iconAsset;
  final Color backgroundColor;
  final Gradient? gradient;
  final Color? borderColor;
  final bool center;
  final TextStyle? titleStyle;
  final TextStyle? valueStyle;
  final TextStyle? descriptionStyle;
  final String title;
  final String value;
  final String description;

  const StatusCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.title,
    required this.value,
    required this.description,
    this.iconAsset,
    this.gradient,
    this.borderColor,
    this.center = false,
    this.titleStyle,
    this.valueStyle,
    this.descriptionStyle,
    String? score,
  });

  @override
  Widget build(BuildContext context) {
    final TextStyle resolvedTitleStyle =
        titleStyle ??
        AppTextStyles.statusTitle.copyWith(
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
          fontFamily: AppTextStyles.fontFamily,
        );

    final TextStyle resolvedValueStyle =
        valueStyle ??
        resolvedTitleStyle.copyWith(
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
          fontFamily: AppTextStyles.fontFamily,
        );

    final TextStyle effectiveValueStyle = resolvedValueStyle.copyWith(
      color: resolvedValueStyle.color ?? resolvedTitleStyle.color,
    );

    return OrientationBuilder(
      builder: (context, orientation) {
        return Container(
          height: 144.66.h,
          width: 400.88.w,
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            gradient: gradient,
            color: gradient == null ? AppColors.cardBackground : null,
            borderRadius: BorderRadius.circular(24.r),
            border: borderColor != null
                ? Border.all(color: borderColor!.withOpacity(0.5), width: 0.6)
                : null,
          ),
          child: Column(
            crossAxisAlignment: center
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: [
              Container(
                height: 35.98.h,
                width: 35.98.w,
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: iconAsset != null
                    ? SvgPicture.asset(
                        iconAsset!,
                        width: 20.w,
                        height: 20.h,
                        color: iconColor,
                      )
                    : Icon(icon, size: 20.sp, color: iconColor),
              ),
              SizedBox(height: 8.h),
              Wrap(
                spacing: 8.w,
                alignment: center ? WrapAlignment.center : WrapAlignment.start,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: center ? 260.w : 220.w,
                    ),
                    child: Text(
                      title,
                      style: resolvedTitleStyle,
                      textAlign: center ? TextAlign.center : TextAlign.start,
                    ),
                  ),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: center ? 200.w : 140.w,
                    ),
                    child: Text(
                      value,
                      style: effectiveValueStyle,
                      textAlign: center ? TextAlign.center : TextAlign.start,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 4.h),
              Text(
                description,
                style:
                    descriptionStyle ??
                    AppTextStyles.statusDescription.copyWith(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w400,
                      fontFamily: AppTextStyles.fontFamily,
                    ),
                textAlign: center ? TextAlign.center : TextAlign.start,
              ),
            ],
          ),
        );
      },
    );
  }
}