import 'package:afiawellness/core/utils/app_images.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import '../../../../core/utils/app_colors.dart';
import '../../viewmodel/logo_glow_provider.dart';

class LogoWithGlowWidget extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LogoGlowProvider(),
      child: Consumer<LogoGlowProvider>(
        builder: (context, provider, child) {
          return OrientationBuilder(
            builder: (context, orientation) {
              return AnimatedBuilder(
                animation: provider.controller,
                builder: (context, animatedChild) {
                  return Transform.translate(
                    offset: Offset(provider.translation.value.w, 0),
                    child: Transform.rotate(
                      angle: provider.rotation.value,
                      child: animatedChild,
                    ),
                  );
                },
                child: child,
              );
            },
          );
        },
        child: Container(
          width: size.w,
          height: size.h,
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryGreen.withAlpha(30),
                blurRadius: blurRadius.r,
                spreadRadius: spreadRadius.r,
              ),
            ],
          ),
          child: SvgPicture.asset(
            AppImages.logo,
            fit: BoxFit.contain,
            color: AppColors.primaryGreen,
          ),
        ),
      ),
    );
  }
}
