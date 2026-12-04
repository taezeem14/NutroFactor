import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:nutrofactor/core/database/app_database.dart';
import 'package:nutrofactor/core/providers/app_providers.dart';
import 'package:nutrofactor/core/services/haptic_service.dart';
import 'package:nutrofactor/core/services/pedometer_service.dart';
import 'package:nutrofactor/core/theme/app_colors.dart';
import 'package:nutrofactor/core/theme/app_typography.dart';
import 'package:nutrofactor/core/utils/unit_formatter.dart';
import 'package:nutrofactor/core/widgets/fa_badge.dart';
import 'package:nutrofactor/core/widgets/mono_card.dart';
import 'package:nutrofactor/core/widgets/rolling_number.dart';
import 'package:nutrofactor/features/expenditure/macro_allocator.dart';

/// Monochrome hardware + manual step counter card with circular progress ring,
/// distance/active-minute/burn telemetry, live sensor bridge toggle, and
/// tactile quick-add step chips.
class StepCounterCard extends ConsumerStatefulWidget {
  const StepCounterCard({super.key});

  @override
  ConsumerState<StepCounterCard> createState() => _StepCounterCardState();
}

class _StepCounterCardState extends ConsumerState<StepCounterCard> {
  StreamSubscription<StepUpdate>? _stepSub;
  bool _activatingSensor = false;

  @override
  void initState() {
    super.initState();
    final PedometerService pedometer = ref.read(pedometerServiceProvider);
    _stepSub = pedometer.stepUpdates.listen((_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _stepSub?.cancel();
    super.dispose();
  }

  Future<void> _toggleOrStartSensor(PedometerService pedometer) async {
    if (_activatingSensor) return;
    HapticService.light();
    setState(() => _activatingSensor = true);
    try {
      final NutroActions actions = ref.read(nutroActionsProvider);
      String statusMsg;
      if (pedometer.alwaysActiveRunning) {
        await actions.setAlwaysActiveSteps(false);
        statusMsg = 'Always-Active background step engine paused.';
      } else if (pedometer.isListening) {
        final bool ok = await actions.setAlwaysActiveSteps(true);
        statusMsg = ok
            ? 'Always-Active Fusion step engine enabled.'
            : (ref.read(pedometerServiceProvider).statusMessage ??
                'Always-Active service unavailable on this device.');
      } else {
        final bool started = await actions.startPedometerBridge();
        statusMsg = ref.read(pedometerServiceProvider).statusMessage ??
            (started
                ? 'Always-Active step sensor connected.'
                : 'Hardware step sensor unavailable on this device.');
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(statusMsg)),
      );
    } finally {
      if (mounted) {
        setState(() => _activatingSensor = false);
      }
    }
  }

  Future<void> _cycleSensitivity(String current) async {
    HapticService.selection();
    final String next = switch (current.toLowerCase().trim()) {
      'strict' => 'balanced',
      'balanced' => 'high',
      _ => 'strict',
    };
    await ref.read(nutroActionsProvider).setStepSensitivity(next);
  }

  Future<void> _addQuickSteps(int delta) async {
    await HapticService.light();
    await ref.read(nutroActionsProvider).addManualSteps(delta);
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final UserProfile? profile = ref.watch(userProfileStreamProvider).valueOrNull;
    final StepLog? stepLog = ref.watch(selectedDayStepLogProvider).valueOrNull;
    final int totalSteps = ref.watch(selectedDayTotalStepsProvider);
    final double trendWeightKg = ref.watch(latestTrendWeightKgProvider);
    final PedometerService pedometer = ref.watch(pedometerServiceProvider);
    ref.watch(latestStepUpdateProvider);

    final String unitSystem = profile?.unitSystem ?? 'metric';
    final int stepGoal = math.max(1000, profile?.dailyStepGoal ?? 10000);
    final double heightCm = profile?.heightCm ?? 175.0;
    final double? customStrideCm = profile?.strideLengthCm;
    final String sensitivity = (profile?.stepSensitivity ?? 'balanced').toLowerCase();
    final String sensitivityLabel = switch (sensitivity) {
      'strict' => 'Strict',
      'high' => 'High',
      _ => 'Balanced',
    };
    final double progress = (totalSteps / stepGoal).clamp(0.0, 1.0).toDouble();
    final int pct = ((totalSteps / stepGoal) * 100.0).round();

    final double distanceKm = stepLog != null && stepLog.distanceKm > 0
        ? stepLog.distanceKm
        : MacroAllocator.estimateStepDistanceKm(
            steps: totalSteps,
            heightCm: heightCm,
            customStrideCm: customStrideCm,
          );
    final int activeMinutes = stepLog != null && stepLog.activeMinutes > 0
        ? stepLog.activeMinutes
        : MacroAllocator.estimateActiveMinutes(totalSteps);
    final double burnKcal = stepLog != null && stepLog.estimatedBurnKcal > 0
        ? stepLog.estimatedBurnKcal
        : MacroAllocator.estimateStepCalories(
            steps: totalSteps,
            weightKg: trendWeightKg,
          );

    final bool alwaysActive = pedometer.alwaysActiveRunning;
    final bool isLiveSensor = pedometer.isListening || alwaysActive;
    final String statusPillText = alwaysActive
        ? 'ALWAYS-ACTIVE · ${pedometer.sensorSource}'
        : (pedometer.isListening
            ? 'LIVE · ${pedometer.sensorSource}'
            : 'ALWAYS-ACTIVE · ${pedometer.sensorSource}');
    final int sensorSteps = stepLog?.sensorSteps ?? 0;
    final int manualSteps = stepLog?.manualSteps ?? 0;

    return MonoCard(
      padding: const EdgeInsets.all(16),
      accentColor: mono.accentSteps,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              FaBadge(
                icon: FontAwesomeIcons.personWalking,
                size: 36,
                iconSize: 15,
                accentColor: mono.accentSteps,
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Daily Activity',
                      style: AppTypography.title(mono.primary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      sensorSteps > 0 && manualSteps > 0
                          ? 'Sensor $sensorSteps · Manual $manualSteps'
                          : 'Goal ${stepGoal.toString()} steps',
                      style: AppTypography.caption(mono.secondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                flex: 2,
                child: GestureDetector(
                  onTap: () => _toggleOrStartSensor(pedometer),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: (isLiveSensor && mono.studioColors)
                          ? mono.accentSteps.withValues(alpha: 0.14)
                          : mono.elevated,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: isLiveSensor
                            ? (mono.studioColors
                                ? mono.accentSteps.withValues(alpha: 0.45)
                                : mono.emphasis)
                            : mono.border,
                        width: mono.borderWidth,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        if (_activatingSensor)
                          SizedBox(
                            width: 10,
                            height: 10,
                            child: CircularProgressIndicator(
                              strokeWidth: 1.6,
                              color: isLiveSensor
                                  ? (mono.studioColors
                                      ? mono.accentSteps
                                      : mono.emphasis)
                                  : mono.primary,
                            ),
                          )
                        else
                          FaIcon(
                            isLiveSensor
                                ? FontAwesomeIcons.satelliteDish
                                : FontAwesomeIcons.shoePrints,
                            size: 10,
                            color: isLiveSensor
                                ? (mono.studioColors
                                    ? mono.accentSteps
                                    : mono.emphasis)
                                : mono.secondary,
                          ),
                        const SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            statusPillText,
                            style: AppTypography.microLabel(
                              isLiveSensor ? mono.primary : mono.secondary,
                            ).copyWith(
                              fontSize: 9,
                              letterSpacing: 0.4,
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
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              SizedBox(
                width: 106,
                height: 106,
                child: RepaintBoundary(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: progress, end: progress),
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOutCubic,
                    builder: (
                      BuildContext context,
                      double animatedProgress,
                      Widget? child,
                    ) {
                      return CustomPaint(
                        painter: _StepRingPainter(
                          progress: animatedProgress,
                          activeColor: mono.studioColors
                              ? mono.accentSteps
                              : mono.emphasis,
                          trackColor: mono.border,
                          isHighContrast: mono.isHighContrast,
                        ),
                        child: child,
                      );
                    },
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            '$pct%',
                            style: AppTypography.monoNumber(
                              mono.emphasis,
                              size: 20,
                              weight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'GOAL',
                            style: AppTypography.microLabel(mono.secondary)
                                .copyWith(fontSize: 8.5),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: RollingNumber(
                        value: totalSteps.toDouble(),
                        decimals: 0,
                        style: AppTypography.monoNumber(
                          mono.emphasis,
                          size: 28,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            'of $stepGoal steps',
                            style:
                                AppTypography.caption(mono.secondary).copyWith(
                              fontFeatures: AppTypography.tabularFigures,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          flex: 0,
                          child: GestureDetector(
                            onTap: () => _cycleSensitivity(sensitivity),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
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
                                sensitivityLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.microLabel(mono.primary)
                                    .copyWith(
                                  fontSize: 8.5,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _StepStat(
                            icon: FontAwesomeIcons.route,
                            value: UnitFormatter.formatDistance(
                              distanceKm,
                              unitSystem,
                            ),
                            label: 'Dist',
                          ),
                        ),
                        Expanded(
                          child: _StepStat(
                            icon: FontAwesomeIcons.stopwatch,
                            value: '${activeMinutes}m',
                            label: 'Active',
                          ),
                        ),
                        Expanded(
                          child: _StepStat(
                            icon: FontAwesomeIcons.fire,
                            value: '${burnKcal.round()}',
                            label: 'kcal',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              for (final ({String label, int delta}) chip
                  in const <({String label, int delta})>[
                (label: '+500', delta: 500),
                (label: '+1k', delta: 1000),
                (label: '+2.5k', delta: 2500),
                (label: '+5k', delta: 5000),
              ])
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: chip.delta == 5000 ? 0 : 8,
                    ),
                    child: _QuickStepChip(
                      label: chip.label,
                      onTap: () => _addQuickSteps(chip.delta),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepStat extends StatelessWidget {
  const _StepStat({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            FaIcon(icon, size: 10, color: mono.secondary),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                style: AppTypography.caption(mono.muted).copyWith(fontSize: 10),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: AppTypography.monoNumber(mono.primary, size: 12.5),
            maxLines: 1,
          ),
        ),
      ],
    );
  }
}

class _QuickStepChip extends StatelessWidget {
  const _QuickStepChip({
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final BorderRadius radius = BorderRadius.circular(10);

    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: Ink(
        height: 36,
        decoration: BoxDecoration(
          color: mono.elevated,
          borderRadius: radius,
          border: Border.all(color: mono.border, width: mono.borderWidth),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          splashColor: mono.primary.withValues(alpha: 0.08),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: AppTypography.monoNumber(
                    mono.primary,
                    size: 12.5,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StepRingPainter extends CustomPainter {
  const _StepRingPainter({
    required this.progress,
    required this.activeColor,
    required this.trackColor,
    required this.isHighContrast,
  });

  final double progress;
  final Color activeColor;
  final Color trackColor;
  final bool isHighContrast;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double strokeWidth = isHighContrast ? 9.5 : 8.5;
    final double radius = math.min(size.width, size.height) / 2 - strokeWidth;
    final Rect rect = Rect.fromCircle(center: center, radius: radius);

    final Paint trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, trackPaint);

    // Subtle 12-tick radial compass marks around inner edge.
    final Paint tickPaint = Paint()
      ..color = trackColor.withValues(alpha: 0.75)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 12; i++) {
      final double angle = (i / 12.0) * math.pi * 2 - math.pi / 2;
      final Offset p1 = Offset(
        center.dx + (radius - strokeWidth * 0.72) * math.cos(angle),
        center.dy + (radius - strokeWidth * 0.72) * math.sin(angle),
      );
      final Offset p2 = Offset(
        center.dx + (radius - strokeWidth * 0.98) * math.cos(angle),
        center.dy + (radius - strokeWidth * 0.98) * math.sin(angle),
      );
      canvas.drawLine(p1, p2, tickPaint);
    }

    final double clamped = progress.clamp(0.0, 1.0).toDouble();
    if (clamped <= 0.002) return;

    final Paint activePaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      clamped * math.pi * 2,
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _StepRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.isHighContrast != isHighContrast;
  }
}
