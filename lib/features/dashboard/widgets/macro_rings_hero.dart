import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:nutrofactor/core/providers/app_providers.dart';
import 'package:nutrofactor/core/services/haptic_service.dart';
import 'package:nutrofactor/core/theme/app_colors.dart';
import 'package:nutrofactor/core/theme/app_typography.dart';
import 'package:nutrofactor/core/widgets/mono_card.dart';
import 'package:nutrofactor/core/widgets/rolling_number.dart';
import 'package:nutrofactor/core/widgets/studio_chrome.dart';
import 'package:nutrofactor/features/expenditure/macro_allocator.dart';

/// Concentric radial dial hero card displaying daily calorie & macronutrient
/// telemetry with tap-to-toggle Remaining / Consumed mode and high-contrast
/// dashed/dotted ring differentiation.
class MacroRingsHero extends StatefulWidget {
  const MacroRingsHero({
    super.key,
    required this.consumed,
    required this.targets,
    this.dayMultiplier = 1.0,
    this.onTapMicros,
  });

  final DailyMacroTotals consumed;
  final MacroTargets targets;
  final double dayMultiplier;
  final VoidCallback? onTapMicros;

  @override
  State<MacroRingsHero> createState() => _MacroRingsHeroState();
}

class _MacroRingsHeroState extends State<MacroRingsHero> {
  bool _showRemaining = true;

  void _toggleMode() {
    HapticService.selection();
    setState(() {
      _showRemaining = !_showRemaining;
    });
  }

  double _ratioFor(double consumed, int target) {
    if (target <= 0) return 0.0;
    final double consumedRatio = (consumed / target).clamp(0.0, 1.0).toDouble();
    if (_showRemaining) {
      return (1.0 - consumedRatio).clamp(0.0, 1.0).toDouble();
    }
    return consumedRatio;
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final DailyMacroTotals consumed = widget.consumed;
    final MacroTargets targets = widget.targets;

    final int targetKcal = math.max(1, targets.calories);
    final double remainingKcal = targetKcal - consumed.calories;
    final bool isOverCalories = remainingKcal < -0.5;
    final double displayKcal = _showRemaining
        ? (isOverCalories ? remainingKcal.abs() : remainingKcal.clamp(0.0, 99999.0).toDouble())
        : consumed.calories;
    final int pctOfTarget = ((consumed.calories / targetKcal) * 100.0).round();

    final String centerModeLabel = _showRemaining
        ? (isOverCalories ? 'OVER TARGET' : 'REMAINING')
        : 'CONSUMED';

    final _RingProgress targetProgress = _RingProgress(
      calories: _ratioFor(consumed.calories, targets.calories),
      protein: _ratioFor(consumed.proteinG, targets.proteinG),
      carbs: _ratioFor(consumed.carbsG, targets.carbsG),
      fat: _ratioFor(consumed.fatG, targets.fatG),
    );

    final Color calorieColor = mono.emphasis;
    final Color proteinColor = mono.accentProtein;
    final Color carbsColor = mono.accentCarbs;
    final Color fatColor = mono.accentFat;

    final bool hasShift = (widget.dayMultiplier - 1.0).abs() >= 0.015;

    return MonoCard(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        'ENERGY & MACROS',
                        style: AppTypography.microLabel(mono.secondary).copyWith(
                          letterSpacing: 1.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (hasShift) ...<Widget>[
                      const SizedBox(width: 8),
                      Flexible(
                        flex: 0,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: mono.elevated,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: mono.border,
                                width: mono.borderWidth,
                              ),
                            ),
                            child: Text(
                              '${widget.dayMultiplier.toStringAsFixed(2)}x DAY',
                              style: AppTypography.microLabel(mono.primary)
                                  .copyWith(
                                fontSize: 9,
                                letterSpacing: 0.7,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                flex: 0,
                child: StudioActionPill(
                  label: _showRemaining ? 'Remaining' : 'Consumed',
                  icon: FontAwesomeIcons.arrowsRotate,
                  onTap: _toggleMode,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Center(
            child: Semantics(
              button: true,
              label:
                  'Macro rings dial. Tap to switch between remaining and consumed calories.',
              child: GestureDetector(
                onTap: _toggleMode,
                behavior: HitTestBehavior.opaque,
                child: SizedBox(
                  width: 244,
                  height: 244,
                  child: RepaintBoundary(
                    child: TweenAnimationBuilder<_RingProgress>(
                      tween: _RingProgressTween(
                        begin: targetProgress,
                        end: targetProgress,
                      ),
                      duration: const Duration(milliseconds: 420),
                      curve: Curves.easeOutCubic,
                      builder: (
                        BuildContext context,
                        _RingProgress animated,
                        Widget? child,
                      ) {
                        return CustomPaint(
                          painter: _ConcentricMacroRingsPainter(
                            progress: animated,
                            calorieColor: calorieColor,
                            proteinColor: proteinColor,
                            carbsColor: carbsColor,
                            fatColor: fatColor,
                            trackColor: mono.border.withValues(
                              alpha: mono.isHighContrast ? 0.65 : 0.85,
                            ),
                            isHighContrast: mono.isHighContrast,
                            isOverCalories: isOverCalories,
                          ),
                          child: child,
                        );
                      },
                      child: Center(
                      child: SizedBox(
                        width: 124,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              centerModeLabel,
                              style: AppTypography.microLabel(
                                isOverCalories && _showRemaining
                                    ? mono.emphasis
                                    : mono.secondary,
                              ).copyWith(
                                fontSize: 9.5,
                                letterSpacing: 1.2,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 4),
                            RollingNumber(
                              value: displayKcal,
                              decimals: 0,
                              prefix:
                                  _showRemaining && isOverCalories ? '+' : '',
                              style: AppTypography.monoNumber(
                                mono.emphasis,
                                size: 32,
                                weight: FontWeight.w700,
                              ).copyWith(height: 1.05),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'kcal',
                              style: AppTypography.caption(mono.secondary),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: mono.elevated,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: mono.border,
                                  width: mono.borderWidth,
                                ),
                              ),
                              child: Text(
                                '$pctOfTarget% of ${targets.calories}',
                                style: AppTypography.caption(mono.primary)
                                    .copyWith(
                                  fontSize: 10.5,
                                  fontFeatures: AppTypography.tabularFigures,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: <Widget>[
              Expanded(
                child: _MacroColumn(
                  label: 'Protein',
                  icon: FontAwesomeIcons.drumstickBite,
                  consumedG: consumed.proteinG,
                  targetG: targets.proteinG,
                  showRemaining: _showRemaining,
                  barColor: proteinColor,
                  pattern: _RingPattern.solid,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MacroColumn(
                  label: 'Carbs',
                  icon: FontAwesomeIcons.wheatAwn,
                  consumedG: consumed.carbsG,
                  targetG: targets.carbsG,
                  showRemaining: _showRemaining,
                  barColor: carbsColor,
                  pattern: _RingPattern.dashed,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MacroColumn(
                  label: 'Fat',
                  icon: FontAwesomeIcons.droplet,
                  consumedG: consumed.fatG,
                  targetG: targets.fatG,
                  showRemaining: _showRemaining,
                  barColor: fatColor,
                  pattern: _RingPattern.dotted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: mono.elevated,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: mono.border, width: mono.borderWidth),
            ),
            child: Row(
              children: <Widget>[
                Flexible(
                  flex: 0,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        FaIcon(
                          FontAwesomeIcons.seedling,
                          size: 11,
                          color: mono.secondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Fiber',
                          style: AppTypography.caption(mono.secondary),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '${consumed.fiberG.round()}g',
                          style:
                              AppTypography.monoNumber(mono.primary, size: 12.5),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 1,
                  height: 12,
                  color: mono.border,
                ),
                const SizedBox(width: 10),
                FaIcon(
                  FontAwesomeIcons.utensils,
                  size: 11,
                  color: mono.secondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${consumed.itemCount} ${consumed.itemCount == 1 ? 'item' : 'items'}',
                    style: AppTypography.caption(mono.secondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                if (widget.onTapMicros != null)
                  Flexible(
                    flex: 0,
                    child: GestureDetector(
                      onTap: () {
                        HapticService.light();
                        widget.onTapMicros!();
                      },
                      behavior: HitTestBehavior.opaque,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              'Micros',
                              style: AppTypography.caption(mono.primary)
                                  .copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(width: 4),
                            FaIcon(
                              FontAwesomeIcons.chevronRight,
                              size: 9,
                              color: mono.secondary,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  Flexible(
                    flex: 0,
                    child: Text(
                      'Tap dial',
                      style: AppTypography.caption(mono.muted).copyWith(
                        fontSize: 10.5,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum _RingPattern { solid, dashed, dotted }

class _MacroColumn extends StatelessWidget {
  const _MacroColumn({
    required this.label,
    required this.icon,
    required this.consumedG,
    required this.targetG,
    required this.showRemaining,
    required this.barColor,
    required this.pattern,
  });

  final String label;
  final IconData icon;
  final double consumedG;
  final int targetG;
  final bool showRemaining;
  final Color barColor;
  final _RingPattern pattern;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final int safeTarget = math.max(1, targetG);
    final double remaining = safeTarget - consumedG;
    final bool isOver = remaining < -0.5;
    final double displayVal = showRemaining
        ? (isOver ? remaining.abs() : remaining.clamp(0.0, 9999.0).toDouble())
        : consumedG;
    final double progress = (consumedG / safeTarget).clamp(0.0, 1.0).toDouble();

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      decoration: BoxDecoration(
        color: mono.elevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: mono.border, width: mono.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              FaIcon(icon, size: 11, color: barColor),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.caption(mono.secondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: RollingNumber(
                    value: displayVal,
                    decimals: 0,
                    prefix: showRemaining && isOver ? '+' : '',
                    suffix: 'g',
                    style: AppTypography.monoNumber(
                      mono.emphasis,
                      size: 16,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            showRemaining
                ? (isOver ? 'over ${targetG}g' : 'of ${targetG}g')
                : '/ ${targetG}g',
            style: AppTypography.caption(mono.muted).copyWith(
              fontSize: 10.5,
              fontFeatures: AppTypography.tabularFigures,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: progress, end: progress),
            duration: const Duration(milliseconds: 480),
            curve: Curves.easeOutCubic,
            builder: (BuildContext context, double animatedProgress, Widget? _) {
              return SizedBox(
                height: 5,
                width: double.infinity,
                child: CustomPaint(
                  painter: _MiniMacroBarPainter(
                    progress: animatedProgress,
                    fillColor: barColor,
                    trackColor: mono.border,
                    highContrast: mono.isHighContrast,
                    pattern: pattern,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MiniMacroBarPainter extends CustomPainter {
  const _MiniMacroBarPainter({
    required this.progress,
    required this.fillColor,
    required this.trackColor,
    required this.highContrast,
    required this.pattern,
  });

  final double progress;
  final Color fillColor;
  final Color trackColor;
  final bool highContrast;
  final _RingPattern pattern;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect trackRect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.height / 2),
    );
    final Paint trackPaint = Paint()..color = trackColor;
    canvas.drawRRect(trackRect, trackPaint);

    final double fillWidth = (size.width * progress.clamp(0.0, 1.0));
    if (fillWidth <= 0.5) return;

    canvas.save();
    canvas.clipRRect(trackRect);

    final Paint fillPaint = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;

    if (!highContrast || pattern == _RingPattern.solid) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, fillWidth, size.height),
          Radius.circular(size.height / 2),
        ),
        fillPaint,
      );
    } else {
      final double segLen = pattern == _RingPattern.dashed ? 7.0 : 3.0;
      final double gapLen = pattern == _RingPattern.dashed ? 3.0 : 3.0;
      double x = 0;
      while (x < fillWidth) {
        final double w = math.min(segLen, fillWidth - x);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, 0, w, size.height),
            Radius.circular(size.height / 2),
          ),
          fillPaint,
        );
        x += segLen + gapLen;
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MiniMacroBarPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.highContrast != highContrast ||
        oldDelegate.pattern != pattern;
  }
}

class _RingProgress {
  const _RingProgress({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  final double calories;
  final double protein;
  final double carbs;
  final double fat;

  static _RingProgress lerp(_RingProgress a, _RingProgress b, double t) {
    return _RingProgress(
      calories: lerpDouble(a.calories, b.calories, t) ?? b.calories,
      protein: lerpDouble(a.protein, b.protein, t) ?? b.protein,
      carbs: lerpDouble(a.carbs, b.carbs, t) ?? b.carbs,
      fat: lerpDouble(a.fat, b.fat, t) ?? b.fat,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is _RingProgress &&
        other.calories == calories &&
        other.protein == protein &&
        other.carbs == carbs &&
        other.fat == fat;
  }

  @override
  int get hashCode => Object.hash(calories, protein, carbs, fat);
}

class _RingProgressTween extends Tween<_RingProgress> {
  _RingProgressTween({required super.begin, required super.end});

  @override
  _RingProgress lerp(double t) {
    final _RingProgress start = begin ?? end!;
    final _RingProgress finish = end ?? begin!;
    return _RingProgress.lerp(start, finish, t);
  }
}

class _ConcentricMacroRingsPainter extends CustomPainter {
  const _ConcentricMacroRingsPainter({
    required this.progress,
    required this.calorieColor,
    required this.proteinColor,
    required this.carbsColor,
    required this.fatColor,
    required this.trackColor,
    required this.isHighContrast,
    required this.isOverCalories,
  });

  final _RingProgress progress;
  final Color calorieColor;
  final Color proteinColor;
  final Color carbsColor;
  final Color fatColor;
  final Color trackColor;
  final bool isHighContrast;
  final bool isOverCalories;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double maxRadius = math.min(size.width, size.height) / 2 - 8;

    final List<({
      double radius,
      double strokeWidth,
      double value,
      Color color,
      _RingPattern pattern,
    })> rings = <({
      double radius,
      double strokeWidth,
      double value,
      Color color,
      _RingPattern pattern,
    })>[
      (
        radius: maxRadius,
        strokeWidth: 11.5,
        value: progress.calories,
        color: calorieColor,
        pattern: _RingPattern.solid,
      ),
      (
        radius: maxRadius - 17.5,
        strokeWidth: 8.0,
        value: progress.protein,
        color: proteinColor,
        pattern: _RingPattern.solid,
      ),
      (
        radius: maxRadius - 31.0,
        strokeWidth: 8.0,
        value: progress.carbs,
        color: carbsColor,
        pattern: _RingPattern.dashed,
      ),
      (
        radius: maxRadius - 44.5,
        strokeWidth: 8.0,
        value: progress.fat,
        color: fatColor,
        pattern: _RingPattern.dotted,
      ),
    ];

    const double startAngle = -math.pi / 2;

    for (final ring in rings) {
      final Rect rect = Rect.fromCircle(center: center, radius: ring.radius);

      // Subtle monochrome circular track.
      final Paint trackPaint = Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = ring.strokeWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, 0, math.pi * 2, false, trackPaint);

      final double clamped = ring.value.clamp(0.0, 1.0).toDouble();
      if (clamped <= 0.002) continue;

      final double sweepAngle = clamped * math.pi * 2;
      final Paint arcPaint = Paint()
        ..color = ring.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = ring.strokeWidth
        ..strokeCap = StrokeCap.round;

      if (!isHighContrast || ring.pattern == _RingPattern.solid) {
        canvas.drawArc(rect, startAngle, sweepAngle, false, arcPaint);
      } else {
        _drawPatternedArc(
          canvas: canvas,
          rect: rect,
          radius: ring.radius,
          startAngle: startAngle,
          sweepAngle: sweepAngle,
          paint: arcPaint,
          dashPx: ring.pattern == _RingPattern.dashed ? 11.0 : 2.2,
          gapPx: ring.pattern == _RingPattern.dashed ? 8.5 : 8.0,
        );
      }
    }

    // Crisp 12-o'clock calibration notch on outer bezel.
    final Paint tickPaint = Paint()
      ..color = calorieColor.withValues(alpha: isOverCalories ? 0.95 : 0.45)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(center.dx, center.dy - maxRadius - 7.5),
      Offset(center.dx, center.dy - maxRadius - 4.0),
      tickPaint,
    );
  }

  void _drawPatternedArc({
    required Canvas canvas,
    required Rect rect,
    required double radius,
    required double startAngle,
    required double sweepAngle,
    required Paint paint,
    required double dashPx,
    required double gapPx,
  }) {
    if (radius <= 0) return;
    final double dashAngle = dashPx / radius;
    final double gapAngle = gapPx / radius;
    double cursor = 0.0;

    while (cursor < sweepAngle) {
      final double segSweep = math.min(dashAngle, sweepAngle - cursor);
      if (segSweep > 0.001) {
        canvas.drawArc(
          rect,
          startAngle + cursor,
          segSweep,
          false,
          paint,
        );
      }
      cursor += dashAngle + gapAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _ConcentricMacroRingsPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.calorieColor != calorieColor ||
        oldDelegate.proteinColor != proteinColor ||
        oldDelegate.carbsColor != carbsColor ||
        oldDelegate.fatColor != fatColor ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.isHighContrast != isHighContrast ||
        oldDelegate.isOverCalories != isOverCalories;
  }
}
