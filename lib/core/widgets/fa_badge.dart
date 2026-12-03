import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../theme/app_colors.dart';

/// Monochrome rounded-square Font Awesome icon badge.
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
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final Color resolvedBg =
        backgroundColor ?? (inverted ? mono.emphasis : mono.elevated);
    final Color resolvedIcon =
        iconColor ?? (inverted ? mono.onEmphasis : mono.primary);
    final Color resolvedBorder =
        borderColor ?? (inverted ? mono.emphasis : mono.border);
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
            splashColor: (inverted ? mono.onEmphasis : mono.primary)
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
