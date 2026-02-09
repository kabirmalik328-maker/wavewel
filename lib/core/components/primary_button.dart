import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';

class PrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final double ?width;
  final double ?height;

  const PrimaryButton({
    super.key,
    required this.text,
    this.onPressed,
    this.width ,
    this.height ,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          elevation: 10,
          shadowColor: AppColors.cardShadow,
          backgroundColor: AppColors.buttonBg,
          foregroundColor: AppColors.buttonText,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.r),
          ),
          textStyle: AppTextStyles.buttonText,
        ),
        child: Text(text),
      ),
    );
  }
}