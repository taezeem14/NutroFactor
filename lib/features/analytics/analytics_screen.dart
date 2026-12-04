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
import 'package:nutrofactor/core/widgets/mono_bottom_sheet.dart';
import 'package:nutrofactor/core/widgets/mono_card.dart';
import 'package:nutrofactor/core/widgets/studio_chrome.dart';
import 'package:nutrofactor/features/dashboard/widgets/weekly_recap_sheet.dart';
import 'package:nutrofactor/features/expenditure/macro_allocator.dart';
import 'package:nutrofactor/features/expenditure/tdee_engine.dart';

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

/// MacroFactor Studio-grade Analytics Suite backed exclusively by live local
/// Drift streams across `1W`, `1M`, `3M`, `6M`, `1Y`, and `All` windows with
/// persistent `D` (Daily), `W` (Weekly), and `M` (Monthly) chart averaging.
class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  static const List<String> _timeframes = <String>[
    '1W',
    '1M',
    '3M',
    '6M',
    '1Y',
    'All',
  ];

  String _timeframe = '1M';

  void _selectTimeframe(String tf) {
    if (_timeframe == tf) return;
    HapticService.selection();
    setState(() => _timeframe = tf);
  }

  Future<void> _openAveragingSheet(String currentMode) async {
    HapticService.light();
    await showMonoBottomSheet<void>(
      context: context,
      title: 'Chart Averaging',
      subtitle: 'Select how telemetry points are aggregated across charts',
      builder: (BuildContext sheetContext) {
        return _ChartAveragingSheet(
          currentMode: currentMode,
          onSelect: (String mode) async {
            HapticService.selection();
            await ref
                .read(nutroActionsProvider)
                .setChartAveragingMode(mode);
            if (sheetContext.mounted) {
              Navigator.of(sheetContext).pop();
            }
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final UserProfile? profile = ref.watch(userProfileStreamProvider).valueOrNull;
    final MacroTargets dayTargets = ref.watch(effectiveDayTargetsProvider);
    final int waterGoalMl = ref.watch(effectiveWaterGoalMlProvider);
    final double trendWeightKg = ref.watch(latestTrendWeightKgProvider);
    final String unitSystem = profile?.unitSystem ?? 'metric';
    final String averagingMode = ref.watch(chartAveragingModeProvider);

    final List<ExpenditureLog> allExpDesc =
        ref.watch(expenditureLogsStreamProvider).valueOrNull ??
            const <ExpenditureLog>[];
    final List<WeightLog> allWeightsDesc =
        ref.watch(weightLogsStreamProvider).valueOrNull ?? const <WeightLog>[];

    final DateTime now = DateTime.now();
    final DateTime endDate = DateTime(now.year, now.month, now.day);
    final int rangeDays = _resolveRangeDays(
      timeframe: _timeframe,
      endDate: endDate,
      allExpDesc: allExpDesc,
      allWeightsDesc: allWeightsDesc,
    );
    final DateTime startDate = DateTime(
      endDate.year,
      endDate.month,
      endDate.day - (rangeDays - 1),
    );
    final String startKey = AppDatabase.formatDateKey(startDate);
    final String endKey = AppDatabase.formatDateKey(endDate);
    final ({String start, String end}) rangeKey = (
      start: startKey,
      end: endKey,
    );

    final List<DateTime> dateAxis = List<DateTime>.generate(
      rangeDays,
      (int i) => DateTime(startDate.year, startDate.month, startDate.day + i),
    );
    final List<_AnalyticsBucket> buckets = _buildBuckets(
      dateAxis: dateAxis,
      averagingMode: averagingMode,
    );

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
      ..sort(
        (ExpenditureLog a, ExpenditureLog b) => a.dateKey.compareTo(b.dateKey),
      );

    final List<WeightLog> allWeightsAsc = List<WeightLog>.of(allWeightsDesc)
      ..sort((WeightLog a, WeightLog b) => a.dateKey.compareTo(b.dateKey));

    final List<WeightLog> rangeWeightsAsc = allWeightsAsc
        .where(
          (WeightLog w) =>
              w.dateKey.compareTo(startKey) >= 0 &&
              w.dateKey.compareTo(endKey) <= 0,
        )
        .toList();

    final double fallbackTdee = allExpDesc.isNotEmpty
        ? allExpDesc.first.expenditureKcal
        : (profile != null
            ? TdeeEngine.calculateColdStartTdee(
                weightKg: trendWeightKg,
                heightCm: profile.heightCm,
                age: profile.age,
                sex: profile.sex,
                activityMultiplier: profile.activityMultiplier,
              )
            : 2250.0);

    final double targetWeeklyRateKg = _computeTargetWeeklyRateKg(
      profile: profile,
      trendWeightKg: trendWeightKg,
    );
    final String dateSpanLabel = _formatDateSpan(startDate, endDate);
    final int stepGoal = math.max(1000, profile?.dailyStepGoal ?? 10000);
    final int safeWaterGoalMl = math.max(500, waterGoalMl);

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
                  // Top Header
                  StudioPageHeader(
                    eyebrow: 'TELEMETRY',
                    title: 'Analytics Suite',
                    icon: FontAwesomeIcons.chartLine,
                    accentColor: mono.accentExpenditure,
                    actions: <Widget>[
                      StudioActionPill(
                        label: 'Recap',
                        icon: FontAwesomeIcons.calendarWeek,
                        accentColor: mono.accentEnergyBalance,
                        onTap: () {
                          HapticService.light();
                          showWeeklyRecapSheet(context, ref);
                        },
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: mono.card,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: mono.border,
                            width: mono.borderWidth,
                          ),
                        ),
                        child: Text(
                          '${rangeDays}D',
                          style: AppTypography.monoNumber(
                            mono.secondary,
                            size: 11.5,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ).animate().fadeIn(
                        duration: const Duration(milliseconds: 220),
                      ),
                  const SizedBox(height: 12),

                  // MacroFactor Timeframe Selector Bar + Chart Averaging (D/W/M)
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: mono.card,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: mono.border,
                              width: mono.borderWidth,
                            ),
                          ),
                          child: LayoutBuilder(
                            builder: (
                              BuildContext context,
                              BoxConstraints constraints,
                            ) {
                              return SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minWidth: constraints.maxWidth,
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: <Widget>[
                                      for (final String tf in _timeframes)
                                        _RangeChip(
                                          label: tf,
                                          selected: _timeframe == tf,
                                          onTap: () => _selectTimeframe(tf),
                                        ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          onTap: () => _openAveragingSheet(averagingMode),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 9,
                            ),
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
                                Text(
                                  averagingMode,
                                  style: AppTypography.monoNumber(
                                    mono.emphasis,
                                    size: 13,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                FaIcon(
                                  FontAwesomeIcons.chevronDown,
                                  size: 10,
                                  color: mono.secondary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ).animate().fadeIn(
                        duration: const Duration(milliseconds: 160),
                        delay: const Duration(milliseconds: 15),
                        curve: Curves.easeOutCubic,
                      ),
                  const SizedBox(height: 16),

                  // 1. Expenditure (TDEE) + Confidence Ribbon
                  RepaintBoundary(
                    child: _ExpenditureChartCard(
                      logsAsc: rangeExpAsc,
                      buckets: buckets,
                      averagingMode: averagingMode,
                      dateSpanLabel: dateSpanLabel,
                    ),
                  ).animate().fadeIn(
                        duration: const Duration(milliseconds: 170),
                        delay: const Duration(milliseconds: 25),
                        curve: Curves.easeOutCubic,
                      ),
                  const SizedBox(height: 14),

                  // 2. Weight Trend (EWMA Spline + Raw Scale Dots)
                  RepaintBoundary(
                    child: _WeightTrendChartCard(
                      weightsAsc: rangeWeightsAsc,
                      buckets: buckets,
                      averagingMode: averagingMode,
                      dateSpanLabel: dateSpanLabel,
                      unitSystem: unitSystem,
                    ),
                  ).animate().fadeIn(
                        duration: const Duration(milliseconds: 170),
                        delay: const Duration(milliseconds: 40),
                        curve: Curves.easeOutCubic,
                      ),
                  const SizedBox(height: 14),

                  // 3. Energy Balance (Intake vs Adaptive Expenditure)
                  RepaintBoundary(
                    child: _EnergyBalanceChartCard(
                      foodLogs: rangeFoods,
                      expLogsAsc: rangeExpAsc,
                      buckets: buckets,
                      averagingMode: averagingMode,
                      dateSpanLabel: dateSpanLabel,
                      fallbackTdee: fallbackTdee,
                      targetCalories: dayTargets.calories.toDouble(),
                    ),
                  ).animate().fadeIn(
                        duration: const Duration(milliseconds: 170),
                        delay: const Duration(milliseconds: 55),
                        curve: Curves.easeOutCubic,
                      ),
                  const SizedBox(height: 14),

                  // 4. Take a Closer Look at Your Macros (Stacked % Split Rows)
                  _MacroBreakdownCard(
                    foodLogs: rangeFoods,
                    buckets: buckets,
                    averagingMode: averagingMode,
                    dateSpanLabel: dateSpanLabel,
                  ).animate().fadeIn(
                        duration: const Duration(milliseconds: 170),
                        delay: const Duration(milliseconds: 65),
                        curve: Curves.easeOutCubic,
                      ),
                  const SizedBox(height: 14),

                  // 5. Step Velocity & Burn
                  RepaintBoundary(
                    child: _StepCountChartCard(
                      stepLogs: rangeSteps,
                      buckets: buckets,
                      averagingMode: averagingMode,
                      dateSpanLabel: dateSpanLabel,
                      stepGoal: stepGoal,
                    ),
                  ).animate().fadeIn(
                        duration: const Duration(milliseconds: 170),
                        delay: const Duration(milliseconds: 75),
                        curve: Curves.easeOutCubic,
                      ),
                  const SizedBox(height: 14),

                  // 6. Hydration Consistency
                  RepaintBoundary(
                    child: _HydrationChartCard(
                      waterLogs: rangeWaters,
                      buckets: buckets,
                      averagingMode: averagingMode,
                      dateSpanLabel: dateSpanLabel,
                      waterGoalMl: safeWaterGoalMl,
                      unitSystem: unitSystem,
                    ),
                  ).animate().fadeIn(
                        duration: const Duration(milliseconds: 170),
                        delay: const Duration(milliseconds: 85),
                        curve: Curves.easeOutCubic,
                      ),
                  const SizedBox(height: 14),

                  // 7. Weight Velocity (Rate of Change)
                  RepaintBoundary(
                    child: _WeightVelocityChartCard(
                      allWeightsAsc: allWeightsAsc,
                      buckets: buckets,
                      startDate: startDate,
                      endDate: endDate,
                      averagingMode: averagingMode,
                      dateSpanLabel: dateSpanLabel,
                      targetWeeklyRateKg: targetWeeklyRateKg,
                      unitSystem: unitSystem,
                    ),
                  ).animate().fadeIn(
                        duration: const Duration(milliseconds: 170),
                        delay: const Duration(milliseconds: 95),
                        curve: Curves.easeOutCubic,
                      ),
                  const SizedBox(height: 14),

                  // 8. Metabolic Insights Summary Card
                  _MetabolicInsightsCard(
                    expLogsAsc: rangeExpAsc,
                    weightsAsc: rangeWeightsAsc,
                    foodLogs: rangeFoods,
                    stepLogs: rangeSteps,
                    waterLogs: rangeWaters,
                    dateAxis: dateAxis,
                    fallbackTdee: fallbackTdee,
                    stepGoal: stepGoal,
                    waterGoalMl: safeWaterGoalMl,
                    targetWeeklyRateKg: targetWeeklyRateKg,
                    unitSystem: unitSystem,
                    dateSpanLabel: dateSpanLabel,
                  ).animate().fadeIn(
                        duration: const Duration(milliseconds: 170),
                        delay: const Duration(milliseconds: 105),
                        curve: Curves.easeOutCubic,
                      ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static int _resolveRangeDays({
    required String timeframe,
    required DateTime endDate,
    required List<ExpenditureLog> allExpDesc,
    required List<WeightLog> allWeightsDesc,
  }) {
    switch (timeframe) {
      case '1W':
        return 7;
      case '1M':
        return 30;
      case '3M':
        return 90;
      case '6M':
        return 180;
      case '1Y':
        return 365;
      case 'All':
        DateTime? earliest;
        for (final ExpenditureLog e in allExpDesc) {
          final DateTime dt = AppDatabase.parseDateKey(e.dateKey);
          if (earliest == null || dt.isBefore(earliest)) earliest = dt;
        }
        for (final WeightLog w in allWeightsDesc) {
          final DateTime dt = AppDatabase.parseDateKey(w.dateKey);
          if (earliest == null || dt.isBefore(earliest)) earliest = dt;
        }
        if (earliest == null) return 30;
        final int span = endDate.difference(earliest).inDays + 1;
        return span.clamp(30, 365);
      default:
        return 30;
    }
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
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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

class _ChartAveragingSheet extends StatelessWidget {
  const _ChartAveragingSheet({
    required this.currentMode,
    required this.onSelect,
  });

  final String currentMode;
  final Future<void> Function(String mode) onSelect;

  static const List<({String code, String title, String subtitle})> _options =
      <({String code, String title, String subtitle})>[
    (
      code: 'D',
      title: 'D - Daily',
      subtitle: 'Individual calendar day telemetry points',
    ),
    (
      code: 'W',
      title: 'W - Weekly',
      subtitle: '7-day weekly bucket averages across range',
    ),
    (
      code: 'M',
      title: 'M - Monthly',
      subtitle: 'Calendar month averages across range',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (int i = 0; i < _options.length; i++) ...<Widget>[
            _AveragingOptionTile(
              title: _options[i].title,
              subtitle: _options[i].subtitle,
              selected: currentMode == _options[i].code,
              onTap: () => onSelect(_options[i].code),
            ),
            if (i < _options.length - 1) const SizedBox(height: 10),
          ],
          const SizedBox(height: 12),
          Text(
            'Preference syncs across all charts and persists locally.',
            style: AppTypography.caption(mono.muted),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _AveragingOptionTile extends StatelessWidget {
  const _AveragingOptionTile({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: selected ? mono.card : mono.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? mono.emphasis : mono.border,
              width: selected ? 1.5 : mono.borderWidth,
            ),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: AppTypography.title(
                        selected ? mono.emphasis : mono.primary,
                      ).copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTypography.caption(mono.secondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              FaIcon(
                selected
                    ? FontAwesomeIcons.circleCheck
                    : FontAwesomeIcons.circle,
                size: 18,
                color: selected ? mono.emphasis : mono.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// Bucketing & Formatting Helpers
// =============================================================================

class _AnalyticsBucket {
  const _AnalyticsBucket({
    required this.index,
    required this.start,
    required this.end,
    required this.dateKeys,
    required this.shortLabel,
    required this.tooltipLabel,
    required this.rowLabel,
  });

  final int index;
  final DateTime start;
  final DateTime end;
  final Set<String> dateKeys;
  final String shortLabel;
  final String tooltipLabel;
  final String rowLabel;
}

List<_AnalyticsBucket> _buildBuckets({
  required List<DateTime> dateAxis,
  required String averagingMode,
}) {
  if (dateAxis.isEmpty) return const <_AnalyticsBucket>[];

  if (averagingMode == 'D') {
    return List<_AnalyticsBucket>.generate(dateAxis.length, (int i) {
      final DateTime dt = dateAxis[i];
      final String key = AppDatabase.formatDateKey(dt);
      return _AnalyticsBucket(
        index: i,
        start: dt,
        end: dt,
        dateKeys: <String>{key},
        shortLabel: DateFormat('M/d').format(dt),
        tooltipLabel: DateFormat('MMM d').format(dt),
        rowLabel: DateFormat('EEE, MMM d').format(dt),
      );
    });
  }

  final List<List<DateTime>> groups = <List<DateTime>>[];

  if (averagingMode == 'W') {
    DateTime? currentWeekStart;
    List<DateTime> current = <DateTime>[];
    for (final DateTime dt in dateAxis) {
      final DateTime ws =
          DateTime(dt.year, dt.month, dt.day - (dt.weekday - 1));
      if (currentWeekStart == null || ws != currentWeekStart) {
        if (current.isNotEmpty) groups.add(current);
        currentWeekStart = ws;
        current = <DateTime>[dt];
      } else {
        current.add(dt);
      }
    }
    if (current.isNotEmpty) groups.add(current);

    return List<_AnalyticsBucket>.generate(groups.length, (int i) {
      final List<DateTime> g = groups[i];
      final DateTime s = g.first;
      final DateTime e = g.last;
      final Set<String> keys = <String>{
        for (final DateTime d in g) AppDatabase.formatDateKey(d),
      };
      final String span = s == e
          ? DateFormat('MMM d').format(s)
          : '${DateFormat('MMM d').format(s)} – ${DateFormat('MMM d').format(e)}';
      return _AnalyticsBucket(
        index: i,
        start: s,
        end: e,
        dateKeys: keys,
        shortLabel: DateFormat('M/d').format(s),
        tooltipLabel: span,
        rowLabel: span,
      );
    });
  }

  // 'M' Monthly
  int? curYear;
  int? curMonth;
  List<DateTime> current = <DateTime>[];
  for (final DateTime dt in dateAxis) {
    if (curYear != dt.year || curMonth != dt.month) {
      if (current.isNotEmpty) groups.add(current);
      curYear = dt.year;
      curMonth = dt.month;
      current = <DateTime>[dt];
    } else {
      current.add(dt);
    }
  }
  if (current.isNotEmpty) groups.add(current);

  final bool multiYear = dateAxis.first.year != dateAxis.last.year;
  return List<_AnalyticsBucket>.generate(groups.length, (int i) {
    final List<DateTime> g = groups[i];
    final DateTime s = g.first;
    final DateTime e = g.last;
    final Set<String> keys = <String>{
      for (final DateTime d in g) AppDatabase.formatDateKey(d),
    };
    return _AnalyticsBucket(
      index: i,
      start: s,
      end: e,
      dateKeys: keys,
      shortLabel: multiYear
          ? DateFormat('MMM yy').format(s)
          : DateFormat('MMM').format(s),
      tooltipLabel: DateFormat('MMMM y').format(s),
      rowLabel: DateFormat('MMM y').format(s),
    );
  });
}

String _averagingHeaderLabel(String mode) {
  switch (mode) {
    case 'W':
      return 'Weekly Average';
    case 'M':
      return 'Monthly Average';
    default:
      return 'Daily Average';
  }
}

String _formatDateSpan(DateTime start, DateTime end) {
  if (start.year == end.year) {
    if (start.month == end.month && start.day == end.day) {
      return DateFormat('MMM d, y').format(end);
    }
    return '${DateFormat('MMM d').format(start)} - ${DateFormat('MMM d, y').format(end)}';
  }
  return '${DateFormat('MMM d, y').format(start)} - ${DateFormat('MMM d, y').format(end)}';
}

double _safeInterval(double span, {int targetTicks = 4}) {
  if (!span.isFinite || span <= 0) return 1.0;
  final double raw = span / targetTicks;
  return raw > 0 ? raw : 1.0;
}

int _bucketLabelStep(int count) {
  if (count <= 7) return 1;
  if (count <= 16) return 3;
  if (count <= 35) return 7;
  if (count <= 95) return 21;
  if (count <= 190) return 45;
  return 90;
}

double _barWidthForBuckets(int count) {
  if (count <= 7) return 16.0;
  if (count <= 14) return 12.0;
  if (count <= 31) return 6.5;
  if (count <= 95) return 2.8;
  return 1.6;
}

// =============================================================================
// Shared Studio Chart Card Chrome
// =============================================================================

class _KpiItem {
  const _KpiItem({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;
}

class _StudioChartCard extends StatelessWidget {
  const _StudioChartCard({
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.dateSpanLabel,
    required this.averageLabel,
    required this.averageValue,
    required this.differenceLabel,
    required this.differenceValue,
    required this.chart,
    this.differenceColor,
    this.trailingBadge,
    this.kpis = const <_KpiItem>[],
    this.legend,
  });

  final IconData icon;
  final Color accentColor;
  final String title;
  final String dateSpanLabel;
  final String averageLabel;
  final String averageValue;
  final String differenceLabel;
  final String differenceValue;
  final Color? differenceColor;
  final Widget? trailingBadge;
  final List<_KpiItem> kpis;
  final Widget? legend;
  final Widget chart;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return MonoCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Title + Date Span + Accent Icon
          Row(
            children: <Widget>[
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: accentColor.withValues(alpha: 0.32),
                    width: mono.borderWidth,
                  ),
                ),
                child: Center(
                  child: FaIcon(
                    icon,
                    size: 14,
                    color: accentColor,
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: AppTypography.title(mono.primary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      dateSpanLabel,
                      style: AppTypography.caption(mono.secondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (trailingBadge != null) ...<Widget>[
                const SizedBox(width: 8),
                trailingBadge!,
              ],
            ],
          ),
          const SizedBox(height: 14),

          // MacroFactor Studio Header: Average + Difference
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      averageLabel,
                      style: AppTypography.caption(mono.secondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        averageValue,
                        style: AppTypography.monoNumber(
                          mono.emphasis,
                          size: 20,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      differenceLabel,
                      style: AppTypography.caption(mono.secondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        differenceValue,
                        style: AppTypography.monoNumber(
                          differenceColor ?? mono.primary,
                          size: 16,
                          weight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (kpis.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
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
                          vertical: 7,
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
                                  .copyWith(fontSize: 8.5, letterSpacing: 0.6),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                kpis[i].value,
                                style: AppTypography.monoNumber(
                                  kpis[i].valueColor ?? mono.primary,
                                  size: 12.5,
                                  weight: FontWeight.w700,
                                ),
                              ),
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
    required this.accentColor,
    required this.message,
    required this.hint,
  });

  final IconData icon;
  final Color accentColor;
  final String message;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return Container(
      height: 165,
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
              FaIcon(icon, size: 22, color: accentColor.withValues(alpha: 0.7)),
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

class _StudioPill extends StatelessWidget {
  const _StudioPill({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: color.withValues(alpha: 0.35),
          width: mono.borderWidth,
        ),
      ),
      child: Text(
        label,
        style: AppTypography.microLabel(color).copyWith(
          fontSize: 9.5,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

// =============================================================================
// CHART 1: Expenditure (Coral + Glowing Nodes + Confidence Ribbon)
// =============================================================================

class _ExpBucketPoint {
  const _ExpBucketPoint({
    required this.bucketIndex,
    required this.avgKcal,
    required this.avgConf,
    required this.isCheckIn,
  });

  final int bucketIndex;
  final double avgKcal;
  final double avgConf;
  final bool isCheckIn;
}

class _ExpenditureChartCard extends StatelessWidget {
  const _ExpenditureChartCard({
    required this.logsAsc,
    required this.buckets,
    required this.averagingMode,
    required this.dateSpanLabel,
  });

  final List<ExpenditureLog> logsAsc;
  final List<_AnalyticsBucket> buckets;
  final String averagingMode;
  final String dateSpanLabel;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final Color accent = mono.accentExpenditure;
    final Color bandFill = accent.withValues(alpha: 0.16);
    final String avgHeader = _averagingHeaderLabel(averagingMode);

    if (logsAsc.isEmpty || buckets.isEmpty) {
      return _StudioChartCard(
        icon: FontAwesomeIcons.fireFlameCurved,
        accentColor: accent,
        title: 'Expenditure',
        dateSpanLabel: dateSpanLabel,
        averageLabel: avgHeader,
        averageValue: '-- kcal',
        differenceLabel: 'Difference',
        differenceValue: '--',
        chart: _ChartEmptyState(
          icon: FontAwesomeIcons.fireFlameCurved,
          accentColor: accent,
          message: 'No expenditure snapshots in range',
          hint: 'Log meals and weigh-ins to calibrate your dynamic TDEE curve.',
        ),
      );
    }

    final Map<String, ExpenditureLog> byKey = <String, ExpenditureLog>{
      for (final ExpenditureLog e in logsAsc) e.dateKey: e,
    };

    final List<_ExpBucketPoint> points = <_ExpBucketPoint>[];
    final Map<int, _ExpBucketPoint> byBucketIdx = <int, _ExpBucketPoint>{};
    final List<FlSpot> mainSpots = <FlSpot>[];
    final List<FlSpot> upperSpots = <FlSpot>[];
    final List<FlSpot> lowerSpots = <FlSpot>[];

    double minVal = double.infinity;
    double maxVal = double.negativeInfinity;
    double sumKcal = 0;
    double sumConf = 0;

    for (final _AnalyticsBucket b in buckets) {
      double bSum = 0;
      double bConf = 0;
      int bCount = 0;
      bool hasCheckIn = false;

      for (final String key in b.dateKeys) {
        final ExpenditureLog? log = byKey[key];
        if (log != null) {
          bSum += log.expenditureKcal;
          bConf += log.confidenceScore.clamp(0.0, 1.0);
          bCount++;
          if (log.isCheckIn) hasCheckIn = true;
        }
      }

      if (bCount == 0) continue;

      final double avgKcal = bSum / bCount;
      final double avgConf = bConf / bCount;
      final double spread = 45.0 + (1.0 - avgConf) * 210.0;
      final double upper = avgKcal + spread;
      final double lower = math.max(800.0, avgKcal - spread);

      final _ExpBucketPoint pt = _ExpBucketPoint(
        bucketIndex: b.index,
        avgKcal: avgKcal,
        avgConf: avgConf,
        isCheckIn: hasCheckIn,
      );
      points.add(pt);
      byBucketIdx[b.index] = pt;
      mainSpots.add(FlSpot(b.index.toDouble(), avgKcal));
      upperSpots.add(FlSpot(b.index.toDouble(), upper));
      lowerSpots.add(FlSpot(b.index.toDouble(), lower));

      sumKcal += avgKcal;
      sumConf += avgConf;
      if (lower < minVal) minVal = lower;
      if (upper > maxVal) maxVal = upper;
    }

    if (points.isEmpty) {
      return _StudioChartCard(
        icon: FontAwesomeIcons.fireFlameCurved,
        accentColor: accent,
        title: 'Expenditure',
        dateSpanLabel: dateSpanLabel,
        averageLabel: avgHeader,
        averageValue: '-- kcal',
        differenceLabel: 'Difference',
        differenceValue: '--',
        chart: _ChartEmptyState(
          icon: FontAwesomeIcons.fireFlameCurved,
          accentColor: accent,
          message: 'No expenditure snapshots in range',
          hint: 'Log meals and weigh-ins to calibrate your dynamic TDEE curve.',
        ),
      );
    }

    final double avgTdee = sumKcal / points.length;
    final int avgConfPct = ((sumConf / points.length) * 100.0).round();
    final double? diff = points.length >= 2
        ? points.last.avgKcal - points.first.avgKcal
        : null;
    final String diffText = diff == null
        ? '--'
        : '${diff >= 0 ? '+' : ''}${diff.round()} kcal';

    final double yPad = math.max(80.0, (maxVal - minVal) * 0.14);
    final double chartMinY = math.max(0.0, ((minVal - yPad) / 50).floor() * 50.0);
    final double chartMaxY = ((maxVal + yPad) / 50).ceil() * 50.0;
    final double yInterval = _safeInterval(chartMaxY - chartMinY);
    final int step = _bucketLabelStep(buckets.length);

    return _StudioChartCard(
      icon: FontAwesomeIcons.fireFlameCurved,
      accentColor: accent,
      title: 'Expenditure',
      dateSpanLabel: dateSpanLabel,
      averageLabel: avgHeader,
      averageValue: '${avgTdee.round()} kcal',
      differenceLabel: 'Difference',
      differenceValue: diffText,
      differenceColor: diff != null ? accent : mono.muted,
      trailingBadge: _StudioPill(
        label: '$avgConfPct% CONF',
        color: accent,
      ),
      legend: Wrap(
        spacing: 14,
        runSpacing: 6,
        children: <Widget>[
          _LegendDot(label: 'Adaptive TDEE', color: accent),
          _LegendDot(
            label: 'Confidence Band',
            color: accent.withValues(alpha: 0.35),
          ),
        ],
      ),
      chart: SizedBox(
        height: 205,
        child: LineChart(
          LineChartData(
            minX: 0,
            maxX: math.max(1, buckets.length - 1).toDouble(),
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
                    if (idx < 0 || idx >= buckets.length) {
                      return const SizedBox.shrink();
                    }
                    if (idx % step != 0 && idx != buckets.length - 1) {
                      return const SizedBox.shrink();
                    }
                    return SideTitleWidget(
                      axisSide: meta.axisSide,
                      space: 6,
                      child: Text(
                        buckets[idx].shortLabel,
                        style: AppTypography.caption(mono.muted).copyWith(
                          fontSize: 9.5,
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
                spots: upperSpots,
                isCurved: upperSpots.length > 2,
                curveSmoothness: 0.25,
                preventCurveOverShooting: true,
                color: Colors.transparent,
                barWidth: 0,
                dotData: const FlDotData(show: false),
              ),
              LineChartBarData(
                spots: lowerSpots,
                isCurved: lowerSpots.length > 2,
                curveSmoothness: 0.25,
                preventCurveOverShooting: true,
                color: Colors.transparent,
                barWidth: 0,
                dotData: const FlDotData(show: false),
              ),
              LineChartBarData(
                spots: mainSpots,
                isCurved: mainSpots.length > 2,
                curveSmoothness: 0.25,
                preventCurveOverShooting: true,
                color: accent,
                barWidth: 2.6,
                isStrokeCapRound: true,
                shadow: Shadow(
                  color: accent.withValues(alpha: 0.35),
                  blurRadius: 8,
                ),
                dotData: FlDotData(
                  show: true,
                  checkToShowDot: (FlSpot spot, LineChartBarData barData) {
                    if (mainSpots.length <= 16) return true;
                    final _ExpBucketPoint? pt = byBucketIdx[spot.x.round()];
                    return pt?.isCheckIn ?? false;
                  },
                  getDotPainter: (
                    FlSpot spot,
                    double percent,
                    LineChartBarData bar,
                    int index,
                  ) {
                    final bool checkIn =
                        byBucketIdx[spot.x.round()]?.isCheckIn ?? false;
                    return FlDotCirclePainter(
                      radius: checkIn || mainSpots.length <= 10 ? 3.8 : 2.6,
                      color: mono.emphasis,
                      strokeWidth: 2.0,
                      strokeColor: accent,
                    );
                  },
                ),
              ),
            ],
            betweenBarsData: mainSpots.length >= 2
                ? <BetweenBarsData>[
                    BetweenBarsData(
                      fromIndex: 0,
                      toIndex: 1,
                      color: bandFill,
                    ),
                  ]
                : const <BetweenBarsData>[],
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
                    if (idx < 0 || idx >= buckets.length) return null;
                    final _AnalyticsBucket b = buckets[idx];
                    final _ExpBucketPoint? pt = byBucketIdx[idx];
                    final int confPct = ((pt?.avgConf ?? 0.0) * 100).round();
                    final String tag =
                        (pt?.isCheckIn ?? false) ? ' · Check-In' : '';
                    return LineTooltipItem(
                      '${b.tooltipLabel}$tag\n${spot.y.round()} kcal ($confPct% conf)',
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
// CHART 2: Weight Trend (Violet EWMA Spline + Faint Raw Scale Dots)
// =============================================================================

class _WeightBucketPoint {
  const _WeightBucketPoint({
    required this.bucketIndex,
    required this.avgTrendDisp,
    required this.avgRawDisp,
  });

  final int bucketIndex;
  final double avgTrendDisp;
  final double avgRawDisp;
}

class _WeightTrendChartCard extends StatelessWidget {
  const _WeightTrendChartCard({
    required this.weightsAsc,
    required this.buckets,
    required this.averagingMode,
    required this.dateSpanLabel,
    required this.unitSystem,
  });

  final List<WeightLog> weightsAsc;
  final List<_AnalyticsBucket> buckets;
  final String averagingMode;
  final String dateSpanLabel;
  final String unitSystem;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final Color accent = mono.accentWeightTrend;
    final Color rawDotColor = accent.withValues(alpha: 0.45);
    final String unit = UnitFormatter.weightUnit(unitSystem);
    final String avgHeader = _averagingHeaderLabel(averagingMode);

    if (weightsAsc.isEmpty || buckets.isEmpty) {
      return _StudioChartCard(
        icon: FontAwesomeIcons.weightScale,
        accentColor: accent,
        title: 'Weight Trend',
        dateSpanLabel: dateSpanLabel,
        averageLabel: avgHeader,
        averageValue: '-- $unit',
        differenceLabel: 'Difference',
        differenceValue: '--',
        chart: _ChartEmptyState(
          icon: FontAwesomeIcons.weightScale,
          accentColor: accent,
          message: 'No weigh-ins logged in this window',
          hint: 'Tap "+ Weigh In" on the Dashboard to start tracking trend weight.',
        ),
      );
    }

    final Map<String, WeightLog> byKey = <String, WeightLog>{
      for (final WeightLog w in weightsAsc) w.dateKey: w,
    };

    final List<_WeightBucketPoint> points = <_WeightBucketPoint>[];
    final Map<int, _WeightBucketPoint> byBucketIdx = <int, _WeightBucketPoint>{};
    final List<FlSpot> trendSpots = <FlSpot>[];
    final List<FlSpot> rawSpots = <FlSpot>[];

    double minY = double.infinity;
    double maxY = double.negativeInfinity;
    double sumTrend = 0;

    for (final _AnalyticsBucket b in buckets) {
      double bTrend = 0;
      double bRaw = 0;
      int bCount = 0;

      for (final String key in b.dateKeys) {
        final WeightLog? log = byKey[key];
        if (log != null) {
          bTrend += UnitFormatter.displayWeight(log.trendWeightKg, unitSystem);
          bRaw += UnitFormatter.displayWeight(log.rawWeightKg, unitSystem);
          bCount++;
        }
      }
      if (bCount == 0) continue;

      final double avgT = bTrend / bCount;
      final double avgR = bRaw / bCount;
      final _WeightBucketPoint pt = _WeightBucketPoint(
        bucketIndex: b.index,
        avgTrendDisp: avgT,
        avgRawDisp: avgR,
      );
      points.add(pt);
      byBucketIdx[b.index] = pt;
      trendSpots.add(FlSpot(b.index.toDouble(), avgT));
      rawSpots.add(FlSpot(b.index.toDouble(), avgR));

      sumTrend += avgT;
      minY = math.min(minY, math.min(avgT, avgR));
      maxY = math.max(maxY, math.max(avgT, avgR));
    }

    if (points.isEmpty) {
      return _StudioChartCard(
        icon: FontAwesomeIcons.weightScale,
        accentColor: accent,
        title: 'Weight Trend',
        dateSpanLabel: dateSpanLabel,
        averageLabel: avgHeader,
        averageValue: '-- $unit',
        differenceLabel: 'Difference',
        differenceValue: '--',
        chart: _ChartEmptyState(
          icon: FontAwesomeIcons.weightScale,
          accentColor: accent,
          message: 'No weigh-ins logged in this window',
          hint: 'Tap "+ Weigh In" on the Dashboard to start tracking trend weight.',
        ),
      );
    }

    final double avgTrend = sumTrend / points.length;
    final double? diff = points.length >= 2
        ? points.last.avgTrendDisp - points.first.avgTrendDisp
        : null;
    final String diffText = diff == null
        ? '--'
        : '${diff >= 0 ? '+' : ''}${diff.toStringAsFixed(1)} $unit';
    final int coveragePct = ((weightsAsc.length /
                math.max(1, buckets.fold<int>(0, (s, b) => s + b.dateKeys.length))) *
            100.0)
        .clamp(0.0, 100.0)
        .round();

    final double pad = math.max(0.6, (maxY - minY) * 0.20);
    final double chartMinY = minY - pad;
    final double chartMaxY = maxY + pad;
    final double yInterval = _safeInterval(chartMaxY - chartMinY);
    final int step = _bucketLabelStep(buckets.length);

    return _StudioChartCard(
      icon: FontAwesomeIcons.weightScale,
      accentColor: accent,
      title: 'Weight Trend',
      dateSpanLabel: dateSpanLabel,
      averageLabel: avgHeader,
      averageValue: '${avgTrend.toStringAsFixed(1)} $unit',
      differenceLabel: 'Difference',
      differenceValue: diffText,
      differenceColor: diff != null ? accent : mono.muted,
      trailingBadge: _StudioPill(
        label: '${weightsAsc.length}D ($coveragePct%)',
        color: accent,
      ),
      legend: Wrap(
        spacing: 14,
        runSpacing: 6,
        children: <Widget>[
          _LegendDot(label: 'EWMA Trend', color: accent),
          _LegendDot(label: 'Scale Weight', color: rawDotColor),
        ],
      ),
      chart: SizedBox(
        height: 205,
        child: LineChart(
          LineChartData(
            minX: 0,
            maxX: math.max(1, buckets.length - 1).toDouble(),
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
                    if (idx < 0 || idx >= buckets.length) {
                      return const SizedBox.shrink();
                    }
                    if (idx % step != 0 && idx != buckets.length - 1) {
                      return const SizedBox.shrink();
                    }
                    return SideTitleWidget(
                      axisSide: meta.axisSide,
                      space: 6,
                      child: Text(
                        buckets[idx].shortLabel,
                        style: AppTypography.caption(mono.muted).copyWith(
                          fontSize: 9.5,
                          fontFeatures: AppTypography.tabularFigures,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            lineBarsData: <LineChartBarData>[
              // 0: Smooth Violet EWMA Trend Spline
              LineChartBarData(
                spots: trendSpots,
                isCurved: trendSpots.length > 2,
                curveSmoothness: 0.28,
                preventCurveOverShooting: true,
                color: accent,
                barWidth: 2.6,
                isStrokeCapRound: true,
                shadow: Shadow(
                  color: accent.withValues(alpha: 0.30),
                  blurRadius: 8,
                ),
                dotData: FlDotData(
                  show: trendSpots.length <= 14,
                  getDotPainter: (
                    FlSpot spot,
                    double percent,
                    LineChartBarData bar,
                    int index,
                  ) {
                    return FlDotCirclePainter(
                      radius: 3.0,
                      color: mono.emphasis,
                      strokeWidth: 1.8,
                      strokeColor: accent,
                    );
                  },
                ),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      accent.withValues(alpha: 0.18),
                      accent.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
              // 1: Faint Raw Scale Scatter Dots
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
                      radius: buckets.length > 30 ? 2.2 : 3.2,
                      color: rawDotColor,
                      strokeWidth: 1.0,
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
                    if (idx < 0 || idx >= buckets.length) return null;
                    final _AnalyticsBucket b = buckets[idx];
                    final _WeightBucketPoint? pt = byBucketIdx[idx];
                    if (pt == null) {
                      return LineTooltipItem(
                        '${b.tooltipLabel}\nTrend: ${spot.y.toStringAsFixed(1)} $unit',
                        AppTypography.caption(mono.primary),
                      );
                    }
                    return LineTooltipItem(
                      '${b.tooltipLabel}\nTrend ${pt.avgTrendDisp.toStringAsFixed(1)} · Scale ${pt.avgRawDisp.toStringAsFixed(1)} $unit',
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
// CHART 3: Energy Balance (Cobalt Intake Bars vs Dashed Expenditure Reference)
// =============================================================================

class _EnergyBucketSummary {
  const _EnergyBucketSummary({
    required this.bucketIndex,
    required this.avgIntakeKcal,
    required this.avgExpenditureKcal,
    required this.loggedDays,
  });

  final int bucketIndex;
  final double avgIntakeKcal;
  final double avgExpenditureKcal;
  final int loggedDays;

  double get netBalanceKcal => avgIntakeKcal - avgExpenditureKcal;
}

class _EnergyBalanceChartCard extends StatelessWidget {
  const _EnergyBalanceChartCard({
    required this.foodLogs,
    required this.expLogsAsc,
    required this.buckets,
    required this.averagingMode,
    required this.dateSpanLabel,
    required this.fallbackTdee,
    required this.targetCalories,
  });

  final List<FoodLog> foodLogs;
  final List<ExpenditureLog> expLogsAsc;
  final List<_AnalyticsBucket> buckets;
  final String averagingMode;
  final String dateSpanLabel;
  final double fallbackTdee;
  final double targetCalories;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final Color barAccent = mono.accentEnergyBalance;
    final Color burnLineColor = mono.accentExpenditure;
    final String avgHeader = _averagingHeaderLabel(averagingMode);

    final Map<String, double> kcalByKey = <String, double>{};
    for (final FoodLog log in foodLogs) {
      kcalByKey[log.dateKey] = (kcalByKey[log.dateKey] ?? 0.0) + log.calories;
    }

    if (kcalByKey.isEmpty || buckets.isEmpty) {
      return _StudioChartCard(
        icon: FontAwesomeIcons.scaleBalanced,
        accentColor: barAccent,
        title: 'Energy Balance',
        dateSpanLabel: dateSpanLabel,
        averageLabel: avgHeader,
        averageValue: '-- kcal',
        differenceLabel: 'Net Balance',
        differenceValue: '--',
        chart: _ChartEmptyState(
          icon: FontAwesomeIcons.utensils,
          accentColor: barAccent,
          message: 'No food intake logged in range',
          hint: 'Log meals to compare daily intake against adaptive expenditure.',
        ),
      );
    }

    final Map<String, double> expByKey = <String, double>{
      for (final ExpenditureLog e in expLogsAsc) e.dateKey: e.expenditureKcal,
    };

    final double barWidth = _barWidthForBuckets(buckets.length);
    final List<BarChartGroupData> groups = <BarChartGroupData>[];
    final Map<int, _EnergyBucketSummary> summaries =
        <int, _EnergyBucketSummary>{};

    int loggedBuckets = 0;
    double sumIntake = 0;
    double sumExp = 0;
    double maxKcal = math.max(fallbackTdee, targetCalories);
    double? firstLoggedIntake;
    double? lastLoggedIntake;

    for (final _AnalyticsBucket b in buckets) {
      double bIntake = 0;
      int foodDays = 0;
      double bExp = 0;
      int expDays = 0;

      for (final String key in b.dateKeys) {
        final double? dayKcal = kcalByKey[key];
        if (dayKcal != null && dayKcal > 0) {
          bIntake += dayKcal;
          foodDays++;
        }
        final double? dayExp = expByKey[key];
        if (dayExp != null && dayExp > 0) {
          bExp += dayExp;
          expDays++;
        }
      }

      final double avgIntake = foodDays > 0 ? bIntake / foodDays : 0.0;
      final double avgExp = expDays > 0 ? bExp / expDays : fallbackTdee;

      if (foodDays > 0) {
        loggedBuckets++;
        sumIntake += avgIntake;
        sumExp += avgExp;
        firstLoggedIntake ??= avgIntake;
        lastLoggedIntake = avgIntake;
        if (avgIntake > maxKcal) maxKcal = avgIntake;
      }
      if (avgExp > maxKcal) maxKcal = avgExp;

      summaries[b.index] = _EnergyBucketSummary(
        bucketIndex: b.index,
        avgIntakeKcal: avgIntake,
        avgExpenditureKcal: avgExp,
        loggedDays: foodDays,
      );

      groups.add(
        BarChartGroupData(
          x: b.index,
          barRods: <BarChartRodData>[
            BarChartRodData(
              toY: avgIntake,
              width: barWidth,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(3.5),
              ),
              color: foodDays > 0
                  ? barAccent
                  : mono.muted.withValues(alpha: 0.2),
            ),
          ],
        ),
      );
    }

    final double avgIntakeAll =
        loggedBuckets > 0 ? sumIntake / loggedBuckets : 0.0;
    final double avgExpAll =
        loggedBuckets > 0 ? sumExp / loggedBuckets : fallbackTdee;
    final double avgBalance = avgIntakeAll - avgExpAll;
    final double? rangeIntakeDiff =
        (loggedBuckets >= 2 &&
                firstLoggedIntake != null &&
                lastLoggedIntake != null)
            ? lastLoggedIntake - firstLoggedIntake
            : null;

    final String netBalanceText =
        '${avgBalance >= 0 ? '+' : ''}${avgBalance.round()} kcal';
    final String diffText = rangeIntakeDiff == null
        ? netBalanceText
        : '${rangeIntakeDiff >= 0 ? '+' : ''}${rangeIntakeDiff.round()} kcal';

    final double chartMaxY =
        math.max(500.0, ((maxKcal * 1.15) / 250.0).ceil() * 250.0);
    final double yInterval = _safeInterval(chartMaxY);
    final int step = _bucketLabelStep(buckets.length);

    return _StudioChartCard(
      icon: FontAwesomeIcons.scaleBalanced,
      accentColor: barAccent,
      title: 'Energy Balance',
      dateSpanLabel: dateSpanLabel,
      averageLabel: avgHeader,
      averageValue: '${avgIntakeAll.round()} kcal',
      differenceLabel: 'Difference',
      differenceValue: diffText,
      differenceColor: barAccent,
      trailingBadge: _StudioPill(
        label: '${avgBalance >= 0 ? '+' : ''}${avgBalance.round()} NET',
        color: avgBalance <= 0 ? mono.accentCarbs : mono.accentFat,
      ),
      kpis: <_KpiItem>[
        _KpiItem(
          label: 'AVG BURN',
          value: '${avgExpAll.round()} kcal',
          valueColor: burnLineColor,
        ),
        _KpiItem(
          label: 'NET BALANCE',
          value: netBalanceText,
          valueColor: barAccent,
        ),
        _KpiItem(
          label: 'TARGET',
          value: '${targetCalories.round()} kcal',
        ),
      ],
      legend: Wrap(
        spacing: 12,
        runSpacing: 6,
        children: <Widget>[
          _LegendDot(label: 'Intake', color: barAccent),
          _LegendDot(
            label: 'Expenditure ${avgExpAll.round()}',
            color: burnLineColor,
            dashed: true,
          ),
        ],
      ),
      chart: SizedBox(
        height: 205,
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
                if (avgExpAll > 0)
                  HorizontalLine(
                    y: avgExpAll,
                    color: burnLineColor,
                    strokeWidth: 1.6,
                    dashArray: <int>[6, 4],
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
                    if (idx < 0 || idx >= buckets.length) {
                      return const SizedBox.shrink();
                    }
                    if (idx % step != 0 && idx != buckets.length - 1) {
                      return const SizedBox.shrink();
                    }
                    return SideTitleWidget(
                      axisSide: meta.axisSide,
                      space: 6,
                      child: Text(
                        buckets[idx].shortLabel,
                        style: AppTypography.caption(mono.muted).copyWith(
                          fontSize: 9.5,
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
                  final _AnalyticsBucket b = buckets[group.x];
                  final _EnergyBucketSummary? s = summaries[group.x];
                  if (s == null || s.loggedDays == 0) {
                    return BarTooltipItem(
                      '${b.tooltipLabel}\nNo intake logged',
                      AppTypography.caption(mono.secondary),
                    );
                  }
                  final double bal = s.netBalanceKcal;
                  return BarTooltipItem(
                    '${b.tooltipLabel}\nIntake ${s.avgIntakeKcal.round()} · Burn ${s.avgExpenditureKcal.round()}\nNet ${bal >= 0 ? '+' : ''}${bal.round()} kcal',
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
// CHART 4: Take a Closer Look at Your Macros (Stacked % P · F · C Rows)
// =============================================================================

class _DailyMacroBucket {
  double calories = 0;
  double proteinG = 0;
  double carbsG = 0;
  double fatG = 0;
}

class _MacroRowItem {
  const _MacroRowItem({
    required this.bucketIndex,
    required this.label,
    required this.calories,
    required this.proteinG,
    required this.fatG,
    required this.carbsG,
    required this.pPct,
    required this.fPct,
    required this.cPct,
  });

  final int bucketIndex;
  final String label;
  final double calories;
  final double proteinG;
  final double fatG;
  final double carbsG;
  final int pPct;
  final int fPct;
  final int cPct;
}

class _MacroBreakdownCard extends StatefulWidget {
  const _MacroBreakdownCard({
    required this.foodLogs,
    required this.buckets,
    required this.averagingMode,
    required this.dateSpanLabel,
  });

  final List<FoodLog> foodLogs;
  final List<_AnalyticsBucket> buckets;
  final String averagingMode;
  final String dateSpanLabel;

  @override
  State<_MacroBreakdownCard> createState() => _MacroBreakdownCardState();
}

class _MacroBreakdownCardState extends State<_MacroBreakdownCard> {
  int? _expandedBucketIndex;
  bool _showAllRows = false;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final Color proteinColor = mono.accentProtein;
    final Color fatColor = mono.accentFat;
    final Color carbsColor = mono.accentCarbs;
    final String avgHeader = _averagingHeaderLabel(widget.averagingMode);

    final Map<String, _DailyMacroBucket> daily = <String, _DailyMacroBucket>{};
    for (final FoodLog log in widget.foodLogs) {
      final _DailyMacroBucket b =
          daily.putIfAbsent(log.dateKey, () => _DailyMacroBucket());
      b.calories += log.calories;
      b.proteinG += log.proteinG;
      b.carbsG += log.carbsG;
      b.fatG += log.fatG;
    }

    final List<_MacroRowItem> rows = <_MacroRowItem>[];
    double sumCal = 0;
    double sumP = 0;
    double sumF = 0;
    double sumC = 0;

    for (final _AnalyticsBucket b in widget.buckets) {
      double bCal = 0;
      double bP = 0;
      double bF = 0;
      double bC = 0;
      int loggedDays = 0;

      for (final String key in b.dateKeys) {
        final _DailyMacroBucket? d = daily[key];
        if (d != null &&
            (d.calories > 0 || d.proteinG > 0 || d.carbsG > 0 || d.fatG > 0)) {
          bCal += d.calories;
          bP += d.proteinG;
          bF += d.fatG;
          bC += d.carbsG;
          loggedDays++;
        }
      }

      if (loggedDays == 0) continue;

      final double avgCal = bCal / loggedDays;
      final double avgP = bP / loggedDays;
      final double avgF = bF / loggedDays;
      final double avgC = bC / loggedDays;

      final double pKcal = avgP * 4.0;
      final double fKcal = avgF * 9.0;
      final double cKcal = avgC * 4.0;
      final double totalMacroKcal = pKcal + fKcal + cKcal;

      final int pPct;
      final int fPct;
      final int cPct;
      if (totalMacroKcal <= 0.1) {
        pPct = 34;
        fPct = 33;
        cPct = 33;
      } else {
        pPct = ((pKcal / totalMacroKcal) * 100.0).round().clamp(0, 100);
        fPct = ((fKcal / totalMacroKcal) * 100.0).round().clamp(0, 100 - pPct);
        cPct = (100 - pPct - fPct).clamp(0, 100);
      }

      rows.add(
        _MacroRowItem(
          bucketIndex: b.index,
          label: b.rowLabel,
          calories: avgCal,
          proteinG: avgP,
          fatG: avgF,
          carbsG: avgC,
          pPct: pPct,
          fPct: fPct,
          cPct: cPct,
        ),
      );
      sumCal += avgCal;
      sumP += avgP;
      sumF += avgF;
      sumC += avgC;
    }

    if (rows.isEmpty) {
      return _StudioChartCard(
        icon: FontAwesomeIcons.chartColumn,
        accentColor: proteinColor,
        title: 'Take a Closer Look at Your Macros',
        dateSpanLabel: widget.dateSpanLabel,
        averageLabel: avgHeader,
        averageValue: '--',
        differenceLabel: 'Protein Split',
        differenceValue: '--',
        chart: _ChartEmptyState(
          icon: FontAwesomeIcons.utensils,
          accentColor: proteinColor,
          message: 'No food logs recorded in range',
          hint: 'Log meals to inspect daily and weekly P / F / C energy splits.',
        ),
      );
    }

    final int count = rows.length;
    final double avgCalAll = sumCal / count;
    final double avgPAll = sumP / count;
    final double avgFAll = sumF / count;
    final double avgCAll = sumC / count;
    final double macroSumAll = avgPAll * 4 + avgFAll * 9 + avgCAll * 4;
    final int avgPPct = macroSumAll > 0
        ? ((avgPAll * 4 / macroSumAll) * 100).round().clamp(0, 100)
        : 0;
    final int avgFPct = macroSumAll > 0
        ? ((avgFAll * 9 / macroSumAll) * 100).round().clamp(0, 100 - avgPPct)
        : 0;
    final int avgCPct = macroSumAll > 0 ? (100 - avgPPct - avgFPct).clamp(0, 100) : 0;

    final int? pDiff =
        rows.length >= 2 ? rows.last.pPct - rows.first.pPct : null;

    // Show newest rows first for crisp MacroFactor-style inspection.
    final List<_MacroRowItem> displayRows = rows.reversed.toList();
    final int visibleCount =
        _showAllRows ? displayRows.length : math.min(6, displayRows.length);

    return _StudioChartCard(
      icon: FontAwesomeIcons.chartColumn,
      accentColor: proteinColor,
      title: 'Take a Closer Look at Your Macros',
      dateSpanLabel: widget.dateSpanLabel,
      averageLabel: avgHeader,
      averageValue: '$avgPPct% P · $avgFPct% F · $avgCPct% C',
      differenceLabel: 'Protein Shift',
      differenceValue:
          pDiff == null ? '${avgPAll.round()}g P' : '${pDiff >= 0 ? '+' : ''}$pDiff% P',
      differenceColor: proteinColor,
      trailingBadge: _StudioPill(
        label: '${avgCalAll.round()} KCAL',
        color: proteinColor,
      ),
      legend: Wrap(
        spacing: 14,
        runSpacing: 6,
        children: <Widget>[
          _LegendDot(label: 'Protein (${avgPAll.round()}g)', color: proteinColor),
          _LegendDot(label: 'Fat (${avgFAll.round()}g)', color: fatColor),
          _LegendDot(label: 'Carbs (${avgCAll.round()}g)', color: carbsColor),
        ],
      ),
      chart: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (int i = 0; i < visibleCount; i++) ...<Widget>[
            _MacroSplitBarRow(
              row: displayRows[i],
              proteinColor: proteinColor,
              fatColor: fatColor,
              carbsColor: carbsColor,
              expanded: _expandedBucketIndex == displayRows[i].bucketIndex,
              onTap: () {
                HapticService.selection();
                setState(() {
                  _expandedBucketIndex =
                      _expandedBucketIndex == displayRows[i].bucketIndex
                          ? null
                          : displayRows[i].bucketIndex;
                });
              },
            ),
            if (i < visibleCount - 1) const SizedBox(height: 10),
          ],
          if (displayRows.length > 6) ...<Widget>[
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: () {
                  HapticService.selection();
                  setState(() => _showAllRows = !_showAllRows);
                },
                child: Text(
                  _showAllRows
                      ? 'Show Recent 6'
                      : 'Show All ${displayRows.length} Buckets',
                  style: AppTypography.caption(mono.emphasis).copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MacroSplitBarRow extends StatelessWidget {
  const _MacroSplitBarRow({
    required this.row,
    required this.proteinColor,
    required this.fatColor,
    required this.carbsColor,
    required this.expanded,
    required this.onTap,
  });

  final _MacroRowItem row;
  final Color proteinColor;
  final Color fatColor;
  final Color carbsColor;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: expanded ? mono.elevated : mono.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: expanded ? proteinColor.withValues(alpha: 0.45) : mono.border,
              width: mono.borderWidth,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      row.label,
                      style: AppTypography.caption(mono.primary).copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: RichText(
                        text: TextSpan(
                          style: AppTypography.monoNumber(
                            mono.secondary,
                            size: 11.5,
                            weight: FontWeight.w700,
                          ),
                          children: <InlineSpan>[
                            TextSpan(
                              text: '${row.pPct}% P',
                              style: TextStyle(color: proteinColor),
                            ),
                            TextSpan(
                              text: ' · ',
                              style: TextStyle(color: mono.muted),
                            ),
                            TextSpan(
                              text: '${row.fPct}% F',
                              style: TextStyle(color: fatColor),
                            ),
                            TextSpan(
                              text: ' · ',
                              style: TextStyle(color: mono.muted),
                            ),
                            TextSpan(
                              text: '${row.cPct}% C',
                              style: TextStyle(color: carbsColor),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: SizedBox(
                  height: 9,
                  child: Row(
                    children: <Widget>[
                      if (row.pPct > 0)
                        Expanded(
                          flex: row.pPct,
                          child: Container(color: proteinColor),
                        ),
                      if (row.pPct > 0 && (row.fPct > 0 || row.cPct > 0))
                        SizedBox(width: 1.5, child: ColoredBox(color: mono.card)),
                      if (row.fPct > 0)
                        Expanded(
                          flex: row.fPct,
                          child: Container(color: fatColor),
                        ),
                      if (row.fPct > 0 && row.cPct > 0)
                        SizedBox(width: 1.5, child: ColoredBox(color: mono.card)),
                      if (row.cPct > 0)
                        Expanded(
                          flex: row.cPct,
                          child: Container(color: carbsColor),
                        ),
                    ],
                  ),
                ),
              ),
              if (expanded) ...<Widget>[
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${row.proteinG.round()}g P · ${row.fatG.round()}g F · ${row.carbsG.round()}g C',
                          style: AppTypography.monoNumber(
                            mono.secondary,
                            size: 11.5,
                            weight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${row.calories.round()} kcal',
                      style: AppTypography.monoNumber(
                        mono.emphasis,
                        size: 11.5,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// CHART 5: Step Velocity & Burn (Coral Bars + Daily Target Dashed Line)
// =============================================================================

class _StepBucketSummary {
  const _StepBucketSummary({
    required this.avgSteps,
    required this.avgBurnKcal,
    required this.activeDays,
  });

  final double avgSteps;
  final double avgBurnKcal;
  final int activeDays;
}

class _StepCountChartCard extends StatelessWidget {
  const _StepCountChartCard({
    required this.stepLogs,
    required this.buckets,
    required this.averagingMode,
    required this.dateSpanLabel,
    required this.stepGoal,
  });

  final List<StepLog> stepLogs;
  final List<_AnalyticsBucket> buckets;
  final String averagingMode;
  final String dateSpanLabel;
  final int stepGoal;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final Color accent = mono.accentSteps;
    final Color belowColor = accent.withValues(alpha: 0.42);
    final Color goalLineColor = mono.secondary;
    final String avgHeader = _averagingHeaderLabel(averagingMode);
    final NumberFormat compactFmt = NumberFormat('#,##0', 'en_US');

    final Map<String, StepLog> byKey = <String, StepLog>{
      for (final StepLog log in stepLogs) log.dateKey: log,
    };

    final bool hasAnySteps = stepLogs.any(
      (StepLog l) => (l.sensorSteps + l.manualSteps) > 0,
    );

    if (!hasAnySteps || buckets.isEmpty) {
      return _StudioChartCard(
        icon: FontAwesomeIcons.personWalking,
        accentColor: accent,
        title: 'Step Velocity & Burn',
        dateSpanLabel: dateSpanLabel,
        averageLabel: avgHeader,
        averageValue: '--',
        differenceLabel: 'Difference',
        differenceValue: '--',
        chart: _ChartEmptyState(
          icon: FontAwesomeIcons.shoePrints,
          accentColor: accent,
          message: 'No steps recorded in this window',
          hint: 'Enable the step sensor or add quick steps from the Dashboard.',
        ),
      );
    }

    final double barWidth = _barWidthForBuckets(buckets.length);
    final List<BarChartGroupData> groups = <BarChartGroupData>[];
    final Map<int, _StepBucketSummary> summaries = <int, _StepBucketSummary>{};

    double sumSteps = 0;
    double sumBurn = 0;
    int activeBuckets = 0;
    int goalHitBuckets = 0;
    double peakSteps = 0;
    double? firstSteps;
    double? lastSteps;

    for (final _AnalyticsBucket b in buckets) {
      int bSteps = 0;
      double bBurn = 0;
      int bDays = 0;

      for (final String key in b.dateKeys) {
        final StepLog? log = byKey[key];
        final int daySteps =
            log != null ? (log.sensorSteps + log.manualSteps) : 0;
        if (daySteps > 0) {
          bSteps += daySteps;
          bBurn += log!.estimatedBurnKcal;
          bDays++;
        }
      }

      final double avgSteps = bDays > 0 ? bSteps / bDays : 0.0;
      final double avgBurn = bDays > 0 ? bBurn / bDays : 0.0;

      if (bDays > 0) {
        activeBuckets++;
        sumSteps += avgSteps;
        sumBurn += avgBurn;
        firstSteps ??= avgSteps;
        lastSteps = avgSteps;
        if (avgSteps > peakSteps) peakSteps = avgSteps;
        if (avgSteps >= stepGoal) goalHitBuckets++;
      }

      summaries[b.index] = _StepBucketSummary(
        avgSteps: avgSteps,
        avgBurnKcal: avgBurn,
        activeDays: bDays,
      );

      groups.add(
        BarChartGroupData(
          x: b.index,
          barRods: <BarChartRodData>[
            BarChartRodData(
              toY: avgSteps,
              width: barWidth,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(3.5),
              ),
              color: avgSteps >= stepGoal ? accent : belowColor,
            ),
          ],
        ),
      );
    }

    final int avgStepsAll =
        activeBuckets > 0 ? (sumSteps / activeBuckets).round() : 0;
    final int avgBurnAll =
        activeBuckets > 0 ? (sumBurn / activeBuckets).round() : 0;
    final int hitPct =
        activeBuckets > 0 ? ((goalHitBuckets / activeBuckets) * 100).round() : 0;
    final double? diff =
        (activeBuckets >= 2 && firstSteps != null && lastSteps != null)
            ? lastSteps - firstSteps
            : null;
    final String diffText = diff == null
        ? '--'
        : '${diff >= 0 ? '+' : ''}${compactFmt.format(diff.round())}';

    final double maxVal = math.max(stepGoal.toDouble(), peakSteps);
    final double chartMaxY = ((maxVal * 1.15) / 1000.0).ceil() * 1000.0;
    final double yInterval = _safeInterval(chartMaxY);
    final int step = _bucketLabelStep(buckets.length);

    return _StudioChartCard(
      icon: FontAwesomeIcons.personWalking,
      accentColor: accent,
      title: 'Step Velocity & Burn',
      dateSpanLabel: dateSpanLabel,
      averageLabel: avgHeader,
      averageValue: '${compactFmt.format(avgStepsAll)} steps',
      differenceLabel: 'Difference',
      differenceValue: diffText,
      differenceColor: diff != null ? accent : mono.muted,
      trailingBadge: _StudioPill(
        label: '$hitPct% GOAL',
        color: accent,
      ),
      kpis: <_KpiItem>[
        _KpiItem(label: 'PEAK', value: compactFmt.format(peakSteps.round())),
        _KpiItem(label: 'AVG BURN', value: '$avgBurnAll kcal', valueColor: accent),
        _KpiItem(label: 'TARGET', value: compactFmt.format(stepGoal)),
      ],
      legend: Wrap(
        spacing: 12,
        runSpacing: 6,
        children: <Widget>[
          _LegendDot(label: 'Goal Met', color: accent),
          _LegendDot(label: 'Below Goal', color: belowColor),
          _LegendDot(
            label: 'Target ${compactFmt.format(stepGoal)}',
            color: goalLineColor,
            dashed: true,
          ),
        ],
      ),
      chart: SizedBox(
        height: 205,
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
                    if (idx < 0 || idx >= buckets.length) {
                      return const SizedBox.shrink();
                    }
                    if (idx % step != 0 && idx != buckets.length - 1) {
                      return const SizedBox.shrink();
                    }
                    return SideTitleWidget(
                      axisSide: meta.axisSide,
                      space: 6,
                      child: Text(
                        buckets[idx].shortLabel,
                        style: AppTypography.caption(mono.muted).copyWith(
                          fontSize: 9.5,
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
                  final _AnalyticsBucket b = buckets[group.x];
                  final _StepBucketSummary? s = summaries[group.x];
                  final int steps = rod.toY.round();
                  final String burn = s != null && s.avgBurnKcal > 0
                      ? ' · ${s.avgBurnKcal.round()} kcal'
                      : '';
                  return BarTooltipItem(
                    '${b.tooltipLabel}\n${compactFmt.format(steps)} steps$burn',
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
// CHART 6: Hydration Consistency (Cyan Area Curve + Target Reference)
// =============================================================================

class _HydrationBucketPoint {
  const _HydrationBucketPoint({
    required this.avgMl,
    required this.displayY,
  });

  final int avgMl;
  final double displayY;
}

class _HydrationChartCard extends StatelessWidget {
  const _HydrationChartCard({
    required this.waterLogs,
    required this.buckets,
    required this.averagingMode,
    required this.dateSpanLabel,
    required this.waterGoalMl,
    required this.unitSystem,
  });

  final List<WaterLog> waterLogs;
  final List<_AnalyticsBucket> buckets;
  final String averagingMode;
  final String dateSpanLabel;
  final int waterGoalMl;
  final String unitSystem;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final Color accent = mono.accentHydration;
    final Color goalLineColor = mono.secondary;
    final bool isImperial = UnitFormatter.isImperial(unitSystem);
    final String avgHeader = _averagingHeaderLabel(averagingMode);

    final Map<String, int> mlByKey = <String, int>{};
    for (final WaterLog log in waterLogs) {
      mlByKey[log.dateKey] =
          (mlByKey[log.dateKey] ?? 0) + log.effectiveHydrationMl;
    }

    if (mlByKey.isEmpty || buckets.isEmpty) {
      return _StudioChartCard(
        icon: FontAwesomeIcons.droplet,
        accentColor: accent,
        title: 'Hydration Consistency',
        dateSpanLabel: dateSpanLabel,
        averageLabel: avgHeader,
        averageValue: '--',
        differenceLabel: 'Difference',
        differenceValue: '--',
        chart: _ChartEmptyState(
          icon: FontAwesomeIcons.glassWater,
          accentColor: accent,
          message: 'No hydration logged in this window',
          hint: 'Tap quick hydration chips on the Dashboard to build your trend.',
        ),
      );
    }

    final List<FlSpot> spots = <FlSpot>[];
    final Map<int, _HydrationBucketPoint> byBucketIdx =
        <int, _HydrationBucketPoint>{};

    int sumMl = 0;
    int activeBuckets = 0;
    int hitBuckets = 0;
    int peakMl = 0;
    int? firstMl;
    int? lastMl;

    for (final _AnalyticsBucket b in buckets) {
      int bMl = 0;
      int bDays = 0;
      for (final String key in b.dateKeys) {
        final int dayMl = mlByKey[key] ?? 0;
        if (dayMl > 0) {
          bMl += dayMl;
          bDays++;
        }
      }
      final int avgMl = bDays > 0 ? (bMl / bDays).round() : 0;
      final double displayY =
          isImperial ? avgMl * UnitFormatter.mlToFlOz : avgMl.toDouble();

      if (bDays > 0) {
        activeBuckets++;
        sumMl += avgMl;
        firstMl ??= avgMl;
        lastMl = avgMl;
        if (avgMl > peakMl) peakMl = avgMl;
        if (avgMl >= waterGoalMl) hitBuckets++;
      }

      byBucketIdx[b.index] = _HydrationBucketPoint(
        avgMl: avgMl,
        displayY: displayY,
      );
      spots.add(FlSpot(b.index.toDouble(), displayY));
    }

    final int avgMlAll = activeBuckets > 0 ? (sumMl / activeBuckets).round() : 0;
    final int hitPct =
        activeBuckets > 0 ? ((hitBuckets / activeBuckets) * 100.0).round() : 0;
    final int? diffMl =
        (activeBuckets >= 2 && firstMl != null && lastMl != null)
            ? lastMl - firstMl
            : null;
    final String diffText;
    if (diffMl == null) {
      diffText = '--';
    } else if (isImperial) {
      final double oz = diffMl * UnitFormatter.mlToFlOz;
      diffText = '${oz >= 0 ? '+' : ''}${oz.toStringAsFixed(0)} oz';
    } else {
      diffText = '${diffMl >= 0 ? '+' : ''}$diffMl ml';
    }

    final double goalDisplay = isImperial
        ? waterGoalMl * UnitFormatter.mlToFlOz
        : waterGoalMl.toDouble();
    final double peakDisplay =
        isImperial ? peakMl * UnitFormatter.mlToFlOz : peakMl.toDouble();
    final double maxVal = math.max(goalDisplay, peakDisplay);
    final double roundUnit = isImperial ? 20.0 : 500.0;
    final double chartMaxY =
        math.max(roundUnit, ((maxVal * 1.15) / roundUnit).ceil() * roundUnit);
    final double yInterval = _safeInterval(chartMaxY);
    final int step = _bucketLabelStep(buckets.length);

    return _StudioChartCard(
      icon: FontAwesomeIcons.droplet,
      accentColor: accent,
      title: 'Hydration Consistency',
      dateSpanLabel: dateSpanLabel,
      averageLabel: avgHeader,
      averageValue: UnitFormatter.formatVolume(avgMlAll, unitSystem),
      differenceLabel: 'Difference',
      differenceValue: diffText,
      differenceColor: diffMl != null ? accent : mono.muted,
      trailingBadge: _StudioPill(
        label: '$hitPct% GOAL',
        color: accent,
      ),
      kpis: <_KpiItem>[
        _KpiItem(
          label: 'PEAK',
          value: UnitFormatter.formatVolume(peakMl, unitSystem),
        ),
        _KpiItem(
          label: 'TARGET',
          value: UnitFormatter.formatVolume(waterGoalMl, unitSystem),
        ),
        _KpiItem(
          label: 'CONSISTENCY',
          value: '$hitPct%',
          valueColor: accent,
        ),
      ],
      legend: Wrap(
        spacing: 12,
        runSpacing: 6,
        children: <Widget>[
          _LegendDot(label: 'Effective Hydration', color: accent),
          _LegendDot(
            label: 'Goal ${UnitFormatter.formatVolume(waterGoalMl, unitSystem)}',
            color: goalLineColor,
            dashed: true,
          ),
        ],
      ),
      chart: SizedBox(
        height: 205,
        child: LineChart(
          LineChartData(
            minX: 0,
            maxX: math.max(1, buckets.length - 1).toDouble(),
            minY: 0,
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
                  interval: 1,
                  getTitlesWidget: (double value, TitleMeta meta) {
                    final int idx = value.round();
                    if (idx < 0 || idx >= buckets.length) {
                      return const SizedBox.shrink();
                    }
                    if (idx % step != 0 && idx != buckets.length - 1) {
                      return const SizedBox.shrink();
                    }
                    return SideTitleWidget(
                      axisSide: meta.axisSide,
                      space: 6,
                      child: Text(
                        buckets[idx].shortLabel,
                        style: AppTypography.caption(mono.muted).copyWith(
                          fontSize: 9.5,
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
                isCurved: spots.length > 2,
                curveSmoothness: 0.25,
                preventCurveOverShooting: true,
                color: accent,
                barWidth: 2.5,
                isStrokeCapRound: true,
                dotData: FlDotData(
                  show: spots.length <= 18,
                  getDotPainter: (
                    FlSpot spot,
                    double percent,
                    LineChartBarData bar,
                    int index,
                  ) {
                    final int ml = byBucketIdx[spot.x.round()]?.avgMl ?? 0;
                    final bool met = ml >= waterGoalMl;
                    return FlDotCirclePainter(
                      radius: met ? 3.2 : 2.3,
                      color: met ? mono.emphasis : accent,
                      strokeWidth: 1.6,
                      strokeColor: accent,
                    );
                  },
                ),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      accent.withValues(alpha: 0.25),
                      accent.withValues(alpha: 0.02),
                    ],
                  ),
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
                    if (idx < 0 || idx >= buckets.length) return null;
                    final _AnalyticsBucket b = buckets[idx];
                    final int ml = byBucketIdx[idx]?.avgMl ?? 0;
                    final int pct = ((ml / waterGoalMl) * 100.0).round();
                    return LineTooltipItem(
                      '${b.tooltipLabel}\n${UnitFormatter.formatVolume(ml, unitSystem)} ($pct%)',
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
// CHART 7: Weight Velocity (Rate of Change)
// =============================================================================

class _VelocityPoint {
  const _VelocityPoint({
    required this.dateKey,
    required this.velocityDisplay,
  });

  final String dateKey;
  final double velocityDisplay;
}

class _WeightVelocityChartCard extends StatelessWidget {
  const _WeightVelocityChartCard({
    required this.allWeightsAsc,
    required this.buckets,
    required this.startDate,
    required this.endDate,
    required this.averagingMode,
    required this.dateSpanLabel,
    required this.targetWeeklyRateKg,
    required this.unitSystem,
  });

  final List<WeightLog> allWeightsAsc;
  final List<_AnalyticsBucket> buckets;
  final DateTime startDate;
  final DateTime endDate;
  final String averagingMode;
  final String dateSpanLabel;
  final double targetWeeklyRateKg;
  final String unitSystem;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final Color accent = mono.accentWeightTrend;
    final Color targetColor = mono.accentExpenditure;
    final String unit = '${UnitFormatter.weightUnit(unitSystem)}/wk';
    final double targetDisplay =
        UnitFormatter.displayWeight(targetWeeklyRateKg, unitSystem);
    final String avgHeader = _averagingHeaderLabel(averagingMode);

    final Map<String, double> dailyVelocityByKey = _computeVelocityMap();
    final List<FlSpot> spots = <FlSpot>[];

    double minY = math.min(0.0, targetDisplay);
    double maxY = math.max(0.0, targetDisplay);
    double sumVel = 0;
    final List<double> bucketValues = <double>[];

    for (final _AnalyticsBucket b in buckets) {
      double bSum = 0;
      int bCount = 0;
      for (final String key in b.dateKeys) {
        final double? v = dailyVelocityByKey[key];
        if (v != null) {
          bSum += v;
          bCount++;
        }
      }
      if (bCount == 0) continue;
      final double avgV = bSum / bCount;
      spots.add(FlSpot(b.index.toDouble(), avgV));
      bucketValues.add(avgV);
      sumVel += avgV;
      if (avgV < minY) minY = avgV;
      if (avgV > maxY) maxY = avgV;
    }

    if (spots.isEmpty) {
      return _StudioChartCard(
        icon: FontAwesomeIcons.gaugeHigh,
        accentColor: accent,
        title: 'Weight Velocity',
        dateSpanLabel: dateSpanLabel,
        averageLabel: avgHeader,
        averageValue: '-- $unit',
        differenceLabel: 'Target Pace',
        differenceValue:
            '${targetDisplay >= 0 ? '+' : ''}${targetDisplay.toStringAsFixed(2)} $unit',
        chart: _ChartEmptyState(
          icon: FontAwesomeIcons.waveSquare,
          accentColor: accent,
          message: 'Need at least 2 weigh-ins across days',
          hint: 'Log weigh-ins over several days to track your weekly rate of change.',
        ),
      );
    }

    final double avgVel = sumVel / bucketValues.length;
    final double currentVel = bucketValues.last;
    final double? diff = bucketValues.length >= 2
        ? bucketValues.last - bucketValues.first
        : null;
    final String diffText = diff == null
        ? '--'
        : '${diff >= 0 ? '+' : ''}${diff.toStringAsFixed(2)} $unit';

    final double pad = math.max(0.25, (maxY - minY) * 0.25);
    final double chartMinY = minY - pad;
    final double chartMaxY = maxY + pad;
    final double yInterval = _safeInterval(chartMaxY - chartMinY);
    final int step = _bucketLabelStep(buckets.length);

    return _StudioChartCard(
      icon: FontAwesomeIcons.gaugeHigh,
      accentColor: accent,
      title: 'Weight Velocity',
      dateSpanLabel: dateSpanLabel,
      averageLabel: avgHeader,
      averageValue:
          '${avgVel >= 0 ? '+' : ''}${avgVel.toStringAsFixed(2)} $unit',
      differenceLabel: 'Difference',
      differenceValue: diffText,
      differenceColor: diff != null ? accent : mono.muted,
      trailingBadge: _StudioPill(
        label:
            'NOW ${currentVel >= 0 ? '+' : ''}${currentVel.toStringAsFixed(2)}',
        color: accent,
      ),
      kpis: <_KpiItem>[
        _KpiItem(
          label: 'CURRENT',
          value:
              '${currentVel >= 0 ? '+' : ''}${currentVel.toStringAsFixed(2)} $unit',
          valueColor: accent,
        ),
        _KpiItem(
          label: 'TARGET PACE',
          value:
              '${targetDisplay >= 0 ? '+' : ''}${targetDisplay.toStringAsFixed(2)} $unit',
          valueColor: targetColor,
        ),
      ],
      legend: Wrap(
        spacing: 12,
        runSpacing: 6,
        children: <Widget>[
          _LegendDot(label: '7D Velocity', color: accent),
          _LegendDot(
            label:
                'Target (${targetDisplay >= 0 ? '+' : ''}${targetDisplay.toStringAsFixed(2)})',
            color: targetColor,
            dashed: true,
          ),
        ],
      ),
      chart: SizedBox(
        height: 205,
        child: LineChart(
          LineChartData(
            minX: 0,
            maxX: math.max(1, buckets.length - 1).toDouble(),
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
                  color: mono.muted.withValues(alpha: 0.60),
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
                    if (idx < 0 || idx >= buckets.length) {
                      return const SizedBox.shrink();
                    }
                    if (idx % step != 0 && idx != buckets.length - 1) {
                      return const SizedBox.shrink();
                    }
                    return SideTitleWidget(
                      axisSide: meta.axisSide,
                      space: 6,
                      child: Text(
                        buckets[idx].shortLabel,
                        style: AppTypography.caption(mono.muted).copyWith(
                          fontSize: 9.5,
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
                isCurved: spots.length > 2,
                curveSmoothness: 0.28,
                preventCurveOverShooting: true,
                color: accent,
                barWidth: 2.5,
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
                      strokeWidth: 1.5,
                      strokeColor: accent,
                    );
                  },
                ),
                belowBarData: BarAreaData(
                  show: true,
                  cutOffY: 0.0,
                  applyCutOffY: true,
                  color: accent.withValues(alpha: 0.14),
                ),
                aboveBarData: BarAreaData(
                  show: true,
                  cutOffY: 0.0,
                  applyCutOffY: true,
                  color: targetColor.withValues(alpha: 0.12),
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
                    if (idx < 0 || idx >= buckets.length) return null;
                    final _AnalyticsBucket b = buckets[idx];
                    final String sign = spot.y >= 0 ? '+' : '';
                    return LineTooltipItem(
                      '${b.tooltipLabel}\n$sign${spot.y.toStringAsFixed(2)} $unit',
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

  Map<String, double> _computeVelocityMap() {
    if (allWeightsAsc.length < 2) return const <String, double>{};

    final List<({DateTime date, WeightLog log})> parsed =
        allWeightsAsc
            .map(
              (WeightLog w) => (
                date: AppDatabase.parseDateKey(w.dateKey),
                log: w,
              ),
            )
            .toList();

    final List<_VelocityPoint> list = <_VelocityPoint>[];

    for (int i = 1; i < parsed.length; i++) {
      final DateTime currDate = parsed[i].date;
      if (currDate.isBefore(startDate) || currDate.isAfter(endDate)) {
        continue;
      }

      // Find earlier anchor closest to 7 days prior within [1..14] days.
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

      list.add(
        _VelocityPoint(
          dateKey: parsed[i].log.dateKey,
          velocityDisplay: velocityDisplay,
        ),
      );
    }

    return <String, double>{
      for (final _VelocityPoint p in list) p.dateKey: p.velocityDisplay,
    };
  }
}

// =============================================================================
// CARD 8: Metabolic Insights Summary
// =============================================================================

class _MetabolicInsightsCard extends StatelessWidget {
  const _MetabolicInsightsCard({
    required this.expLogsAsc,
    required this.weightsAsc,
    required this.foodLogs,
    required this.stepLogs,
    required this.waterLogs,
    required this.dateAxis,
    required this.fallbackTdee,
    required this.stepGoal,
    required this.waterGoalMl,
    required this.targetWeeklyRateKg,
    required this.unitSystem,
    required this.dateSpanLabel,
  });

  final List<ExpenditureLog> expLogsAsc;
  final List<WeightLog> weightsAsc;
  final List<FoodLog> foodLogs;
  final List<StepLog> stepLogs;
  final List<WaterLog> waterLogs;
  final List<DateTime> dateAxis;
  final double fallbackTdee;
  final int stepGoal;
  final int waterGoalMl;
  final double targetWeeklyRateKg;
  final String unitSystem;
  final String dateSpanLabel;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final String weightUnit = UnitFormatter.weightUnit(unitSystem);

    final double latestTdee =
        expLogsAsc.isNotEmpty ? expLogsAsc.last.expenditureKcal : fallbackTdee;
    final int confPct = expLogsAsc.isNotEmpty
        ? ((expLogsAsc.last.confidenceScore.clamp(0.0, 1.0)) * 100.0).round()
        : 0;

    final double? trendDeltaDisplay = weightsAsc.length >= 2
        ? UnitFormatter.displayWeight(
            weightsAsc.last.trendWeightKg - weightsAsc.first.trendWeightKg,
            unitSystem,
          )
        : null;

    final Map<String, double> kcalByKey = <String, double>{};
    for (final FoodLog f in foodLogs) {
      kcalByKey[f.dateKey] = (kcalByKey[f.dateKey] ?? 0.0) + f.calories;
    }
    final List<double> loggedKcals =
        kcalByKey.values.where((double v) => v > 0).toList();
    final double? avgIntake = loggedKcals.isNotEmpty
        ? loggedKcals.reduce((double a, double b) => a + b) / loggedKcals.length
        : null;
    final double? netBalance =
        avgIntake != null ? avgIntake - latestTdee : null;

    final int activeStepDays = stepLogs
        .where((StepLog s) => (s.sensorSteps + s.manualSteps) >= stepGoal)
        .length;
    final int loggedStepDays = stepLogs
        .where((StepLog s) => (s.sensorSteps + s.manualSteps) > 0)
        .length;

    final Map<String, int> mlByKey = <String, int>{};
    for (final WaterLog w in waterLogs) {
      mlByKey[w.dateKey] =
          (mlByKey[w.dateKey] ?? 0) + w.effectiveHydrationMl;
    }
    final int hitWaterDays =
        mlByKey.values.where((int ml) => ml >= waterGoalMl).length;

    final double targetRateDisp =
        UnitFormatter.displayWeight(targetWeeklyRateKg, unitSystem);

    return MonoCard(
      elevated: true,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: mono.accentEnergyBalance.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: mono.accentEnergyBalance.withValues(alpha: 0.32),
                    width: mono.borderWidth,
                  ),
                ),
                child: Center(
                  child: FaIcon(
                    FontAwesomeIcons.bolt,
                    size: 14,
                    color: mono.accentEnergyBalance,
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Metabolic Insights',
                      style: AppTypography.title(mono.primary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Synthesis · $dateSpanLabel',
                      style: AppTypography.caption(mono.secondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _InsightRow(
            icon: FontAwesomeIcons.fireFlameCurved,
            accentColor: mono.accentExpenditure,
            title: 'Adaptive Expenditure',
            detail: expLogsAsc.isNotEmpty
                ? '${latestTdee.round()} kcal/day at $confPct% solver confidence'
                : 'Cold-start baseline ${latestTdee.round()} kcal/day',
          ),
          const SizedBox(height: 8),
          _InsightRow(
            icon: FontAwesomeIcons.weightScale,
            accentColor: mono.accentWeightTrend,
            title: 'Trend Trajectory',
            detail: trendDeltaDisplay != null
                ? '${trendDeltaDisplay >= 0 ? '+' : ''}${trendDeltaDisplay.toStringAsFixed(1)} $weightUnit across window · Target ${targetRateDisp >= 0 ? '+' : ''}${targetRateDisp.toStringAsFixed(2)} $weightUnit/wk'
                : 'Log weigh-ins across multiple days to unlock trend velocity',
          ),
          const SizedBox(height: 8),
          _InsightRow(
            icon: FontAwesomeIcons.scaleBalanced,
            accentColor: mono.accentEnergyBalance,
            title: 'Energy Adherence',
            detail: avgIntake != null && netBalance != null
                ? 'Averaging ${avgIntake.round()} kcal/day (${netBalance >= 0 ? '+' : ''}${netBalance.round()} kcal vs burn across ${loggedKcals.length}d)'
                : 'Log nutrition days to measure energy balance against TDEE',
          ),
          const SizedBox(height: 8),
          _InsightRow(
            icon: FontAwesomeIcons.droplet,
            accentColor: mono.accentHydration,
            title: 'Habits & Recovery',
            detail:
                'Steps goal hit $activeStepDays/${math.max(1, loggedStepDays)} active days · Hydration goal hit $hitWaterDays/${math.max(1, mlByKey.length)} logged days',
          ),
        ],
      ),
    );
  }
}

class _InsightRow extends StatelessWidget {
  const _InsightRow({
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final Color accentColor;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: mono.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: mono.border, width: mono.borderWidth),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: FaIcon(icon, size: 13, color: accentColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: AppTypography.subtitle(mono.primary).copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  detail,
                  style: AppTypography.caption(mono.secondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
