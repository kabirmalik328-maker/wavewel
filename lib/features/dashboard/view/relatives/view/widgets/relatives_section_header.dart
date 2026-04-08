import 'package:afiawellness/features/dashboard/view/relatives/view/widgets/relatives_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RelativesSectionHeader extends StatelessWidget {
  final Widget leading;
  final String title;

  const RelativesSectionHeader({
    super.key,
    required this.leading,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        leading,
        SizedBox(width: 10.w),
        Text(
          title,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w800,
            color: RelativesUi.sectionLabel,
            letterSpacing: 1.0,
          ),
        ),
      ],
    );
  }
}
