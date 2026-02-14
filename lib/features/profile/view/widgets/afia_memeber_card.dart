import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';

class AfiaMemberCard extends StatelessWidget {
  const AfiaMemberCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.languageSelectedBgStart,
            AppColors.languageSelectedBgEnd,
          ],
        ),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle,
              color: AppColors.primaryGreen, size: 28.sp),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              "You are an Afia Member. Enjoy exclusive benefits!",
              style: AppTextStyles.bodySmall.copyWith(height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}
