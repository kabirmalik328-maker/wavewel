import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/app_strings.dart';

class RememberMeWidget extends StatelessWidget {
  final bool isChecked;
  final ValueChanged<bool?>? onChanged;

  const RememberMeWidget({
    super.key,
    required this.isChecked,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        return Row(
          children: [
            SizedBox(
              height: 20.h,
              width: 20.w,
              child: Checkbox(
                value: isChecked,
                onChanged: onChanged,
                activeColor: AppColors.primaryGreen,
              ),
            ),
            SizedBox(width: 8.w),
            Text(
              AppStrings.rememberMe.tr(),
              style: AppTextStyles.bodySmall,
            ),
          ],
        );
      },
    );
  }
}
