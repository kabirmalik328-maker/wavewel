import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/app_icons.dart';

class BackButtonWidget extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;

  const BackButtonWidget({super.key, required this.text, this.onTap});

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        return GestureDetector(
          onTap:
              onTap ??
              () {
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                }
              },
          child: Row(
            children: [
              Icon(AppIcons.arrowBack, size: 20.sp, color: Color(0xff6B7280)),
              SizedBox(width: 8.w),
              Flexible(
                child: Text(
                  text.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w400,
                    color: Color(0xff6B7280),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
