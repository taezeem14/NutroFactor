import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Matte monochromatic container with hairline 1px border geometry.
///
/// Supports optional [header], [elevated] surface tone, and clipped [InkWell]
/// ripple feedback when [onTap] or [onLongPress] is supplied.
class MonoCard extends StatelessWidget {
  const MonoCard({
    super.key,
    required this.child,
    this.header,
    this.elevated = false,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.borderRadius = 16,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth,
    this.showHeaderDivider = false,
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
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final Color resolvedBackground =
        backgroundColor ?? (elevated ? mono.elevated : mono.card);
    final Color resolvedBorder = borderColor ?? mono.border;
    final double resolvedBorderWidth = borderWidth ?? mono.borderWidth;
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
            splashColor: mono.primary.withValues(alpha: 0.07),
            highlightColor: mono.primary.withValues(alpha: 0.04),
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
