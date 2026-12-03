import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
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
import 'package:nutrofactor/features/expenditure/macro_allocator.dart';

final _foodLogsRangeProvider = StreamProvider.autoDispose
    .family<List<FoodLog>, ({String start, String end})>((ref, range) {
  return ref.watch(nutritionDaoProvider).watchFoodLogsRange(
        range.start,
        range.end,
      );
});

final _stepLogsRangeProvider = StreamProvider.autoDispose
    .family<List<StepLog>, ({String start, String end})>((ref, range) {
  return ref.watch(wellnessDaoProvider).watchStepLogsRange(
        range.start,
        range.end,
      );
});

final _waterLogsRangeProvider = StreamProvider.autoDispose
    .family<List<WaterLog>, ({String start, String end})>((ref, range) {
  return ref.watch(wellnessDaoProvider).watchWaterLogsRange(
        range.start,
        range.end,
      );
});

/// 6-Chart Interactive Monochromatic Analytics Suite backed exclusively by live
/// local Drift streams across selectable `14D`, `30D`, and `90D` windows.
class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  int _rangeDays = 14;

  void _selectRange(int days) {
    if (_rangeDays == days) return;
    HapticService.selection();
    setState(() => _rangeDays = days);
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final UserProfile? profile = ref.watch(userProfileStreamProvider).valueOrNull;
    final MacroTargets dayTargets = ref.watch(effectiveDayTargetsProvider);
    final int waterGoalMl = ref.watch(effectiveWaterGoalMlProvider);
    final double trendWeightKg = ref.watch(latestTrendWeightKgProvider);
    final String unitSystem = profile?.unitSystem ?? 'metric';

    final DateTime now = DateTime.now();
    final DateTime endDate = DateTime(now.year, now.month, now.day);
    final DateTime startDate = DateTime(
      endDate.year,
      endDate.month,
      endDate.day - (_rangeDays - 1),
    );
    final String startKey = AppDatabase.formatDateKey(startDate);
    final String endKey = AppDatabase.formatDateKey(endDate);
    final ({String start, String end}) rangeKey = (
      start: startKey,
      end: endKey,
    );

    final List<DateTime> dateAxis = List<DateTime>.generate(
      _rangeDays,
      (int i) => DateTime(startDate.year, startDate.month, startDate.day + i),
    );

    final List<ExpenditureLog> allExpDesc =
        ref.watch(expenditureLogsStreamProvider).valueOrNull ??
            const <ExpenditureLog>[];
    final List<WeightLog> allWeightsDesc =
        ref.watch(weightLogsStreamProvider).valueOrNull ?? const <WeightLog>[];
    final List<FoodLog> rangeFoods =
        ref.watch(_foodLogsRangeProvider(rangeKey)).valueOrNull ??
            const <FoodLog>[];
    final List<StepLog> rangeSteps =
        ref.watch(_stepLogsRangeProvider(rangeKey)).valueOrNull ??
            const <StepLog>[];
    final List<WaterLog> rangeWaters =
        ref.watch(_waterLogsRangeProvider(rangeKey)).valueOrNull ??
            const <WaterLog>[];

    final List<ExpenditureLog> rangeExpAsc = allExpDesc
        .where(
          (ExpenditureLog e) =>
              e.dateKey.compareTo(startKey) >= 0 &&
              e.dateKey.compareTo(endKey) <= 0,
        )
        .toList()
      ..sort((ExpenditureLog a, ExpenditureLog b) => a.dateKey.compareTo(b.dateKey));

    final List<WeightLog> allWeightsAsc = List<WeightLog>.of(allWeightsDesc)
      ..sort((WeightLog a, WeightLog b) => a.dateKey.compareTo(b.dateKey));

    final List<WeightLog> rangeWeightsAsc = allWeightsAsc
        .where(
          (WeightLog w) =>
              w.dateKey.compareTo(startKey) >= 0 &&
              w.dateKey.compareTo(endKey) <= 0,
        )
        .toList();

    final double targetWeeklyRateKg = _computeTargetWeeklyRateKg(
      profile: profile,
      trendWeightKg: trendWeightKg,
    );

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: <Widget>[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 108),
            sliver: SliverList(
              delegate: SliverChildListDelegate(
                <Widget>[
                  // Top Header + Range Selector
                  Row(
                    children: <Widget>[
                      const FaBadge(
                        icon: FontAwesomeIcons.chartLine,
                        size: 40,
                        iconSize: 16,
                        inverted: true,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'TELEMETRY',
                              style: AppTypography.microLabel(mono.secondary)
                                  .copyWith(letterSpacing: 1.6),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Analytics Suite',
                              style: AppTypography.headline(mono.primary),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: mono.card,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: mono.border,
                            width: mono.borderWidth,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            for (final int days in const <int>[14, 30, 90])
                              _RangeChip(
                                label: '${days}D',
                                selected: _rangeDays == days,
                                onTap: () => _selectRange(days),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ).animate().fadeIn(
                        duration: const Duration(milliseconds: 220),
                      ),
                  const SizedBox(height: 16),

                  // Chart 1: Dynamic Expenditure (TDEE) + Confidence Band
                  _ExpenditureChartCard(
                    logsAsc: rangeExpAsc,
                    startDate: startDate,
                    rangeDays: _rangeDays,
                  )
                      .animate()
                      .fadeIn(
                        duration: const Duration(milliseconds: 250),
                        delay: const Duration(milliseconds: 30),
                      ),
                  const SizedBox(height: 14),

                  // Chart 2: Scale Weight vs EWMA Trend Weight
                  _WeightTrendChartCard(
                    weightsAsc: rangeWeightsAsc,
                    startDate: startDate,
                    rangeDays: _rangeDays,
                    unitSystem: unitSystem,
                  )
                      .animate()
                      .fadeIn(
                        duration: const Duration(milliseconds: 250),
                        delay: const Duration(milliseconds: 60),
                      ),
                  const SizedBox(height: 14),

                  // Chart 3: Daily Calories & Macro Stacked Bars
                  _MacrosStackedChartCard(
                    foodLogs: rangeFoods,
                    dateAxis: dateAxis,
                    targetCalories: dayTargets.calories.toDouble(),
                  )
                      .animate()
                      .fadeIn(
                        duration: const Duration(milliseconds: 250),
                        delay: const Duration(milliseconds: 90),
                      ),
                  const SizedBox(height: 14),

                  // Chart 4: Daily Step Count
                  _StepCountChartCard(
                    stepLogs: rangeSteps,
                    dateAxis: dateAxis,
                    stepGoal: math.max(1000, profile?.dailyStepGoal ?? 10000),
                  )
                      .animate()
                      .fadeIn(
                        duration: const Duration(milliseconds: 250),
                        delay: const Duration(milliseconds: 120),
                      ),
                  const SizedBox(height: 14),

                  // Chart 5: Daily Hydration
                  _HydrationChartCard(
                    waterLogs: rangeWaters,
                    dateAxis: dateAxis,
                    waterGoalMl: math.max(500, waterGoalMl),
                    unitSystem: unitSystem,
                  )
                      .animate()
                      .fadeIn(
                        duration: const Duration(milliseconds: 250),
                        delay: const Duration(milliseconds: 150),
                      ),
                  const SizedBox(height: 14),

                  // Chart 6: Weekly Weight Velocity
                  _WeightVelocityChartCard(
                    allWeightsAsc: allWeightsAsc,
                    startDate: startDate,
                    endDate: endDate,
                    rangeDays: _rangeDays,
                    targetWeeklyRateKg: targetWeeklyRateKg,
                    unitSystem: unitSystem,
                  )
                      .animate()
                      .fadeIn(
                        duration: const Duration(milliseconds: 250),
                        delay: const Duration(milliseconds: 180),
                      ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static double _computeTargetWeeklyRateKg({
    required UserProfile? profile,
    required double trendWeightKg,
  }) {
    if (profile == null) return 0.0;
    final String goal = profile.goalType.toLowerCase().trim();
    final double pct = switch (goal) {
      'lose' => -profile.targetWeeklyRatePct.abs(),
      'gain' => profile.targetWeeklyRatePct.abs(),
      'reverse' => profile.targetWeeklyRatePct.abs().clamp(0.0, 0.25).toDouble(),
      _ => 0.0,
    };
    return trendWeightKg * (pct / 100.0);
  }
}

class _RangeChip extends StatelessWidget {
  const _RangeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? mono.emphasis : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          style: AppTypography.caption(
            selected ? mono.onEmphasis : mono.secondary,
          ).copyWith(
            fontWeight: FontWeight.w700,
            fontFeatures: AppTypography.tabularFigures,
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// Shared Monochrome Chart Chrome & Helpers
// =============================================================================

class _KpiItem {
  const _KpiItem({required this.label, required this.value});

  final String label;
  final String value;
}

class _ChartSectionCard extends StatelessWidget {
  const _ChartSectionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.kpis,
    required this.chart,
    this.legend,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final List<_KpiItem> kpis;
  final Widget chart;
  final Widget? legend;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return MonoCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              FaBadge(icon: icon, size: 34, iconSize: 14),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: AppTypography.title(mono.primary)),
                    const SizedBox(height: 1),
                    Text(subtitle, style: AppTypography.caption(mono.secondary)),
                  ],
                ),
              ),
            ],
          ),
          if (kpis.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                for (int i = 0; i < kpis.length; i++)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: i == kpis.length - 1 ? 0 : 8,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: mono.elevated,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: mono.border,
                            width: mono.borderWidth,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              kpis[i].label,
                              style: AppTypography.microLabel(mono.muted)
                                  .copyWith(fontSize: 8.5, letterSpacing: 0.7),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              kpis[i].value,
                              style: AppTypography.monoNumber(
                                mono.emphasis,
                                size: 13.5,
                                weight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
          if (legend != null) ...<Widget>[
            const SizedBox(height: 10),
            legend!,
          ],
          const SizedBox(height: 14),
          chart,
        ],
      ),
    );
  }
}

class _ChartEmptyState extends StatelessWidget {
  const _ChartEmptyState({
    required this.icon,
    required this.message,
    required this.hint,
  });

  final IconData icon;
  final String message;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return Container(
      height: 170,
      decoration: BoxDecoration(
        color: mono.elevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: mono.border, width: mono.borderWidth),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              FaIcon(icon, size: 22, color: mono.muted),
              const SizedBox(height: 10),
              Text(
                message,
                style: AppTypography.subtitle(mono.primary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                hint,
                style: AppTypography.caption(mono.secondary),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.label,
    required this.color,
    this.dashed = false,
  });

  final String label;
  final Color color;
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (dashed)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(width: 5, height: 2, color: color),
              const SizedBox(width: 2),
              Container(width: 5, height: 2, color: color),
            ],
          )
        else
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        const SizedBox(width: 5),
        Text(
          label,
          style: AppTypography.caption(mono.secondary).copyWith(fontSize: 10.5),
        ),
      ],
    );
  }
}

double _safeInterval(double span, {int targetTicks = 4}) {
  if (!span.isFinite || span <= 0) return 1.0;
  final double raw = span / targetTicks;
  return raw > 0 ? raw : 1.0;
}

int _xLabelStep(int rangeDays) {
  if (rangeDays <= 14) return 3;
  if (rangeDays <= 30) return 7;
  return 21;
}

double _barWidthForRange(int rangeDays) {
  if (rangeDays <= 14) return 12.0;
  if (rangeDays <= 30) return 6.5;
  return 2.4;
}

String _shortDate(DateTime dt) => DateFormat('M/d').format(dt);

String _tooltipDate(DateTime dt) => DateFormat('MMM d').format(dt);

// =============================================================================
// CHART 1: Dynamic Expenditure (TDEE) + Confidence Band
// =============================================================================

class _ExpenditureChartCard extends StatelessWidget {
  const _ExpenditureChartCard({
    required this.logsAsc,
    required this.startDate,
    required this.rangeDays,
  });

  final List<ExpenditureLog> logsAsc;
  final DateTime startDate;
  final int rangeDays;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final Color primaryLine =
        mono.isDark ? AppColors.alabaster : AppColors.lightPrimary;
    final Color bandFill = mono.primary.withValues(alpha: 0.13);

    if (logsAsc.isEmpty) {
      return const _ChartSectionCard(
        icon: FontAwesomeIcons.fireFlameCurved,
        title: 'Dynamic Expenditure (TDEE)',
        subtitle: 'Adaptive metabolic burn & confidence envelope',
        kpis: <_KpiItem>[
          _KpiItem(label: 'AVG TDEE', value: '--'),
          _KpiItem(label: 'MIN / MAX', value: '--'),
          _KpiItem(label: 'CONFIDENCE', value: '--'),
        ],
        chart: _ChartEmptyState(
          icon: FontAwesomeIcons.fireFlameCurved,
          message: 'No expenditure snapshots in range',
          hint: 'Log meals and weigh-ins to calibrate your dynamic TDEE curve.',
        ),
      );
    }

    final List<FlSpot> mainSpots = <FlSpot>[];
    final List<FlSpot> upperSpots = <FlSpot>[];
    final List<FlSpot> lowerSpots = <FlSpot>[];
    final Map<int, ExpenditureLog> byDayIdx = <int, ExpenditureLog>{};

    double sumTdee = 0;
    double sumConf = 0;
    double minVal = double.infinity;
    double maxVal = double.negativeInfinity;

    for (final ExpenditureLog log in logsAsc) {
      final DateTime dt = AppDatabase.parseDateKey(log.dateKey);
      final int dayIdx = dt.difference(startDate).inDays.clamp(0, rangeDays - 1);
      final double spread =
          45.0 + (1.0 - log.confidenceScore.clamp(0.0, 1.0)) * 210.0;
      final double upper = log.expenditureKcal + spread;
      final double lower = math.max(800.0, log.expenditureKcal - spread);

      byDayIdx[dayIdx] = log;
      mainSpots.add(FlSpot(dayIdx.toDouble(), log.expenditureKcal));
      upperSpots.add(FlSpot(dayIdx.toDouble(), upper));
      lowerSpots.add(FlSpot(dayIdx.toDouble(), lower));

      sumTdee += log.expenditureKcal;
      sumConf += log.confidenceScore.clamp(0.0, 1.0);
      if (lower < minVal) minVal = lower;
      if (upper > maxVal) maxVal = upper;
    }

    final double avgTdee = sumTdee / logsAsc.length;
    final int avgConfPct = ((sumConf / logsAsc.length) * 100.0).round();
    final double minTdee = logsAsc
        .map((ExpenditureLog e) => e.expenditureKcal)
        .reduce(math.min);
    final double maxTdee = logsAsc
        .map((ExpenditureLog e) => e.expenditureKcal)
        .reduce(math.max);

    final double yPad = math.max(80.0, (maxVal - minVal) * 0.14);
    final double chartMinY = math.max(0.0, ((minVal - yPad) / 50).floor() * 50.0);
    final double chartMaxY = ((maxVal + yPad) / 50).ceil() * 50.0;
    final double yInterval = _safeInterval(chartMaxY - chartMinY);
    final int step = _xLabelStep(rangeDays);

    return _ChartSectionCard(
      icon: FontAwesomeIcons.fireFlameCurved,
      title: 'Dynamic Expenditure (TDEE)',
      subtitle: 'Adaptive metabolic burn & confidence envelope',
      kpis: <_KpiItem>[
        _KpiItem(label: 'AVG TDEE', value: '${avgTdee.round()} kcal'),
        _KpiItem(
          label: 'MIN / MAX',
          value: '${minTdee.round()}–${maxTdee.round()}',
        ),
        _KpiItem(label: 'AVG CONF', value: '$avgConfPct%'),
      ],
      legend: Wrap(
        spacing: 14,
        runSpacing: 6,
        children: <Widget>[
          _LegendDot(label: 'Adaptive TDEE', color: primaryLine),
          _LegendDot(
            label: 'Confidence Band',
            color: mono.primary.withValues(alpha: 0.32),
          ),
        ],
      ),
      chart: SizedBox(
        height: 210,
        child: LineChart(
          LineChartData(
            minX: 0,
            maxX: math.max(1, rangeDays - 1).toDouble(),
            minY: chartMinY,
            maxY: chartMaxY,
            clipData: const FlClipData.all(),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: yInterval,
              getDrawingHorizontalLine: (double value) => FlLine(
                color: mono.border,
                strokeWidth: 1,
              ),
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 44,
                  interval: yInterval,
                  getTitlesWidget: (double value, TitleMeta meta) {
                    if (value == meta.min || value == meta.max) {
                      return const SizedBox.shrink();
                    }
                    return SideTitleWidget(
                      axisSide: meta.axisSide,
                      space: 6,
                      child: Text(
                        value.round().toString(),
                        style: AppTypography.caption(mono.muted).copyWith(
                          fontSize: 10,
                          fontFeatures: AppTypography.tabularFigures,
                        ),
                      ),
                    );
                  },
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 24,
                  interval: 1,
                  getTitlesWidget: (double value, TitleMeta meta) {
                    final int idx = value.round();
                    if (idx < 0 || idx >= rangeDays) {
                      return const SizedBox.shrink();
                    }
                    if (idx % step != 0 && idx != rangeDays - 1) {
                      return const SizedBox.shrink();
                    }
                    final DateTime dt = DateTime(
                      startDate.year,
                      startDate.month,
                      startDate.day + idx,
                    );
                    return SideTitleWidget(
                      axisSide: meta.axisSide,
                      space: 6,
                      child: Text(
                        _shortDate(dt),
                        style: AppTypography.caption(mono.muted).copyWith(
                          fontSize: 10,
                          fontFeatures: AppTypography.tabularFigures,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            lineBarsData: <LineChartBarData>[
              // 0: Upper confidence envelope
              LineChartBarData(
                spots: upperSpots,
                isCurved: true,
                curveSmoothness: 0.25,
                preventCurveOverShooting: true,
                color: Colors.transparent,
                barWidth: 0,
                dotData: const FlDotData(show: false),
              ),
              // 1: Lower confidence envelope
              LineChartBarData(
                spots: lowerSpots,
                isCurved: true,
                curveSmoothness: 0.25,
                preventCurveOverShooting: true,
                color: Colors.transparent,
                barWidth: 0,
                dotData: const FlDotData(show: false),
              ),
              // 2: Primary Adaptive TDEE curve
              LineChartBarData(
                spots: mainSpots,
                isCurved: true,
                curveSmoothness: 0.25,
                preventCurveOverShooting: true,
                color: primaryLine,
                barWidth: 2.4,
                isStrokeCapRound: true,
                dotData: FlDotData(
                  show: true,
                  checkToShowDot: (FlSpot spot, LineChartBarData barData) {
                    if (mainSpots.length <= 3) return true;
                    final ExpenditureLog? log = byDayIdx[spot.x.round()];
                    return log?.isCheckIn ?? false;
                  },
                  getDotPainter: (
                    FlSpot spot,
                    double percent,
                    LineChartBarData bar,
                    int index,
                  ) {
                    return FlDotCirclePainter(
                      radius: 3.5,
                      color: mono.emphasis,
                      strokeWidth: 1.5,
                      strokeColor: mono.card,
                    );
                  },
                ),
              ),
            ],
            betweenBarsData: <BetweenBarsData>[
              BetweenBarsData(
                fromIndex: 0,
                toIndex: 1,
                color: bandFill,
              ),
            ],
            lineTouchData: LineTouchData(
              handleBuiltInTouches: true,
              touchTooltipData: LineTouchTooltipData(
                getTooltipColor: (LineBarSpot touchedSpot) => mono.elevated,
                tooltipBorder: BorderSide(
                  color: mono.border,
                  width: mono.borderWidth,
                ),
                tooltipRoundedRadius: 10,
                getTooltipItems: (List<LineBarSpot> touchedSpots) {
                  return touchedSpots.map((LineBarSpot spot) {
                    if (spot.barIndex != 2) return null;
                    final int idx = spot.x.round();
                    final DateTime dt = DateTime(
                      startDate.year,
                      startDate.month,
                      startDate.day + idx,
                    );
                    final ExpenditureLog? log = byDayIdx[idx];
                    final int confPct =
                        ((log?.confidenceScore ?? 0.0) * 100).round();
                    final String checkTag =
                        (log?.isCheckIn ?? false) ? ' · Check-In' : '';
                    return LineTooltipItem(
                      '${_tooltipDate(dt)}$checkTag\n${spot.y.round()} kcal ($confPct% conf)',
                      AppTypography.caption(mono.primary).copyWith(
                        fontWeight: FontWeight.w600,
                        fontFeatures: AppTypography.tabularFigures,
                      ),
                    );
                  }).toList();
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// CHART 2: Scale Weight vs EWMA Trend Weight
// =============================================================================

class _WeightTrendChartCard extends StatelessWidget {
  const _WeightTrendChartCard({
    required this.weightsAsc,
    required this.startDate,
    required this.rangeDays,
    required this.unitSystem,
  });

  final List<WeightLog> weightsAsc;
  final DateTime startDate;
  final int rangeDays;
  final String unitSystem;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final String unit = UnitFormatter.weightUnit(unitSystem);
    final Color trendColor =
        mono.isDark ? AppColors.alabaster : AppColors.lightPrimary;
    final Color rawDotColor =
        mono.isDark ? AppColors.silver : AppColors.lightSecondary;

    if (weightsAsc.isEmpty) {
      return _ChartSectionCard(
        icon: FontAwesomeIcons.weightScale,
        title: 'Scale vs EWMA Trend Weight',
        subtitle: 'Gap-interpolated 10-day exponential smoothing ($unit)',
        kpis: const <_KpiItem>[
          _KpiItem(label: 'TREND', value: '--'),
          _KpiItem(label: 'RANGE DELTA', value: '--'),
          _KpiItem(label: 'WEIGH-INS', value: '0%'),
        ],
        chart: const _ChartEmptyState(
          icon: FontAwesomeIcons.weightScale,
          message: 'No weigh-ins logged in this window',
          hint: 'Tap "+ Weigh In" on the Dashboard to start tracking trend weight.',
        ),
      );
    }

    final List<FlSpot> trendSpots = <FlSpot>[];
    final List<FlSpot> rawSpots = <FlSpot>[];
    final Map<int, WeightLog> byDayIdx = <int, WeightLog>{};

    double minY = double.infinity;
    double maxY = double.negativeInfinity;

    for (final WeightLog w in weightsAsc) {
      final DateTime dt = AppDatabase.parseDateKey(w.dateKey);
      final int idx = dt.difference(startDate).inDays.clamp(0, rangeDays - 1);
      final double trendDisp =
          UnitFormatter.displayWeight(w.trendWeightKg, unitSystem);
      final double rawDisp =
          UnitFormatter.displayWeight(w.rawWeightKg, unitSystem);

      byDayIdx[idx] = w;
      trendSpots.add(FlSpot(idx.toDouble(), trendDisp));
      rawSpots.add(FlSpot(idx.toDouble(), rawDisp));

      minY = math.min(minY, math.min(trendDisp, rawDisp));
      maxY = math.max(maxY, math.max(trendDisp, rawDisp));
    }

    final double latestTrend = UnitFormatter.displayWeight(
      weightsAsc.last.trendWeightKg,
      unitSystem,
    );
    final double firstTrend = UnitFormatter.displayWeight(
      weightsAsc.first.trendWeightKg,
      unitSystem,
    );
    final double rangeDelta = latestTrend - firstTrend;
    final int coveragePct =
        ((weightsAsc.length / rangeDays) * 100.0).clamp(0.0, 100.0).round();

    final double pad = math.max(0.6, (maxY - minY) * 0.20);
    final double chartMinY = (minY - pad);
    final double chartMaxY = (maxY + pad);
    final double yInterval = _safeInterval(chartMaxY - chartMinY);
    final int step = _xLabelStep(rangeDays);

    return _ChartSectionCard(
      icon: FontAwesomeIcons.weightScale,
      title: 'Scale vs EWMA Trend Weight',
      subtitle: 'Smoothed trend spline overlaid with raw scale weigh-ins',
      kpis: <_KpiItem>[
        _KpiItem(
          label: 'CURRENT TREND',
          value: '${latestTrend.toStringAsFixed(1)} $unit',
        ),
        _KpiItem(
          label: 'RANGE DELTA',
          value:
              '${rangeDelta >= 0 ? '+' : ''}${rangeDelta.toStringAsFixed(1)} $unit',
        ),
        _KpiItem(
          label: 'COVERAGE',
          value: '${weightsAsc.length}d ($coveragePct%)',
        ),
      ],
      legend: Wrap(
        spacing: 14,
        runSpacing: 6,
        children: <Widget>[
          _LegendDot(label: 'EWMA Trend', color: trendColor),
          _LegendDot(label: 'Raw Scale', color: rawDotColor),
        ],
      ),
      chart: SizedBox(
        height: 210,
        child: LineChart(
          LineChartData(
            minX: 0,
            maxX: math.max(1, rangeDays - 1).toDouble(),
            minY: chartMinY,
            maxY: chartMaxY,
            clipData: const FlClipData.all(),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: yInterval,
              getDrawingHorizontalLine: (double value) => FlLine(
                color: mono.border,
                strokeWidth: 1,
              ),
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 44,
                  interval: yInterval,
                  getTitlesWidget: (double value, TitleMeta meta) {
                    if (value == meta.min || value == meta.max) {
                      return const SizedBox.shrink();
                    }
                    return SideTitleWidget(
                      axisSide: meta.axisSide,
                      space: 6,
                      child: Text(
                        value.toStringAsFixed(1),
                        style: AppTypography.caption(mono.muted).copyWith(
                          fontSize: 10,
                          fontFeatures: AppTypography.tabularFigures,
                        ),
                      ),
                    );
                  },
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 24,
                  interval: 1,
                  getTitlesWidget: (double value, TitleMeta meta) {
                    final int idx = value.round();
                    if (idx < 0 || idx >= rangeDays) {
                      return const SizedBox.shrink();
                    }
                    if (idx % step != 0 && idx != rangeDays - 1) {
                      return const SizedBox.shrink();
                    }
                    final DateTime dt = DateTime(
                      startDate.year,
                      startDate.month,
                      startDate.day + idx,
                    );
                    return SideTitleWidget(
                      axisSide: meta.axisSide,
                      space: 6,
                      child: Text(
                        _shortDate(dt),
                        style: AppTypography.caption(mono.muted).copyWith(
                          fontSize: 10,
                          fontFeatures: AppTypography.tabularFigures,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            lineBarsData: <LineChartBarData>[
              // 0: Smooth EWMA Trend Spline
              LineChartBarData(
                spots: trendSpots,
                isCurved: true,
                curveSmoothness: 0.28,
                preventCurveOverShooting: true,
                color: trendColor,
                barWidth: 2.5,
                isStrokeCapRound: true,
                dotData: FlDotData(show: trendSpots.length <= 2),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      trendColor.withValues(alpha: 0.14),
                      trendColor.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
              // 1: Raw Scale Weigh-In Scatter Dots (transparent connecting line)
              LineChartBarData(
                show: true,
                spots: rawSpots,
                color: Colors.transparent,
                barWidth: 0,
                dotData: FlDotData(
                  show: true,
                  getDotPainter: (
                    FlSpot spot,
                    double percent,
                    LineChartBarData bar,
                    int index,
                  ) {
                    return FlDotCirclePainter(
                      radius: rangeDays > 30 ? 2.4 : 3.4,
                      color: rawDotColor,
                      strokeWidth: 1.2,
                      strokeColor: mono.card,
                    );
                  },
                ),
              ),
            ],
            lineTouchData: LineTouchData(
              handleBuiltInTouches: true,
              touchTooltipData: LineTouchTooltipData(
                getTooltipColor: (LineBarSpot touchedSpot) => mono.elevated,
                tooltipBorder: BorderSide(
                  color: mono.border,
                  width: mono.borderWidth,
                ),
                tooltipRoundedRadius: 10,
                getTooltipItems: (List<LineBarSpot> touchedSpots) {
                  return touchedSpots.map((LineBarSpot spot) {
                    if (spot.barIndex != 0) return null;
                    final int idx = spot.x.round();
                    final WeightLog? log = byDayIdx[idx];
                    final DateTime dt = DateTime(
                      startDate.year,
                      startDate.month,
                      startDate.day + idx,
                    );
                    if (log == null) {
                      return LineTooltipItem(
                        '${_tooltipDate(dt)}\nTrend: ${spot.y.toStringAsFixed(1)} $unit',
                        AppTypography.caption(mono.primary),
                      );
                    }
                    final double rawVal =
                        UnitFormatter.displayWeight(log.rawWeightKg, unitSystem);
                    final double trendVal = UnitFormatter.displayWeight(
                      log.trendWeightKg,
                      unitSystem,
                    );
                    return LineTooltipItem(
                      '${_tooltipDate(dt)}\nTrend ${trendVal.toStringAsFixed(1)} · Scale ${rawVal.toStringAsFixed(1)} $unit',
                      AppTypography.caption(mono.primary).copyWith(
                        fontWeight: FontWeight.w600,
                        fontFeatures: AppTypography.tabularFigures,
                      ),
                    );
                  }).toList();
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// CHART 3: Daily Calories & Macro Stacked Bars
// =============================================================================

class _DailyMacroBucket {
  double calories = 0;
  double proteinG = 0;
  double carbsG = 0;
  double fatG = 0;
}

class _MacrosStackedChartCard extends StatelessWidget {
  const _MacrosStackedChartCard({
    required this.foodLogs,
    required this.dateAxis,
    required this.targetCalories,
  });

  final List<FoodLog> foodLogs;
  final List<DateTime> dateAxis;
  final double targetCalories;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final int rangeDays = dateAxis.length;
    final Color proteinColor =
        mono.isDark ? AppColors.alabaster : AppColors.lightPrimary;
    final Color carbsColor =
        mono.isDark ? AppColors.silver : AppColors.lightSecondary;
    final Color fatColor =
        mono.isDark ? AppColors.graphite : AppColors.lightMuted;
    final Color targetLineColor =
        mono.isDark ? AppColors.graphite : AppColors.lightSecondary;

    final Map<String, _DailyMacroBucket> buckets =
        <String, _DailyMacroBucket>{};
    for (final FoodLog log in foodLogs) {
      final _DailyMacroBucket b =
          buckets.putIfAbsent(log.dateKey, () => _DailyMacroBucket());
      b.calories += log.calories;
      b.proteinG += log.proteinG;
      b.carbsG += log.carbsG;
      b.fatG += log.fatG;
    }

    if (buckets.isEmpty) {
      return const _ChartSectionCard(
        icon: FontAwesomeIcons.chartColumn,
        title: 'Daily Calories & Macros',
        subtitle: 'Stacked P / C / F energy intake vs calorie target',
        kpis: <_KpiItem>[
          _KpiItem(label: 'AVG INTAKE', value: '--'),
          _KpiItem(label: 'AVG PROTEIN', value: '--'),
          _KpiItem(label: 'ADHERENCE', value: '0%'),
        ],
        chart: _ChartEmptyState(
          icon: FontAwesomeIcons.utensils,
          message: 'No food logs recorded in range',
          hint: 'Log meals to inspect calorie adherence and macro stacking.',
        ),
      );
    }

    int loggedDays = 0;
    int adherentDays = 0;
    double sumKcal = 0;
    double sumProtein = 0;
    double maxKcal = targetCalories;

    final double barWidth = _barWidthForRange(rangeDays);
    final List<BarChartGroupData> groups = <BarChartGroupData>[];

    for (int i = 0; i < rangeDays; i++) {
      final String key = AppDatabase.formatDateKey(dateAxis[i]);
      final _DailyMacroBucket? b = buckets[key];
      final double totalKcal = b?.calories ?? 0.0;

      if (b != null && totalKcal > 0) {
        loggedDays++;
        sumKcal += totalKcal;
        sumProtein += b.proteinG;
        if (targetCalories > 0 &&
            (totalKcal - targetCalories).abs() <= targetCalories * 0.12) {
          adherentDays++;
        }
        if (totalKcal > maxKcal) maxKcal = totalKcal;
      }

      final double pKcal = (b?.proteinG ?? 0.0) * 4.0;
      final double cKcal = (b?.carbsG ?? 0.0) * 4.0;
      final double fKcal = (b?.fatG ?? 0.0) * 9.0;
      final double macroSum = pKcal + cKcal + fKcal;

      final List<BarChartRodStackItem> stackItems;
      if (totalKcal <= 0) {
        stackItems = const <BarChartRodStackItem>[];
      } else if (macroSum <= 1.0) {
        stackItems = <BarChartRodStackItem>[
          BarChartRodStackItem(0, totalKcal, carbsColor),
        ];
      } else {
        final double scale = totalKcal / macroSum;
        final double seg1 = pKcal * scale;
        final double seg2 = seg1 + cKcal * scale;
        stackItems = <BarChartRodStackItem>[
          BarChartRodStackItem(0, seg1, proteinColor),
          BarChartRodStackItem(seg1, seg2, carbsColor),
          BarChartRodStackItem(seg2, totalKcal, fatColor),
        ];
      }

      groups.add(
        BarChartGroupData(
          x: i,
          barRods: <BarChartRodData>[
            BarChartRodData(
              toY: totalKcal,
              width: barWidth,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(3),
              ),
              color: Colors.transparent,
              rodStackItems: stackItems,
            ),
          ],
        ),
      );
    }

    final double avgKcal = loggedDays > 0 ? sumKcal / loggedDays : 0.0;
    final double avgProtein = loggedDays > 0 ? sumProtein / loggedDays : 0.0;
    final int adherencePct = loggedDays > 0
        ? ((adherentDays / loggedDays) * 100.0).round()
        : 0;

    final double chartMaxY =
        math.max(500.0, ((maxKcal * 1.15) / 250.0).ceil() * 250.0);
    final double yInterval = _safeInterval(chartMaxY);
    final int step = _xLabelStep(rangeDays);

    return _ChartSectionCard(
      icon: FontAwesomeIcons.chartColumn,
      title: 'Daily Calories & Macros',
      subtitle: 'Stacked protein, carb & fat intake vs daily target',
      kpis: <_KpiItem>[
        _KpiItem(label: 'AVG INTAKE', value: '${avgKcal.round()} kcal'),
        _KpiItem(label: 'AVG PROTEIN', value: '${avgProtein.round()}g'),
        _KpiItem(label: 'ON TARGET', value: '$adherencePct%'),
      ],
      legend: Wrap(
        spacing: 12,
        runSpacing: 6,
        children: <Widget>[
          _LegendDot(label: 'Protein', color: proteinColor),
          _LegendDot(label: 'Carbs', color: carbsColor),
          _LegendDot(label: 'Fat', color: fatColor),
          _LegendDot(
            label: 'Target ${targetCalories.round()}',
            color: targetLineColor,
            dashed: true,
          ),
        ],
      ),
      chart: SizedBox(
        height: 210,
        child: BarChart(
          BarChartData(
            minY: 0,
            maxY: chartMaxY,
            alignment: BarChartAlignment.spaceBetween,
            barGroups: groups,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: yInterval,
              getDrawingHorizontalLine: (double value) => FlLine(
                color: mono.border,
                strokeWidth: 1,
              ),
            ),
            borderData: FlBorderData(show: false),
            extraLinesData: ExtraLinesData(
              horizontalLines: <HorizontalLine>[
                if (targetCalories > 0)
                  HorizontalLine(
                    y: targetCalories,
                    color: targetLineColor,
                    strokeWidth: 1.4,
                    dashArray: <int>[5, 4],
                  ),
              ],
            ),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 44,
                  interval: yInterval,
                  getTitlesWidget: (double value, TitleMeta meta) {
                    if (value == meta.max) return const SizedBox.shrink();
                    return SideTitleWidget(
                      axisSide: meta.axisSide,
                      space: 6,
                      child: Text(
                        value.round().toString(),
                        style: AppTypography.caption(mono.muted).copyWith(
                          fontSize: 10,
                          fontFeatures: AppTypography.tabularFigures,
                        ),
                      ),
                    );
                  },
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 24,
                  getTitlesWidget: (double value, TitleMeta meta) {
                    final int idx = value.round();
                    if (idx < 0 || idx >= rangeDays) {
                      return const SizedBox.shrink();
                    }
                    if (idx % step != 0 && idx != rangeDays - 1) {
                      return const SizedBox.shrink();
                    }
                    return SideTitleWidget(
                      axisSide: meta.axisSide,
                      space: 6,
                      child: Text(
                        _shortDate(dateAxis[idx]),
                        style: AppTypography.caption(mono.muted).copyWith(
                          fontSize: 10,
                          fontFeatures: AppTypography.tabularFigures,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            barTouchData: BarTouchData(
              enabled: true,
              touchTooltipData: BarTouchTooltipData(
                getTooltipColor: (BarChartGroupData group) => mono.elevated,
                tooltipBorder: BorderSide(
                  color: mono.border,
                  width: mono.borderWidth,
                ),
                tooltipRoundedRadius: 10,
                getTooltipItem: (
                  BarChartGroupData group,
                  int groupIndex,
                  BarChartRodData rod,
                  int rodIndex,
                ) {
                  final DateTime dt = dateAxis[group.x];
                  final _DailyMacroBucket? b =
                      buckets[AppDatabase.formatDateKey(dt)];
                  if (b == null || b.calories <= 0) {
                    return BarTooltipItem(
                      '${_tooltipDate(dt)}\nNo logs',
                      AppTypography.caption(mono.secondary),
                    );
                  }
                  return BarTooltipItem(
                    '${_tooltipDate(dt)} · ${b.calories.round()} kcal\nP ${b.proteinG.round()}g · C ${b.carbsG.round()}g · F ${b.fatG.round()}g',
                    AppTypography.caption(mono.primary).copyWith(
                      fontWeight: FontWeight.w600,
                      fontFeatures: AppTypography.tabularFigures,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// CHART 4: Daily Step Count
// =============================================================================

class _StepCountChartCard extends StatelessWidget {
  const _StepCountChartCard({
    required this.stepLogs,
    required this.dateAxis,
    required this.stepGoal,
  });

  final List<StepLog> stepLogs;
  final List<DateTime> dateAxis;
  final int stepGoal;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final int rangeDays = dateAxis.length;
    final Color hitColor = mono.emphasis;
    final Color baseColor =
        mono.isDark ? AppColors.silver : AppColors.lightSecondary;
    final Color goalLineColor =
        mono.isDark ? AppColors.graphite : AppColors.lightSecondary;

    final Map<String, StepLog> byKey = <String, StepLog>{
      for (final StepLog log in stepLogs) log.dateKey: log,
    };

    final bool hasAnySteps = stepLogs.any(
      (StepLog l) => (l.sensorSteps + l.manualSteps) > 0,
    );

    if (!hasAnySteps) {
      return _ChartSectionCard(
        icon: FontAwesomeIcons.personWalking,
        title: 'Daily Step Count',
        subtitle: 'Accelerometer & manual activity vs $stepGoal goal',
        kpis: const <_KpiItem>[
          _KpiItem(label: 'AVG STEPS', value: '--'),
          _KpiItem(label: 'PEAK DAY', value: '--'),
          _KpiItem(label: 'GOAL HIT', value: '0%'),
        ],
        chart: const _ChartEmptyState(
          icon: FontAwesomeIcons.shoePrints,
          message: 'No steps recorded in this window',
          hint: 'Enable the step sensor or add quick steps from the Dashboard.',
        ),
      );
    }

    int totalSum = 0;
    int activeDays = 0;
    int goalHitDays = 0;
    int peakSteps = 0;

    final double barWidth = _barWidthForRange(rangeDays);
    final List<BarChartGroupData> groups = <BarChartGroupData>[];

    for (int i = 0; i < rangeDays; i++) {
      final StepLog? log = byKey[AppDatabase.formatDateKey(dateAxis[i])];
      final int steps = log != null ? (log.sensorSteps + log.manualSteps) : 0;
      if (steps > 0) {
        activeDays++;
        totalSum += steps;
        if (steps > peakSteps) peakSteps = steps;
        if (steps >= stepGoal) goalHitDays++;
      }

      groups.add(
        BarChartGroupData(
          x: i,
          barRods: <BarChartRodData>[
            BarChartRodData(
              toY: steps.toDouble(),
              width: barWidth,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(3),
              ),
              color: steps >= stepGoal ? hitColor : baseColor,
            ),
          ],
        ),
      );
    }

    final int avgSteps = activeDays > 0 ? (totalSum / activeDays).round() : 0;
    final int hitPct =
        activeDays > 0 ? ((goalHitDays / activeDays) * 100.0).round() : 0;

    final double maxVal = math.max(stepGoal.toDouble(), peakSteps.toDouble());
    final double chartMaxY = ((maxVal * 1.15) / 1000.0).ceil() * 1000.0;
    final double yInterval = _safeInterval(chartMaxY);
    final int step = _xLabelStep(rangeDays);
    final NumberFormat compactFmt = NumberFormat('#,##0', 'en_US');

    return _ChartSectionCard(
      icon: FontAwesomeIcons.personWalking,
      title: 'Daily Step Count',
      subtitle: 'Hardware sensor + manual steps vs daily goal',
      kpis: <_KpiItem>[
        _KpiItem(label: 'AVG STEPS', value: compactFmt.format(avgSteps)),
        _KpiItem(label: 'PEAK DAY', value: compactFmt.format(peakSteps)),
        _KpiItem(label: 'GOAL HIT', value: '$hitPct%'),
      ],
      legend: Wrap(
        spacing: 12,
        runSpacing: 6,
        children: <Widget>[
          _LegendDot(label: 'Goal Met', color: hitColor),
          _LegendDot(label: 'Below Goal', color: baseColor),
          _LegendDot(
            label: 'Goal ${compactFmt.format(stepGoal)}',
            color: goalLineColor,
            dashed: true,
          ),
        ],
      ),
      chart: SizedBox(
        height: 210,
        child: BarChart(
          BarChartData(
            minY: 0,
            maxY: chartMaxY,
            alignment: BarChartAlignment.spaceBetween,
            barGroups: groups,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: yInterval,
              getDrawingHorizontalLine: (double value) => FlLine(
                color: mono.border,
                strokeWidth: 1,
              ),
            ),
            borderData: FlBorderData(show: false),
            extraLinesData: ExtraLinesData(
              horizontalLines: <HorizontalLine>[
                HorizontalLine(
                  y: stepGoal.toDouble(),
                  color: goalLineColor,
                  strokeWidth: 1.4,
                  dashArray: <int>[5, 4],
                ),
              ],
            ),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 40,
                  interval: yInterval,
                  getTitlesWidget: (double value, TitleMeta meta) {
                    if (value == meta.max) return const SizedBox.shrink();
                    final String label = value >= 1000
                        ? '${(value / 1000).toStringAsFixed(value % 1000 == 0 ? 0 : 1)}k'
                        : value.round().toString();
                    return SideTitleWidget(
                      axisSide: meta.axisSide,
                      space: 6,
                      child: Text(
                        label,
                        style: AppTypography.caption(mono.muted).copyWith(
                          fontSize: 10,
                          fontFeatures: AppTypography.tabularFigures,
                        ),
                      ),
                    );
                  },
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 24,
                  getTitlesWidget: (double value, TitleMeta meta) {
                    final int idx = value.round();
                    if (idx < 0 || idx >= rangeDays) {
                      return const SizedBox.shrink();
                    }
                    if (idx % step != 0 && idx != rangeDays - 1) {
                      return const SizedBox.shrink();
                    }
                    return SideTitleWidget(
                      axisSide: meta.axisSide,
                      space: 6,
                      child: Text(
                        _shortDate(dateAxis[idx]),
                        style: AppTypography.caption(mono.muted).copyWith(
                          fontSize: 10,
                          fontFeatures: AppTypography.tabularFigures,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            barTouchData: BarTouchData(
              enabled: true,
              touchTooltipData: BarTouchTooltipData(
                getTooltipColor: (BarChartGroupData group) => mono.elevated,
                tooltipBorder: BorderSide(
                  color: mono.border,
                  width: mono.borderWidth,
                ),
                tooltipRoundedRadius: 10,
                getTooltipItem: (
                  BarChartGroupData group,
                  int groupIndex,
                  BarChartRodData rod,
                  int rodIndex,
                ) {
                  final DateTime dt = dateAxis[group.x];
                  final StepLog? log = byKey[AppDatabase.formatDateKey(dt)];
                  final int steps = rod.toY.round();
                  final String burn = log != null && log.estimatedBurnKcal > 0
                      ? ' · ${log.estimatedBurnKcal.round()} kcal'
                      : '';
                  return BarTooltipItem(
                    '${_tooltipDate(dt)}\n${compactFmt.format(steps)} steps$burn',
                    AppTypography.caption(mono.primary).copyWith(
                      fontWeight: FontWeight.w600,
                      fontFeatures: AppTypography.tabularFigures,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// CHART 5: Daily Hydration
// =============================================================================

class _HydrationChartCard extends StatelessWidget {
  const _HydrationChartCard({
    required this.waterLogs,
    required this.dateAxis,
    required this.waterGoalMl,
    required this.unitSystem,
  });

  final List<WaterLog> waterLogs;
  final List<DateTime> dateAxis;
  final int waterGoalMl;
  final String unitSystem;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final int rangeDays = dateAxis.length;
    final bool isImperial = UnitFormatter.isImperial(unitSystem);
    final Color hitColor = mono.emphasis;
    final Color baseColor =
        mono.isDark ? AppColors.silver : AppColors.lightSecondary;
    final Color goalLineColor =
        mono.isDark ? AppColors.graphite : AppColors.lightSecondary;

    final Map<String, int> mlByKey = <String, int>{};
    for (final WaterLog log in waterLogs) {
      mlByKey[log.dateKey] =
          (mlByKey[log.dateKey] ?? 0) + log.effectiveHydrationMl;
    }

    if (mlByKey.isEmpty) {
      return _ChartSectionCard(
        icon: FontAwesomeIcons.droplet,
        title: 'Daily Hydration',
        subtitle:
            'Effective hydration vs ${UnitFormatter.formatVolume(waterGoalMl, unitSystem)} goal',
        kpis: const <_KpiItem>[
          _KpiItem(label: 'DAILY AVG', value: '--'),
          _KpiItem(label: 'PEAK DAY', value: '--'),
          _KpiItem(label: 'GOAL HIT', value: '0%'),
        ],
        chart: const _ChartEmptyState(
          icon: FontAwesomeIcons.glassWater,
          message: 'No hydration logged in this window',
          hint: 'Tap quick hydration chips on the Dashboard to build your trend.',
        ),
      );
    }

    int sumMl = 0;
    int loggedDays = 0;
    int hitDays = 0;
    int peakMl = 0;

    final double barWidth = _barWidthForRange(rangeDays);
    final double goalDisplay = isImperial
        ? waterGoalMl * UnitFormatter.mlToFlOz
        : waterGoalMl.toDouble();
    final List<BarChartGroupData> groups = <BarChartGroupData>[];

    for (int i = 0; i < rangeDays; i++) {
      final int ml = mlByKey[AppDatabase.formatDateKey(dateAxis[i])] ?? 0;
      if (ml > 0) {
        loggedDays++;
        sumMl += ml;
        if (ml > peakMl) peakMl = ml;
        if (ml >= waterGoalMl) hitDays++;
      }
      final double displayY =
          isImperial ? ml * UnitFormatter.mlToFlOz : ml.toDouble();

      groups.add(
        BarChartGroupData(
          x: i,
          barRods: <BarChartRodData>[
            BarChartRodData(
              toY: displayY,
              width: barWidth,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(3),
              ),
              color: ml >= waterGoalMl ? hitColor : baseColor,
            ),
          ],
        ),
      );
    }

    final int avgMl = loggedDays > 0 ? (sumMl / loggedDays).round() : 0;
    final int hitPct =
        loggedDays > 0 ? ((hitDays / loggedDays) * 100.0).round() : 0;

    final double peakDisplay =
        isImperial ? peakMl * UnitFormatter.mlToFlOz : peakMl.toDouble();
    final double maxVal = math.max(goalDisplay, peakDisplay);
    final double roundUnit = isImperial ? 20.0 : 500.0;
    final double chartMaxY =
        math.max(roundUnit, ((maxVal * 1.15) / roundUnit).ceil() * roundUnit);
    final double yInterval = _safeInterval(chartMaxY);
    final int step = _xLabelStep(rangeDays);

    return _ChartSectionCard(
      icon: FontAwesomeIcons.droplet,
      title: 'Daily Hydration',
      subtitle: 'Retention-adjusted fluid intake vs daily goal',
      kpis: <_KpiItem>[
        _KpiItem(
          label: 'DAILY AVG',
          value: UnitFormatter.formatVolume(avgMl, unitSystem),
        ),
        _KpiItem(
          label: 'PEAK DAY',
          value: UnitFormatter.formatVolume(peakMl, unitSystem),
        ),
        _KpiItem(label: 'GOAL HIT', value: '$hitPct%'),
      ],
      legend: Wrap(
        spacing: 12,
        runSpacing: 6,
        children: <Widget>[
          _LegendDot(label: 'Goal Met', color: hitColor),
          _LegendDot(label: 'In Progress', color: baseColor),
          _LegendDot(
            label: 'Goal ${UnitFormatter.formatVolume(waterGoalMl, unitSystem)}',
            color: goalLineColor,
            dashed: true,
          ),
        ],
      ),
      chart: SizedBox(
        height: 210,
        child: BarChart(
          BarChartData(
            minY: 0,
            maxY: chartMaxY,
            alignment: BarChartAlignment.spaceBetween,
            barGroups: groups,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: yInterval,
              getDrawingHorizontalLine: (double value) => FlLine(
                color: mono.border,
                strokeWidth: 1,
              ),
            ),
            borderData: FlBorderData(show: false),
            extraLinesData: ExtraLinesData(
              horizontalLines: <HorizontalLine>[
                HorizontalLine(
                  y: goalDisplay,
                  color: goalLineColor,
                  strokeWidth: 1.4,
                  dashArray: <int>[5, 4],
                ),
              ],
            ),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 42,
                  interval: yInterval,
                  getTitlesWidget: (double value, TitleMeta meta) {
                    if (value == meta.max) return const SizedBox.shrink();
                    final String label = isImperial
                        ? '${value.round()}oz'
                        : (value >= 1000
                            ? '${(value / 1000).toStringAsFixed(1)}L'
                            : '${value.round()}');
                    return SideTitleWidget(
                      axisSide: meta.axisSide,
                      space: 6,
                      child: Text(
                        label,
                        style: AppTypography.caption(mono.muted).copyWith(
                          fontSize: 10,
                          fontFeatures: AppTypography.tabularFigures,
                        ),
                      ),
                    );
                  },
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 24,
                  getTitlesWidget: (double value, TitleMeta meta) {
                    final int idx = value.round();
                    if (idx < 0 || idx >= rangeDays) {
                      return const SizedBox.shrink();
                    }
                    if (idx % step != 0 && idx != rangeDays - 1) {
                      return const SizedBox.shrink();
                    }
                    return SideTitleWidget(
                      axisSide: meta.axisSide,
                      space: 6,
                      child: Text(
                        _shortDate(dateAxis[idx]),
                        style: AppTypography.caption(mono.muted).copyWith(
                          fontSize: 10,
                          fontFeatures: AppTypography.tabularFigures,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            barTouchData: BarTouchData(
              enabled: true,
              touchTooltipData: BarTouchTooltipData(
                getTooltipColor: (BarChartGroupData group) => mono.elevated,
                tooltipBorder: BorderSide(
                  color: mono.border,
                  width: mono.borderWidth,
                ),
                tooltipRoundedRadius: 10,
                getTooltipItem: (
                  BarChartGroupData group,
                  int groupIndex,
                  BarChartRodData rod,
                  int rodIndex,
                ) {
                  final DateTime dt = dateAxis[group.x];
                  final int ml =
                      mlByKey[AppDatabase.formatDateKey(dt)] ?? 0;
                  final int pct = ((ml / waterGoalMl) * 100.0).round();
                  return BarTooltipItem(
                    '${_tooltipDate(dt)}\n${UnitFormatter.formatVolume(ml, unitSystem)} ($pct%)',
                    AppTypography.caption(mono.primary).copyWith(
                      fontWeight: FontWeight.w600,
                      fontFeatures: AppTypography.tabularFigures,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// CHART 6: Weekly Weight Velocity (Rolling 7-Day Trend Rate)
// =============================================================================

class _VelocityPoint {
  const _VelocityPoint({
    required this.dayIndex,
    required this.date,
    required this.velocityDisplay,
  });

  final int dayIndex;
  final DateTime date;
  final double velocityDisplay;
}

class _WeightVelocityChartCard extends StatelessWidget {
  const _WeightVelocityChartCard({
    required this.allWeightsAsc,
    required this.startDate,
    required this.endDate,
    required this.rangeDays,
    required this.targetWeeklyRateKg,
    required this.unitSystem,
  });

  final List<WeightLog> allWeightsAsc;
  final DateTime startDate;
  final DateTime endDate;
  final int rangeDays;
  final double targetWeeklyRateKg;
  final String unitSystem;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final String unit = '${UnitFormatter.weightUnit(unitSystem)}/wk';
    final double targetDisplay =
        UnitFormatter.displayWeight(targetWeeklyRateKg, unitSystem);
    final Color lineColor =
        mono.isDark ? AppColors.alabaster : AppColors.lightPrimary;
    final Color targetColor =
        mono.isDark ? AppColors.silver : AppColors.lightSecondary;

    final List<_VelocityPoint> points = _computeVelocitySeries();

    if (points.isEmpty) {
      return _ChartSectionCard(
        icon: FontAwesomeIcons.gaugeHigh,
        title: 'Weekly Weight Velocity',
        subtitle: 'Rolling 7-day trend rate ($unit) vs target pace',
        kpis: <_KpiItem>[
          const _KpiItem(label: 'CURRENT', value: '--'),
          const _KpiItem(label: 'AVG RATE', value: '--'),
          _KpiItem(
            label: 'TARGET',
            value:
                '${targetDisplay >= 0 ? '+' : ''}${targetDisplay.toStringAsFixed(2)} $unit',
          ),
        ],
        chart: const _ChartEmptyState(
          icon: FontAwesomeIcons.waveSquare,
          message: 'Need at least 2 weigh-ins across days',
          hint: 'Log weigh-ins over several days to track your weekly rate of change.',
        ),
      );
    }

    final List<FlSpot> spots = <FlSpot>[];
    final Map<int, _VelocityPoint> byDayIdx = <int, _VelocityPoint>{};
    double sumVel = 0;
    double minY = math.min(0.0, targetDisplay);
    double maxY = math.max(0.0, targetDisplay);

    for (final _VelocityPoint p in points) {
      spots.add(FlSpot(p.dayIndex.toDouble(), p.velocityDisplay));
      byDayIdx[p.dayIndex] = p;
      sumVel += p.velocityDisplay;
      if (p.velocityDisplay < minY) minY = p.velocityDisplay;
      if (p.velocityDisplay > maxY) maxY = p.velocityDisplay;
    }

    final double currentVel = points.last.velocityDisplay;
    final double avgVel = sumVel / points.length;
    final double pad = math.max(0.25, (maxY - minY) * 0.25);
    final double chartMinY = minY - pad;
    final double chartMaxY = maxY + pad;
    final double yInterval = _safeInterval(chartMaxY - chartMinY);
    final int step = _xLabelStep(rangeDays);

    return _ChartSectionCard(
      icon: FontAwesomeIcons.gaugeHigh,
      title: 'Weekly Weight Velocity',
      subtitle: 'Rolling 7-day trend rate ($unit) vs target pace',
      kpis: <_KpiItem>[
        _KpiItem(
          label: 'CURRENT',
          value:
              '${currentVel >= 0 ? '+' : ''}${currentVel.toStringAsFixed(2)} $unit',
        ),
        _KpiItem(
          label: 'AVG RATE',
          value:
              '${avgVel >= 0 ? '+' : ''}${avgVel.toStringAsFixed(2)} $unit',
        ),
        _KpiItem(
          label: 'TARGET',
          value:
              '${targetDisplay >= 0 ? '+' : ''}${targetDisplay.toStringAsFixed(2)} $unit',
        ),
      ],
      legend: Wrap(
        spacing: 12,
        runSpacing: 6,
        children: <Widget>[
          _LegendDot(label: '7D Velocity', color: lineColor),
          _LegendDot(
            label:
                'Target (${targetDisplay >= 0 ? '+' : ''}${targetDisplay.toStringAsFixed(2)})',
            color: targetColor,
            dashed: true,
          ),
        ],
      ),
      chart: SizedBox(
        height: 210,
        child: LineChart(
          LineChartData(
            minX: 0,
            maxX: math.max(1, rangeDays - 1).toDouble(),
            minY: chartMinY,
            maxY: chartMaxY,
            clipData: const FlClipData.all(),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: yInterval,
              getDrawingHorizontalLine: (double value) => FlLine(
                color: mono.border,
                strokeWidth: 1,
              ),
            ),
            borderData: FlBorderData(show: false),
            extraLinesData: ExtraLinesData(
              horizontalLines: <HorizontalLine>[
                HorizontalLine(
                  y: 0.0,
                  color: mono.muted.withValues(alpha: 0.55),
                  strokeWidth: 1.0,
                ),
                HorizontalLine(
                  y: targetDisplay,
                  color: targetColor,
                  strokeWidth: 1.4,
                  dashArray: <int>[5, 4],
                ),
              ],
            ),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 44,
                  interval: yInterval,
                  getTitlesWidget: (double value, TitleMeta meta) {
                    if (value == meta.min || value == meta.max) {
                      return const SizedBox.shrink();
                    }
                    final String prefix = value > 0.005 ? '+' : '';
                    return SideTitleWidget(
                      axisSide: meta.axisSide,
                      space: 6,
                      child: Text(
                        '$prefix${value.toStringAsFixed(1)}',
                        style: AppTypography.caption(mono.muted).copyWith(
                          fontSize: 10,
                          fontFeatures: AppTypography.tabularFigures,
                        ),
                      ),
                    );
                  },
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 24,
                  interval: 1,
                  getTitlesWidget: (double value, TitleMeta meta) {
                    final int idx = value.round();
                    if (idx < 0 || idx >= rangeDays) {
                      return const SizedBox.shrink();
                    }
                    if (idx % step != 0 && idx != rangeDays - 1) {
                      return const SizedBox.shrink();
                    }
                    final DateTime dt = DateTime(
                      startDate.year,
                      startDate.month,
                      startDate.day + idx,
                    );
                    return SideTitleWidget(
                      axisSide: meta.axisSide,
                      space: 6,
                      child: Text(
                        _shortDate(dt),
                        style: AppTypography.caption(mono.muted).copyWith(
                          fontSize: 10,
                          fontFeatures: AppTypography.tabularFigures,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            lineBarsData: <LineChartBarData>[
              LineChartBarData(
                spots: spots,
                isCurved: true,
                curveSmoothness: 0.28,
                preventCurveOverShooting: true,
                color: lineColor,
                barWidth: 2.4,
                isStrokeCapRound: true,
                dotData: FlDotData(
                  show: spots.length <= 16,
                  getDotPainter: (
                    FlSpot spot,
                    double percent,
                    LineChartBarData bar,
                    int index,
                  ) {
                    return FlDotCirclePainter(
                      radius: 2.8,
                      color: mono.emphasis,
                      strokeWidth: 1.2,
                      strokeColor: mono.card,
                    );
                  },
                ),
                belowBarData: BarAreaData(
                  show: true,
                  cutOffY: 0.0,
                  applyCutOffY: true,
                  color: mono.primary.withValues(alpha: 0.10),
                ),
                aboveBarData: BarAreaData(
                  show: true,
                  cutOffY: 0.0,
                  applyCutOffY: true,
                  color: mono.secondary.withValues(alpha: 0.10),
                ),
              ),
            ],
            lineTouchData: LineTouchData(
              handleBuiltInTouches: true,
              touchTooltipData: LineTouchTooltipData(
                getTooltipColor: (LineBarSpot touchedSpot) => mono.elevated,
                tooltipBorder: BorderSide(
                  color: mono.border,
                  width: mono.borderWidth,
                ),
                tooltipRoundedRadius: 10,
                getTooltipItems: (List<LineBarSpot> touchedSpots) {
                  return touchedSpots.map((LineBarSpot spot) {
                    final int idx = spot.x.round();
                    final DateTime dt = byDayIdx[idx]?.date ??
                        DateTime(
                          startDate.year,
                          startDate.month,
                          startDate.day + idx,
                        );
                    final String sign = spot.y >= 0 ? '+' : '';
                    return LineTooltipItem(
                      '${_tooltipDate(dt)}\n$sign${spot.y.toStringAsFixed(2)} $unit',
                      AppTypography.caption(mono.primary).copyWith(
                        fontWeight: FontWeight.w600,
                        fontFeatures: AppTypography.tabularFigures,
                      ),
                    );
                  }).toList();
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<_VelocityPoint> _computeVelocitySeries() {
    if (allWeightsAsc.length < 2) return const <_VelocityPoint>[];

    final List<({DateTime date, WeightLog log})> parsed =
        allWeightsAsc
            .map(
              (WeightLog w) => (
                date: AppDatabase.parseDateKey(w.dateKey),
                log: w,
              ),
            )
            .toList();

    final List<_VelocityPoint> result = <_VelocityPoint>[];

    for (int i = 1; i < parsed.length; i++) {
      final DateTime currDate = parsed[i].date;
      if (currDate.isBefore(startDate) || currDate.isAfter(endDate)) {
        continue;
      }

      // Find the best earlier anchor closest to 7 days prior within [1..14] days.
      ({DateTime date, WeightLog log})? anchor;
      int bestDistFrom7 = 1 << 30;
      for (int j = i - 1; j >= 0; j--) {
        final int span = currDate.difference(parsed[j].date).inDays;
        if (span < 1) continue;
        if (span > 14) break;
        final int dist = (span - 7).abs();
        if (dist < bestDistFrom7) {
          bestDistFrom7 = dist;
          anchor = parsed[j];
        }
      }

      if (anchor == null) continue;
      final int spanDays = currDate.difference(anchor.date).inDays;
      if (spanDays <= 0) continue;

      final double deltaKg =
          parsed[i].log.trendWeightKg - anchor.log.trendWeightKg;
      final double velocityKgWk = (deltaKg / spanDays) * 7.0;
      final double velocityDisplay =
          UnitFormatter.displayWeight(velocityKgWk, unitSystem);
      final int dayIdx =
          currDate.difference(startDate).inDays.clamp(0, rangeDays - 1);

      result.add(
        _VelocityPoint(
          dayIndex: dayIdx,
          date: currDate,
          velocityDisplay: velocityDisplay,
        ),
      );
    }

    return result;
  }
}
