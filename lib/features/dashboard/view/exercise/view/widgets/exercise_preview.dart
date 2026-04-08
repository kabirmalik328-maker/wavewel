import 'dart:math' as math;
import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_images.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';
import 'package:afiawellness/core/utils/app_strings.dart';

class ExercisePreview extends StatefulWidget {
  final String? subtitle;

  const ExercisePreview({super.key, this.subtitle});

  @override
  State<ExercisePreview> createState() => _ExercisePreviewState();
}

class _ExercisePreviewState extends State<ExercisePreview>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    context.locale;
    final isArabic = context.locale.languageCode == 'ar';
    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(color: AppColors.black.withOpacity(0.40)),
            ),
          ),

          Center(
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (context, _) {
                final t = _ctrl.value;

                final pulse = 1.0 + 0.035 * math.sin(2 * math.pi * t);

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        IgnorePointer(
                          child: Container(
                            width: 210.w * pulse,
                            height: 210.h * pulse,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  AppColors.primaryGreen,

                                  AppColors.primaryBlue.withOpacity(0.05),
                                  Colors.transparent,
                                ],
                                stops: const [0.0, 0.60, 1.0],
                              ),
                            ),
                          ),
                        ),

                        _Ring(progress: (t + 0.0) % 1.0, scaleFactor: 1.0),
                        _Ring(progress: (t + 0.33) % 1.0, scaleFactor: 1.05),
                        _Ring(progress: (t + 0.66) % 1.0, scaleFactor: 1.12),

                        for (var i = 0; i < 4; i++) _Particle(index: i, t: t),

                        Transform.scale(
                          scale: pulse,
                          child: Container(
                            width: 150.w,
                            height: 150.h,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.black.withOpacity(0.20),
                                  blurRadius: 48,
                                  offset: const Offset(0, 22),
                                ),
                                BoxShadow(
                                  color: AppColors.primaryGreen.withOpacity(
                                    0.06,
                                  ),
                                  blurRadius: 18,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Center(
                              child: SvgPicture.asset(
                                AppImages.logo,
                                width: 78.w,
                                height: 78.h,
                                colorFilter: ColorFilter.mode(
                                  AppColors.primaryGreen,
                                  BlendMode.srcIn,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 20.h),

                    Text(
                      AppStrings.afia.tr(),
                      style: AppTextStyles.heading3.copyWith(
                        color: AppColors.white.withOpacity(0.92),
                        fontWeight: FontWeight.w900,
                        fontSize: isArabic ? 58.sp : 34.sp,
                        height: 1.0,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    SizedBox(height: 2.h),
                    Text(
                      AppStrings.beWell.tr(),
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.white.withOpacity(0.90),
                        fontWeight: FontWeight.w700,
                        fontSize: isArabic ? 21.sp : 15.sp,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    if (!isArabic) ...[
                      SizedBox(height: 6.h),
                      Text(
                        AppStrings.yourWellnessCompanion.tr(),
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.white.withOpacity(0.65),
                          fontWeight: FontWeight.w600,
                          fontSize: 12.sp,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],

                    SizedBox(height: isArabic ? 22.h : 26.h),

                    AnimatedBuilder(
                      animation: _ctrl,
                      builder: (context, _) {
                        final t = _ctrl.value;

                        // Smooth light animation (opacity pulse)
                        final opacity = 0.85 + 0.15 * math.sin(2 * math.pi * t);

                        return Text(
                          AppStrings.comingSoon.tr(),
                          style: AppTextStyles.heading1.copyWith(
                            color: AppColors.white.withOpacity(opacity),
                            fontWeight: FontWeight.w800,
                            fontSize: isArabic ? 24.sp : 22.sp,
                          ),
                          textAlign: TextAlign.center,
                        );
                      },
                    ),
                    if (widget.subtitle != null) ...[
                      SizedBox(height: 10.h),
                      Padding(
                        padding: EdgeInsets.only(left: 40, right: 40),
                        child: Text(
                          widget.subtitle!,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.white.withOpacity(0.72),
                            fontWeight: FontWeight.w400,
                            fontSize: 14.sp,
                          ),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),

          Positioned(
            right: 18.w,
            top: 18.h,
            child: SafeArea(
              child: GestureDetector(
                onTap: () => Navigator.of(context).maybePop(),
                child: Container(
                  width: 44.w,
                  height: 44.h,
                  decoration: BoxDecoration(
                    color: AppColors.white.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(
                      color: AppColors.white.withOpacity(0.18),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.black.withOpacity(0.18),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.close,
                    color: AppColors.white.withOpacity(0.92),
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.progress, this.scaleFactor = 1.0});

  final double progress;
  final double scaleFactor;

  @override
  Widget build(BuildContext context) {
    final eased = Curves.easeOutCubic.transform(progress);

    final baseMin = 160.w;
    final baseMax = 280.w;

    final size = lerpDouble(
      baseMin * scaleFactor,
      baseMax * scaleFactor,
      eased,
    )!;

    final opacity = lerpDouble(0.16, 0.0, eased)!;

    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            radius: 0.95,
            colors: [
              AppColors.primaryGreen.withOpacity(opacity * 0.60),
              AppColors.primaryBlue.withOpacity(opacity * 0.45),
              Colors.transparent,
            ],
            stops: const [0.0, 0.62, 1.0],
          ),
        ),
      ),
    );
  }
}

class _Particle extends StatelessWidget {
  const _Particle({required this.index, required this.t});

  final int index;
  final double t;

  @override
  Widget build(BuildContext context) {
    final angle = (t + index * 0.25) * 2 * math.pi;

    final radius = 105.w;

    final dx = math.cos(angle) * radius;
    final dy = math.sin(angle) * (radius * 0.65);

    final opacity = 0.08 + 0.06 * math.sin(2 * math.pi * (t + index * 0.2));

    return IgnorePointer(
      child: Transform.translate(
        offset: Offset(dx, dy),
        child: Opacity(
          opacity: opacity.clamp(0.0, 0.18),
          child: Container(
            width: (7 + index * 2).w,
            height: (7 + index * 2).w,
            decoration: BoxDecoration(
              color: AppColors.white.withOpacity(0.75),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.white.withOpacity(0.12),
                  blurRadius: 8,
                  spreadRadius: 0.5,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
