import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';

/// Application theme using Sora for tight geometric display headings
/// and Manrope for clean, high-contrast body typography.
abstract final class AppTheme {
  static ThemeData darkTheme() {
    final base = ThemeData.dark(useMaterial3: true);
    final manrope = GoogleFonts.manropeTextTheme(base.textTheme);

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      canvasColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.accent,
        secondary: AppColors.pureWhite,
        surface: AppColors.backgroundElevated,
        onPrimary: AppColors.pureWhite,
        onSecondary: AppColors.background,
        onSurface: AppColors.textPrimary,
      ),
      textTheme: manrope.copyWith(
        displayLarge: GoogleFonts.sora(
          fontSize: 64,
          fontWeight: FontWeight.w600,
          letterSpacing: -2.0,
          height: 1.05,
          color: AppColors.textPrimary,
        ),
        displayMedium: GoogleFonts.sora(
          fontSize: 48,
          fontWeight: FontWeight.w600,
          letterSpacing: -1.5,
          height: 1.08,
          color: AppColors.textPrimary,
        ),
        headlineLarge: GoogleFonts.sora(
          fontSize: 38,
          fontWeight: FontWeight.w600,
          letterSpacing: -1.1,
          height: 1.12,
          color: AppColors.textPrimary,
        ),
        headlineMedium: GoogleFonts.sora(
          fontSize: 28,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.7,
          height: 1.18,
          color: AppColors.textPrimary,
        ),
        titleLarge: GoogleFonts.sora(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
          color: AppColors.textPrimary,
        ),
        bodyLarge: GoogleFonts.manrope(
          fontSize: 17,
          fontWeight: FontWeight.w300,
          height: 1.65,
          letterSpacing: 0.1,
          color: AppColors.textSecondary,
        ),
        bodyMedium: GoogleFonts.manrope(
          fontSize: 15,
          fontWeight: FontWeight.w300,
          height: 1.6,
          letterSpacing: 0.1,
          color: AppColors.textSecondary,
        ),
        labelMedium: GoogleFonts.manrope(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 2.0,
          color: AppColors.textMuted,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0x0DFFFFFF),
        hintStyle: GoogleFonts.manrope(
          fontSize: 14,
          fontWeight: FontWeight.w300,
          color: AppColors.textMuted,
        ),
        labelStyle: GoogleFonts.manrope(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.pureWhite, width: 1.2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error, width: 1.2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      ),
    );
  }
}
