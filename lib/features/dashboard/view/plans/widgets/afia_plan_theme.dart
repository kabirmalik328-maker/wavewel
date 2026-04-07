import 'package:flutter/material.dart';
import 'package:afiawellness/core/utils/app_colors.dart';
import 'afia_plan_card.dart';

class AfiaPlanTheme {
  final Color accent;
  final Color border;
  final Color background;
  final IconData icon;

  const AfiaPlanTheme({
    required this.accent,
    required this.border,
    required this.background,
    required this.icon,
  });

  factory AfiaPlanTheme.fromType(AfiaPlanType type) {
    switch (type) {
      case AfiaPlanType.basic:
        return AfiaPlanTheme(
          accent: AppColors.primaryGreen,
          border: AppColors.primaryGreen,
          background: const Color(0xFFEAF7F0),
          icon: Icons.spa_outlined,
        );
      case AfiaPlanType.sport:
        return const AfiaPlanTheme(
          accent: Color(0xFFFF7A00),
          border: Color(0xFFFFB37A),
          background: Color(0xFFFFF6ED),
          icon: Icons.bolt_rounded,
        );
      case AfiaPlanType.family:
        return const AfiaPlanTheme(
          accent: Color(0xFFFF2D55),
          border: Color(0xFFFF9CB1),
          background: Color(0xFFFFF2F5),
          icon: Icons.favorite_border_rounded,
        );
      case AfiaPlanType.premium:
        return const AfiaPlanTheme(
          accent: Color(0xFF9F7AFF),
          border: Color(0xFFCDB8FF),
          background: Color(0xFFF6F1FF),
          icon: Icons.star_outline_rounded,
        );
    }
  }
}
