import 'dart:ui';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/features/dashboard/view/relatives/view/widgets/relatives_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RelativesGradientButton extends StatelessWidget {
  final bool enabled;
  final bool isLoading;
  final String text;
  final VoidCallback onPressed;

  const RelativesGradientButton({
    super.key,
    required this.enabled,
    this.isLoading = false,
    required this.text,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        gradient: RelativesUi.primaryBtnGradient,
        boxShadow: [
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
                onPressed: (enabled && !isLoading) ? onPressed : null,
                child: Center(
                  child: isLoading
                      ? SizedBox(
                          width: 20.w,
                          height: 20.h,
                          child: const CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : FittedBox(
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
            if (!enabled && !isLoading)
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
}
