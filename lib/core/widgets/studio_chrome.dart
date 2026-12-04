import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'fa_badge.dart';

/// Unified Studio top header used across all primary navigation tabs so
/// typography, spacing, action buttons, and visual rhythm remain identical.
class StudioPageHeader extends StatelessWidget {
  const StudioPageHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.icon,
    this.accentColor,
    this.actions = const <Widget>[],
  });

  final String eyebrow;
  final String title;
  final IconData? icon;
  final Color? accentColor;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        if (icon != null) ...<Widget>[
          FaBadge(
            icon: icon!,
            size: 38,
            iconSize: 15,
            inverted: accentColor == null,
            accentColor: accentColor,
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                eyebrow.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.microLabel(mono.muted).copyWith(
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.headline(mono.primary),
              ),
            ],
          ),
        ),
        if (actions.isNotEmpty) ...<Widget>[
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: actions,
          ),
        ],
      ],
    );
  }
}

/// Consistent Studio section label above grouped cards & settings blocks.
class StudioSectionHeader extends StatelessWidget {
  const StudioSectionHeader({
    super.key,
    required this.title,
    this.icon,
    this.trailing,
  });

  final String title;
  final IconData? icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return Row(
      children: <Widget>[
        if (icon != null) ...<Widget>[
          FaIcon(icon!, size: 11, color: mono.muted),
          const SizedBox(width: 7),
        ],
        Expanded(
          child: Text(
            title.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.microLabel(mono.muted).copyWith(
              letterSpacing: 1.2,
            ),
          ),
        ),
        if (trailing != null) ...<Widget>[
          const SizedBox(width: 8),
          trailing!,
        ],
      ],
    );
  }
}

/// Compact pill button matching Studio card & hairline tokens.
class StudioActionPill extends StatelessWidget {
  const StudioActionPill({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.accentColor,
    this.filled = false,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color? accentColor;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final Color? studioTint =
        (accentColor != null && mono.studioColors) ? accentColor : null;
    final Color bg = filled
        ? (studioTint ?? mono.emphasis)
        : mono.elevated;
    final Color fg = filled
        ? mono.onEmphasis
        : (studioTint ?? mono.primary);
    final Color borderColor = filled
        ? bg
        : (studioTint != null
            ? studioTint.withValues(alpha: 0.34)
            : mono.border);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderColor, width: mono.borderWidth),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (icon != null) ...<Widget>[
                  FaIcon(icon!, size: 11, color: fg),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption(fg).copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
