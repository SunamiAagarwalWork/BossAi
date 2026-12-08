import 'package:flutter/material.dart';

/// Centralized color palette for BossAi's dark astronomical/biotech aesthetic.
abstract final class AppColors {
  // Primary dark canvas
  static const Color background = Color(0xFF05060F);
  static const Color backgroundElevated = Color(0xFF0A0C1B);
  static const Color surfaceGlass = Color(0x14FFFFFF);
  static const Color surfaceGlassStrong = Color(0x1FFFFFFF);

  // Subtle indigo/violet radial glow & restrained brand accent
  static const Color accent = Color(0xFF6C63FF);
  static const Color accentSoft = Color(0x336C63FF);
  static const Color ambientIndigo = Color(0xFF1A1642);
  static const Color ambientViolet = Color(0xFF281C59);

  // Pure white animation & light-beam system
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color beamCore = Color(0xFFFFFFFF);
  static const Color beamHalo = Color(0x66FFFFFF);
  static const Color lineSubtle = Color(0x28FFFFFF);
  static const Color lineBright = Color(0xB3FFFFFF);

  // Typography
  static const Color textPrimary = Color(0xFFF8F9FF);
  static const Color textSecondary = Color(0xFFB4B9D6);
  static const Color textMuted = Color(0xFF7B82A6);

  // Borders
  static const Color borderSubtle = Color(0x1FFFFFFF);
  static const Color borderActive = Color(0x55FFFFFF);
  static const Color borderAccent = Color(0x666C63FF);

  // Status
  static const Color success = Color(0xFF4ADE80);
  static const Color error = Color(0xFFF87171);

  /// Version-safe opacity helper compatible across all Flutter stable releases.
  static Color alpha(Color color, double opacity) {
    final clamped = opacity.clamp(0.0, 1.0);
    return color.withAlpha((clamped * 255).round());
  }
}
