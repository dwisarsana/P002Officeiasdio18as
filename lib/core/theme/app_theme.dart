import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:bathroom_ai/core/constants/app_colors.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark, // Making both themes dark for cohesive Cyber-Arctic feel
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.accent,
        surface: AppColors.surface,
        tertiary: AppColors.primary,
        onSurface: AppColors.textMain,
      ),
      textTheme: GoogleFonts.dmSansTextTheme().copyWith(
        displayLarge: GoogleFonts.raleway(
          fontWeight: FontWeight.w900,
          color: AppColors.textMain,
          letterSpacing: -1.0,
        ),
        displayMedium: GoogleFonts.raleway(
          fontWeight: FontWeight.w800,
          color: AppColors.textMain,
          letterSpacing: -0.5,
        ),
        titleLarge: GoogleFonts.raleway(
          fontWeight: FontWeight.w700,
          color: AppColors.textMain,
        ),
        bodyLarge: GoogleFonts.dmSans(color: AppColors.textMain),
        bodyMedium: GoogleFonts.dmSans(color: AppColors.textSecondary),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: AppColors.textMain),
        titleTextStyle: TextStyle(
          color: AppColors.textMain,
          fontSize: 18,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return lightTheme; // Using same theme for consistency in this total redesign
  }
}
