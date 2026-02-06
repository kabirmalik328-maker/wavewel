import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../core/utils/app_strings.dart';
import '../../../core/config/app_routes.dart';
import '../../../core/components/animated_fade_slide.dart';
import 'widgets/logo_with_glow_widget.dart';

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        context.go(AppRoutes.onboarding);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: Center(
          child: AppFadeSlide(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const LogoWithGlowWidget(),
                
                SizedBox(height: 24.h),
                
                Text(
                  AppStrings.afia.tr(),
                  style: AppTextStyles.loadingTitle,
                ),
                
                SizedBox(height: 8.h),
                
                Text(
                  AppStrings.beWell.tr(),
                  style: AppTextStyles.heading4,
                ),
                
                SizedBox(height: 4.h),
                
                Text(
                  AppStrings.yourWellnessCompanion.tr(),
                  style: AppTextStyles.subtitle1,
                ),
                
                SizedBox(height: 48.h),
                
                ThreeDotLoader(
                  dotSize: 10.sp,
                  spacing: 12.w,
                  color: AppColors.primaryGreen,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ThreeDotLoader extends StatefulWidget {
  final double dotSize;
  final double spacing;
  final Color? color;

  const ThreeDotLoader({
    super.key,
    this.dotSize = 10,
    this.spacing = 12,
    this.color,
  });

  @override
  State<ThreeDotLoader> createState() => _ThreeDotLoaderState();
}

class _ThreeDotLoaderState extends State<ThreeDotLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _a1;
  late final Animation<double> _a2;
  late final Animation<double> _a3;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    _a1 = Tween(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.6, curve: Curves.easeInOut)),
    );
    _a2 = Tween(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.2, 0.8, curve: Curves.easeInOut)),
    );
    _a3 = Tween(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.4, 1.0, curve: Curves.easeInOut)),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? AppColors.primaryGreen;
    return SizedBox(
      width: (widget.dotSize * 3) + (widget.spacing * 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ScaleTransition(scale: _a1, child: DotWidget(size: widget.dotSize, color: color)),
          SizedBox(width: widget.spacing),
          ScaleTransition(scale: _a2, child: DotWidget(size: widget.dotSize, color: color)),
          SizedBox(width: widget.spacing),
          ScaleTransition(scale: _a3, child: DotWidget(size: widget.dotSize, color: color)),
        ],
      ),
    );
  }
}

class DotWidget extends StatelessWidget {
  final double size;
  final Color color;

  const DotWidget({
    super.key,
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}
