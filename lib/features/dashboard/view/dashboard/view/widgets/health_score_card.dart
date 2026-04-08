import 'package:afiawellness/features/dashboard/view/dashboard/viewmodel/home_state_viewmodel.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';
import 'package:afiawellness/core/utils/app_strings.dart';
// import '../../viewmodel/home_provider.dart';

class HealthScoreCard extends StatelessWidget {
  const HealthScoreCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeProvider>(
      builder: (context, viewModel, _) {
        return OrientationBuilder(
          builder: (context, orientation) {
            return Container(
              height: 226.44.h,
              width: 194.44.w,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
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
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.healthScore.tr(),
                    style: AppTextStyles.cardTitle,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 24.h),
                  Padding(
                    padding: EdgeInsets.all(6.w),
                    child: SizedBox(
                      width: 120.w,
                      height: 120.h,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          TweenAnimationBuilder<double>(
                            tween: Tween<double>(
                              begin: 0,
                              end: (viewModel.healthScore / 100).clamp(
                                0.0,
                                1.0,
                              ),
                            ),
                            duration: const Duration(milliseconds: 900),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, child) {
                              return SizedBox(
                                width: 140.w,
                                height: 140.h,
                                child: CustomPaint(
                                  painter: _ArcPainter(
                                    progress: value,
                                    strokeWidth: 8.w,
                                    startColor: const Color(0xFF2D9CDB),
                                    endColor: const Color(0xFF27AE60),
                                  ),
                                ),
                              );
                            },
                          ),

                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              RichText(
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: '${viewModel.healthScore.toInt()}',
                                      style: AppTextStyles.cardScoreValue,
                                    ),
                                    TextSpan(
                                      text: '/100',
                                      style: AppTextStyles.cardScoreLabel,
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 6.h),
                              Text(
                                viewModel.healthScoreLabel,
                                style: AppTextStyles.cardScoreLabel,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _ArcPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final Color startColor;
  final Color endColor;

  _ArcPainter({
    required this.progress,
    required this.strokeWidth,
    required this.startColor,
    required this.endColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - strokeWidth / 2;

    final rect = Rect.fromCircle(center: center, radius: radius);

    final shader = SweepGradient(
      startAngle: 0.0,
      endAngle: math.pi * 2,
      colors: [startColor, endColor],
      stops: [0.0, 1.0],
      transform: GradientRotation(-math.pi / 2),
    ).createShader(rect);

    final bgPaint = Paint()
      ..color = AppColors.cardBorderGray.withOpacity(0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt
      ..isAntiAlias = true;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      0,
      2 * math.pi,
      false,
      bgPaint,
    );

    final paint = Paint()
      ..shader = shader
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final sweep = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweep,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _ArcPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.startColor != startColor ||
        oldDelegate.endColor != endColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
