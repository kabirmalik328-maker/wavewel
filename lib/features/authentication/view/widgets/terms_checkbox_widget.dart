import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';

class TermsCheckboxWidget extends StatelessWidget {
  final bool isChecked;
  final ValueChanged<bool?>? onChanged;

  const TermsCheckboxWidget({
    super.key,
    required this.isChecked,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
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
        Expanded(
          child: RichText(
            text: TextSpan(
              style: AppTextStyles.bodySmall,
              children: [
                TextSpan(text: 'agree_to_terms'.tr()),
                const TextSpan(text: ' '),
                TextSpan(
                  text: 'terms_of_service'.tr(),
                  style: AppTextStyles.linkSmall,
                ),
                TextSpan(text: ' ${'and'.tr()} '),
                TextSpan(
                  text: 'privacy_policy'.tr(),
                  style: AppTextStyles.linkSmall,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
