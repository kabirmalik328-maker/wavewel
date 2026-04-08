import 'package:afiawellness/core/utils/app_strings.dart';
import 'package:afiawellness/features/dashboard/view/relatives/view/widgets/relatives_ui.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RelativesLinkNewButton extends StatelessWidget {
  final VoidCallback onTap;

  const RelativesLinkNewButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18.r),
      child: DottedBorder(
        color: RelativesUi.linkBorder,
        strokeWidth: 1.6,
        borderType: BorderType.RRect,
        radius: Radius.circular(18.r),
        dashPattern: const [7, 6],
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: 14.h),
          decoration: BoxDecoration(
            color: RelativesUi.linkBg,
            borderRadius: BorderRadius.circular(18.r),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 38.w,
                height: 38.h,
                decoration: const BoxDecoration(
                  color: RelativesUi.linkIconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.add,
                  size: 20.sp,
                  color: RelativesUi.linkIconFg,
                ),
              ),
              SizedBox(width: 12.w),
              Text(
                AppStrings.linkNewRelative.tr(),
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w900,
                  color: RelativesUi.linkText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
