import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';
import 'package:afiawellness/features/dashboard/view/dashboard/viewmodel/home_state_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
// import '../../viewmodel/home_provider.dart';
import 'line_chart_painter.dart';

class WellnessTrendCard extends StatelessWidget {
  const WellnessTrendCard({super.key});

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        return Container(
          height: 226.44.h,
          width: 194.44.w,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 0.h),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(24.r),
            border: Border.all(
              color: AppColors.cardBorderGray.withOpacity(0.5),
              width: 0.6,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.cardShadowDark.withOpacity(0.1),
                blurRadius: 2,
                spreadRadius: -1,
                offset: const Offset(0, 1),
              ),
              BoxShadow(
                color: AppColors.cardShadowDark.withOpacity(0.1),
                blurRadius: 3,
                spreadRadius: 0,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(
                AppStrings.wellnessTrend.tr(),
                style: AppTextStyles.cardTitle,
              ),
              SizedBox(height: 4.h),
              Text(
                AppStrings.past15Days.tr(),
                style: AppTextStyles.cardSubtitle,
              ),
              SizedBox(height: 4.h),

              Consumer<HomeProvider>(
                builder: (context, viewModel, _) {
                  return Text(
                    viewModel.wellnessTrend,
                    style: AppTextStyles.cardValue,
                  );
                },
              ),
              SizedBox(height: 10.h),
              Expanded(
                child: Consumer<HomeProvider>(
                  builder: (context, viewModel, _) {
                    return CustomPaint(
                      painter: LineChartPainter(
                        List<double>.from(viewModel.wellnessChartData),
                      ),
                      size: Size(double.infinity, double.infinity),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
