import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Smoothly interpolates numeric readouts with tabular figure alignment.
class RollingNumber extends StatelessWidget {
  const RollingNumber({
    super.key,
    required this.value,
    this.initialValue,
    this.decimals = 0,
    this.prefix = '',
    this.suffix = '',
    this.useCommas = true,
    this.style,
    this.duration = const Duration(milliseconds: 300),
    this.curve = Curves.easeOutCubic,
    this.textAlign,
    this.maxLines = 1,
    this.overflow = TextOverflow.ellipsis,
  }) : assert(decimals >= 0, 'decimals must be non-negative');

  static final Map<int, NumberFormat> _formatCache = <int, NumberFormat>{};

  static NumberFormat _cachedFormatter(int decimals) {
    return _formatCache.putIfAbsent(
      decimals,
      () => NumberFormat(
        decimals > 0 ? '#,##0.${'0' * decimals}' : '#,##0',
        'en_US',
      ),
    );
  }

  final double value;
  final double? initialValue;
  final int decimals;
  final String prefix;
  final String suffix;
  final bool useCommas;
  final TextStyle? style;
  final Duration duration;
  final Curve curve;
  final TextAlign? textAlign;
  final int maxLines;
  final TextOverflow overflow;

  String _formatValue(double raw, NumberFormat? formatter) {
    if (!raw.isFinite) {
      return '${prefix}0$suffix';
    }

    // Prevent negative zero artifacts such as "-0" or "-0.0".
    final double epsilon = decimals == 0 ? 0.5 : 0.5 / math.pow(10, decimals);
    final double normalized = raw.abs() < epsilon ? 0.0 : raw;

    final String numberText = formatter != null
        ? formatter.format(normalized)
        : normalized.toStringAsFixed(decimals);

    return '$prefix$numberText$suffix';
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final TextStyle baseStyle = style ?? AppTypography.displayMetric(mono.emphasis);
    final TextStyle resolvedStyle = baseStyle.copyWith(
      fontFeatures: AppTypography.tabularFigures,
    );

    final double safeTarget = value.isFinite ? value : 0.0;
    final double safeBegin =
        (initialValue != null && initialValue!.isFinite) ? initialValue! : 0.0;
    final NumberFormat? formatter =
        useCommas ? _cachedFormatter(decimals) : null;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: safeBegin, end: safeTarget),
      duration: duration,
      curve: curve,
      builder: (BuildContext context, double animatedValue, Widget? _) {
        return Text(
          _formatValue(animatedValue, formatter),
          style: resolvedStyle,
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: overflow,
        );
      },
    );
  }
}
