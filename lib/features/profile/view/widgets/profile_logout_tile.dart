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
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.error.withOpacity(0.25),
          width: 1.3,
        ),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: ProfileOptionTile(
        icon: Icons.logout,
        iconColor: AppColors.error,
        iconBg: AppColors.lightRedBackground,
        title: title,
        subtitle: subtitle,
        onTap: onTap,
      ),
    );
  }
}
