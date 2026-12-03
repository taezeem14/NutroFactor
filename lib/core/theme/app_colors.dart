import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// Strict pure-obsidian monochromatic color tokens for NutroFactor.
///
/// Zero chromatic hues are permitted anywhere in the design system; visual
/// hierarchy is expressed strictly through luminance, elevation, and 1px
/// hairline geometry.
abstract final class AppColors {
  // Obsidian Dark Scale
  static const Color voidBlack = Color(0xFF000000);
  static const Color obsidian = Color(0xFF09090B);
  static const Color charcoal = Color(0xFF121215);
  static const Color elevated = Color(0xFF18181B);
  static const Color hairline = Color(0xFF27272A);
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
}

/// Semantic monochromatic palette attached to [ThemeData.extensions].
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

  /// Foreground ink color rendered on top of [emphasis] fills.
  Color get onEmphasis => isDark ? AppColors.voidBlack : AppColors.pureWhite;

  /// Foreground ink color rendered on top of [primary] fills.
  Color get onPrimary => isDark ? AppColors.voidBlack : AppColors.pureWhite;

  /// Pure obsidian dark monochrome preset.
  static MonoPalette dark({bool highContrast = false}) {
    if (highContrast) {
      return const MonoPalette(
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
      );
    }

    return const MonoPalette(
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
    );
  }

  /// Crisp alabaster light monochrome preset.
  static MonoPalette light({bool highContrast = false}) {
    if (highContrast) {
      return const MonoPalette(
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
      );
    }

    return const MonoPalette(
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
  }) {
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
      isDark: isDark ?? this.isDark,
      isHighContrast: isHighContrast ?? this.isHighContrast,
      borderWidth: borderWidth ?? this.borderWidth,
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
        other.borderWidth == borderWidth;
  }

  @override
  int get hashCode => Object.hash(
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
      );
}

/// Convenience accessor for the active [MonoPalette] on any [BuildContext].
extension MonoPaletteContext on BuildContext {
  MonoPalette get mono =>
      Theme.of(this).extension<MonoPalette>() ?? MonoPalette.dark();
}
