import 'package:flutter/material.dart';

import 'tokens.dart';

/// The single type scale. Sizes are tuned for Arabic: generous line height,
/// no negative tracking, and weights that hold up at small sizes.
TextTheme buildTextTheme(AppColors c) {
  return TextTheme(
    displaySmall: TextStyle(
      fontFamily: 'PlexArabic',
      fontSize: 30,
      height: 1.25,
      fontWeight: FontWeight.w700,
      color: c.ink,
    ),
    headlineMedium: TextStyle(
      fontFamily: 'PlexArabic',
      fontSize: 23,
      height: 1.35,
      fontWeight: FontWeight.w700,
      color: c.ink,
    ),
    headlineSmall: TextStyle(
      fontFamily: 'PlexArabic',
      fontSize: 19,
      height: 1.4,
      fontWeight: FontWeight.w600,
      color: c.ink,
    ),
    titleMedium: TextStyle(
      fontFamily: 'PlexArabic',
      fontSize: 16,
      height: 1.5,
      fontWeight: FontWeight.w600,
      color: c.ink,
    ),
    titleSmall: TextStyle(
      fontFamily: 'PlexArabic',
      fontSize: 14,
      height: 1.5,
      fontWeight: FontWeight.w600,
      color: c.inkSoft,
    ),
    bodyLarge: TextStyle(
      fontFamily: 'PlexArabic',
      fontSize: 17,
      height: 1.75,
      fontWeight: FontWeight.w400,
      color: c.ink,
    ),
    bodyMedium: TextStyle(
      fontFamily: 'PlexArabic',
      fontSize: 15,
      height: 1.7,
      fontWeight: FontWeight.w400,
      color: c.ink,
    ),
    bodySmall: TextStyle(
      fontFamily: 'PlexArabic',
      fontSize: 13,
      height: 1.6,
      fontWeight: FontWeight.w400,
      color: c.inkSoft,
    ),
    labelLarge: TextStyle(
      fontFamily: 'PlexArabic',
      fontSize: 15,
      height: 1.3,
      fontWeight: FontWeight.w600,
      color: c.ink,
    ),
    labelMedium: TextStyle(
      fontFamily: 'PlexArabic',
      fontSize: 13,
      height: 1.3,
      fontWeight: FontWeight.w500,
      color: c.inkSoft,
    ),
    labelSmall: TextStyle(
      fontFamily: 'PlexArabic',
      fontSize: 11.5,
      height: 1.3,
      fontWeight: FontWeight.w500,
      color: c.inkFaint,
    ),
  );
}

ThemeData buildTheme(Brightness brightness) {
  final c = brightness == Brightness.dark ? AppColors.dark : AppColors.light;
  final textTheme = buildTextTheme(c);
  final scheme = ColorScheme(
    brightness: brightness,
    primary: c.primary,
    onPrimary: c.primaryInk,
    primaryContainer: c.primarySoft,
    onPrimaryContainer: c.ink,
    secondary: c.ink,
    onSecondary: c.bg,
    secondaryContainer: c.surfaceAlt,
    onSecondaryContainer: c.ink,
    tertiary: c.success,
    onTertiary: c.bg,
    error: c.danger,
    onError: Colors.white,
    errorContainer: c.dangerSoft,
    onErrorContainer: c.ink,
    surface: c.surface,
    onSurface: c.ink,
    surfaceContainerHighest: c.surfaceAlt,
    outline: c.line,
    outlineVariant: c.line,
    shadow: const Color(0x22000000),
    scrim: const Color(0x66000000),
    inverseSurface: c.ink,
    onInverseSurface: c.bg,
    inversePrimary: c.primarySoft,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: 'PlexArabic',
    colorScheme: scheme,
    scaffoldBackgroundColor: c.bg,
    textTheme: textTheme,
    splashFactory: InkSparkle.splashFactory,
    dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
    appBarTheme: AppBarTheme(
      backgroundColor: c.bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: textTheme.headlineSmall,
      iconTheme: IconThemeData(color: c.ink, size: 22),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.ink,
      contentTextStyle: TextStyle(
        fontFamily: 'PlexArabic',
        fontSize: 14,
        height: 1.5,
        color: c.bg,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.md),
      ),
      insetPadding: const EdgeInsets.all(Space.x4),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.xl)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.lg),
      ),
      titleTextStyle: textTheme.headlineSmall,
      contentTextStyle: textTheme.bodyMedium,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.surface,
      hintStyle: textTheme.bodyMedium?.copyWith(color: c.inkFaint),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: Space.x4,
        vertical: Space.x4,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        borderSide: BorderSide(color: c.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        borderSide: BorderSide(color: c.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        borderSide: BorderSide(color: c.primary, width: 1.6),
      ),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: c.primary,
      selectionColor: c.primary.withValues(alpha: 0.22),
      selectionHandleColor: c.primary,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: c.primary,
      linearTrackColor: c.surfaceAlt,
      circularTrackColor: c.surfaceAlt,
    ),
  );
}
