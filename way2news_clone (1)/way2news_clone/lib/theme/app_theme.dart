import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const primary = Color(0xFFE8412B); // Way2News-style red-orange
  static const primaryDark = Color(0xFFC22F1C);
  static const background = Color(0xFFF7F7F9);
  static const cardDark = Color(0xFF141414);
  static const textDark = Color(0xFF1A1A1A);
  static const textMuted = Color(0xFF8A8A8E);
  static const chipBg = Color(0xFFF0F0F2);
}

class AppTheme {
  static ThemeData get light {
    final base = ThemeData.light();
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: base.colorScheme.copyWith(
        primary: AppColors.primary,
        secondary: AppColors.primary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        surfaceTintColor: Colors.white,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(base.textTheme).apply(
        bodyColor: AppColors.textDark,
        displayColor: AppColors.textDark,
      ),
      splashFactory: InkRipple.splashFactory,
    );
  }
}
