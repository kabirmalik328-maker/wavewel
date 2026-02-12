import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/utils/app_text_styles.dart';

class AuthFooterWidget extends StatelessWidget {
  final String questionText;
  final String actionText;
  final VoidCallback onActionTap;

  const AuthFooterWidget({
    super.key,
    required this.questionText,
    required this.actionText,
    required this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              questionText.tr(),
              style: AppTextStyles.authFooterQuestion,
            ),
            TextButton(
              onPressed: onActionTap,
              child: Text(
                actionText.tr(),
                style: AppTextStyles.authFooterAction,
              ),
            ),
          ],
        );
      },
    );
  }
}
