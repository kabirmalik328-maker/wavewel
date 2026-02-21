import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/utils/app_text_styles.dart';

class AuthHeaderWidget extends StatelessWidget {
  final String title;
  final String subtitle;
  final TextAlign textAlign;

  const AuthHeaderWidget({
    super.key,
    required this.title,
    required this.subtitle,
    this.textAlign = TextAlign.center,
  });

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        return Column(
          children: [
            Center(
              child: Text(
                title.tr(),
                style: AppTextStyles.welcome,
                textAlign: textAlign,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              subtitle.tr(),
              style: AppTextStyles.journey,
              textAlign: textAlign,
            ),
          ],
        );
      },
    );
  }
}
