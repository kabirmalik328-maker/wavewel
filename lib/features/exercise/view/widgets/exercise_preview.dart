import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:afiawellness/core/utils/app_images.dart';
import 'package:afiawellness/core/utils/app_text_styles.dart';

class ExercisePreview extends StatefulWidget {
  const ExercisePreview({super.key});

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
    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          /// Blur + dim overlay
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                color: Colors.black.withOpacity(0.55),
              ),
            ),
          ),

          /// Center UI
          Center(
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (context, _) {
                final t = _ctrl.value;

                /// gentle breathing pulse
                final pulse = 1.0 + 0.035 * math.sin(2 * math.pi * t);

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    /// =================== STACK ONLY FOR CIRCLE ===================
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        /// Inner glow
                        IgnorePointer(
                          child: Container(
                            width: 210.w * pulse,
                            height: 210.w * pulse,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  AppColors.primaryGreen.withOpacity(0.12),
                                  AppColors.primaryBlue.withOpacity(0.08),
                                  Colors.transparent,
                                ],
                                stops: const [0.0, 0.60, 1.0],
                              ),
                            ),
                          ),
                        ),

                        /// Rings
                        _Ring(progress: (t + 0.0) % 1.0, scaleFactor: 1.0),
                        _Ring(progress: (t + 0.33) % 1.0, scaleFactor: 1.05),
                        _Ring(progress: (t + 0.66) % 1.0, scaleFactor: 1.12),

                        /// Particles
                        for (var i = 0; i < 4; i++) _Particle(index: i, t: t),

                        /// White circle
                        Transform.scale(
                          scale: pulse,
                          child: Container(
                            width: 150.w,
                            height: 150.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.20),
                                  blurRadius: 48,
                                  offset: const Offset(0, 22),
                                ),
                                BoxShadow(
                                  color:
                                      AppColors.primaryGreen.withOpacity(0.06),
                                  blurRadius: 18,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Center(
                              child: SvgPicture.asset(
                                AppImages.logo,
                                width: 78.w,
                                height: 78.w,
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

                    /// =================== TEXT STARTS FROM HERE ===================
                    SizedBox(height: 18.h),

                    Text(
                      "Afia",
                      style: AppTextStyles.heading3.copyWith(
                        color: Colors.white.withOpacity(0.85),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 4.h),

                    Text(
                      "Be Well",
                      style: AppTextStyles.bodySmall.copyWith(
                        color: Colors.white.withOpacity(0.70),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 6.h),

                    Text(
                      "Your wellness companion",
                      style: AppTextStyles.bodySmall.copyWith(
                        color: Colors.white.withOpacity(0.65),
                      ),
                    ),

                    SizedBox(height: 38.h),

                    Text(
                      "Coming Soon",
                      style: AppTextStyles.heading1.copyWith(
                        color: Colors.white.withOpacity(0.95),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          /// Close Button
          Positioned(
            right: 18.w,
            top: 18.h,
            child: SafeArea(
              child: GestureDetector(
                onTap: () => Navigator.of(context).maybePop(),
                child: Container(
                  width: 44.w,
                  height: 44.w,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.18),
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.18),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.close,
                    color: Colors.white.withOpacity(0.92),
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

    /// Rings only around circle
    final baseMin = 160.w;
    final baseMax = 280.w;

    final size =
        lerpDouble(baseMin * scaleFactor, baseMax * scaleFactor, eased)!;

    final opacity = lerpDouble(0.22, 0.0, eased)!;

    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            radius: 0.95,
            colors: [
              AppColors.primaryGreen.withOpacity(opacity * 0.70),
              AppColors.primaryBlue.withOpacity(opacity * 0.55),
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

    final opacity = 0.10 + 0.08 * math.sin(2 * math.pi * (t + index * 0.2));

    return IgnorePointer(
      child: Transform.translate(
        offset: Offset(dx, dy),
        child: Opacity(
          opacity: opacity.clamp(0.0, 0.22),
          child: Container(
            width: (7 + index * 2).w,
            height: (7 + index * 2).w,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withOpacity(0.18),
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
