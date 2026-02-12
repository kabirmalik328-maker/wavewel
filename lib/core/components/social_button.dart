import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../utils/app_colors.dart';
import '../utils/app_text_styles.dart';

class SocialButton extends StatelessWidget {
  final String text;
  final String icon;
  final VoidCallback onPressed;
  final Color backgroundColor;
  final bool isLoading;

  const SocialButton({
    super.key,
    required this.text,
    required this.icon,
    required this.onPressed,
    this.backgroundColor = AppColors.white,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 49.17.h,
      width: 166.47.w,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: backgroundColor == AppColors.white
              ? AppColors.socialButtonBorder
              : Colors.transparent,
          width: 0.6.w,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowColor,
            offset: Offset(0, 1.h),
            blurRadius: 2.r,
            spreadRadius: -1.r,
          ),
          BoxShadow(
            color: AppColors.shadowColor,
            offset: Offset(0, 1.h),
            blurRadius: 3.r,
            spreadRadius: 0,
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          shadowColor: Colors.transparent,
          elevation: 0,
          minimumSize: Size(double.infinity, 49.17.h), // match container height
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
        ),
        child: isLoading
            ? SizedBox(
                height: 24.h,
                width: 24.w,
                child: CircularProgressIndicator(
                  color: backgroundColor == AppColors.white
                      ? AppColors.textPrimary
                      : AppColors.white,
                  strokeWidth: 2.w,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min, // Prevent Row from expanding infinitely
                children: [
                  Image.asset(
                    icon,
                    height: 24.h,
                    width: 24.w,
                  ),
                  SizedBox(width: 12.w),
                  Flexible( // Allow text to wrap or shrink if needed
                    child: Text(
                      text,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: backgroundColor == AppColors.white
                            ? AppColors.textPrimary
                            : AppColors.white,
                      ),
                      overflow: TextOverflow.ellipsis, // Handle text overflow
                      maxLines: 1,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
