import 'package:flutter/material.dart';
import '../../../../core/utils/app_colors.dart';
import 'profile_option_tile.dart';

class ProfileLogoutTile extends StatelessWidget {
  final VoidCallback onTap;
  final String title;
  final String subtitle;

  const ProfileLogoutTile({
    super.key,
    required this.onTap,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return ProfileOptionTile(
      icon: Icons.logout,
      iconColor: AppColors.error,
      iconBg: AppColors.lightRedBackground, // light pink
      title: title,
      subtitle: subtitle,
      onTap: onTap,
      

      // ✅ image style
      borderColor: AppColors.error.withOpacity(0.25),
      borderWidth: 1.5,
      titleColor: AppColors.error,
      chevronColor: AppColors.error.withOpacity(0.7),
      cardColor: Colors.white,
    );
  }
}