import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_images.dart';

class HomeFloatingActionButton extends StatelessWidget {
  final bool selected;

  const HomeFloatingActionButton({
    super.key,
    required this.selected,
    required bool transparentBackground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64.w,
      height: 64.h,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF27AE60), Color(0xFF2D9CDB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),

        shape: BoxShape.circle,
        boxShadow: [
          // glow like image (accent)
          BoxShadow(
            color: AppColors.stableGreen.withOpacity(0.22),
            blurRadius: 40,
            spreadRadius: 10,
            offset: const Offset(0, 10),
          ),
          // primary drop shadow (from design)
          BoxShadow(
            color: Color(0x40000000), // #000000 at 25% opacity
            offset: const Offset(0, 25),
            blurRadius: 50,
            spreadRadius: -12,
          ),
        ],
      ),
      child: Center(
        child: SvgPicture.asset(
          AppImages.logo, // aap apna heart icon bhi rakh sakte ho
          width: 30.w,
          height: 30.h,
          colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
        ),
      ),
    );
  }
}
