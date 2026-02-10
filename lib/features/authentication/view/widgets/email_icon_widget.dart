import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/utils/app_colors.dart';

class EmailIconWidget extends StatelessWidget {
  final IconData icon;
  final double size;

  const EmailIconWidget({
    super.key,
    required this.icon,
    this.size = 120,
  });

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        return Container(
          height: size.h,
          width: size.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.primaryGreen.withAlpha((0.1 * 255).round()),
          ),
            child: Icon(
              icon,
              size: (size * 0.5).sp,
              color: AppColors.primaryGreen,
            ),
        );
      },
    );
  }
}
