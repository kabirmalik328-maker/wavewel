import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/app_icons.dart';

class BackButtonWidget extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;

  const BackButtonWidget({
    super.key,
    required this.text,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () {
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      },
      child: Row(
        children: [
          Icon(
            AppIcons.arrowBack,
            size: 24.sp,
            color: AppColors.textPrimary,
          ),
          SizedBox(width: 8.w),
          Text(
            text.tr(),
            style: AppTextStyles.bodyMedium,
          ),
        ],
      ),
    );
  }
}
