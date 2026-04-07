import 'package:flutter/material.dart';

/// Wearables UI constants.
///
/// Keep values identical to avoid any design changes.
class WearablesUi {
  static const double dialogBarrierOpacity = 0.55;

  static const Color actionsBg = Color(0xffF8FAFC);
  static const Color actionsTopBorder = Color(0xFFE5E7EB);

  static const Color bulletText = Color(0xFF6B7280);

  static const Color outlinedBorder = Color(0xFFD6DEE6);
  static const Color darkTitle = Color(0xFF111827);

  static const LinearGradient agreeBtnGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF27AE60), Color(0xFF2D9CDB)],
  );
}
