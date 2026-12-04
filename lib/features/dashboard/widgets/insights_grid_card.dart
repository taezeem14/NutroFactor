import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:nutrofactor/core/database/app_database.dart';
import 'package:nutrofactor/core/providers/app_providers.dart';
import 'package:nutrofactor/core/services/haptic_service.dart';
import 'package:nutrofactor/core/theme/app_colors.dart';
import 'package:nutrofactor/core/theme/app_typography.dart';
import 'package:nutrofactor/core/utils/unit_formatter.dart';
import 'package:nutrofactor/core/widgets/fa_badge.dart';
import 'package:nutrofactor/core/widgets/mono_card.dart';
import 'package:nutrofactor/core/widgets/studio_chrome.dart';
import 'package:nutrofactor/features/dashboard/widgets/configure_dashboard_sheet.dart';
import 'package:nutrofactor/features/dashboard/widgets/dashboard_range_providers.dart';
import 'package:nutrofactor/features/dashboard/widgets/weekly_recap_sheet.dart';
import 'package:nutrofactor/features/expenditure/tdee_engine.dart';

/// 2x2 Studio mini-sparkline telemetry grid summarizing 7-day Expenditure,
/// Weight Trend, Steps, and Hydration trends with 60fps [CustomPainter] paths.
class InsightsGridCard extends ConsumerWidget {
  const InsightsGridCard({super.key});

  void _openAnalytics(WidgetRef ref) {
    HapticService.light();
    ref.read(navTabIndexProvider.notifier).state = 2;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MonoPalette mono = context.mono;
    final DateTime selectedDate = ref.watch(selectedDateProvider);
    final window = buildDashboardDateWindow(selectedDate, 7);

    final UserProfile? profile =
        ref.watch(userProfileStreamProvider).valueOrNull;
    final String unitSystem = profile?.unitSystem ?? 'metric';

    final List<ExpenditureLog> expLogs =
        ref.watch(expenditureLogsStreamProvider).valueOrNull ??
            const <ExpenditureLog>[];
    final ExpenditureLog? latestExp = ref.watch(latestExpenditureLogProvider);
    final List<WeightLog> weightLogs =
        ref.watch(weightLogsStreamProvider).valueOrNull ?? const <WeightLog>[];
    final WeightLog? latestWeight = ref.watch(latestWeightLogProvider);
    final double trendWeightKg = ref.watch(latestTrendWeightKgProvider);

    final List<StepLog> stepLogs7d =
        ref.watch(stepLogsRangeProvider(window.range)).valueOrNull ??
            const <StepLog>[];
    final int todaySteps = ref.watch(selectedDayTotalStepsProvider);

    final List<WaterLog> waterLogs7d =
        ref.watch(waterLogsRangeProvider(window.range)).valueOrNull ??
            const <WaterLog>[];
    final int todayWaterMl = ref.watch(selectedDayEffectiveWaterMlProvider);

    final double currentTdee = latestExp?.expenditureKcal ??
        (profile != null
            ? TdeeEngine.calculateColdStartTdee(
                weightKg: trendWeightKg,
                heightCm: profile.heightCm,
                age: profile.age,
                sex: profile.sex,
                activityMultiplier: profile.activityMultiplier,
              )
            : 2250.0);

    // 7-day Expenditure series
    final Map<String, double> expMap = <String, double>{
      for (final ExpenditureLog e in expLogs) e.dateKey: e.expenditureKcal,
    };
    double lastKnownExp = currentTdee;
    final List<double> expSeries = <double>[];
    for (final String k in window.keys) {
      if (expMap.containsKey(k)) {
        lastKnownExp = expMap[k]!;
      }
      expSeries.add(lastKnownExp);
    }

    // 7-day Weight Trend + Raw Scale series
    final Map<String, WeightLog> weightMap = <String, WeightLog>{
      for (final WeightLog w in weightLogs) w.dateKey: w,
    };
    final List<double?> rawWeightSeries = <double?>[];
    final List<double> trendSeries = <double>[];
    double carryTrend = trendWeightKg;
    // Find earliest available trend in window to carry forward cleanly
    for (final String k in window.keys) {
      if (weightMap.containsKey(k)) {
        carryTrend = weightMap[k]!.trendWeightKg;
        break;
      }
    }
    for (final String k in window.keys) {
      final WeightLog? entry = weightMap[k];
      if (entry != null) {
        carryTrend = entry.trendWeightKg;
        rawWeightSeries.add(entry.rawWeightKg);
      } else {
        rawWeightSeries.add(null);
      }
      trendSeries.add(carryTrend);
    }

    // 7-day Steps series
    final Map<String, int> stepsMap = <String, int>{
      for (final StepLog s in stepLogs7d)
        s.dateKey: s.sensorSteps + s.manualSteps,
    };
    final List<double> stepsSeries = <double>[
      for (final String k in window.keys) (stepsMap[k] ?? 0).toDouble(),
    ];

    // 7-day Hydration series
    final Map<String, int> waterMap = <String, int>{};
    for (final WaterLog w in waterLogs7d) {
      waterMap[w.dateKey] = (waterMap[w.dateKey] ?? 0) + w.effectiveHydrationMl;
    }
    final List<double> waterSeries = <double>[
      for (final String k in window.keys) (waterMap[k] ?? 0).toDouble(),
    ];

    final NumberFormat intFmt = NumberFormat.decimalPattern();

    return MonoCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              FaBadge(
                icon: FontAwesomeIcons.chartLine,
                size: 32,
                iconSize: 13,
                accentColor: mono.accentWeightTrend,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Insights & Analytics',
                      style: AppTypography.title(mono.primary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '7-day Studio telemetry',
                      style: AppTypography.caption(mono.secondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              StudioActionPill(
                label: 'Weekly Recap',
                icon: FontAwesomeIcons.calendarCheck,
                accentColor: mono.accentWeightTrend,
                onTap: () {
                  HapticService.light();
                  showWeeklyRecapSheet(context, ref);
                },
              ),
              StudioActionPill(
                label: 'See All',
                icon: FontAwesomeIcons.chevronRight,
                onTap: () => _openAnalytics(ref),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: _InsightMiniTile(
                  title: 'Expenditure',
                  subtitle: 'Last 7 days',
                  valueText: '${intFmt.format(currentTdee.round())} kcal',
                  accentColor: mono.accentExpenditure,
                  onTap: () => _openAnalytics(ref),
                  sparkline: CustomPaint(
                    painter: _LineSparklinePainter(
                      values: expSeries,
                      lineColor: mono.studioColors
                          ? mono.accentExpenditure
                          : mono.emphasis,
                      fillUnder: true,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _InsightMiniTile(
                  title: 'Weight Trend',
                  subtitle: 'Last 7 days',
                  valueText: latestWeight != null
                      ? UnitFormatter.formatWeight(trendWeightKg, unitSystem)
                      : '-- ${UnitFormatter.weightUnit(unitSystem)}',
                  accentColor: mono.accentWeightTrend,
                  onTap: () => _openAnalytics(ref),
                  sparkline: CustomPaint(
                    painter: _WeightSparklinePainter(
                      trendValues: trendSeries,
                      rawValues: rawWeightSeries,
                      lineColor: mono.studioColors
                          ? mono.accentWeightTrend
                          : mono.emphasis,
                      dotColor: mono.primary,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: _InsightMiniTile(
                  title: 'Steps',
                  subtitle: 'Last 7 days',
                  valueText: intFmt.format(todaySteps),
                  accentColor: mono.accentSteps,
                  onTap: () => _openAnalytics(ref),
                  sparkline: CustomPaint(
                    painter: _BarSparklinePainter(
                      values: stepsSeries,
                      barColor: mono.studioColors
                          ? mono.accentSteps
                          : mono.emphasis,
                      trackColor: mono.border,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _InsightMiniTile(
                  title: 'Hydration',
                  subtitle: 'Last 7 days',
                  valueText: UnitFormatter.formatVolume(
                    todayWaterMl,
                    unitSystem,
                  ),
                  accentColor: mono.accentHydration,
                  onTap: () => _openAnalytics(ref),
                  sparkline: CustomPaint(
                    painter: _LineSparklinePainter(
                      values: waterSeries,
                      lineColor: mono.studioColors
                          ? mono.accentHydration
                          : mono.emphasis,
                      fillUnder: true,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            child: OutlinedButton.icon(
              onPressed: () {
                HapticService.light();
                showConfigureDashboardSheet(context, ref);
              },
              icon: FaIcon(
                FontAwesomeIcons.sliders,
                size: 12,
                color: mono.primary,
              ),
              label: const Text(
                'Add or Remove Insights',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InsightMiniTile extends StatelessWidget {
  const _InsightMiniTile({
    required this.title,
    required this.subtitle,
    required this.valueText,
    required this.accentColor,
    required this.sparkline,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String valueText;
  final Color accentColor;
  final Widget sparkline;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final BorderRadius radius = BorderRadius.circular(14);
    final Color effectiveAccent =
        mono.studioColors ? accentColor : mono.emphasis;

    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          color: mono.elevated,
          borderRadius: radius,
          border: Border.all(color: mono.border, width: mono.borderWidth),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          splashColor: effectiveAccent.withValues(alpha: 0.1),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: effectiveAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        title,
                        style: AppTypography.subtitle(mono.primary).copyWith(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    FaIcon(
                      FontAwesomeIcons.chevronRight,
                      size: 9,
                      color: mono.muted,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTypography.caption(mono.muted).copyWith(
                    fontSize: 10,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 36,
                  width: double.infinity,
                  child: sparkline,
                ),
                const SizedBox(height: 8),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    valueText,
                    style: AppTypography.monoNumber(
                      mono.emphasis,
                      size: 14.5,
                      weight: FontWeight.w700,
                    ),
                    maxLines: 1,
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

class _LineSparklinePainter extends CustomPainter {
  const _LineSparklinePainter({
    required this.values,
    required this.lineColor,
    required this.fillUnder,
  });

  final List<double> values;
  final Color lineColor;
  final bool fillUnder;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty || size.width <= 2 || size.height <= 2) return;
    double minVal = values.first;
    double maxVal = values.first;
    for (final double v in values) {
      minVal = math.min(minVal, v);
      maxVal = math.max(maxVal, v);
    }
    final double span = (maxVal - minVal).abs();
    final double padMin = span < 1e-3 ? minVal - 1.0 : minVal - span * 0.15;
    final double padMax = span < 1e-3 ? maxVal + 1.0 : maxVal + span * 0.15;
    final double denom = math.max(1e-6, padMax - padMin);

    final Path linePath = Path();
    final Path fillPath = Path();
    final List<Offset> pts = <Offset>[];

    for (int i = 0; i < values.length; i++) {
      final double x = values.length == 1
          ? size.width / 2
          : (i / (values.length - 1)) * size.width;
      final double norm = ((values[i] - padMin) / denom).clamp(0.0, 1.0);
      final double y = size.height - norm * (size.height - 6) - 3;
      pts.add(Offset(x, y));
    }

    if (pts.length == 1) {
      canvas.drawCircle(pts.first, 3.0, Paint()..color = lineColor);
      return;
    }

    linePath.moveTo(pts.first.dx, pts.first.dy);
    fillPath.moveTo(pts.first.dx, size.height);
    fillPath.lineTo(pts.first.dx, pts.first.dy);

    for (int i = 0; i < pts.length - 1; i++) {
      final Offset p0 = pts[i];
      final Offset p1 = pts[i + 1];
      final double midX = (p0.dx + p1.dx) / 2;
      linePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
      fillPath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    fillPath.lineTo(pts.last.dx, size.height);
    fillPath.close();

    if (fillUnder) {
      canvas.drawPath(
        fillPath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              lineColor.withValues(alpha: 0.28),
              lineColor.withValues(alpha: 0.02),
            ],
          ).createShader(Offset.zero & size),
      );
    }

    canvas.drawPath(
      linePath,
      Paint()
        ..color = lineColor
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    canvas.drawCircle(pts.last, 2.8, Paint()..color = lineColor);
  }

  @override
  bool shouldRepaint(covariant _LineSparklinePainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.fillUnder != fillUnder;
  }
}

class _WeightSparklinePainter extends CustomPainter {
  const _WeightSparklinePainter({
    required this.trendValues,
    required this.rawValues,
    required this.lineColor,
    required this.dotColor,
  });

  final List<double> trendValues;
  final List<double?> rawValues;
  final Color lineColor;
  final Color dotColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (trendValues.isEmpty || size.width <= 2 || size.height <= 2) return;
    double minVal = trendValues.first;
    double maxVal = trendValues.first;
    for (final double v in trendValues) {
      minVal = math.min(minVal, v);
      maxVal = math.max(maxVal, v);
    }
    for (final double? r in rawValues) {
      if (r != null) {
        minVal = math.min(minVal, r);
        maxVal = math.max(maxVal, r);
      }
    }
    final double span = (maxVal - minVal).abs();
    final double padMin = span < 0.05 ? minVal - 0.5 : minVal - span * 0.2;
    final double padMax = span < 0.05 ? maxVal + 0.5 : maxVal + span * 0.2;
    final double denom = math.max(1e-6, padMax - padMin);

    double yFor(double v) {
      final double norm = ((v - padMin) / denom).clamp(0.0, 1.0);
      return size.height - norm * (size.height - 6) - 3;
    }

    final List<Offset> pts = <Offset>[];
    for (int i = 0; i < trendValues.length; i++) {
      final double x = trendValues.length == 1
          ? size.width / 2
          : (i / (trendValues.length - 1)) * size.width;
      pts.add(Offset(x, yFor(trendValues[i])));
    }

    final Path linePath = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (int i = 0; i < pts.length - 1; i++) {
      final Offset p0 = pts[i];
      final Offset p1 = pts[i + 1];
      final double midX = (p0.dx + p1.dx) / 2;
      linePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    canvas.drawPath(
      linePath,
      Paint()
        ..color = lineColor
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    final Paint rawDotPaint = Paint()..color = dotColor.withValues(alpha: 0.7);
    for (int i = 0; i < rawValues.length; i++) {
      final double? raw = rawValues[i];
      if (raw == null) continue;
      final double x = rawValues.length == 1
          ? size.width / 2
          : (i / (rawValues.length - 1)) * size.width;
      canvas.drawCircle(Offset(x, yFor(raw)), 2.2, rawDotPaint);
    }

    canvas.drawCircle(pts.last, 3.0, Paint()..color = lineColor);
  }

  @override
  bool shouldRepaint(covariant _WeightSparklinePainter oldDelegate) {
    return oldDelegate.trendValues != trendValues ||
        oldDelegate.rawValues != rawValues ||
        oldDelegate.lineColor != lineColor;
  }
}

class _BarSparklinePainter extends CustomPainter {
  const _BarSparklinePainter({
    required this.values,
    required this.barColor,
    required this.trackColor,
  });

  final List<double> values;
  final Color barColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty || size.width <= 2 || size.height <= 2) return;
    double maxVal = 1.0;
    for (final double v in values) {
      maxVal = math.max(maxVal, v);
    }

    final double colW = size.width / values.length;
    final double barW = math.min(10.0, colW * 0.56);

    for (int i = 0; i < values.length; i++) {
      final double cx = colW * i + colW / 2;
      final double left = cx - barW / 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, 0, barW, size.height),
          Radius.circular(barW / 2),
        ),
        Paint()..color = trackColor.withValues(alpha: 0.45),
      );
      if (values[i] > 0) {
        final double h =
            ((values[i] / maxVal).clamp(0.08, 1.0) * size.height).toDouble();
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(left, size.height - h, barW, h),
            Radius.circular(barW / 2),
          ),
          Paint()..color = barColor,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BarSparklinePainter oldDelegate) {
    return oldDelegate.values != values || oldDelegate.barColor != barColor;
  }
}
