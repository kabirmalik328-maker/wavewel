import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static ThemeData light() {
    return ThemeData(
      fontFamily: 'Inter',
      useMaterial3: true,
      textTheme: const TextTheme(
        titleMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w400),
        titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
      ),
    );
  }
}
