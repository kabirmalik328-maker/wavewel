import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class LeadingIcon extends StatelessWidget {
  final String svgAsset; // path to your SVG
  final Color bg;

  const LeadingIcon({
    super.key,
    required this.svgAsset,
    required this.bg,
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
      padding: EdgeInsets.all(12.w), // optional, to center the SVG nicely
      child: SvgPicture.asset(
        svgAsset,
        fit: BoxFit.contain,
      ),
    );
  }
}
