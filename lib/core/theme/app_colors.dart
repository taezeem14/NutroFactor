import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// Monochromatic & MacroFactor Studio color tokens for NutroFactor.
///
/// Structural surfaces use a deep matte obsidian / alabaster monochromatic scale
/// with 1px hairline geometry, paired with an optional scientific data-viz
/// accent palette (`studioColors`) that automatically collapses to crisp
/// grayscale luminance shades when Pure Monochrome mode is selected.
abstract final class AppColors {
  // Obsidian Dark Scale
  static const Color voidBlack = Color(0xFF000000);
  static const Color obsidian = Color(0xFF09090B);
  static const Color charcoal = Color(0xFF121216);
  static const Color elevated = Color(0xFF1A1A20);
  static const Color hairline = Color(0xFF23232A);
  static const Color graphite = Color(0xFF52525B);
  static const Color silver = Color(0xFFA1A1AA);
  static const Color alabaster = Color(0xFFFAFAFA);
  static const Color pureWhite = Color(0xFFFFFFFF);

  // High-Contrast Dark Intermediate Tone
  static const Color platinum = Color(0xFFD4D4D8);

  // Monochrome Light Scale
  static const Color lightCanvas = Color(0xFFFFFFFF);
  static const Color lightSurface = Color(0xFFFAFAFA);
  static const Color lightCard = Color(0xFFF4F4F5);
  static const Color lightElevated = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE4E4E7);
  static const Color lightMuted = Color(0xFFA1A1AA);
  static const Color lightSecondary = Color(0xFF52525B);
  static const Color lightPrimary = Color(0xFF18181B);
  static const Color lightEmphasis = Color(0xFF000000);

  // MacroFactor Studio Scientific Data-Viz Accents
  /// Expenditure / TDEE, Step bars, Deficit/Target line.
  static const Color coral = Color(0xFFE8734A);

  /// Weight Trend spline & nodes.
  static const Color violet = Color(0xFF8B7CF6);

  /// Energy Balance bars, Protein, Pinned Nutrient bars.
  static const Color cobalt = Color(0xFF5B8DEF);

  /// Carbs, Weigh-in habit consistency matrix.
  static const Color emerald = Color(0xFF34D399);

  /// Fat, Fasting metabolic sparks.
  static const Color amber = Color(0xFFEAB308);

  /// Hydration wave & bars, Micronutrients.
  static const Color cyan = Color(0xFF38BDF8);

  // Pure Monochrome Grayscale Fallback Accents (Dark)
  static const Color _darkMonoEmerald = Color(0xFFB4B4BD);
  static const Color _darkMonoCyan = Color(0xFF8C8C96);

  // Pure Monochrome Grayscale Fallback Accents (Light)
  static const Color _lightMonoCobalt = Color(0xFF3F3F46);
  static const Color _lightMonoAmber = Color(0xFF71717A);
  static const Color _lightMonoCyan = Color(0xFF63636D);
}

/// Semantic palette attached to [ThemeData.extensions].
@immutable
class MonoPalette extends ThemeExtension<MonoPalette> {
  const MonoPalette({
    required this.canvas,
    required this.surface,
    required this.card,
    required this.elevated,
    required this.border,
    required this.muted,
    required this.secondary,
    required this.primary,
    required this.emphasis,
    required this.isDark,
    required this.isHighContrast,
    required this.borderWidth,
    this.studioColors = true,
    this.coral = AppColors.coral,
    this.violet = AppColors.violet,
    this.cobalt = AppColors.cobalt,
    this.emerald = AppColors.emerald,
    this.amber = AppColors.amber,
    this.cyan = AppColors.cyan,
  });

  /// Deepest background layer (pure OLED black in dark mode, pure white in light).
  final Color canvas;

  /// Primary scaffold/viewport background.
  final Color surface;

  /// Matte card and input container surface.
  final Color card;

  /// Elevated container, modal sheet, and dialog surface.
  final Color elevated;

  /// Crisp hairline divider and container border color.
  final Color border;

  /// Muted hints, disabled controls, and low-priority metadata.
  final Color muted;

  /// Secondary labels, subtitles, and captions.
  final Color secondary;

  /// Primary body copy, titles, and active icons.
  final Color primary;

  /// Maximum-contrast hero numerals, active fills, and primary CTA backgrounds.
  final Color emphasis;

  /// Whether this palette targets a dark brightness appearance.
  final bool isDark;

  /// Whether high-contrast accessibility elevation & strokes are enabled.
  final bool isHighContrast;

  /// Standard border stroke width (`1.5` in high-contrast mode, `1.0` otherwise).
  final double borderWidth;

  /// Whether MacroFactor Studio scientific data-viz colors are enabled.
  final bool studioColors;

  /// Expenditure / TDEE, Step bars, and Deficit/Target accent.
  final Color coral;

  /// Weight Trend spline & nodes accent.
  final Color violet;

  /// Energy Balance bars, Protein, and Pinned Nutrient accent.
  final Color cobalt;

  /// Carbs and Weigh-in habit consistency matrix accent.
  final Color emerald;

  /// Fat and Fasting metabolic sparks accent.
  final Color amber;

  /// Hydration wave & bars and Micronutrients accent.
  final Color cyan;

  /// Foreground ink color rendered on top of [emphasis] fills.
  Color get onEmphasis => isDark ? AppColors.voidBlack : AppColors.pureWhite;

  /// Foreground ink color rendered on top of [primary] fills.
  Color get onPrimary => isDark ? AppColors.voidBlack : AppColors.pureWhite;

  /// Expenditure / TDEE telemetry accent.
  Color get accentExpenditure => coral;

  /// Weight Trend smoothed curve & scatter node accent.
  Color get accentWeightTrend => violet;

  /// Energy Balance surplus/deficit bar accent.
  Color get accentEnergyBalance => cobalt;

  /// Protein macro & pinned nutrient bar accent.
  Color get accentProtein => cobalt;

  /// Carbohydrate macro bar accent.
  Color get accentCarbs => emerald;

  /// Dietary fat macro & fasting spark accent.
  Color get accentFat => amber;

  /// Daily step bar telemetry accent.
  Color get accentSteps => coral;

  /// Hydration wave & micronutrient accent.
  Color get accentHydration => cyan;

  /// Weigh-in habit consistency matrix accent.
  Color get accentHabitWeigh => emerald;

  /// Food logging habit consistency matrix accent.
  Color get accentHabitFood => coral;

  /// Deep obsidian dark preset with optional Studio scientific accents.
  static MonoPalette dark({
    bool highContrast = false,
    bool studioColors = true,
  }) {
    if (highContrast) {
      return studioColors
          ? const MonoPalette(
              canvas: AppColors.voidBlack,
              surface: AppColors.voidBlack,
              card: AppColors.obsidian,
              elevated: AppColors.charcoal,
              border: AppColors.silver,
              muted: AppColors.silver,
              secondary: AppColors.platinum,
              primary: AppColors.pureWhite,
              emphasis: AppColors.pureWhite,
              isDark: true,
              isHighContrast: true,
              borderWidth: 1.5,
              studioColors: true,
              coral: AppColors.coral,
              violet: AppColors.violet,
              cobalt: AppColors.cobalt,
              emerald: AppColors.emerald,
              amber: AppColors.amber,
              cyan: AppColors.cyan,
            )
          : const MonoPalette(
              canvas: AppColors.voidBlack,
              surface: AppColors.voidBlack,
              card: AppColors.obsidian,
              elevated: AppColors.charcoal,
              border: AppColors.silver,
              muted: AppColors.silver,
              secondary: AppColors.platinum,
              primary: AppColors.pureWhite,
              emphasis: AppColors.pureWhite,
              isDark: true,
              isHighContrast: true,
              borderWidth: 1.5,
              studioColors: false,
              coral: AppColors.pureWhite,
              violet: AppColors.pureWhite,
              cobalt: AppColors.alabaster,
              emerald: AppColors.platinum,
              amber: AppColors.platinum,
              cyan: AppColors.silver,
            );
    }

    return studioColors
        ? const MonoPalette(
            canvas: AppColors.voidBlack,
            surface: AppColors.obsidian,
            card: AppColors.charcoal,
            elevated: AppColors.elevated,
            border: AppColors.hairline,
            muted: AppColors.graphite,
            secondary: AppColors.silver,
            primary: AppColors.alabaster,
            emphasis: AppColors.pureWhite,
            isDark: true,
            isHighContrast: false,
            borderWidth: 1.0,
            studioColors: true,
            coral: AppColors.coral,
            violet: AppColors.violet,
            cobalt: AppColors.cobalt,
            emerald: AppColors.emerald,
            amber: AppColors.amber,
            cyan: AppColors.cyan,
          )
        : const MonoPalette(
            canvas: AppColors.voidBlack,
            surface: AppColors.obsidian,
            card: AppColors.charcoal,
            elevated: AppColors.elevated,
            border: AppColors.hairline,
            muted: AppColors.graphite,
            secondary: AppColors.silver,
            primary: AppColors.alabaster,
            emphasis: AppColors.pureWhite,
            isDark: true,
            isHighContrast: false,
            borderWidth: 1.0,
            studioColors: false,
            coral: AppColors.pureWhite,
            violet: AppColors.alabaster,
            cobalt: AppColors.platinum,
            emerald: AppColors._darkMonoEmerald,
            amber: AppColors.silver,
            cyan: AppColors._darkMonoCyan,
          );
  }

  /// Crisp alabaster light preset with optional Studio scientific accents.
  static MonoPalette light({
    bool highContrast = false,
    bool studioColors = true,
  }) {
    if (highContrast) {
      return studioColors
          ? const MonoPalette(
              canvas: AppColors.pureWhite,
              surface: AppColors.pureWhite,
              card: AppColors.lightSurface,
              elevated: AppColors.pureWhite,
              border: AppColors.graphite,
              muted: AppColors.graphite,
              secondary: AppColors.hairline,
              primary: AppColors.voidBlack,
              emphasis: AppColors.voidBlack,
              isDark: false,
              isHighContrast: true,
              borderWidth: 1.5,
              studioColors: true,
              coral: AppColors.coral,
              violet: AppColors.violet,
              cobalt: AppColors.cobalt,
              emerald: AppColors.emerald,
              amber: AppColors.amber,
              cyan: AppColors.cyan,
            )
          : const MonoPalette(
              canvas: AppColors.pureWhite,
              surface: AppColors.pureWhite,
              card: AppColors.lightSurface,
              elevated: AppColors.pureWhite,
              border: AppColors.graphite,
              muted: AppColors.graphite,
              secondary: AppColors.hairline,
              primary: AppColors.voidBlack,
              emphasis: AppColors.voidBlack,
              isDark: false,
              isHighContrast: true,
              borderWidth: 1.5,
              studioColors: false,
              coral: AppColors.voidBlack,
              violet: AppColors.voidBlack,
              cobalt: AppColors.obsidian,
              emerald: AppColors.charcoal,
              amber: AppColors.hairline,
              cyan: AppColors.graphite,
            );
    }

    return studioColors
        ? const MonoPalette(
            canvas: AppColors.lightCanvas,
            surface: AppColors.lightSurface,
            card: AppColors.lightCard,
            elevated: AppColors.lightElevated,
            border: AppColors.lightBorder,
            muted: AppColors.lightMuted,
            secondary: AppColors.lightSecondary,
            primary: AppColors.lightPrimary,
            emphasis: AppColors.lightEmphasis,
            isDark: false,
            isHighContrast: false,
            borderWidth: 1.0,
            studioColors: true,
            coral: AppColors.coral,
            violet: AppColors.violet,
            cobalt: AppColors.cobalt,
            emerald: AppColors.emerald,
            amber: AppColors.amber,
            cyan: AppColors.cyan,
          )
        : const MonoPalette(
            canvas: AppColors.lightCanvas,
            surface: AppColors.lightSurface,
            card: AppColors.lightCard,
            elevated: AppColors.lightElevated,
            border: AppColors.lightBorder,
            muted: AppColors.lightMuted,
            secondary: AppColors.lightSecondary,
            primary: AppColors.lightPrimary,
            emphasis: AppColors.lightEmphasis,
            isDark: false,
            isHighContrast: false,
            borderWidth: 1.0,
            studioColors: false,
            coral: AppColors.lightEmphasis,
            violet: AppColors.lightPrimary,
            cobalt: AppColors._lightMonoCobalt,
            emerald: AppColors.lightSecondary,
            amber: AppColors._lightMonoAmber,
            cyan: AppColors._lightMonoCyan,
          );
  }

  @override
  MonoPalette copyWith({
    Color? canvas,
    Color? surface,
    Color? card,
    Color? elevated,
    Color? border,
    Color? muted,
    Color? secondary,
    Color? primary,
    Color? emphasis,
    bool? isDark,
    bool? isHighContrast,
    double? borderWidth,
    bool? studioColors,
    Color? coral,
    Color? violet,
    Color? cobalt,
    Color? emerald,
    Color? amber,
    Color? cyan,
  }) {
    final bool nextIsDark = isDark ?? this.isDark;
    final bool nextHighContrast = isHighContrast ?? this.isHighContrast;
    final bool nextStudioColors = studioColors ?? this.studioColors;
    final bool accentModeChanged = nextStudioColors != this.studioColors ||
        nextIsDark != this.isDark ||
        nextHighContrast != this.isHighContrast;
    final MonoPalette defaults = nextIsDark
        ? MonoPalette.dark(
            highContrast: nextHighContrast,
            studioColors: nextStudioColors,
          )
        : MonoPalette.light(
            highContrast: nextHighContrast,
            studioColors: nextStudioColors,
          );

    return MonoPalette(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      card: card ?? this.card,
      elevated: elevated ?? this.elevated,
      border: border ?? this.border,
      muted: muted ?? this.muted,
      secondary: secondary ?? this.secondary,
      primary: primary ?? this.primary,
      emphasis: emphasis ?? this.emphasis,
      isDark: nextIsDark,
      isHighContrast: nextHighContrast,
      borderWidth: borderWidth ?? this.borderWidth,
      studioColors: nextStudioColors,
      coral: coral ?? (accentModeChanged ? defaults.coral : this.coral),
      violet: violet ?? (accentModeChanged ? defaults.violet : this.violet),
      cobalt: cobalt ?? (accentModeChanged ? defaults.cobalt : this.cobalt),
      emerald: emerald ?? (accentModeChanged ? defaults.emerald : this.emerald),
      amber: amber ?? (accentModeChanged ? defaults.amber : this.amber),
      cyan: cyan ?? (accentModeChanged ? defaults.cyan : this.cyan),
    );
  }

  @override
  MonoPalette lerp(covariant ThemeExtension<MonoPalette>? other, double t) {
    if (other is! MonoPalette) {
      return this;
    }

    return MonoPalette(
      canvas: Color.lerp(canvas, other.canvas, t) ?? canvas,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      card: Color.lerp(card, other.card, t) ?? card,
      elevated: Color.lerp(elevated, other.elevated, t) ?? elevated,
      border: Color.lerp(border, other.border, t) ?? border,
      muted: Color.lerp(muted, other.muted, t) ?? muted,
      secondary: Color.lerp(secondary, other.secondary, t) ?? secondary,
      primary: Color.lerp(primary, other.primary, t) ?? primary,
      emphasis: Color.lerp(emphasis, other.emphasis, t) ?? emphasis,
      isDark: t < 0.5 ? isDark : other.isDark,
      isHighContrast: t < 0.5 ? isHighContrast : other.isHighContrast,
      borderWidth: lerpDouble(borderWidth, other.borderWidth, t) ?? borderWidth,
      studioColors: t < 0.5 ? studioColors : other.studioColors,
      coral: Color.lerp(coral, other.coral, t) ?? coral,
      violet: Color.lerp(violet, other.violet, t) ?? violet,
      cobalt: Color.lerp(cobalt, other.cobalt, t) ?? cobalt,
      emerald: Color.lerp(emerald, other.emerald, t) ?? emerald,
      amber: Color.lerp(amber, other.amber, t) ?? amber,
      cyan: Color.lerp(cyan, other.cyan, t) ?? cyan,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MonoPalette &&
        other.canvas == canvas &&
        other.surface == surface &&
        other.card == card &&
        other.elevated == elevated &&
        other.border == border &&
        other.muted == muted &&
        other.secondary == secondary &&
        other.primary == primary &&
        other.emphasis == emphasis &&
        other.isDark == isDark &&
        other.isHighContrast == isHighContrast &&
        other.borderWidth == borderWidth &&
        other.studioColors == studioColors &&
        other.coral == coral &&
        other.violet == violet &&
        other.cobalt == cobalt &&
        other.emerald == emerald &&
        other.amber == amber &&
        other.cyan == cyan;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        canvas,
        surface,
        card,
        elevated,
        border,
        muted,
        secondary,
        primary,
        emphasis,
        isDark,
        isHighContrast,
        borderWidth,
        studioColors,
        coral,
        violet,
        cobalt,
        emerald,
        amber,
        cyan,
      ]);
}

/// Convenience accessor for the active [MonoPalette] on any [BuildContext].
extension MonoPaletteContext on BuildContext {
  MonoPalette get mono =>
      Theme.of(this).extension<MonoPalette>() ?? MonoPalette.dark();
}
