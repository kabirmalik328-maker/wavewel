import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/utils/app_text_styles.dart';

class OrDividerWidget extends StatelessWidget {
  final String text;

  const OrDividerWidget({
    super.key,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        return Center(
          child: Text(
            text.tr(),
            style: AppTextStyles.subtitle1,
          ),
        );
      },
    );
  }
}
