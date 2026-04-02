import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';

class GradientButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isLoading;
  final Widget? icon;
  final bool iconTrailing;
  final LinearGradient? gradient;
  final List<BoxShadow>? boxShadow;

  const GradientButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.iconTrailing = false,
    this.gradient,
    this.boxShadow,
  });

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        return Container(
          width: double.infinity,
          height: 56.h,
          decoration: BoxDecoration(
            gradient: gradient ?? AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(12.r),
            boxShadow:
                boxShadow ??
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
                ],
          ),
          child: ElevatedButton(
            onPressed: isLoading ? null : onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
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
                          style: AppTextStyles.button,
                        ),
                      ),
                      if (iconTrailing && icon != null) ...[
                        SizedBox(width: 8.w),
                        icon!,
                      ],
                    ],
                  ),
          ),
        );
      },
    );
  }
}
