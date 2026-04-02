import 'package:flutter/material.dart';

/// Relatives UI constants.
///
/// IMPORTANT: Keep these values identical to the previous hardcoded ones
/// to avoid any design change.
class RelativesUi {
  // Screen + cards
  static const Color screenBg = Color(0xFFF6F5F1);
  static const Color surfaceWhite = Colors.white;
  static const Color borderLight = Color(0xFFF0F1F4);
  static const Color sectionLabel = Color(0xFF7B8190);

  // Status colors
  static const Color stable = Color(0xFF13B66B);
  static const Color pending = Color(0xFFFF8A00);
  static const Color declined = Color(0xFFE23B56);

  // Avatars
  static const Color avatarStableBg = Color(0xFFDDF6EB);
  static const Color avatarPendingBg = Color(0xFFFBE8C9);
  static const Color avatarDeclinedBg = Color(0xFFFFE6EA);

  static const Color avatarStableText = Color(0xFF0B9B6B);
  static const Color avatarPendingText = Color(0xFFC77700);
  static const Color avatarDeclinedText = Color(0xFFE23B56);

  // Link new relative button
  static const Color linkBorder = Color(0xFF16B86B);
  static const Color linkBg = Color(0xFFF6FFFB);
  static const Color linkIconBg = Color(0xFFDDF6EB);
  static const Color linkIconFg = Color(0xFF16B86B);
  static const Color linkText = Color(0xFF16B86B);

  // Empty state
  static const Color emptyIcon = Color(0xFFA0A6B6);
  static const Color titleText = Color(0xFF1C1D22);
  static const Color bodyMuted = Color(0xFF8B91A1);
  static const Color nameMuted = Color(0xFF6E7483);

  // Accept/disconnect chips
  static const Color acceptBg = Color(0xFFDDF6EB);
  static const Color acceptFg = Color(0xFF13B66B);
  static const Color disconnectBg = Color(0xFFFFE6EA);
  static const Color disconnectFg = Color(0xFFE23B56);

  // Dialog colors used in this screen
  static const Color dialogHeaderBg = Color(0xFFfefefd);
  static const Color dialogHeaderBorder = Color(0xFFF0F1F4);
  static const Color dialogHeaderIconBg = Color(0xFFcdfbec);
  static const Color dialogHeaderIconFg = Color(0xFF16B86B);
  static const Color dialogClose = Color(0xFF6E7483);
  static const Color dialogBodyBg = Color(0xfffaf9f6);
  static const Color dialogLabel = Color(0xFF4B4F5C);
  static const Color dialogFieldBorder = Color(0xFFE8E8EE);
  static const Color dialogFieldIcon = Color(0xFF8B91A1);
  static const Color dialogHint = Color(0xFFA0A6B6);
  static const Color dialogHelp = Color(0xFF8B91A1);
  static const Color dialogNoteBg = Color(0xfff4f7fa);
  static const Color dialogCancelBg = Color(0xFFF1F2F6);
  static const Color dialogCancelText = Color(0xFF6E7483);

  static const LinearGradient primaryBtnGradient = LinearGradient(
    colors: [Color(0xFF27AE60), Color(0xFF2D9CDB)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  // Disconnect dialog
  static const Color disconnectIconBg = Color(0xFFFFE7EC);
  static const Color disconnectDangerBtn = Color(0xFFE80B3A);
}
