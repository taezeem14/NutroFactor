import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../services/haptic_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Displays an obsidian monochromatic modal bottom sheet with hairline top
/// border, drag pill handle, optional header, and keyboard-safe insets.
Future<T?> showMonoBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  String? title,
  String? subtitle,
  Widget? trailing,
  bool isScrollControlled = true,
  double maxHeightFactor = 0.92,
  bool isDismissible = true,
  bool enableDrag = true,
  bool showCloseButton = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: AppColors.voidBlack.withValues(alpha: 0.72),
    elevation: 0,
    builder: (BuildContext sheetContext) {
      return _MonoBottomSheetContainer(
        title: title,
        subtitle: subtitle,
        trailing: trailing,
        maxHeightFactor: maxHeightFactor,
        showCloseButton: showCloseButton,
        child: builder(sheetContext),
      );
    },
  );
}

class _MonoBottomSheetContainer extends StatelessWidget {
  const _MonoBottomSheetContainer({
    required this.child,
    required this.maxHeightFactor,
    required this.showCloseButton,
    this.title,
    this.subtitle,
    this.trailing,
  });

  final Widget child;
  final double maxHeightFactor;
  final bool showCloseButton;
  final String? title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final MediaQueryData media = MediaQuery.of(context);
    final double maxHeight = media.size.height * maxHeightFactor;
    final bool hasHeader =
        title != null || subtitle != null || trailing != null;

    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: mono.elevated,
            shape: RoundedRectangleBorder(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              side: BorderSide(color: mono.border, width: mono.borderWidth),
            ),
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(24),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const SizedBox(height: 10),
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: mono.muted.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  if (hasHeader) ...<Widget>[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 14, 16, 14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                if (title != null)
                                  Text(
                                    title!,
                                    style: AppTypography.headline(mono.primary),
                                  ),
                                if (subtitle != null) ...<Widget>[
                                  const SizedBox(height: 2),
                                  Text(
                                    subtitle!,
                                    style: AppTypography.bodyMuted(
                                      mono.secondary,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (trailing != null) ...<Widget>[
                            const SizedBox(width: 12),
                            trailing!,
                          ],
                          if (showCloseButton) ...<Widget>[
                            const SizedBox(width: 8),
                            _SheetCloseButton(
                              onPressed: () {
                                HapticService.light();
                                Navigator.of(context).maybePop();
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                    Divider(
                      height: 1,
                      thickness: mono.borderWidth,
                      color: mono.border,
                    ),
                  ] else
                    const SizedBox(height: 12),
                  Flexible(child: child),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SheetCloseButton extends StatelessWidget {
  const _SheetCloseButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final BorderRadius radius = BorderRadius.circular(10);

    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: Ink(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: mono.card,
          borderRadius: radius,
          border: Border.all(color: mono.border, width: mono.borderWidth),
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: radius,
          splashColor: mono.primary.withValues(alpha: 0.08),
          child: Center(
            child: FaIcon(
              FontAwesomeIcons.xmark,
              size: 14,
              color: mono.secondary,
            ),
          ),
        ),
      ),
    );
  }
}
