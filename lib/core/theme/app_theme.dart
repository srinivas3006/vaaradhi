import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// STRICT DESIGN SYSTEM:
/// Adhering to the 70-20-10 layout rule: 
/// 70% Backgrounds (White/Black), 20% Surfaces/Text (Grey), 10% Primary Accent (Orange).
class AppColors {
  static const primary = Color(0xFFFF4D00);      // Main highlights, active tab icons, primary buttons, loaders
  static const accent = Color(0xFFFFC107);       // Poll highlights, secondary accents
  
  static const backgroundLight = Color(0xFFFFFFFF); // Main app canvas background
  static const backgroundDark = Color(0xFF121212);  // Dark mode canvas
  
  static const cardLight = Color(0xFFF5F5F5);       // News cards background variation, separations
  static const cardDark = Color(0xFF1E1E1E);        // Cards in dark mode
  
  static const surfaceLight = Color(0xFFFFFFFF);
  static const surfaceDark = Color(0xFF2C2C2C);
  
  static const textPrimary = Color(0xFF1A1A1A);     // Headlines, titles, crucial copy
  static const textSecondary = Color(0xFF6B6B6B);   // Summary body text, views counters, time ago metadata
  static const textDark = Color(0xFFEDEDED);        // Canvas text elements during Dark Mode
  
  static const breaking = Color(0xFFE53935);        // Breaking news ticking bar background, alerts
  static const interactive = Color(0xFF2962FF);     // Hyperlinks, external utility elements
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.accent,
        surface: AppColors.backgroundLight,
        error: AppColors.breaking,
      ),
      scaffoldBackgroundColor: AppColors.backgroundLight,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.backgroundLight,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.textPrimary),
        titleTextStyle: TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.bold),
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: const CardThemeData(
        color: AppColors.cardLight,
        elevation: 0,
        margin: EdgeInsets.symmetric(vertical: 8),
      ),
      textTheme: _buildTextTheme(Brightness.light),
      iconTheme: const IconThemeData(color: AppColors.textSecondary),
      useMaterial3: true,
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.accent,
        surface: AppColors.cardDark,
        error: AppColors.breaking,
      ),
      scaffoldBackgroundColor: AppColors.backgroundDark,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.backgroundDark,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.textDark),
        titleTextStyle: TextStyle(color: AppColors.textDark, fontSize: 20, fontWeight: FontWeight.bold),
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: const CardThemeData(
        color: AppColors.cardDark,
        elevation: 0,
        margin: EdgeInsets.symmetric(vertical: 8),
      ),
      textTheme: _buildTextTheme(Brightness.dark),
      iconTheme: const IconThemeData(color: AppColors.textDark),
      useMaterial3: true,
    );
  }

  static TextTheme _buildTextTheme(Brightness brightness) {
    final baseTheme = brightness == Brightness.dark ? ThemeData.dark().textTheme : ThemeData.light().textTheme;
    final textColor = brightness == Brightness.dark ? AppColors.textDark : AppColors.textPrimary;
    final secondaryColor = brightness == Brightness.dark ? AppColors.textDark : AppColors.textSecondary;

    // We configure TextTheme with Noto Sans Telugu, using explicitly defined sizes 
    // to allow MediaQuery's textScaler to scale them dynamically across devices.
    return GoogleFonts.notoSansTeluguTextTheme(baseTheme).copyWith(
      displayLarge: TextStyle(color: textColor, fontWeight: FontWeight.bold),
      displayMedium: TextStyle(color: textColor, fontWeight: FontWeight.bold),
      displaySmall: TextStyle(color: textColor, fontWeight: FontWeight.bold),
      headlineLarge: TextStyle(color: textColor, fontWeight: FontWeight.w800),
      headlineMedium: TextStyle(color: textColor, fontWeight: FontWeight.w700),
      headlineSmall: TextStyle(color: textColor, fontWeight: FontWeight.w600),
      titleLarge: TextStyle(color: textColor, fontWeight: FontWeight.w600),
      titleMedium: TextStyle(color: textColor, fontWeight: FontWeight.w500),
      titleSmall: TextStyle(color: secondaryColor, fontWeight: FontWeight.w500),
      bodyLarge: TextStyle(color: textColor, fontWeight: FontWeight.normal),
      bodyMedium: TextStyle(color: secondaryColor, fontWeight: FontWeight.normal),
      bodySmall: TextStyle(color: secondaryColor, fontWeight: FontWeight.normal),
      labelLarge: TextStyle(color: textColor, fontWeight: FontWeight.w600),
      labelMedium: TextStyle(color: secondaryColor, fontWeight: FontWeight.w500),
      labelSmall: TextStyle(color: secondaryColor, fontWeight: FontWeight.w500),
    );
  }
}
