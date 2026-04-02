import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';

class AfiaButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isLoading;
  final Widget? icon;
  final bool iconTrailing;
  final LinearGradient? gradient;
  final List<BoxShadow>? boxShadow;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final bool isEnabled;

  const AfiaButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.iconTrailing = false,
    this.gradient,
    this.boxShadow,
    this.width,
    this.height,
    this.borderRadius,
    this.isEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: isEnabled ? 1.0 : 0.6,
      child: Container(
        width: width ?? double.infinity,
        height: height ?? 56.h,
        decoration: BoxDecoration(
          gradient: isEnabled ? (gradient ?? AppColors.primaryGradient) : null,
          color: isEnabled ? null : AppColors.backgroundLight,
          borderRadius: borderRadius ?? BorderRadius.circular(12.r),
          boxShadow: isEnabled
              ? (boxShadow ??
                    [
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
                    ])
              : null,
        ),
        child: ElevatedButton(
          onPressed: (isLoading || !isEnabled) ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: borderRadius ?? BorderRadius.circular(12.r),
            ),
          ),
          child: isLoading
              ? SizedBox(
                  height: 24.h,
                  width: 24.w,
                  child: CircularProgressIndicator(
                    color: AppColors.white,
                    strokeWidth: 2.w,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (!iconTrailing && icon != null) ...[
                      icon!,
                      SizedBox(width: 8.w),
                    ],
                    Flexible(
                      child: Text(
                        text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.button.copyWith(
                          color: isEnabled
                              ? AppColors.white
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                    if (iconTrailing && icon != null) ...[
                      SizedBox(width: 8.w),
                      icon!,
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}
