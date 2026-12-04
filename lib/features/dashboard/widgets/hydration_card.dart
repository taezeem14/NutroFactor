import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:nutrofactor/core/database/app_database.dart';
import 'package:nutrofactor/core/providers/app_providers.dart';
import 'package:nutrofactor/core/services/haptic_service.dart';
import 'package:nutrofactor/core/theme/app_colors.dart';
import 'package:nutrofactor/core/theme/app_typography.dart';
import 'package:nutrofactor/core/utils/unit_formatter.dart';
import 'package:nutrofactor/core/widgets/fa_badge.dart';
import 'package:nutrofactor/core/widgets/mono_bottom_sheet.dart';
import 'package:nutrofactor/core/widgets/mono_card.dart';
import 'package:nutrofactor/core/widgets/rolling_number.dart';
import 'package:nutrofactor/core/widgets/studio_chrome.dart';

/// 60fps dual-sine-wave animated liquid hydration vessel rendered inside a
/// minimalist monochrome capsule via [CustomPainter].
class HydrationWaveGauge extends StatefulWidget {
  const HydrationWaveGauge({
    super.key,
    required this.progress,
    this.width = 86,
    this.height = 128,
  });

  final double progress;
  final double width;
  final double height;

  @override
  State<HydrationWaveGauge> createState() => _HydrationWaveGaugeState();
}

class _HydrationWaveGaugeState extends State<HydrationWaveGauge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat();
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final double clampedProgress = widget.progress.clamp(0.0, 1.0).toDouble();
    final int pct = (widget.progress * 100.0).clamp(0.0, 999.0).round();

    final Color frontWaveColor = mono.studioColors
        ? mono.accentHydration.withValues(alpha: mono.isDark ? 0.88 : 0.84)
        : (mono.isDark
            ? AppColors.alabaster.withValues(alpha: 0.90)
            : AppColors.lightPrimary.withValues(alpha: 0.88));
    final Color backWaveColor = mono.studioColors
        ? mono.accentHydration.withValues(alpha: 0.34)
        : (mono.isDark
            ? AppColors.silver.withValues(alpha: 0.34)
            : AppColors.graphite.withValues(alpha: 0.32));
    final Color crestColor =
        mono.studioColors ? mono.accentHydration : mono.emphasis;

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: clampedProgress, end: clampedProgress),
        duration: const Duration(milliseconds: 560),
        curve: Curves.easeOutCubic,
        builder: (BuildContext context, double animatedLevel, Widget? _) {
          return RepaintBoundary(
            child: AnimatedBuilder(
              animation: _waveController,
              builder: (BuildContext context, Widget? child) {
                return CustomPaint(
                  painter: _HydrationCapsulePainter(
                    level: animatedLevel,
                    phase: _waveController.value * math.pi * 2,
                    surfaceColor: mono.elevated,
                    borderColor: mono.isHighContrast
                        ? mono.primary
                        : (mono.studioColors
                            ? mono.accentHydration.withValues(alpha: 0.45)
                            : mono.border),
                    borderWidth: mono.isHighContrast ? 1.8 : 1.2,
                    frontWaveColor: frontWaveColor,
                    backWaveColor: backWaveColor,
                    crestColor: crestColor,
                    tickColor: mono.muted.withValues(alpha: 0.55),
                  ),
                  child: child,
                );
              },
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: mono.canvas.withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: mono.border,
                      width: mono.borderWidth,
                    ),
                  ),
                  child: Text(
                    '$pct%',
                    style: AppTypography.monoNumber(
                      mono.emphasis,
                      size: 12,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _HydrationCapsulePainter extends CustomPainter {
  const _HydrationCapsulePainter({
    required this.level,
    required this.phase,
    required this.surfaceColor,
    required this.borderColor,
    required this.borderWidth,
    required this.frontWaveColor,
    required this.backWaveColor,
    required this.crestColor,
    required this.tickColor,
  });

  final double level;
  final double phase;
  final Color surfaceColor;
  final Color borderColor;
  final double borderWidth;
  final Color frontWaveColor;
  final Color backWaveColor;
  final Color crestColor;
  final Color tickColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect outerRect = Offset.zero & size;
    final Radius radius = Radius.circular(size.width * 0.42);
    final RRect capsule = RRect.fromRectAndRadius(outerRect, radius);

    // Matte vessel interior.
    canvas.drawRRect(capsule, Paint()..color = surfaceColor);

    canvas.save();
    canvas.clipRRect(capsule);

    final double safeLevel = level.clamp(0.0, 1.0).toDouble();
    if (safeLevel > 0.004) {
      final double baseY = size.height * (1.0 - safeLevel);
      // Taper wave amplitude cleanly near 0% and 100% so liquid looks natural.
      final double edgeDamp =
          math.sin(safeLevel * math.pi).clamp(0.22, 1.0).toDouble();
      final double ampFront = 4.4 * edgeDamp;
      final double ampBack = 3.6 * edgeDamp;

      // Back wave (phase-shifted, softer monochrome tone).
      final Path backPath = _buildWavePath(
        size: size,
        baseY: baseY + 1.5,
        amplitude: ampBack,
        phaseShift: -phase * 0.85 + 1.4,
        wavelength: size.width * 1.15,
      );
      canvas.drawPath(backPath, Paint()..color = backWaveColor);

      // Front wave (primary monochrome liquid).
      final Path frontPath = _buildWavePath(
        size: size,
        baseY: baseY,
        amplitude: ampFront,
        phaseShift: phase,
        wavelength: size.width * 0.95,
      );
      canvas.drawPath(frontPath, Paint()..color = frontWaveColor);

      // Crisp 1px surface crest highlight.
      final Path crestLine = Path();
      for (double x = 0; x <= size.width; x += 2.0) {
        final double y = baseY +
            ampFront *
                math.sin((x / (size.width * 0.95)) * math.pi * 2 + phase);
        if (x == 0) {
          crestLine.moveTo(x, y);
        } else {
          crestLine.lineTo(x, y);
        }
      }
      canvas.drawPath(
        crestLine,
        Paint()
          ..color = crestColor.withValues(alpha: 0.75)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }

    // Minimalist laboratory graduation ticks on the right inner wall.
    final Paint tickPaint = Paint()
      ..color = tickColor
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round;
    for (final double fraction in const <double>[0.25, 0.50, 0.75]) {
      final double y = size.height * (1.0 - fraction);
      final double tickLen = fraction == 0.50 ? 10.0 : 6.0;
      canvas.drawLine(
        Offset(size.width - tickLen - 5.0, y),
        Offset(size.width - 5.0, y),
        tickPaint,
      );
    }

    canvas.restore();

    // Crisp capsule hairline border.
    final Paint borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        outerRect.deflate(borderWidth / 2),
        radius,
      ),
      borderPaint,
    );
  }

  Path _buildWavePath({
    required Size size,
    required double baseY,
    required double amplitude,
    required double phaseShift,
    required double wavelength,
  }) {
    final Path path = Path();
    path.moveTo(0, size.height);
    for (double x = 0; x <= size.width; x += 2.0) {
      final double y = baseY +
          amplitude * math.sin((x / wavelength) * math.pi * 2 + phaseShift);
      path.lineTo(x, y);
    }
    path.lineTo(size.width, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant _HydrationCapsulePainter oldDelegate) {
    return oldDelegate.level != level ||
        oldDelegate.phase != phase ||
        oldDelegate.surfaceColor != surfaceColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.frontWaveColor != frontWaveColor ||
        oldDelegate.backWaveColor != backWaveColor;
  }
}

/// Smart Hydration dashboard card displaying the animated wave vessel,
/// effective hydration volume vs dynamic/manual target, beverage-aware quick-log
/// chips, custom volume sheet, and single-tap undo of the last logged drink.
class HydrationCard extends ConsumerWidget {
  const HydrationCard({super.key});

  Future<void> _quickLog(
    WidgetRef ref, {
    required int volumeMl,
    required String beverageType,
  }) async {
    await HapticService.light();
    await ref.read(nutroActionsProvider).logWater(
          volumeMl: volumeMl,
          beverageType: beverageType,
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MonoPalette mono = context.mono;
    final UserProfile? profile = ref.watch(userProfileStreamProvider).valueOrNull;
    final List<WaterLog> waterLogs =
        ref.watch(selectedDayWaterLogsProvider).valueOrNull ??
            const <WaterLog>[];
    final int effectiveMl = ref.watch(selectedDayEffectiveWaterMlProvider);
    final int goalMl = math.max(500, ref.watch(effectiveWaterGoalMlProvider));

    final String unitSystem = profile?.unitSystem ?? 'metric';
    final bool isImperial = UnitFormatter.isImperial(unitSystem);
    final bool autoGoal = profile?.autoWaterGoal ?? true;
    final double progress = (effectiveMl / goalMl).clamp(0.0, 1.5).toDouble();
    final int pctFilled = ((effectiveMl / goalMl) * 100.0).round();

    final double displayAmount =
        isImperial ? effectiveMl * UnitFormatter.mlToFlOz : effectiveMl.toDouble();
    final String displayUnit = isImperial ? ' oz' : ' ml';

    final WaterLog? lastLog = waterLogs.isNotEmpty ? waterLogs.first : null;

    return MonoCard(
      padding: const EdgeInsets.all(16),
      accentColor: mono.accentHydration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              FaBadge(
                icon: FontAwesomeIcons.droplet,
                size: 36,
                iconSize: 15,
                accentColor: mono.accentHydration,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Smart Hydration',
                      style: AppTypography.title(mono.primary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      autoGoal
                          ? 'Auto · 35ml/kg + step offset'
                          : 'Manual daily hydration target',
                      style: AppTypography.caption(mono.secondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                flex: 0,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                    decoration: BoxDecoration(
                      color: pctFilled >= 100 ? mono.emphasis : mono.elevated,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: pctFilled >= 100 ? mono.emphasis : mono.border,
                        width: mono.borderWidth,
                      ),
                    ),
                    child: Text(
                      autoGoal ? 'AUTO' : 'MANUAL',
                      style: AppTypography.microLabel(
                        pctFilled >= 100 ? mono.onEmphasis : mono.primary,
                      ).copyWith(fontSize: 9.5, letterSpacing: 0.7),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              HydrationWaveGauge(progress: progress),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'EFFECTIVE HYDRATION',
                      style: AppTypography.microLabel(mono.secondary)
                          .copyWith(fontSize: 9.5),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: RollingNumber(
                        value: displayAmount,
                        decimals: 0,
                        suffix: displayUnit,
                        style: AppTypography.monoNumber(
                          mono.studioColors
                              ? mono.accentHydration
                              : mono.emphasis,
                          size: 28,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Goal ${UnitFormatter.formatVolume(goalMl, unitSystem)} · $pctFilled% filled',
                      style: AppTypography.caption(mono.secondary).copyWith(
                        fontFeatures: AppTypography.tabularFigures,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 12),
                    if (lastLog != null)
                      GestureDetector(
                        onTap: () async {
                          await HapticService.light();
                          await ref
                              .read(nutroActionsProvider)
                              .deleteWaterLog(lastLog.id);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: mono.elevated,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: mono.border,
                              width: mono.borderWidth,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              FaIcon(
                                FontAwesomeIcons.rotateLeft,
                                size: 11,
                                color: mono.secondary,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  'Undo ${UnitFormatter.formatVolume(lastLog.volumeMl, unitSystem)} ${_capitalize(lastLog.beverageType)}',
                                  style: AppTypography.caption(mono.primary)
                                      .copyWith(fontWeight: FontWeight.w500),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      Text(
                        'Electrolytes 1.15x · Tea 0.95x · Coffee 0.80x',
                        style: AppTypography.caption(mono.muted).copyWith(
                          fontSize: 10.5,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              _HydrationQuickChip(
                icon: FontAwesomeIcons.glassWater,
                volumeLabel: isImperial ? '8 oz' : '250 ml',
                typeLabel: 'Glass',
                onTap: () => _quickLog(
                  ref,
                  volumeMl: 250,
                  beverageType: 'water',
                ),
              ),
              _HydrationQuickChip(
                icon: FontAwesomeIcons.bottleWater,
                volumeLabel: isImperial ? '17 oz' : '500 ml',
                typeLabel: 'Bottle',
                onTap: () => _quickLog(
                  ref,
                  volumeMl: 500,
                  beverageType: 'water',
                ),
              ),
              _HydrationQuickChip(
                icon: FontAwesomeIcons.flask,
                volumeLabel: isImperial ? '25 oz' : '750 ml',
                typeLabel: 'Shaker',
                onTap: () => _quickLog(
                  ref,
                  volumeMl: 750,
                  beverageType: 'water',
                ),
              ),
              _HydrationQuickChip(
                icon: FontAwesomeIcons.bolt,
                volumeLabel: isImperial ? '11 oz' : '330 ml',
                typeLabel: 'Electrolytes',
                onTap: () => _quickLog(
                  ref,
                  volumeMl: 330,
                  beverageType: 'electrolytes',
                ),
              ),
              _HydrationQuickChip(
                icon: FontAwesomeIcons.sliders,
                volumeLabel: 'Custom',
                typeLabel: 'Drink',
                highlighted: true,
                onTap: () {
                  HapticService.light();
                  _showCustomHydrationSheet(context, ref);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _capitalize(String value) {
    if (value.isEmpty) return 'Water';
    return value[0].toUpperCase() + value.substring(1);
  }
}

class _HydrationQuickChip extends StatelessWidget {
  const _HydrationQuickChip({
    required this.icon,
    required this.volumeLabel,
    required this.typeLabel,
    required this.onTap,
    this.highlighted = false,
  });

  final IconData icon;
  final String volumeLabel;
  final String typeLabel;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final BorderRadius radius = BorderRadius.circular(10);

    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          color: highlighted ? mono.emphasis : mono.elevated,
          borderRadius: radius,
          border: Border.all(
            color: highlighted ? mono.emphasis : mono.border,
            width: mono.borderWidth,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          splashColor: (highlighted ? mono.onEmphasis : mono.primary)
              .withValues(alpha: 0.08),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                FaIcon(
                  icon,
                  size: 12,
                  color: highlighted ? mono.onEmphasis : mono.primary,
                ),
                const SizedBox(width: 7),
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        volumeLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.monoNumber(
                          highlighted ? mono.onEmphasis : mono.primary,
                          size: 12,
                          weight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        typeLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption(
                          highlighted
                              ? mono.onEmphasis.withValues(alpha: 0.78)
                              : mono.secondary,
                        ).copyWith(fontSize: 9.5),
                      ),
                    ],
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

Future<void> _showCustomHydrationSheet(BuildContext context, WidgetRef ref) {
  return showMonoBottomSheet<void>(
    context: context,
    title: 'Custom Hydration',
    subtitle: 'Adjust volume and beverage retention factor',
    builder: (BuildContext sheetContext) {
      return const _CustomHydrationSheetContent();
    },
  );
}

class _CustomHydrationSheetContent extends ConsumerStatefulWidget {
  const _CustomHydrationSheetContent();

  @override
  ConsumerState<_CustomHydrationSheetContent> createState() =>
      _CustomHydrationSheetContentState();
}

class _CustomHydrationSheetContentState
    extends ConsumerState<_CustomHydrationSheetContent> {
  double _volumeMl = 400.0;
  String _beverageType = 'water';
  bool _saving = false;

  static const List<({
    String id,
    String label,
    String factorText,
    IconData icon,
  })> _beverages = <({
    String id,
    String label,
    String factorText,
    IconData icon,
  })>[
    (
      id: 'water',
      label: 'Water',
      factorText: '1.00x',
      icon: FontAwesomeIcons.glassWater,
    ),
    (
      id: 'electrolytes',
      label: 'Electrolytes',
      factorText: '1.15x',
      icon: FontAwesomeIcons.bolt,
    ),
    (
      id: 'tea',
      label: 'Tea',
      factorText: '0.95x',
      icon: FontAwesomeIcons.mugHot,
    ),
    (
      id: 'coffee',
      label: 'Coffee',
      factorText: '0.80x',
      icon: FontAwesomeIcons.mugSaucer,
    ),
  ];

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref.read(nutroActionsProvider).logWater(
            volumeMl: _volumeMl.round(),
            beverageType: _beverageType,
          );
      await HapticService.medium();
      if (!mounted) return;
      Navigator.of(context).pop();
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final UserProfile? profile = ref.watch(userProfileStreamProvider).valueOrNull;
    final String unitSystem = profile?.unitSystem ?? 'metric';
    final int rawMl = _volumeMl.round();
    final int effectiveMl =
        WellnessDao.computeEffectiveHydrationMl(rawMl, _beverageType);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          StudioSectionHeader(
            title: 'Volume',
            icon: FontAwesomeIcons.droplet,
            trailing: Text(
              UnitFormatter.formatVolume(rawMl, unitSystem),
              style: AppTypography.displayMetric(mono.emphasis)
                  .copyWith(fontSize: 22),
            ),
          ),
          const SizedBox(height: 8),
          Slider(
            value: _volumeMl,
            min: 50,
            max: 1500,
            divisions: 29,
            onChanged: (double value) {
              HapticService.selection();
              setState(() => _volumeMl = value);
            },
          ),
          Row(
            children: <Widget>[
              Text(
                UnitFormatter.formatVolume(50, unitSystem),
                style: AppTypography.caption(mono.muted),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Effective: ${UnitFormatter.formatVolume(effectiveMl, unitSystem)}',
                      style: AppTypography.caption(mono.primary).copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                UnitFormatter.formatVolume(1500, unitSystem),
                style: AppTypography.caption(mono.muted),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const StudioSectionHeader(
            title: 'Beverage Type',
            icon: FontAwesomeIcons.glassWater,
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 2.8,
            children: <Widget>[
              for (final bev in _beverages)
                _BeverageTile(
                  icon: bev.icon,
                  label: bev.label,
                  factorText: bev.factorText,
                  selected: _beverageType == bev.id,
                  onTap: () {
                    HapticService.selection();
                    setState(() => _beverageType = bev.id);
                  },
                ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _saving ? null : _save,
              icon: FaIcon(
                FontAwesomeIcons.droplet,
                size: 14,
                color: mono.onEmphasis,
              ),
              label: Text(
                _saving
                    ? 'Logging...'
                    : 'Log ${UnitFormatter.formatVolume(rawMl, unitSystem)}',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BeverageTile extends StatelessWidget {
  const _BeverageTile({
    required this.icon,
    required this.label,
    required this.factorText,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String factorText;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final BorderRadius radius = BorderRadius.circular(12);

    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          color: selected ? mono.emphasis : mono.card,
          borderRadius: radius,
          border: Border.all(
            color: selected ? mono.emphasis : mono.border,
            width: mono.borderWidth,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: <Widget>[
                FaIcon(
                  icon,
                  size: 14,
                  color: selected ? mono.onEmphasis : mono.primary,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        label,
                        style: AppTypography.subtitle(
                          selected ? mono.onEmphasis : mono.primary,
                        ).copyWith(fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        factorText,
                        style: AppTypography.caption(
                          selected
                              ? mono.onEmphasis.withValues(alpha: 0.78)
                              : mono.secondary,
                        ).copyWith(fontSize: 10),
                      ),
                    ],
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
