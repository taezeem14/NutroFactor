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
import 'package:nutrofactor/core/widgets/mono_bottom_sheet.dart';
import 'package:nutrofactor/core/widgets/mono_card.dart';
import 'package:nutrofactor/core/widgets/studio_chrome.dart';
import 'package:nutrofactor/features/dashboard/widgets/dashboard_range_providers.dart';
import 'package:nutrofactor/features/expenditure/macro_allocator.dart';
import 'package:nutrofactor/features/expenditure/tdee_engine.dart';

/// Opens the MacroFactor Studio 7-Day Weekly Recap digest bottom sheet
/// summarizing the last 7 calendar days ending today.
Future<void> showWeeklyRecapSheet(BuildContext context, WidgetRef ref) {
  final DateTime now = DateTime.now();
  final DateTime today = DateTime(now.year, now.month, now.day);
  final window = buildDashboardDateWindow(today, 7);
  final String spanLabel =
      '${DateFormat('MMM d').format(window.dates.first)} – ${DateFormat('MMM d').format(window.dates.last)}';

  return showMonoBottomSheet<void>(
    context: context,
    title: 'Weekly Recap',
    subtitle: '7-day telemetry digest ending today · $spanLabel',
    builder: (BuildContext sheetContext) {
      return _WeeklyRecapSheetContent(today: today);
    },
  );
}

class _WeeklyRecapSheetContent extends ConsumerWidget {
  const _WeeklyRecapSheetContent({required this.today});

  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MonoPalette mono = context.mono;
    final window = buildDashboardDateWindow(today, 7);

    final UserProfile? profile =
        ref.watch(userProfileStreamProvider).valueOrNull;
    final WeeklyProgram? program =
        ref.watch(latestProgramStreamProvider).valueOrNull;
    final MacroTargets fallbackTargets = ref.watch(effectiveDayTargetsProvider);
    final int waterGoalMl =
        math.max(500, ref.watch(effectiveWaterGoalMlProvider));
    final double latestTrendKg = ref.watch(latestTrendWeightKgProvider);
    final ExpenditureLog? latestExp = ref.watch(latestExpenditureLogProvider);
    final List<ExpenditureLog> allExpDesc =
        ref.watch(expenditureLogsStreamProvider).valueOrNull ??
            const <ExpenditureLog>[];
    final List<WeightLog> allWeightsDesc =
        ref.watch(weightLogsStreamProvider).valueOrNull ?? const <WeightLog>[];

    final List<FoodLog> foodLogs7d =
        ref.watch(foodLogsRangeProvider(window.range)).valueOrNull ??
            const <FoodLog>[];
    final List<StepLog> stepLogs7d =
        ref.watch(stepLogsRangeProvider(window.range)).valueOrNull ??
            const <StepLog>[];
    final List<WaterLog> waterLogs7d =
        ref.watch(waterLogsRangeProvider(window.range)).valueOrNull ??
            const <WaterLog>[];

    final String unitSystem = profile?.unitSystem ?? 'metric';
    final int stepGoal = math.max(1000, profile?.dailyStepGoal ?? 10000);
    final int activeTab = ref.watch(navTabIndexProvider);
    final NumberFormat intFmt = NumberFormat('#,##0', 'en_US');

    // 1. Food & Macro aggregation across 7 days ending today
    final Map<String, double> kcalByKey = <String, double>{};
    final Map<String, double> proteinByKey = <String, double>{};
    final Map<String, double> carbsByKey = <String, double>{};
    final Map<String, double> fatByKey = <String, double>{};
    for (final FoodLog log in foodLogs7d) {
      kcalByKey[log.dateKey] = (kcalByKey[log.dateKey] ?? 0.0) + log.calories;
      proteinByKey[log.dateKey] =
          (proteinByKey[log.dateKey] ?? 0.0) + log.proteinG;
      carbsByKey[log.dateKey] = (carbsByKey[log.dateKey] ?? 0.0) + log.carbsG;
      fatByKey[log.dateKey] = (fatByKey[log.dateKey] ?? 0.0) + log.fatG;
    }

    final Map<int, double> multipliers =
        parseDayMultipliersJson(program?.dayMultipliersJson);
    final MacroTargets? programBase = program != null
        ? MacroTargets(
            calories: program.baseCalories,
            proteinG: program.proteinG,
            carbsG: program.carbsG,
            fatG: program.fatG,
            dailyCaloricDelta: 0,
            floorApplied: false,
          )
        : null;

    double targetKcalSum = 0.0;
    double targetProteinSum = 0.0;
    int loggedDays = 0;
    double loggedKcalSum = 0.0;
    double loggedProteinSum = 0.0;
    double loggedCarbsSum = 0.0;
    double loggedFatSum = 0.0;
    int proteinHitDays = 0;
    final List<bool> loggedDayFlags = <bool>[];

    for (int i = 0; i < window.keys.length; i++) {
      final String key = window.keys[i];
      final DateTime dt = window.dates[i];
      final MacroTargets dayTarget = programBase != null
          ? MacroAllocator.targetsForWeekday(
              baseTargets: programBase,
              multipliers: multipliers,
              weekday: dt.weekday,
            )
          : fallbackTargets;
      targetKcalSum += dayTarget.calories;
      targetProteinSum += dayTarget.proteinG;

      final double dayKcal = kcalByKey[key] ?? 0.0;
      final double dayP = proteinByKey[key] ?? 0.0;
      final bool isLogged = dayKcal > 0 || dayP > 0;
      loggedDayFlags.add(isLogged);

      if (isLogged) {
        loggedDays++;
        loggedKcalSum += dayKcal;
        loggedProteinSum += dayP;
        loggedCarbsSum += carbsByKey[key] ?? 0.0;
        loggedFatSum += fatByKey[key] ?? 0.0;
        if (dayTarget.proteinG > 0 && dayP >= dayTarget.proteinG * 0.90) {
          proteinHitDays++;
        }
      }
    }

    final double avgTargetKcal = targetKcalSum / 7.0;
    final double avgTargetProtein = targetProteinSum / 7.0;
    final double? avgIntakeKcal =
        loggedDays > 0 ? loggedKcalSum / loggedDays : null;
    final double? avgProteinG =
        loggedDays > 0 ? loggedProteinSum / loggedDays : null;
    final double? avgCarbsG =
        loggedDays > 0 ? loggedCarbsSum / loggedDays : null;
    final double? avgFatG = loggedDays > 0 ? loggedFatSum / loggedDays : null;

    final int? proteinHitPct = (avgProteinG != null && avgTargetProtein > 0)
        ? ((avgProteinG / avgTargetProtein) * 100.0).round()
        : null;

    // 2. 7d Avg Expenditure
    final double fallbackTdee = latestExp?.expenditureKcal ??
        (profile != null
            ? TdeeEngine.calculateColdStartTdee(
                weightKg: latestTrendKg,
                heightCm: profile.heightCm,
                age: profile.age,
                sex: profile.sex,
                activityMultiplier: profile.activityMultiplier,
              )
            : 2250.0);

    final Set<String> windowKeySet = window.keys.toSet();
    final List<ExpenditureLog> expInWindow = allExpDesc
        .where((ExpenditureLog e) => windowKeySet.contains(e.dateKey))
        .toList();
    final double avgExpKcal = expInWindow.isNotEmpty
        ? expInWindow.fold<double>(
                0.0,
                (double s, ExpenditureLog e) => s + e.expenditureKcal,
              ) /
            expInWindow.length
        : fallbackTdee;
    final double? avgNetKcal =
        avgIntakeKcal != null ? avgIntakeKcal - avgExpKcal : null;

    // 3. 7d Weight Trend Change
    final List<WeightLog> allWeightsAsc = List<WeightLog>.of(allWeightsDesc)
      ..sort((WeightLog a, WeightLog b) => a.dateKey.compareTo(b.dateKey));
    final List<WeightLog> weightsInWindow = allWeightsAsc
        .where((WeightLog w) => windowKeySet.contains(w.dateKey))
        .toList();

    double? weightTrendDeltaKg;
    if (weightsInWindow.length >= 2) {
      weightTrendDeltaKg = weightsInWindow.last.trendWeightKg -
          weightsInWindow.first.trendWeightKg;
    } else if (weightsInWindow.length == 1 && allWeightsAsc.length >= 2) {
      final WeightLog latestInWin = weightsInWindow.first;
      final DateTime latestDt = AppDatabase.parseDateKey(latestInWin.dateKey);
      WeightLog? priorAnchor;
      int bestDist = 1 << 30;
      for (final WeightLog w in allWeightsAsc) {
        if (w.dateKey.compareTo(latestInWin.dateKey) >= 0) continue;
        final DateTime wDt = AppDatabase.parseDateKey(w.dateKey);
        final int diff = latestDt.difference(wDt).inDays;
        if (diff >= 2 && diff <= 14) {
          final int dist = (diff - 7).abs();
          if (dist < bestDist) {
            bestDist = dist;
            priorAnchor = w;
          }
        }
      }
      if (priorAnchor != null) {
        weightTrendDeltaKg =
            latestInWin.trendWeightKg - priorAnchor.trendWeightKg;
      }
    }

    // 4. Avg Daily Steps
    final Map<String, int> stepsByKey = <String, int>{
      for (final StepLog s in stepLogs7d)
        s.dateKey: s.sensorSteps + s.manualSteps,
    };
    int stepActiveDays = 0;
    int stepGoalHitDays = 0;
    int totalSteps7d = 0;
    for (final String key in window.keys) {
      final int daySteps = stepsByKey[key] ?? 0;
      if (daySteps > 0) {
        stepActiveDays++;
        totalSteps7d += daySteps;
        if (daySteps >= stepGoal) stepGoalHitDays++;
      }
    }
    final int? avgDailySteps =
        stepActiveDays > 0 ? (totalSteps7d / stepActiveDays).round() : null;

    // 5. Hydration Avg ml/oz
    final Map<String, int> waterByKey = <String, int>{};
    for (final WaterLog w in waterLogs7d) {
      waterByKey[w.dateKey] =
          (waterByKey[w.dateKey] ?? 0) + w.effectiveHydrationMl;
    }
    int waterLoggedDays = 0;
    int waterGoalHitDays = 0;
    int totalWater7dMl = 0;
    for (final String key in window.keys) {
      final int dayMl = waterByKey[key] ?? 0;
      if (dayMl > 0) {
        waterLoggedDays++;
        totalWater7dMl += dayMl;
        if (dayMl >= waterGoalMl) waterGoalHitDays++;
      }
    }
    final int? avgWaterMl =
        waterLoggedDays > 0 ? (totalWater7dMl / waterLoggedDays).round() : null;

    // Formatted metric strings
    final String calorieValue = avgIntakeKcal != null
        ? '${intFmt.format(avgIntakeKcal.round())} kcal'
        : '-- kcal';
    final String calorieSubtitle;
    if (avgIntakeKcal == null) {
      calorieSubtitle = 'Target ${intFmt.format(avgTargetKcal.round())} kcal/d';
    } else {
      final int diff = (avgIntakeKcal - avgTargetKcal).round();
      final String sign = diff > 0 ? '+' : '';
      calorieSubtitle =
          'Target ${intFmt.format(avgTargetKcal.round())} · $sign$diff kcal/d';
    }

    final String proteinValue = avgProteinG != null && proteinHitPct != null
        ? '${avgProteinG.round()}g ($proteinHitPct%)'
        : '-- g';
    final String proteinSubtitle = avgProteinG != null
        ? 'Target ${avgTargetProtein.round()}g · $proteinHitDays/$loggedDays days ≥90%'
        : 'Target ${avgTargetProtein.round()}g/d';

    final String expenditureValue = '${intFmt.format(avgExpKcal.round())} kcal';
    final String expenditureSubtitle = avgNetKcal != null
        ? 'Net ${avgNetKcal >= 0 ? '+' : ''}${avgNetKcal.round()} kcal/d'
        : (expInWindow.isNotEmpty
            ? '${expInWindow.length}d solver average'
            : 'Baseline TDEE');

    final String weightUnit = UnitFormatter.weightUnit(unitSystem);
    final String weightChangeValue;
    if (weightTrendDeltaKg == null) {
      weightChangeValue = allWeightsDesc.isNotEmpty
          ? UnitFormatter.formatWeight(latestTrendKg, unitSystem)
          : '-- $weightUnit';
    } else {
      final double dispDelta =
          UnitFormatter.displayWeight(weightTrendDeltaKg, unitSystem);
      final String sign = dispDelta > 0.02 ? '+' : '';
      weightChangeValue = '$sign${dispDelta.toStringAsFixed(1)} $weightUnit';
    }
    final String weightSubtitle = weightTrendDeltaKg != null
        ? 'Now ${UnitFormatter.formatWeight(latestTrendKg, unitSystem)} EWMA'
        : 'Log 2+ weigh-ins for 7d delta';

    final String stepsValue =
        avgDailySteps != null ? intFmt.format(avgDailySteps) : '--';
    final String stepsSubtitle = avgDailySteps != null
        ? '$stepGoalHitDays/$stepActiveDays days hit ${intFmt.format(stepGoal)}'
        : 'Goal ${intFmt.format(stepGoal)} steps/d';

    final String hydrationValue = avgWaterMl != null
        ? UnitFormatter.formatVolume(avgWaterMl, unitSystem)
        : '-- ${UnitFormatter.volumeUnit(unitSystem)}';
    final String hydrationSubtitle = avgWaterMl != null
        ? 'Goal ${UnitFormatter.formatVolume(waterGoalMl, unitSystem)} · $waterGoalHitDays/$waterLoggedDays hit'
        : 'Goal ${UnitFormatter.formatVolume(waterGoalMl, unitSystem)}';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Adherence Overview Card
          MonoCard(
            padding: const EdgeInsets.all(14),
            accentColor: mono.accentEnergyBalance,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    FaBadge(
                      icon: FontAwesomeIcons.calendarCheck,
                      size: 34,
                      iconSize: 14,
                      accentColor: mono.accentEnergyBalance,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Logged Days',
                            style: AppTypography.title(mono.primary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            loggedDays == 7
                                ? 'Complete 7-day logging streak'
                                : '$loggedDays of 7 days with food intake',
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
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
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
                          '$loggedDays/7',
                          style: AppTypography.monoNumber(
                            mono.emphasis,
                            size: 13,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    for (int i = 0; i < window.dates.length; i++) ...<Widget>[
                      Expanded(
                        child: _DayAdherenceCell(
                          dayLabel: UnitFormatter.weekdayShort(
                            window.dates[i].weekday,
                          ).substring(0, 1),
                          logged: loggedDayFlags[i],
                          isToday: i == window.dates.length - 1,
                        ),
                      ),
                      if (i < window.dates.length - 1) const SizedBox(width: 6),
                    ],
                  ],
                ),
                if (avgProteinG != null &&
                    avgCarbsG != null &&
                    avgFatG != null) ...<Widget>[
                  const SizedBox(height: 10),
                  Container(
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
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '7d Macro Avg · ${avgProteinG.round()}g P · ${avgCarbsG.round()}g C · ${avgFatG.round()}g F',
                        style: AppTypography.monoNumber(
                          mono.secondary,
                          size: 11.5,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          const StudioSectionHeader(
            title: '7-Day Telemetry Digest',
            icon: FontAwesomeIcons.chartSimple,
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: _RecapMetricTile(
                  icon: FontAwesomeIcons.utensils,
                  label: 'CALORIE INTAKE',
                  value: calorieValue,
                  subtitle: calorieSubtitle,
                  accentColor: mono.accentEnergyBalance,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _RecapMetricTile(
                  icon: FontAwesomeIcons.drumstickBite,
                  label: 'PROTEIN HIT AVG',
                  value: proteinValue,
                  subtitle: proteinSubtitle,
                  accentColor: mono.accentProtein,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: _RecapMetricTile(
                  icon: FontAwesomeIcons.fireFlameCurved,
                  label: '7D AVG EXPENDITURE',
                  value: expenditureValue,
                  subtitle: expenditureSubtitle,
                  accentColor: mono.accentExpenditure,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _RecapMetricTile(
                  icon: FontAwesomeIcons.weightScale,
                  label: '7D WEIGHT TREND',
                  value: weightChangeValue,
                  subtitle: weightSubtitle,
                  accentColor: mono.accentWeightTrend,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: _RecapMetricTile(
                  icon: FontAwesomeIcons.personWalking,
                  label: 'AVG DAILY STEPS',
                  value: stepsValue,
                  subtitle: stepsSubtitle,
                  accentColor: mono.accentSteps,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _RecapMetricTile(
                  icon: FontAwesomeIcons.droplet,
                  label: 'HYDRATION AVG',
                  value: hydrationValue,
                  subtitle: hydrationSubtitle,
                  accentColor: mono.accentHydration,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              if (activeTab != 2)
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        HapticService.light();
                        Navigator.of(context).pop();
                        ref.read(navTabIndexProvider.notifier).state = 2;
                      },
                      icon: FaIcon(
                        FontAwesomeIcons.chartLine,
                        size: 13,
                        color: mono.primary,
                      ),
                      label: const Text(
                        'Open Analytics Suite',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                )
              else
                Expanded(
                  child: SizedBox(
                    height: 44,
                    child: OutlinedButton(
                      onPressed: () {
                        HapticService.light();
                        Navigator.of(context).pop();
                      },
                      child: const Text('Done'),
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

class _DayAdherenceCell extends StatelessWidget {
  const _DayAdherenceCell({
    required this.dayLabel,
    required this.logged,
    required this.isToday,
  });

  final String dayLabel;
  final bool logged;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final Color activeColor =
        mono.studioColors ? mono.accentEnergyBalance : mono.emphasis;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(
        color: logged ? activeColor.withValues(alpha: 0.16) : mono.elevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: logged
              ? activeColor.withValues(alpha: 0.45)
              : (isToday ? mono.primary.withValues(alpha: 0.4) : mono.border),
          width: mono.borderWidth,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            dayLabel,
            style: AppTypography.microLabel(
              isToday ? mono.emphasis : mono.secondary,
            ).copyWith(fontSize: 9.5),
          ),
          const SizedBox(height: 5),
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: logged ? activeColor : mono.border,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecapMetricTile extends StatelessWidget {
  const _RecapMetricTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.subtitle,
    required this.accentColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final String subtitle;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final Color effectiveAccent =
        mono.studioColors ? accentColor : mono.emphasis;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: mono.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: mono.border, width: mono.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              FaIcon(icon, size: 11, color: effectiveAccent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.microLabel(mono.secondary).copyWith(
                    fontSize: 9,
                    letterSpacing: 0.7,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppTypography.monoNumber(
                mono.emphasis,
                size: 16,
                weight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: AppTypography.caption(mono.muted).copyWith(
              fontSize: 10.5,
              fontFeatures: AppTypography.tabularFigures,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
