// core/themes/app_theme.dart
import 'package:flutter/material.dart';
import 'package:projet_arduino/core/constants/app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData base() {
    final cs = ColorScheme.fromSeed(seedColor: AppColors.black);

    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      scaffoldBackgroundColor: AppColors.lightYellow,
      canvasColor: AppColors.lightYellow,
      fontFamily: 'JuliusSansOne',
      textTheme: TextTheme(
        bodyMedium: TextStyle(color: cs.onSurface, fontWeight: FontWeight.bold),
      ),
    );
  }
}
