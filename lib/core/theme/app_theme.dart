import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_typography.dart';

/// Material 3 studio-monochromatic themes for NutroFactor.
abstract final class AppTheme {
  static ThemeData dark({
    bool highContrast = false,
    bool studioColors = true,
  }) {
    final MonoPalette palette = MonoPalette.dark(
      highContrast: highContrast,
      studioColors: studioColors,
    );
    return _buildTheme(palette, Brightness.dark);
  }

  static ThemeData light({
    bool highContrast = false,
    bool studioColors = true,
  }) {
    final MonoPalette palette = MonoPalette.light(
      highContrast: highContrast,
      studioColors: studioColors,
    );
    return _buildTheme(palette, Brightness.light);
  }

  static ThemeData _buildTheme(MonoPalette palette, Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    final TextTheme textTheme = AppTypography.textTheme(palette);

    final ColorScheme colorScheme = ColorScheme(
      brightness: brightness,
      primary: palette.emphasis,
      onPrimary: palette.onEmphasis,
      primaryContainer: palette.elevated,
      onPrimaryContainer: palette.primary,
      secondary: palette.primary,
      onSecondary: palette.onPrimary,
      secondaryContainer: palette.card,
      onSecondaryContainer: palette.primary,
      tertiary: palette.secondary,
      onTertiary: palette.onEmphasis,
      tertiaryContainer: palette.card,
      onTertiaryContainer: palette.secondary,
      error: palette.emphasis,
      onError: palette.onEmphasis,
      errorContainer: palette.elevated,
      onErrorContainer: palette.emphasis,
      surface: palette.surface,
      onSurface: palette.primary,
      surfaceDim: palette.canvas,
      surfaceBright: palette.elevated,
      surfaceContainerLowest: palette.canvas,
      surfaceContainerLow: palette.surface,
      surfaceContainer: palette.card,
      surfaceContainerHigh: palette.elevated,
      surfaceContainerHighest: palette.elevated,
      onSurfaceVariant: palette.secondary,
      outline: palette.border,
      outlineVariant: palette.border,
      shadow: AppColors.voidBlack,
      scrim: AppColors.voidBlack,
      inverseSurface: palette.primary,
      onInverseSurface: palette.canvas,
      inversePrimary: palette.canvas,
      surfaceTint: Colors.transparent,
    );

    final BorderSide defaultBorder = BorderSide(
      color: palette.border,
      width: palette.borderWidth,
    );

    final BorderSide focusedBorder = BorderSide(
      color: palette.emphasis,
      width: palette.isHighContrast ? 2.0 : 1.5,
    );

    final OutlineInputBorder inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: defaultBorder,
    );

    final OutlineInputBorder focusedInputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: focusedBorder,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: AppTypography.sansFamily,
      colorScheme: colorScheme,
      extensions: <ThemeExtension<dynamic>>[palette],
      scaffoldBackgroundColor: palette.canvas,
      canvasColor: palette.canvas,
      splashColor: palette.primary.withValues(alpha: 0.06),
      highlightColor: palette.primary.withValues(alpha: 0.04),
      hoverColor: palette.primary.withValues(alpha: 0.04),
      focusColor: palette.emphasis.withValues(alpha: 0.12),
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      iconTheme: IconThemeData(color: palette.primary, size: 18),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.fuchsia: FadeForwardsPageTransitionsBuilder(),
        },
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: palette.emphasis,
        selectionColor: palette.emphasis.withValues(alpha: 0.22),
        selectionHandleColor: palette.emphasis,
      ),
      appBarTheme: AppBarThemeData(
        backgroundColor: palette.canvas,
        foregroundColor: palette.primary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 16,
        titleTextStyle: AppTypography.headline(palette.primary),
        iconTheme: IconThemeData(color: palette.primary, size: 18),
        actionsIconTheme: IconThemeData(color: palette.primary, size: 18),
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light.copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: palette.canvas,
                systemNavigationBarIconBrightness: Brightness.light,
              )
            : SystemUiOverlayStyle.dark.copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: palette.canvas,
                systemNavigationBarIconBrightness: Brightness.dark,
              ),
      ),
      cardTheme: CardThemeData(
        color: palette.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: defaultBorder,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: palette.border,
        thickness: palette.borderWidth,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: palette.card,
        hoverColor: palette.elevated.withValues(alpha: 0.72),
        isDense: false,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        hintStyle: AppTypography.bodyMuted(palette.muted),
        labelStyle: AppTypography.subtitle(palette.secondary),
        floatingLabelStyle: AppTypography.caption(palette.primary).copyWith(
          fontWeight: FontWeight.w600,
        ),
        helperStyle: AppTypography.caption(palette.muted),
        errorStyle: AppTypography.caption(palette.emphasis),
        prefixIconColor: palette.secondary,
        suffixIconColor: palette.secondary,
        border: inputBorder,
        enabledBorder: inputBorder,
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: palette.border.withValues(alpha: 0.5),
            width: palette.borderWidth,
          ),
        ),
        focusedBorder: focusedInputBorder,
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: palette.primary,
            width: palette.borderWidth,
          ),
        ),
        focusedErrorBorder: focusedInputBorder,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          elevation: const WidgetStatePropertyAll<double>(0),
          shadowColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
          surfaceTintColor: const WidgetStatePropertyAll<Color>(
            Colors.transparent,
          ),
          minimumSize: const WidgetStatePropertyAll<Size>(Size(0, 48)),
          padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
            EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          ),
          shape: WidgetStatePropertyAll<OutlinedBorder>(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          textStyle: WidgetStatePropertyAll<TextStyle>(
            AppTypography.title(palette.onEmphasis).copyWith(
              fontSize: 14,
              letterSpacing: -0.1,
            ),
          ),
          backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
            if (states.contains(WidgetState.disabled)) {
              return palette.border;
            }
            if (states.contains(WidgetState.pressed)) {
              return palette.emphasis.withValues(alpha: 0.86);
            }
            return palette.emphasis;
          }),
          foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
            if (states.contains(WidgetState.disabled)) {
              return palette.muted;
            }
            return palette.onEmphasis;
          }),
          overlayColor: WidgetStatePropertyAll<Color>(
            palette.onEmphasis.withValues(alpha: 0.08),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          elevation: const WidgetStatePropertyAll<double>(0),
          minimumSize: const WidgetStatePropertyAll<Size>(Size(0, 48)),
          padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
            EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          ),
          shape: WidgetStatePropertyAll<OutlinedBorder>(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          textStyle: WidgetStatePropertyAll<TextStyle>(
            AppTypography.title(palette.primary).copyWith(fontSize: 14),
          ),
          side: WidgetStateProperty.resolveWith<BorderSide>((states) {
            if (states.contains(WidgetState.disabled)) {
              return BorderSide(
                color: palette.border.withValues(alpha: 0.5),
                width: palette.borderWidth,
              );
            }
            if (states.contains(WidgetState.pressed) ||
                states.contains(WidgetState.focused)) {
              return focusedBorder;
            }
            return defaultBorder;
          }),
          foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
            if (states.contains(WidgetState.disabled)) {
              return palette.muted;
            }
            return palette.primary;
          }),
          backgroundColor: WidgetStatePropertyAll<Color>(
            palette.card.withValues(alpha: 0.6),
          ),
          overlayColor: WidgetStatePropertyAll<Color>(
            palette.primary.withValues(alpha: 0.08),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll<Size>(Size(0, 40)),
          padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
            EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
          shape: WidgetStatePropertyAll<OutlinedBorder>(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          textStyle: WidgetStatePropertyAll<TextStyle>(
            AppTypography.subtitle(palette.primary).copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
            if (states.contains(WidgetState.disabled)) {
              return palette.muted;
            }
            return palette.primary;
          }),
          overlayColor: WidgetStatePropertyAll<Color>(
            palette.primary.withValues(alpha: 0.08),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: palette.card,
        selectedColor: palette.emphasis,
        disabledColor: palette.card.withValues(alpha: 0.45),
        secondarySelectedColor: palette.emphasis,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        selectedShadowColor: Colors.transparent,
        elevation: 0,
        pressElevation: 0,
        checkmarkColor: palette.onEmphasis,
        deleteIconColor: palette.secondary,
        side: defaultBorder,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        labelPadding: const EdgeInsets.symmetric(horizontal: 4),
        labelStyle: AppTypography.subtitle(palette.primary).copyWith(
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: AppTypography.subtitle(palette.onEmphasis)
            .copyWith(fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: palette.emphasis,
        inactiveTrackColor: palette.border,
        disabledActiveTrackColor: palette.muted,
        disabledInactiveTrackColor: palette.border.withValues(alpha: 0.5),
        thumbColor: palette.emphasis,
        disabledThumbColor: palette.muted,
        overlayColor: palette.emphasis.withValues(alpha: 0.14),
        valueIndicatorColor: palette.elevated,
        valueIndicatorTextStyle: AppTypography.caption(palette.primary),
        activeTickMarkColor: palette.onEmphasis.withValues(alpha: 0.5),
        inactiveTickMarkColor: palette.muted.withValues(alpha: 0.5),
        trackHeight: 4,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.disabled)) {
            return palette.muted;
          }
          if (states.contains(WidgetState.selected)) {
            return palette.onEmphasis;
          }
          return palette.secondary;
        }),
        trackColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.disabled)) {
            return palette.card;
          }
          if (states.contains(WidgetState.selected)) {
            return palette.emphasis;
          }
          return palette.card;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.selected)) {
            return palette.emphasis;
          }
          return palette.border;
        }),
        trackOutlineWidth: WidgetStatePropertyAll<double>(palette.borderWidth),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.elevated,
        modalBackgroundColor: palette.elevated,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: AppColors.voidBlack.withValues(alpha: 0.72),
        elevation: 0,
        modalElevation: 0,
        clipBehavior: Clip.antiAlias,
        dragHandleColor: palette.muted.withValues(alpha: 0.65),
        dragHandleSize: const Size(36, 4),
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          side: defaultBorder,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.elevated,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        barrierColor: AppColors.voidBlack.withValues(alpha: 0.72),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: defaultBorder,
        ),
        titleTextStyle: AppTypography.headline(palette.primary),
        contentTextStyle: AppTypography.body(palette.secondary),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.elevated,
        contentTextStyle: AppTypography.body(palette.primary),
        actionTextColor: palette.emphasis,
        disabledActionTextColor: palette.muted,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: defaultBorder,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: palette.emphasis,
        linearTrackColor: palette.border,
        circularTrackColor: palette.border,
      ),
    );
  }
}
