import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/utils/app_colors.dart';
import 'package:flutter_svg/flutter_svg.dart';

class RoundIconButton extends StatelessWidget {
  final IconData? icon; // kept nullable for backward-compat
  final String? svgAsset; // optional SVG asset path
  final VoidCallback onTap;

  const RoundIconButton({
    super.key,
    this.icon,
    this.svgAsset,
    required this.onTap,
  }) : assert(
         icon != null || svgAsset != null,
         'Either icon or svgAsset must be provided',
       );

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
                color: Colors.black.withOpacity(0.06),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: svgAsset != null
              ? SvgPicture.asset(
                  svgAsset!,
                  width: 22.sp,
                  height: 22.sp,
                  color: const Color(0xff4B5563),
                )
              : Icon(icon, color: const Color(0xff4B5563), size: 22.sp),
        ),
      ),
    );
  }
}
