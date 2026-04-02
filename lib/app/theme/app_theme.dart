import 'package:afiawellness/core/utils/app_colors.dart';
import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static ThemeData light() {
    return ThemeData(
      fontFamily: 'Inter',
      useMaterial3: true,
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          elevation: const WidgetStatePropertyAll(0),
          shadowColor: const WidgetStatePropertyAll(Colors.transparent),
          backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
          foregroundColor: const WidgetStatePropertyAll(Colors.white),
          backgroundBuilder: (context, states, child) {
            if (states.contains(WidgetState.disabled)) {
              return ColoredBox(
                color: AppColors.backgroundLight,
                child: child ?? const SizedBox.shrink(),
              );
            }

            return DecoratedBox(
              decoration: const BoxDecoration(
                gradient: AppColors.signInGradient,
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
        ),
      ),
      textTheme: const TextTheme(
        titleMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w400),
        titleSmall: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
      ),
    );
  }
}
