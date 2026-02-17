import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/app_colors.dart';

class RoundBackButton extends StatelessWidget {
  final VoidCallback onTap;
  const RoundBackButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 0,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(14.r),
        onTap: onTap,
        child: Container(
          width: 43.98.w,
          height: 43.98.h,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Color(0xffFFFFFF).withOpacity(0.9),

            borderRadius: BorderRadius.circular(14.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.10),
                offset: const Offset(0, 4),
                blurRadius: 6,
                spreadRadius: -4,
              ),
              // Layer 2 — soft, larger shadow
              BoxShadow(
                color: Colors.black.withOpacity(0.10),
                offset: const Offset(0, 10),
                blurRadius: 15,
                spreadRadius: -3,
              ),
            ],
          ),
          child: Icon(
            Icons.arrow_back,
            size: 22.sp,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
