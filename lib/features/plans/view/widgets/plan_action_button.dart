import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/utils/app_text_styles.dart';

class PlanActionButton extends StatelessWidget {
  final Color accent;
  final String text;
  final bool isCurrent;
  final bool isComingSoon;
  final VoidCallback onPressed;

  const PlanActionButton({
    super.key,
    required this.accent,
    required this.text,
    required this.isCurrent,
    required this.isComingSoon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = isCurrent || isComingSoon;

    final bg = isCurrent
        ? const Color(0xFFE5EAF0) // Active Now (grey)
        : (isComingSoon
            ? accent.withOpacity(0.45) // Coming soon tinted
            : accent);

    final fg = isCurrent ? const Color(0xFF607089) : Colors.white;

    return SizedBox(
      width: double.infinity,
      height: 50.h,
      child: ElevatedButton(
        onPressed: disabled ? null : onPressed,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: bg,
          disabledBackgroundColor: bg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14.r),
          ),
        ),
        child: Text(
          text,
          style: AppTextStyles.button.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 16.sp,
            fontFamily: AppTextStyles.fontFamily,
            color: fg,
          ),
        ),
      ),
    );
  }
}