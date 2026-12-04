import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';

import '../../core/database/app_database.dart';
import '../../core/providers/app_providers.dart';
import '../../core/services/haptic_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/fa_badge.dart';
import '../../core/widgets/mono_bottom_sheet.dart';
import '../../core/widgets/mono_card.dart';
import 'fasting_stage.dart';

/// Live intermittent fasting chronograph card with circular progress dial,
/// 4-segment physiological stage tracker, protocol picker, and history viewer.
class FastingTimerCard extends ConsumerStatefulWidget {
  const FastingTimerCard({super.key});

  @override
  ConsumerState<FastingTimerCard> createState() => _FastingTimerCardState();
}

class _FastingTimerCardState extends ConsumerState<FastingTimerCard> {
  Timer? _ticker;
  DateTime _now = DateTime.now();
  bool _showRemainingPrimary = false;
  int? _inspectedStageIndex;

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _syncTicker(bool hasActiveSession) {
    final bool tabVisible = TickerMode.valuesOf(context).enabled;
    final bool shouldTick = hasActiveSession && tabVisible;
    if (shouldTick && _ticker == null) {
      _now = DateTime.now();
      _ticker = Timer.periodic(const Duration(seconds: 1), (Timer _) {
        if (!mounted) return;
        setState(() {
          _now = DateTime.now();
        });
      });
    } else if (!shouldTick && _ticker != null) {
      _ticker?.cancel();
      _ticker = null;
    }
  }

  static String _formatHms(Duration duration) {
    final Duration safe = duration.isNegative ? Duration.zero : duration;
    final int hours = safe.inHours;
    final int minutes = safe.inMinutes.remainder(60);
    final int seconds = safe.inSeconds.remainder(60);
    return '${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  static String _formatShortDuration(Duration duration) {
    final Duration safe = duration.isNegative ? Duration.zero : duration;
    final int hours = safe.inHours;
    final int minutes = safe.inMinutes.remainder(60);
    if (hours > 0 && minutes > 0) return '${hours}h ${minutes}m';
    if (hours > 0) return '${hours}h';
    return '${minutes}m';
  }

  static IconData _stageIcon(FastingStage stage) {
    if (stage == FastingStage.anabolic) return FontAwesomeIcons.utensils;
    if (stage == FastingStage.catabolic) return FontAwesomeIcons.bolt;
    if (stage == FastingStage.fatBurning) return FontAwesomeIcons.fire;
    return FontAwesomeIcons.atom;
  }

  Future<void> _openStartFastSheet({FastingSession? activeSession}) async {
    HapticService.light();
    await showMonoBottomSheet<void>(
      context: context,
      title: activeSession == null ? 'Start Fast' : 'Update Fast Protocol',
      subtitle: 'Select a window preset or customize target hours & start time',
      builder: (BuildContext sheetContext) {
        return _StartFastSheet(
          initialProtocol: activeSession?.protocol ?? '16:8',
          initialHours: activeSession?.targetHours ?? 16,
          initialStartedAt: activeSession?.startedAt,
        );
      },
    );
  }

  Future<void> _confirmAndEndFast(FastingSession session) async {
    HapticService.medium();
    final Duration elapsed = _now.difference(session.startedAt);
    final Duration safeElapsed = elapsed.isNegative ? Duration.zero : elapsed;
    final Duration targetDuration = Duration(hours: session.targetHours);
    final bool targetReached = safeElapsed >= targetDuration;
    final FastingStage stage = FastingStage.stageForElapsed(safeElapsed);
    final MonoPalette mono = context.mono;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Row(
            children: <Widget>[
              const FaBadge(
                icon: FontAwesomeIcons.stop,
                size: 34,
                iconSize: 14,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'End Current Fast?',
                  style: AppTypography.headline(mono.primary),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                targetReached
                    ? 'You completed your ${session.protocol} (${session.targetHours}h) goal and reached the ${stage.name} phase.'
                    : 'You are ${_formatShortDuration(targetDuration - safeElapsed)} away from your ${session.targetHours}h ${session.protocol} goal.',
                style: AppTypography.body(mono.secondary),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: mono.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: mono.border,
                    width: mono.borderWidth,
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'ELAPSED',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.microLabel(mono.muted),
                          ),
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              _formatHms(safeElapsed),
                              style: AppTypography.monoNumber(
                                mono.emphasis,
                                size: 18,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          Text(
                            'STAGE REACHED',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.microLabel(mono.muted),
                          ),
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Text(
                              stage.name,
                              style: AppTypography.subtitle(mono.primary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep Fasting'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('End Fast'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await ref.read(wellnessDaoProvider).endActiveFast();
      HapticService.medium();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Fast completed (${_formatShortDuration(safeElapsed)} · ${stage.name}).',
            ),
          ),
        );
      }
    }
  }

  Future<void> _openHistorySheet() async {
    HapticService.light();
    await showMonoBottomSheet<void>(
      context: context,
      title: 'Fasting History',
      subtitle: 'Recent intermittent fasting sessions & metabolic milestones',
      builder: (BuildContext _) => const _FastingHistorySheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final AsyncValue<FastingSession?> activeAsync =
        ref.watch(activeFastingSessionStreamProvider);
    final FastingSession? activeSession = activeAsync.valueOrNull;
    final List<FastingSession> history =
        ref.watch(fastingHistoryStreamProvider).valueOrNull ??
            const <FastingSession>[];

    _syncTicker(activeSession != null);

    final bool isActive = activeSession != null;
    final Duration elapsed = isActive
        ? _now.difference(activeSession.startedAt)
        : Duration.zero;
    final Duration safeElapsed = elapsed.isNegative ? Duration.zero : elapsed;
    final int targetHours = activeSession?.targetHours ?? 16;
    final Duration targetDuration = Duration(hours: targetHours);
    final double rawProgress = targetDuration.inSeconds > 0
        ? safeElapsed.inSeconds / targetDuration.inSeconds
        : 0.0;
    final double dialProgress = rawProgress.clamp(0.0, 1.0).toDouble();
    final bool goalExceeded = isActive && safeElapsed >= targetDuration;
    final Duration remainingOrOver = goalExceeded
        ? safeElapsed - targetDuration
        : targetDuration - safeElapsed;

    final FastingStage currentStage = FastingStage.stageForElapsed(safeElapsed);
    final FastingStage? nextStage = FastingStage.nextStageFor(safeElapsed);
    final Duration? timeToNext = FastingStage.timeUntilNextStage(safeElapsed);
    final int activeStageIndex = FastingStage.stages.indexOf(currentStage);
    final int displayStageIndex = _inspectedStageIndex ?? activeStageIndex;
    final FastingStage displayedStage = FastingStage.stages[
        displayStageIndex.clamp(0, FastingStage.stages.length - 1)];

    final DateFormat stampFmt = DateFormat('EEE, HH:mm');
    final DateTime? targetEnd = isActive
        ? activeSession.startedAt.add(targetDuration)
        : null;

    final int completedCount =
        history.where((FastingSession s) => !s.isActive).length;

    final Color fastingAccent =
        mono.studioColors ? mono.accentFat : mono.emphasis;

    return MonoCard(
      accentColor: mono.accentFat,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Header Row
          Row(
            children: <Widget>[
              FaBadge(
                icon: isActive
                    ? _stageIcon(currentStage)
                    : FontAwesomeIcons.clock,
                inverted: isActive,
                accentColor: mono.accentFat,
                size: 38,
                iconSize: 16,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'INTERMITTENT FASTING',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.microLabel(mono.muted),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isActive ? currentStage.name : 'Fasting Chronograph',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.title(mono.primary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Protocol Pill
              Flexible(
                flex: 0,
                child: InkWell(
                  onTap: () =>
                      _openStartFastSheet(activeSession: activeSession),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isActive ? fastingAccent : mono.elevated,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: isActive ? fastingAccent : mono.border,
                        width: mono.borderWidth,
                      ),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        isActive
                            ? '${activeSession.protocol} · ${activeSession.targetHours}h'
                            : '16:8 Ready',
                        maxLines: 1,
                        style: AppTypography.monoNumber(
                          isActive ? mono.onEmphasis : mono.primary,
                          size: 11,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FaBadge(
                icon: FontAwesomeIcons.clockRotateLeft,
                size: 34,
                iconSize: 14,
                onTap: _openHistorySheet,
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Circular Monochromatic Chronograph Dial
          Center(
            child: GestureDetector(
              onTap: () {
                if (!isActive) return;
                HapticService.selection();
                setState(() {
                  _showRemainingPrimary = !_showRemainingPrimary;
                });
              },
              child: SizedBox(
                width: 212,
                height: 212,
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _FastingDialPainter(
                      progress: dialProgress,
                      goalExceeded: goalExceeded,
                      targetHours: targetHours,
                      trackColor: mono.border,
                      tickColor: mono.muted.withValues(alpha: 0.45),
                      activeColor: fastingAccent,
                      milestoneColor: mono.secondary,
                      strokeWidth: mono.isHighContrast ? 11.0 : 9.0,
                    ),
                    child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            !isActive
                                ? 'READY TO FAST'
                                : goalExceeded
                                    ? (_showRemainingPrimary
                                        ? 'TARGET EXCEEDED'
                                        : 'ELAPSED TIME')
                                    : (_showRemainingPrimary
                                        ? 'REMAINING'
                                        : 'ELAPSED TIME'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.microLabel(mono.secondary),
                          ),
                          const SizedBox(height: 6),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              !isActive
                                  ? '00:00:00'
                                  : _formatHms(
                                      _showRemainingPrimary
                                          ? remainingOrOver
                                          : safeElapsed,
                                    ),
                              style: AppTypography.monoNumber(
                                mono.emphasis,
                                size: 30,
                                weight: FontWeight.w700,
                              ).copyWith(letterSpacing: -0.8),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: mono.elevated,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: mono.border,
                                width: mono.borderWidth,
                              ),
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                !isActive
                                    ? '$completedCount completed'
                                    : goalExceeded
                                        ? '+${_formatShortDuration(remainingOrOver)} past goal'
                                        : '${(dialProgress * 100).round()}% · ${_formatShortDuration(remainingOrOver)} left',
                                style: AppTypography.monoNumber(
                                  mono.primary,
                                  size: 11,
                                  weight: FontWeight.w600,
                                ),
                              ),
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

          const SizedBox(height: 18),

          // Start & Target End Timestamp Strip
          Row(
            children: <Widget>[
              Expanded(
                child: _TimestampTile(
                  label: 'STARTED',
                  value: isActive
                      ? stampFmt.format(activeSession.startedAt)
                      : 'Not active',
                  icon: FontAwesomeIcons.play,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _TimestampTile(
                  label: 'TARGET END',
                  value: isActive && targetEnd != null
                      ? stampFmt.format(targetEnd)
                      : 'Select window',
                  icon: FontAwesomeIcons.flagCheckered,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Active Physiological Stage Badge + 4-Segment Metabolic Bar
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: mono.elevated,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: mono.border,
                width: mono.borderWidth,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    FaIcon(
                      _stageIcon(displayedStage),
                      size: 13,
                      color: fastingAccent,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${displayedStage.name} (${displayedStage.shortLabel})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.subtitle(mono.primary).copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (isActive && _inspectedStageIndex == null) ...<Widget>[
                      const SizedBox(width: 8),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            nextStage != null && timeToNext != null
                                ? '${_formatShortDuration(timeToNext)} to ${nextStage.name}'
                                : 'Peak Stage',
                            style: AppTypography.monoNumber(
                              mono.secondary,
                              size: 11,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ] else if (_inspectedStageIndex != null) ...<Widget>[
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          HapticService.selection();
                          setState(() => _inspectedStageIndex = null);
                        },
                        child: Text(
                          'Active',
                          style: AppTypography.caption(fastingAccent).copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),

                // 4-Segment Metabolic Stage Bar
                Row(
                  children: List<Widget>.generate(
                    FastingStage.stages.length,
                    (int index) {
                      final FastingStage stage = FastingStage.stages[index];
                      final double fill = isActive
                          ? stage.progressFor(safeElapsed)
                          : 0.0;
                      final bool isSelected = displayStageIndex == index;
                      final bool isReached =
                          isActive && index <= activeStageIndex;

                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: index < FastingStage.stages.length - 1
                                ? 6
                                : 0,
                          ),
                          child: GestureDetector(
                            onTap: () {
                              HapticService.selection();
                              setState(() {
                                _inspectedStageIndex =
                                    _inspectedStageIndex == index
                                        ? null
                                        : index;
                              });
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(999),
                                  child: Container(
                                    height: isSelected ? 7 : 5,
                                    color: mono.border,
                                    alignment: Alignment.centerLeft,
                                    child: FractionallySizedBox(
                                      widthFactor: fill.clamp(0.0, 1.0),
                                      child: Container(
                                        color: isReached
                                            ? fastingAccent
                                            : mono.secondary,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    stage.shortLabel,
                                    textAlign: TextAlign.center,
                                    style: AppTypography.caption(
                                      isSelected
                                          ? fastingAccent
                                          : (isReached
                                              ? mono.primary
                                              : mono.muted),
                                    ).copyWith(
                                      fontSize: 10,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 10),
                Text(
                  displayedStage.description,
                  style: AppTypography.bodyMuted(mono.secondary).copyWith(
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Action Buttons
          if (!isActive)
            Row(
              children: <Widget>[
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: () => _openStartFastSheet(),
                    icon: FaIcon(
                      FontAwesomeIcons.play,
                      size: 13,
                      color: mono.onEmphasis,
                    ),
                    label: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Start Fast'),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _openHistorySheet,
                    icon: FaIcon(
                      FontAwesomeIcons.clockRotateLeft,
                      size: 13,
                      color: mono.primary,
                    ),
                    label: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('History'),
                    ),
                  ),
                ),
              ],
            )
          else
            Row(
              children: <Widget>[
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: () => _confirmAndEndFast(activeSession),
                    icon: FaIcon(
                      FontAwesomeIcons.stop,
                      size: 13,
                      color: mono.onEmphasis,
                    ),
                    label: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('End Fast'),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        _openStartFastSheet(activeSession: activeSession),
                    icon: FaIcon(
                      FontAwesomeIcons.sliders,
                      size: 13,
                      color: mono.primary,
                    ),
                    label: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Edit'),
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

class _TimestampTile extends StatelessWidget {
  const _TimestampTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: mono.elevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: mono.border, width: mono.borderWidth),
      ),
      child: Row(
        children: <Widget>[
          FaIcon(icon, size: 12, color: mono.secondary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(label, style: AppTypography.microLabel(mono.muted)),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.subtitle(mono.primary).copyWith(
                    fontFeatures: AppTypography.tabularFigures,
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

class _FastingDialPainter extends CustomPainter {
  const _FastingDialPainter({
    required this.progress,
    required this.goalExceeded,
    required this.targetHours,
    required this.trackColor,
    required this.tickColor,
    required this.activeColor,
    required this.milestoneColor,
    required this.strokeWidth,
  });

  final double progress;
  final bool goalExceeded;
  final int targetHours;
  final Color trackColor;
  final Color tickColor;
  final Color activeColor;
  final Color milestoneColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double outerRadius = math.min(size.width, size.height) / 2;
    final double ringRadius = outerRadius - 14;

    // 60 precision chronograph ticks on the outer bezel.
    final Paint tickPaint = Paint()
      ..color = tickColor
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < 60; i++) {
      final double angle = -math.pi / 2 + (2 * math.pi * i / 60);
      final bool isMajor = i % 5 == 0;
      tickPaint.strokeWidth = isMajor ? 1.5 : 0.9;
      final double innerTick = outerRadius - (isMajor ? 6 : 4);
      final Offset p1 = Offset(
        center.dx + innerTick * math.cos(angle),
        center.dy + innerTick * math.sin(angle),
      );
      final Offset p2 = Offset(
        center.dx + outerRadius * math.cos(angle),
        center.dy + outerRadius * math.sin(angle),
      );
      canvas.drawLine(p1, p2, tickPaint);
    }

    // Background circular track.
    final Paint trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, ringRadius, trackPaint);

    // Stage threshold notch markers (4h, 12h, 16h) inside the target window.
    if (targetHours > 0) {
      final Paint milestonePaint = Paint()
        ..color = milestoneColor.withValues(alpha: 0.7)
        ..style = PaintingStyle.fill;
      for (final int threshold in const <int>[4, 12, 16]) {
        if (threshold < targetHours) {
          final double frac = threshold / targetHours;
          final double angle = -math.pi / 2 + 2 * math.pi * frac;
          final Offset dotCenter = Offset(
            center.dx + ringRadius * math.cos(angle),
            center.dy + ringRadius * math.sin(angle),
          );
          canvas.drawCircle(dotCenter, 2.2, milestonePaint);
        }
      }
    }

    // Active progress arc.
    final double clamped = progress.clamp(0.0, 1.0);
    if (clamped > 0.001) {
      final Rect arcRect = Rect.fromCircle(center: center, radius: ringRadius);
      final Paint activePaint = Paint()
        ..color = activeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      final double sweep = 2 * math.pi * clamped;
      canvas.drawArc(arcRect, -math.pi / 2, sweep, false, activePaint);

      // Subtle glowing inner halo when target is reached/exceeded.
      if (goalExceeded) {
        final Paint haloPaint = Paint()
          ..color = activeColor.withValues(alpha: 0.16)
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth + 6;
        canvas.drawCircle(center, ringRadius, haloPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _FastingDialPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.goalExceeded != goalExceeded ||
        oldDelegate.targetHours != targetHours ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

class _StartFastSheet extends ConsumerStatefulWidget {
  const _StartFastSheet({
    required this.initialProtocol,
    required this.initialHours,
    this.initialStartedAt,
  });

  final String initialProtocol;
  final int initialHours;
  final DateTime? initialStartedAt;

  @override
  ConsumerState<_StartFastSheet> createState() => _StartFastSheetState();
}

class _StartFastSheetState extends ConsumerState<_StartFastSheet> {
  late String _protocol;
  late int _targetHours;
  late DateTime _startedAt;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _protocol = widget.initialProtocol;
    _targetHours = widget.initialHours.clamp(8, 48);
    _startedAt = widget.initialStartedAt ?? DateTime.now();
  }

  Future<void> _pickStartDateTime() async {
    final DateTime now = DateTime.now();
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _startedAt.isAfter(now) ? now : _startedAt,
      firstDate: now.subtract(const Duration(days: 7)),
      lastDate: now,
    );
    if (pickedDate == null || !mounted) return;

    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_startedAt),
    );
    if (pickedTime == null || !mounted) return;

    final DateTime combined = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    setState(() {
      _startedAt = combined.isAfter(DateTime.now()) ? DateTime.now() : combined;
    });
  }

  Future<void> _submit() async {
    if (_saving) return;
    setState(() => _saving = true);
    HapticService.medium();

    await ref.read(wellnessDaoProvider).startFast(
          protocol: _protocol,
          targetHours: _targetHours,
          startedAt: _startedAt,
        );

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final DateFormat fmt = DateFormat('EEE, MMM d · HH:mm');
    final DateTime targetEnd = _startedAt.add(Duration(hours: _targetHours));

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'PROTOCOL PRESETS',
            style: AppTypography.microLabel(mono.muted),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: FastingStage.presets.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 2.0,
            ),
            itemBuilder: (BuildContext context, int index) {
              final ({String protocol, int hours, String subtitle}) preset =
                  FastingStage.presets[index];
              final bool selected = _protocol == preset.protocol;

              return InkWell(
                onTap: () {
                  HapticService.selection();
                  setState(() {
                    _protocol = preset.protocol;
                    if (preset.protocol != 'Custom') {
                      _targetHours = preset.hours;
                    }
                  });
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? mono.emphasis : mono.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected ? mono.emphasis : mono.border,
                      width: mono.borderWidth,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              preset.protocol,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.title(
                                selected ? mono.onEmphasis : mono.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            preset.protocol == 'Custom'
                                ? '${_targetHours}h'
                                : '${preset.hours}h',
                            style: AppTypography.monoNumber(
                              selected
                                  ? mono.onEmphasis.withValues(alpha: 0.8)
                                  : mono.secondary,
                              size: 12,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        preset.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption(
                          selected
                              ? mono.onEmphasis.withValues(alpha: 0.75)
                              : mono.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 18),

          // Custom Hours Slider
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: mono.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: mono.border, width: mono.borderWidth),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'TARGET DURATION',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.microLabel(mono.muted),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          '$_targetHours hours',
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
                Slider(
                  value: _targetHours.toDouble(),
                  min: 8,
                  max: 48,
                  divisions: 40,
                  onChanged: (double value) {
                    final int rounded = value.round();
                    if (rounded != _targetHours) {
                      HapticService.selection();
                      setState(() {
                        _targetHours = rounded;
                        // Match known preset if exact, otherwise Custom.
                        String matched = 'Custom';
                        for (final preset in FastingStage.presets) {
                          if (preset.protocol != 'Custom' &&
                              preset.hours == rounded) {
                            matched = preset.protocol;
                            break;
                          }
                        }
                        _protocol = matched;
                      });
                    }
                  },
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text('8h', style: AppTypography.caption(mono.muted)),
                    Text('16h', style: AppTypography.caption(mono.muted)),
                    Text('24h', style: AppTypography.caption(mono.muted)),
                    Text('36h', style: AppTypography.caption(mono.muted)),
                    Text('48h', style: AppTypography.caption(mono.muted)),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Start Time Editor
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: mono.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: mono.border, width: mono.borderWidth),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'START TIME',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.microLabel(mono.muted),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            fmt.format(_startedAt),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.monoNumber(
                              mono.primary,
                              size: 13,
                              weight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: _pickStartDateTime,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      icon: FaIcon(
                        FontAwesomeIcons.calendarDay,
                        size: 13,
                        color: mono.primary,
                      ),
                      label: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('Edit'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <(String, Duration)>[
                    ('Now', Duration.zero),
                    ('-30m', const Duration(minutes: 30)),
                    ('-1h', const Duration(hours: 1)),
                    ('-2h', const Duration(hours: 2)),
                    ('-4h', const Duration(hours: 4)),
                  ].map(((String, Duration) offset) {
                    return ActionChip(
                      label: Text(offset.$1),
                      onPressed: () {
                        HapticService.selection();
                        setState(() {
                          _startedAt = DateTime.now().subtract(offset.$2);
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                Divider(color: mono.border, height: 1),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'TARGET END',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.microLabel(mono.muted),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          fmt.format(targetEnd),
                          style: AppTypography.monoNumber(
                            mono.emphasis,
                            size: 13,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          ElevatedButton.icon(
            onPressed: _saving ? null : _submit,
            icon: FaIcon(
              FontAwesomeIcons.play,
              size: 13,
              color: mono.onEmphasis,
            ),
            label: Text('Start $_protocol (${_targetHours}h) Fast'),
          ),
        ],
      ),
    );
  }
}

class _FastingHistorySheet extends ConsumerWidget {
  const _FastingHistorySheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MonoPalette mono = context.mono;
    final AsyncValue<List<FastingSession>> historyAsync =
        ref.watch(fastingHistoryStreamProvider);

    return historyAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (Object err, StackTrace _) => Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'Unable to load fasting history: $err',
          style: AppTypography.body(mono.secondary),
        ),
      ),
      data: (List<FastingSession> sessions) {
        final List<FastingSession> completed =
            sessions.where((FastingSession s) => !s.isActive).toList();

        Duration totalDuration = Duration.zero;
        Duration longest = Duration.zero;
        int goalsHit = 0;

        for (final FastingSession s in completed) {
          final DateTime end = s.endedAt ?? s.startedAt;
          final Duration d = end.difference(s.startedAt);
          final Duration safe = d.isNegative ? Duration.zero : d;
          totalDuration += safe;
          if (safe > longest) longest = safe;
          if (safe >= Duration(hours: s.targetHours)) goalsHit++;
        }

        final Duration avgDuration = completed.isNotEmpty
            ? Duration(seconds: totalDuration.inSeconds ~/ completed.length)
            : Duration.zero;
        final int hitRatePct = completed.isNotEmpty
            ? ((goalsHit / completed.length) * 100).round()
            : 0;
        final DateFormat dayFmt = DateFormat('MMM d, HH:mm');

        if (sessions.isEmpty) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 36),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const FaBadge(
                  icon: FontAwesomeIcons.clockRotateLeft,
                  size: 48,
                  iconSize: 20,
                ),
                const SizedBox(height: 14),
                Text(
                  'No Fasting Sessions Yet',
                  style: AppTypography.title(mono.primary),
                ),
                const SizedBox(height: 6),
                Text(
                  'Completed fasts will be archived here with duration and metabolic stage milestones.',
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMuted(mono.secondary),
                ),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Summary Metrics Strip
              Row(
                children: <Widget>[
                  Expanded(
                    child: _HistoryStatTile(
                      label: 'COMPLETED',
                      value: '${completed.length}',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _HistoryStatTile(
                      label: 'AVG FAST',
                      value: FastingTimerCardStateHelper.shortDuration(
                        avgDuration,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _HistoryStatTile(
                      label: 'LONGEST',
                      value: FastingTimerCardStateHelper.shortDuration(longest),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _HistoryStatTile(
                      label: 'GOAL RATE',
                      value: '$hitRatePct%',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              ...sessions.map((FastingSession session) {
                final DateTime endTime =
                    session.isActive ? DateTime.now() : (session.endedAt ?? session.startedAt);
                final Duration raw = endTime.difference(session.startedAt);
                final Duration dur = raw.isNegative ? Duration.zero : raw;
                final bool metGoal = dur >= Duration(hours: session.targetHours);
                final FastingStage stage = FastingStage.stageForElapsed(dur);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: mono.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: session.isActive ? mono.emphasis : mono.border,
                        width: mono.borderWidth,
                      ),
                    ),
                    child: Row(
                      children: <Widget>[
                        FaBadge(
                          icon: session.isActive
                              ? FontAwesomeIcons.play
                              : (metGoal
                                  ? FontAwesomeIcons.check
                                  : FontAwesomeIcons.clock),
                          inverted: session.isActive || metGoal,
                          size: 36,
                          iconSize: 14,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Flexible(
                                    child: Text(
                                      '${session.protocol} (${session.targetHours}h)',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.title(mono.primary)
                                          .copyWith(fontSize: 15),
                                    ),
                                  ),
                                  if (session.isActive) ...<Widget>[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: mono.emphasis,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        'ACTIVE',
                                        style: AppTypography.microLabel(
                                          mono.onEmphasis,
                                        ).copyWith(fontSize: 9),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${dayFmt.format(session.startedAt)} · ${stage.name}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.caption(mono.secondary),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: <Widget>[
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Text(
                                FastingTimerCardStateHelper.shortDuration(dur),
                                style: AppTypography.monoNumber(
                                  mono.emphasis,
                                  size: 16,
                                  weight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              metGoal ? 'Goal met' : 'Target ${session.targetHours}h',
                              style: AppTypography.caption(
                                metGoal ? mono.primary : mono.muted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

class _HistoryStatTile extends StatelessWidget {
  const _HistoryStatTile({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: mono.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: mono.border, width: mono.borderWidth),
      ),
      child: Column(
        children: <Widget>[
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: AppTypography.monoNumber(
                mono.emphasis,
                size: 15,
                weight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.microLabel(mono.muted).copyWith(fontSize: 9),
          ),
        ],
      ),
    );
  }
}

/// Shared duration formatter helper for fasting widgets.
abstract final class FastingTimerCardStateHelper {
  static String shortDuration(Duration duration) {
    final Duration safe = duration.isNegative ? Duration.zero : duration;
    final int hours = safe.inHours;
    final int minutes = safe.inMinutes.remainder(60);
    if (hours > 0 && minutes > 0) return '${hours}h ${minutes}m';
    if (hours > 0) return '${hours}h';
    return '${minutes}m';
  }
}
