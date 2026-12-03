import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../theme/app_colors.dart';

/// Rounded-square Font Awesome icon badge with optional Studio accent tint.
///
/// When [accentColor] is provided and `context.mono.studioColors` is enabled,
/// renders a subtle tinted fill (`accentColor.withValues(alpha: 0.14)`) paired
/// with [accentColor] icon ink. Automatically reverts to strict monochrome when
/// [accentColor] is omitted or Pure Monochrome mode is active.
class FaBadge extends StatelessWidget {
  const FaBadge({
    super.key,
    required this.icon,
    this.size = 36,
    this.iconSize = 15,
    this.inverted = false,
    this.outlined = true,
    this.borderRadius = 10,
    this.backgroundColor,
    this.iconColor,
    this.borderColor,
    this.accentColor,
    this.onTap,
  });

  final IconData icon;
  final double size;
  final double iconSize;
  final bool inverted;
  final bool outlined;
  final double borderRadius;
  final Color? backgroundColor;
  final Color? iconColor;
  final Color? borderColor;
  final Color? accentColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final Color? effectiveAccent =
        (accentColor != null && mono.studioColors) ? accentColor : null;

    final Color resolvedBg = backgroundColor ??
        (inverted
            ? (effectiveAccent ?? mono.emphasis)
            : (effectiveAccent != null
                ? effectiveAccent.withValues(alpha: 0.14)
                : mono.elevated));

    final Color resolvedIcon = iconColor ??
        (inverted ? mono.onEmphasis : (effectiveAccent ?? mono.primary));

    final Color resolvedBorder = borderColor ??
        (inverted
            ? (effectiveAccent ?? mono.emphasis)
            : (effectiveAccent != null
                ? effectiveAccent.withValues(alpha: 0.28)
                : mono.border));

    final BorderRadius radius = BorderRadius.circular(borderRadius);

    final BoxDecoration decoration = BoxDecoration(
      color: resolvedBg,
      borderRadius: radius,
      border: outlined
          ? Border.all(color: resolvedBorder, width: mono.borderWidth)
          : null,
    );

    final Widget iconWidget = Center(
      child: FaIcon(
        icon,
        size: iconSize,
        color: resolvedIcon,
      ),
    );

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: Ink(
          width: size,
          height: size,
          decoration: decoration,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            splashColor: (inverted
                    ? mono.onEmphasis
                    : (effectiveAccent ?? mono.primary))
                .withValues(alpha: 0.1),
            child: iconWidget,
          ),
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: decoration,
      child: iconWidget,
    );
  }
}
