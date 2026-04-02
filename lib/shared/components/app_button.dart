import 'package:flutter/material.dart';
import 'package:afiawellness/core/utils/app_colors.dart';

class AppButton extends StatelessWidget {
  final String title;
  final VoidCallback? onTap;

  const AppButton({super.key, required this.title, this.onTap});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
      onPressed: onTap,
      child: Text(title),
    );
  }
}
