import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/app_strings.dart';
import '../../viewmodel/home_provider.dart';
import 'line_chart_painter.dart';

class WellnessTrendCard extends StatelessWidget {
  final HomeProvider provider;

  const WellnessTrendCard({
    super.key,
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppStrings.wellnessTrend.tr(), style: AppTextStyles.statusTitle),
          SizedBox(height: 8.h),
          Text(provider.wellnessTrend, style: AppTextStyles.statusValue),
          SizedBox(height: 12.h),
          SizedBox(
            height: 60.h,
            child: CustomPaint(
              painter: LineChartPainter(provider.wellnessChartData),
              size: Size(double.infinity, 60.h),
            ),
          ),
        ],
      ),
    );
  }
}
