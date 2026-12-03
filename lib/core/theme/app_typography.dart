import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Typography scale for NutroFactor using bundled offline fonts
/// (`PlusJakartaSans` for clean geometric UI hierarchy and `JetBrainsMono` for
/// high-precision tabular telemetry numbers).
///
/// All numeric styles enforce tabular figures (`FontFeature.tabularFigures()`)
/// so live macro counters, TDEE values, and rolling step telemetry never jitter
/// horizontally during animations.
abstract final class AppTypography {
  static const String sansFamily = 'PlusJakartaSans';
  static const String monoFamily = 'JetBrainsMono';

  static const List<FontFeature> tabularFigures = [
    FontFeature.tabularFigures(),
  ];

  static TextStyle displayHero(Color color) => TextStyle(
        fontFamily: sansFamily,
        fontSize: 42,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.5,
        height: 1.05,
        color: color,
        fontFeatures: tabularFigures,
      );

  static TextStyle displayMetric(Color color) => TextStyle(
        fontFamily: sansFamily,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
        height: 1.1,
        color: color,
        fontFeatures: tabularFigures,
      );

  static TextStyle headline(Color color) => TextStyle(
        fontFamily: sansFamily,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.4,
        height: 1.25,
        color: color,
      );

  static TextStyle title(Color color) => TextStyle(
        fontFamily: sansFamily,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        height: 1.3,
        color: color,
      );

  static TextStyle subtitle(Color color) => TextStyle(
        fontFamily: sansFamily,
        fontSize: 13,
        fontWeight: FontWeight.w500,
        height: 1.35,
        color: color,
      );

  static TextStyle body(Color color) => TextStyle(
        fontFamily: sansFamily,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: color,
      );

  static TextStyle bodyMuted(Color color) => TextStyle(
        fontFamily: sansFamily,
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: color,
      );

  static TextStyle caption(Color color) => TextStyle(
        fontFamily: sansFamily,
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.4,
        height: 1.3,
        color: color,
      );

  static TextStyle microLabel(Color color) => TextStyle(
        fontFamily: sansFamily,
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.1,
        height: 1.2,
        color: color,
      );

  static TextStyle monoNumber(
    Color color, {
    double size = 16,
    FontWeight weight = FontWeight.w600,
  }) =>
      TextStyle(
        fontFamily: monoFamily,
        fontSize: size,
        fontWeight: weight,
        letterSpacing: -0.3,
        height: 1.15,
        color: color,
        fontFeatures: tabularFigures,
      );

  /// Builds a Material 3 [TextTheme] synchronized with the active [MonoPalette].
  static TextTheme textTheme(MonoPalette palette) {
    return TextTheme(
      displayLarge: displayHero(palette.emphasis),
      displayMedium: displayMetric(palette.emphasis),
      displaySmall: displayMetric(palette.emphasis).copyWith(
        fontSize: 24,
        letterSpacing: -0.6,
      ),
      headlineLarge: headline(palette.primary),
      headlineMedium: headline(palette.primary),
      headlineSmall: title(palette.primary),
      titleLarge: headline(palette.primary),
      titleMedium: title(palette.primary),
      titleSmall: subtitle(palette.primary),
      bodyLarge: body(palette.primary),
      bodyMedium: body(palette.primary),
      bodySmall: bodyMuted(palette.secondary),
      labelLarge: subtitle(palette.primary),
      labelMedium: caption(palette.secondary),
      labelSmall: microLabel(palette.secondary),
    ).apply(fontFamily: sansFamily);
  }
}
