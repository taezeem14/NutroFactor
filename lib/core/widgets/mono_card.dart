import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Matte monochromatic container with hairline 1px border geometry and
/// optional Studio top-edge accent indicator.
///
/// Supports optional [header], [elevated] surface tone, [accentColor] when
/// `studioColors` is enabled, and clipped [InkWell] ripple feedback when
/// [onTap] or [onLongPress] is supplied.
class MonoCard extends StatelessWidget {
  const MonoCard({
    super.key,
    required this.child,
    this.header,
    this.elevated = false,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.borderRadius = 18,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth,
    this.showHeaderDivider = false,
    this.accentColor,
    this.onTap,
    this.onLongPress,
  });

  final Widget child;
  final Widget? header;
  final bool elevated;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final Color? backgroundColor;
  final Color? borderColor;
  final double? borderWidth;
  final bool showHeaderDivider;
  final Color? accentColor;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final Color resolvedBackground =
        backgroundColor ?? (elevated ? mono.elevated : mono.card);
    final Color resolvedBorder = borderColor ?? mono.border;
    final double resolvedBorderWidth = borderWidth ?? mono.borderWidth;
    final Color? effectiveAccent =
        (accentColor != null && mono.studioColors) ? accentColor : null;
    final BorderRadius radius = BorderRadius.circular(borderRadius);
    final bool isInteractive = onTap != null || onLongPress != null;

    Widget content = Padding(
      padding: padding,
      child: header == null
          ? child
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                header!,
                if (showHeaderDivider) ...<Widget>[
                  const SizedBox(height: 12),
                  Divider(
                    height: 1,
                    thickness: mono.borderWidth,
                    color: mono.border,
                  ),
                  const SizedBox(height: 12),
                ] else
                  const SizedBox(height: 12),
                child,
              ],
            ),
    );

    if (effectiveAccent != null) {
      content = CustomPaint(
        foregroundPainter: _CardAccentPainter(
          color: effectiveAccent,
          borderRadius: borderRadius,
        ),
        child: content,
      );
    }

    if (isInteractive) {
      content = Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            color: resolvedBackground,
            borderRadius: radius,
            border: Border.all(
              color: resolvedBorder,
              width: resolvedBorderWidth,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            onLongPress: onLongPress,
            borderRadius: radius,
            splashColor: (effectiveAccent ?? mono.primary).withValues(
              alpha: 0.08,
            ),
            highlightColor: (effectiveAccent ?? mono.primary).withValues(
              alpha: 0.04,
            ),
            child: content,
          ),
        ),
      );
    } else {
      content = DecoratedBox(
        decoration: BoxDecoration(
          color: resolvedBackground,
          borderRadius: radius,
          border: Border.all(
            color: resolvedBorder,
            width: resolvedBorderWidth,
          ),
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: content,
        ),
      );
    }

    if (margin != null) {
      return Padding(padding: margin!, child: content);
    }
    return content;
  }
}

class _CardAccentPainter extends CustomPainter {
  const _CardAccentPainter({
    required this.color,
    required this.borderRadius,
  });

  final Color color;
  final double borderRadius;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    // Restrained studio corner hairline along the top-left curve edge so cards
    // stay matte and scientific without neon glows or heavy AI gradients.
    final Paint barPaint = Paint()
      ..color = color.withValues(alpha: 0.72)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final double startX = borderRadius.clamp(12.0, 22.0);
    final double endX = (size.width * 0.28).clamp(startX + 16.0, 72.0);
    if (endX <= size.width - borderRadius) {
      canvas.drawLine(
        Offset(startX, 1.0),
        Offset(endX, 1.0),
        barPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CardAccentPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.borderRadius != borderRadius;
  }
}
