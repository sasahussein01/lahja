import 'package:flutter/material.dart';

/// Spacing scale. Every gap in the app comes from here.
class Space {
  static const double x1 = 4;
  static const double x2 = 8;
  static const double x3 = 12;
  static const double x4 = 16;
  static const double x5 = 20;
  static const double x6 = 24;
  static const double x7 = 32;
  static const double x8 = 44;
}

/// Corner radii.
class Radii {
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 22;
  static const double xl = 28;
  static const double pill = 999;
}

/// The palette. One accent (clay), warm neutrals, calm status colours.
/// Both variants are checked for AA contrast on their own backgrounds.
class AppColors {
  const AppColors({
    required this.bg,
    required this.surface,
    required this.surfaceAlt,
    required this.surfaceSunken,
    required this.ink,
    required this.inkSoft,
    required this.inkFaint,
    required this.line,
    required this.primary,
    required this.primaryInk,
    required this.primarySoft,
    required this.success,
    required this.successSoft,
    required this.danger,
    required this.dangerSoft,
    required this.warn,
  });

  final Color bg;
  final Color surface;
  final Color surfaceAlt;
  final Color surfaceSunken;
  final Color ink;
  final Color inkSoft;
  final Color inkFaint;
  final Color line;
  final Color primary;
  final Color primaryInk;
  final Color primarySoft;
  final Color success;
  final Color successSoft;
  final Color danger;
  final Color dangerSoft;
  final Color warn;

  static const AppColors light = AppColors(
    bg: Color(0xFFFAF7F2),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFF3EDE4),
    surfaceSunken: Color(0xFFEFE8DD),
    ink: Color(0xFF1B1714),
    inkSoft: Color(0xFF5B5348),
    inkFaint: Color(0xFF8C8375),
    line: Color(0xFFE6DCCE),
    primary: Color(0xFFA9502B),
    primaryInk: Color(0xFFFFFFFF),
    primarySoft: Color(0xFFF7E8DF),
    success: Color(0xFF2E7256),
    successSoft: Color(0xFFE2F0E9),
    danger: Color(0xFFAF3527),
    dangerSoft: Color(0xFFF9E5E1),
    warn: Color(0xFF8A5E12),
  );

  static const AppColors dark = AppColors(
    bg: Color(0xFF131110),
    surface: Color(0xFF1D1A17),
    surfaceAlt: Color(0xFF262119),
    surfaceSunken: Color(0xFF2C2620),
    ink: Color(0xFFF6F0E7),
    inkSoft: Color(0xFFB4AA9C),
    inkFaint: Color(0xFF8A8073),
    line: Color(0xFF352F28),
    primary: Color(0xFFE68B62),
    primaryInk: Color(0xFF241009),
    primarySoft: Color(0xFF3A241A),
    success: Color(0xFF7CC4A1),
    successSoft: Color(0xFF1D2E26),
    danger: Color(0xFFF08C7C),
    dangerSoft: Color(0xFF33201C),
    warn: Color(0xFFD9A94F),
  );

  static AppColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}
