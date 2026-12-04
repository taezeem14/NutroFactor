import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    sheetAnimationStyle: const AnimationStyle(
      duration: Duration(milliseconds: 250),
      reverseDuration: Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    ),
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

/// Opens a lifecycle-safe single-field text modal sheet whose
/// [TextEditingController] is disposed only after the exit animation unmounts.
Future<T?> showMonoTextPromptSheet<T>({
  required BuildContext context,
  required String title,
  String? subtitle,
  required String initialValue,
  String? labelText,
  String? hintText,
  String? suffixText,
  IconData? prefixIcon,
  TextStyle? inputStyle,
  TextInputType keyboardType = TextInputType.text,
  List<TextInputFormatter>? inputFormatters,
  TextCapitalization textCapitalization = TextCapitalization.none,
  TextInputAction textInputAction = TextInputAction.done,
  int minLines = 1,
  int maxLines = 1,
  double maxHeightFactor = 0.65,
  String confirmLabel = 'Apply',
  IconData? confirmIcon,
  String? secondaryLabel,
  Future<void> Function(BuildContext sheetCtx)? onSecondary,
  required Future<void> Function(BuildContext sheetCtx, String text) onConfirm,
}) {
  return showMonoBottomSheet<T>(
    context: context,
    title: title,
    subtitle: subtitle,
    maxHeightFactor: maxHeightFactor,
    builder: (BuildContext _) => _MonoTextPromptBody(
      initialValue: initialValue,
      labelText: labelText,
      hintText: hintText,
      suffixText: suffixText,
      prefixIcon: prefixIcon,
      inputStyle: inputStyle,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      textCapitalization: textCapitalization,
      textInputAction: textInputAction,
      minLines: minLines,
      maxLines: maxLines,
      confirmLabel: confirmLabel,
      confirmIcon: confirmIcon,
      secondaryLabel: secondaryLabel,
      onSecondary: onSecondary,
      onConfirm: onConfirm,
    ),
  );
}

class _MonoTextPromptBody extends StatefulWidget {
  const _MonoTextPromptBody({
    required this.initialValue,
    required this.confirmLabel,
    required this.onConfirm,
    this.labelText,
    this.hintText,
    this.suffixText,
    this.prefixIcon,
    this.inputStyle,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction = TextInputAction.done,
    this.minLines = 1,
    this.maxLines = 1,
    this.confirmIcon,
    this.secondaryLabel,
    this.onSecondary,
  });

  final String initialValue;
  final String? labelText;
  final String? hintText;
  final String? suffixText;
  final IconData? prefixIcon;
  final TextStyle? inputStyle;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;
  final TextInputAction textInputAction;
  final int minLines;
  final int maxLines;
  final String confirmLabel;
  final IconData? confirmIcon;
  final String? secondaryLabel;
  final Future<void> Function(BuildContext sheetCtx)? onSecondary;
  final Future<void> Function(BuildContext sheetCtx, String text) onConfirm;

  @override
  State<_MonoTextPromptBody> createState() => _MonoTextPromptBodyState();
}

class _MonoTextPromptBodyState extends State<_MonoTextPromptBody> {
  late final TextEditingController _ctrl =
      TextEditingController(text: widget.initialValue);
  bool _submitting = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    try {
      await widget.onConfirm(context, _ctrl.text);
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  Future<void> _runSecondary() async {
    final handler = widget.onSecondary;
    if (_submitting || handler == null) return;
    setState(() => _submitting = true);
    try {
      await handler(context);
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          TextField(
            controller: _ctrl,
            autofocus: true,
            keyboardType: widget.keyboardType,
            inputFormatters: widget.inputFormatters,
            textCapitalization: widget.textCapitalization,
            textInputAction: widget.textInputAction,
            minLines: widget.minLines,
            maxLines: widget.maxLines,
            style: widget.inputStyle,
            onSubmitted: widget.maxLines == 1 ? (_) => _submit() : null,
            decoration: InputDecoration(
              labelText: widget.labelText,
              hintText: widget.hintText,
              suffixText: widget.suffixText,
              alignLabelWithHint: widget.maxLines > 1,
              prefixIcon: widget.prefixIcon == null
                  ? null
                  : Padding(
                      padding: const EdgeInsets.all(14),
                      child: FaIcon(
                        widget.prefixIcon!,
                        size: 15,
                        color: mono.secondary,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              if (widget.secondaryLabel != null &&
                  widget.onSecondary != null) ...<Widget>[
                OutlinedButton(
                  onPressed: _submitting ? null : _runSecondary,
                  child: Text(widget.secondaryLabel!),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: widget.confirmIcon == null
                    ? ElevatedButton(
                        onPressed: _submitting ? null : _submit,
                        child: Text(widget.confirmLabel),
                      )
                    : ElevatedButton.icon(
                        onPressed: _submitting ? null : _submit,
                        icon: FaIcon(
                          widget.confirmIcon!,
                          size: 13,
                          color: mono.onEmphasis,
                        ),
                        label: Text(widget.confirmLabel),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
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
