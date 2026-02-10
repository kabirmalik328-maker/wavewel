import 'package:afiawellness/core/utils/app_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/utils/app_colors.dart';

class LogoWithGlowWidget extends StatefulWidget {
  final double size;
  final double blurRadius;
  final double spreadRadius;

  const LogoWithGlowWidget({
    super.key,
    this.size = 175.3,
    this.blurRadius = 40,
    this.spreadRadius = 18,
  });

  @override
  State<LogoWithGlowWidget> createState() => _LogoWithGlowWidgetState();
}

class _LogoWithGlowWidgetState extends State<LogoWithGlowWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _rotation;
  late final Animation<double> _translation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat();

    _rotation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -0.15), weight: 20),
      TweenSequenceItem(tween: Tween(begin: -0.15, end: 0.15), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 0.15, end: -0.08), weight: 20),
      TweenSequenceItem(tween: Tween(begin: -0.08, end: 0.0), weight: 30),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _translation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -2.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: -2.0, end: 2.0), weight: 30),
      TweenSequenceItem(tween: Tween(begin: 2.0, end: -1.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: -1.0, end: 0.0), weight: 30),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;
    return OrientationBuilder(
      builder: (context, orientation) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(_translation.value.w, 0),
              child: Transform.rotate(
                angle: _rotation.value,
                child: child,
              ),
            );
          },
          child: Container(
            width: size.w,
            height: size.h,
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              // color: AppColors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryGreen.withAlpha(30),
                  blurRadius: widget.blurRadius.r,
                  spreadRadius: widget.spreadRadius.r,
                ),
              ],
            ),
            child: SvgPicture.asset(
              AppImages.logo,
              fit: BoxFit.contain,
              color: const Color(0xff27AE60),
            ),
          ),
        );
      },
    );
  }
}
