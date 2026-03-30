import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class LeadingIcon extends StatelessWidget {
  final String svgAsset;
  final Color bg;
  final Color? color;

  const LeadingIcon({
    super.key,
    required this.svgAsset,
    required this.bg,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46.w,
      height: 46.w,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14.r),
      ),
      padding: EdgeInsets.all(12.w),
      child: SvgPicture.asset(
        svgAsset,
        fit: BoxFit.contain,
        colorFilter: color != null
            ? ColorFilter.mode(color!, BlendMode.srcIn)
            : null,
      ),
    );
  }
}
