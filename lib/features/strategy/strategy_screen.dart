import 'dart:math' as math;

import 'package:drift/drift.dart' show Value;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';

import '../../core/database/app_database.dart';
import '../../core/providers/app_providers.dart';
import '../../core/services/haptic_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/unit_formatter.dart';
import '../../core/widgets/fa_badge.dart';
import '../../core/widgets/mono_bottom_sheet.dart';
import '../../core/widgets/mono_card.dart';
import '../../core/widgets/rolling_number.dart';
import '../../core/widgets/studio_chrome.dart';
import '../expenditure/macro_allocator.dart';
import '../expenditure/tdee_engine.dart';
import 'weekly_checkin_sheet.dart';

final _strategyFoodLogsRangeProvider = StreamProvider.autoDispose
    .family<List<FoodLog>, ({String start, String end})>((ref, range) {
  return ref.watch(nutritionDaoProvider).watchFoodLogsRange(
        range.start,
        range.end,
      );
});

final _strategyStepLogsRangeProvider = StreamProvider.autoDispose
    .family<List<StepLog>, ({String start, String end})>((ref, range) {
  return ref.watch(wellnessDaoProvider).watchStepLogsRange(
        range.start,
        range.end,
      );
});

/// Main Strategy & Adaptive Coaching screen hosting:
/// 1. Weekly Adaptive TDEE Check-In Hero Card
/// 2. Live 7-Day Weekly Coaching Scorecard
/// 3. MacroFactor Goal Weight & Projected Arrival Forecaster
/// 4. Active Goal, Rate Guardrail Zones, Coaching Mode & Macro Allocation Editor
/// 5. Collaborative 7-Day Calorie Shifter with locked weekly energy budget
class StrategyScreen extends ConsumerStatefulWidget {
  const StrategyScreen({super.key});

  @override
  ConsumerState<StrategyScreen> createState() => _StrategyScreenState();
}

class _StrategyScreenState extends ConsumerState<StrategyScreen> {
  // Editable Goal & Coaching state
  String _goalType = 'maintain';
  double _weeklyRateMagnitudePct = 0.0;
  String _coachingMode = 'coached';
  String _macroPreset = 'balanced';
  double _proteinPerKg = 2.0;
  bool _goalDirty = false;
  bool _isSavingPlan = false;
  String? _lastProfileSignature;

  // Editable Collaborative 7-Day Multiplier state
  Map<int, double> _multipliers = MacroAllocator.defaultDayMultipliers();
  final Set<int> _lockedWeekdays = <int>{};
  bool _scheduleDirty = false;
  bool _isSavingSchedule = false;
  String? _lastProgramSignature;

  void _syncProfileIfClean(UserProfile? profile) {
    if (profile == null || _goalDirty) return;
    final String signature =
        '${profile.goalType}|${profile.targetWeeklyRatePct.toStringAsFixed(3)}|'
        '${profile.coachingMode}|${profile.macroPreset}|'
        '${profile.proteinPerKg.toStringAsFixed(2)}';
    if (signature == _lastProfileSignature) return;
    _lastProfileSignature = signature;
    _goalType = profile.goalType;
    _weeklyRateMagnitudePct = profile.targetWeeklyRatePct.abs();
    _coachingMode = profile.coachingMode;
    _macroPreset = profile.macroPreset;
    _proteinPerKg = profile.proteinPerKg.clamp(1.4, 2.8).toDouble();
  }

  void _syncProgramIfClean(WeeklyProgram? program) {
    if (program == null || _scheduleDirty) return;
    final String signature = '${program.id}|${program.dayMultipliersJson}';
    if (signature == _lastProgramSignature) return;
    _lastProgramSignature = signature;
    _multipliers = parseDayMultipliersJson(program.dayMultipliersJson);
  }

  double get _signedRatePct => switch (_goalType) {
        'maintain' => 0.0,
        'lose' => -_weeklyRateMagnitudePct.abs(),
        'gain' => _weeklyRateMagnitudePct.abs(),
        'reverse' => _weeklyRateMagnitudePct.abs().clamp(0.0, 0.25).toDouble(),
        _ => 0.0,
      };

  void _selectGoal(String goal) {
    HapticService.selection();
    final double defaultRate = switch (goal) {
      'lose' => 0.50,
      'maintain' => 0.0,
      'gain' => 0.25,
      'reverse' => 0.15,
      _ => 0.0,
    };
    setState(() {
      _goalType = goal;
      _weeklyRateMagnitudePct = defaultRate;
      _goalDirty = true;
    });
  }

  void _selectCoachingMode(String mode) {
    HapticService.selection();
    setState(() {
      _coachingMode = mode;
      _goalDirty = true;
    });
  }

  void _selectMacroPreset(String preset) {
    HapticService.selection();
    setState(() {
      _macroPreset = preset;
      if (preset == 'high_protein' && _proteinPerKg < 2.4) {
        _proteinPerKg = 2.4;
      }
      _goalDirty = true;
    });
  }

  void _applyMultiplierPreset(Map<int, double> preset) {
    HapticService.selection();
    setState(() {
      _lockedWeekdays.clear();
      _multipliers = Map<int, double>.of(preset);
      _scheduleDirty = true;
    });
  }

  void _toggleDayLock(int weekday) {
    HapticService.selection();
    if (_lockedWeekdays.contains(weekday)) {
      setState(() => _lockedWeekdays.remove(weekday));
      return;
    }
    if (_lockedWeekdays.length >= 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Keep at least 2 days unlocked so the weekly calorie budget can rebalance.',
          ),
        ),
      );
      return;
    }
    setState(() => _lockedWeekdays.add(weekday));
  }

  void _onDayMultiplierChanged(int weekday, double newVal) {
    final Map<int, double> rebalanced = MacroAllocator.rebalanceDayMultipliers(
      current: _multipliers,
      changedWeekday: weekday,
      newMultiplier: newVal,
      lockedWeekdays: _lockedWeekdays,
    );
    setState(() {
      _multipliers = rebalanced;
      _scheduleDirty = true;
    });
  }

  Future<void> _openGoalWeightEditor({
    required double trendWeightKg,
    required double? currentGoalWeightKg,
    required String unitSystem,
  }) async {
    HapticService.light();
    final bool? updated = await showMonoBottomSheet<bool>(
      context: context,
      title: 'Target Goal Weight',
      subtitle: 'Forecast arrival date & weekly trajectory',
      builder: (BuildContext sheetContext) {
        return _GoalWeightEditorSheet(
          trendWeightKg: trendWeightKg,
          currentGoalWeightKg: currentGoalWeightKg,
          unitSystem: unitSystem,
          goalType: _goalType,
          onSave: (double? newGoalKg) async {
            await ref.read(nutroActionsProvider).setGoalWeightKg(newGoalKg);
          },
        );
      },
    );
    if (updated == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Goal weight updated.')),
      );
    }
  }

  Future<void> _saveGoalAndPlan({
    required UserProfile? profile,
    required MacroTargets allocatedTargets,
  }) async {
    if (_isSavingPlan) return;
    setState(() => _isSavingPlan = true);
    HapticService.medium();

    try {
      final ProfileDao profileDao = ref.read(profileDaoProvider);
      final ExpenditureDao expenditureDao = ref.read(expenditureDaoProvider);

      await profileDao.upsertProfile(
        UserProfilesCompanion(
          goalType: Value(_goalType),
          targetWeeklyRatePct: Value(_signedRatePct),
          coachingMode: Value(_coachingMode),
          macroPreset: Value(_macroPreset),
          proteinPerKg: Value(_proteinPerKg.clamp(1.4, 2.8).toDouble()),
        ),
      );

      final DateTime now = DateTime.now();
      final DateTime today = DateTime(now.year, now.month, now.day);
      final DateTime weekStart = today.subtract(
        Duration(days: today.weekday - DateTime.monday),
      );
      final String weekStartKey = AppDatabase.formatDateKey(weekStart);

      await expenditureDao.saveWeeklyProgram(
        WeeklyProgramsCompanion(
          weekStartDateKey: Value(weekStartKey),
          baseCalories: Value(allocatedTargets.calories),
          proteinG: Value(allocatedTargets.proteinG),
          carbsG: Value(allocatedTargets.carbsG),
          fatG: Value(allocatedTargets.fatG),
          dayMultipliersJson: Value(encodeDayMultipliersJson(_multipliers)),
        ),
      );

      await ref.read(nutroActionsProvider).syncHomeWidget();

      if (!mounted) return;
      setState(() {
        _goalDirty = false;
        _scheduleDirty = false;
        _lastProfileSignature = null;
        _lastProgramSignature = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Plan recalculated: ${allocatedTargets.calories} kcal '
            '(P ${allocatedTargets.proteinG}g · C ${allocatedTargets.carbsG}g · F ${allocatedTargets.fatG}g)',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save strategy plan: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSavingPlan = false);
      }
    }
  }

  Future<void> _saveSevenDaySchedule({
    required WeeklyProgram? latestProgram,
    required MacroTargets fallbackTargets,
  }) async {
    if (_isSavingSchedule) return;
    setState(() => _isSavingSchedule = true);
    HapticService.medium();

    try {
      final ExpenditureDao expenditureDao = ref.read(expenditureDaoProvider);
      final DateTime now = DateTime.now();
      final DateTime today = DateTime(now.year, now.month, now.day);
      final DateTime weekStart = today.subtract(
        Duration(days: today.weekday - DateTime.monday),
      );
      final String weekStartKey = latestProgram?.weekStartDateKey ??
          AppDatabase.formatDateKey(weekStart);

      await expenditureDao.saveWeeklyProgram(
        WeeklyProgramsCompanion(
          id: latestProgram != null
              ? Value(latestProgram.id)
              : const Value.absent(),
          weekStartDateKey: Value(weekStartKey),
          baseCalories: Value(
            latestProgram?.baseCalories ?? fallbackTargets.calories,
          ),
          proteinG: Value(latestProgram?.proteinG ?? fallbackTargets.proteinG),
          carbsG: Value(latestProgram?.carbsG ?? fallbackTargets.carbsG),
          fatG: Value(latestProgram?.fatG ?? fallbackTargets.fatG),
          dayMultipliersJson: Value(encodeDayMultipliersJson(_multipliers)),
        ),
      );

      await ref.read(nutroActionsProvider).syncHomeWidget();

      if (!mounted) return;
      setState(() {
        _scheduleDirty = false;
        _lastProgramSignature = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('7-day collaborative calorie schedule saved.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save 7-day schedule: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSavingSchedule = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final UserProfile? profile = ref.watch(userProfileStreamProvider).valueOrNull;
    final WeeklyProgram? latestProgram =
        ref.watch(latestProgramStreamProvider).valueOrNull;
    final List<ExpenditureLog> expenditureLogs =
        ref.watch(expenditureLogsStreamProvider).valueOrNull ??
            const <ExpenditureLog>[];
    final ExpenditureLog? latestExpenditure =
        ref.watch(latestExpenditureLogProvider);
    final List<WeightLog> weightLogs =
        ref.watch(weightLogsStreamProvider).valueOrNull ?? const <WeightLog>[];
    final double trendWeightKg = ref.watch(latestTrendWeightKgProvider);

    _syncProfileIfClean(profile);
    _syncProgramIfClean(latestProgram);

    final String unitSystem = profile?.unitSystem ?? 'metric';
    final double activeTdee = latestExpenditure?.expenditureKcal ??
        (profile != null
            ? TdeeEngine.calculateColdStartTdee(
                weightKg: trendWeightKg,
                heightCm: profile.heightCm,
                age: profile.age,
                sex: profile.sex,
                activityMultiplier: profile.activityMultiplier,
              )
            : 2250.0);
    final double confidenceScore =
        (latestExpenditure?.confidenceScore ?? 0.35).clamp(0.0, 1.0).toDouble();

    ExpenditureLog? lastCheckIn;
    for (final ExpenditureLog log in expenditureLogs) {
      if (log.isCheckIn) {
        lastCheckIn = log;
        break;
      }
    }

    final List<WeightPoint> weightPoints = weightLogs
        .map(
          (WeightLog row) => WeightPoint(
            date: AppDatabase.parseDateKey(row.dateKey),
            rawWeightKg: row.rawWeightKg,
            trendWeightKg: row.trendWeightKg,
          ),
        )
        .toList();
    final double weeklyVelocityKg =
        TdeeEngine.calculateWeeklyVelocityKg(weightPoints);

    final MacroTargets liveAllocatedTargets = MacroAllocator.allocate(
      tdeeKcal: activeTdee,
      trendWeightKg: trendWeightKg,
      sex: profile?.sex ?? 'male',
      age: profile?.age,
      goalType: _goalType,
      targetWeeklyRatePct: _signedRatePct,
      macroPreset: _macroPreset,
      proteinPerKg: _proteinPerKg,
    );

    final MacroTargets baseShifterTargets = (latestProgram != null && !_goalDirty)
        ? MacroTargets(
            calories: latestProgram.baseCalories,
            proteinG: latestProgram.proteinG,
            carbsG: latestProgram.carbsG,
            fatG: latestProgram.fatG,
            dailyCaloricDelta: latestProgram.baseCalories - activeTdee,
            floorApplied: false,
          )
        : liveAllocatedTargets;

    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime weekAgo = today.subtract(const Duration(days: 6));
    final ({String start, String end}) sevenDayRange = (
      start: AppDatabase.formatDateKey(weekAgo),
      end: AppDatabase.formatDateKey(today),
    );
    final List<FoodLog> weekFoodLogs =
        ref.watch(_strategyFoodLogsRangeProvider(sevenDayRange)).valueOrNull ??
            const <FoodLog>[];
    final List<StepLog> weekStepLogs =
        ref.watch(_strategyStepLogsRangeProvider(sevenDayRange)).valueOrNull ??
            const <StepLog>[];

    return Scaffold(
      backgroundColor: mono.canvas,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: mono.emphasis,
          backgroundColor: mono.elevated,
          onRefresh: () async {
            HapticService.light();
            await ref.read(nutroActionsProvider).refreshExpenditure();
          },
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
                      StudioPageHeader(
                        eyebrow: 'COACHING',
                        title: 'Strategy',
                        icon: FontAwesomeIcons.compass,
                        accentColor: mono.accentExpenditure,
                        actions: <Widget>[
                          StudioActionPill(
                            label: 'Check-In',
                            icon: FontAwesomeIcons.wandMagicSparkles,
                            accentColor: mono.accentExpenditure,
                            onTap: () => showWeeklyCheckInSheet(context, ref),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      _buildWeeklyCheckInHeroCard(
                        context: context,
                        mono: mono,
                        activeTdee: activeTdee,
                        confidenceScore: confidenceScore,
                        lastCheckIn: lastCheckIn,
                        weeklyVelocityKg: weeklyVelocityKg,
                        unitSystem: unitSystem,
                      ),
                      const SizedBox(height: 18),

                      const StudioSectionHeader(
                        title: 'Weekly Coaching Scorecard',
                        icon: FontAwesomeIcons.clipboardCheck,
                      ),
                      const SizedBox(height: 10),
                      _buildWeeklyScorecardCard(
                        mono: mono,
                        profile: profile,
                        startDate: weekAgo,
                        endDate: today,
                        foodLogs: weekFoodLogs,
                        stepLogs: weekStepLogs,
                        weightLogsDesc: weightLogs,
                        targetCalories: baseShifterTargets.calories,
                        unitSystem: unitSystem,
                      ),
                      const SizedBox(height: 18),

                      const StudioSectionHeader(
                        title: 'Goal Forecaster',
                        icon: FontAwesomeIcons.flagCheckered,
                      ),
                      const SizedBox(height: 10),
                      _buildGoalForecasterCard(
                        mono: mono,
                        profile: profile,
                        trendWeightKg: trendWeightKg,
                        unitSystem: unitSystem,
                        today: today,
                      ),
                      const SizedBox(height: 18),

                      const StudioSectionHeader(
                        title: 'Program Configuration',
                        icon: FontAwesomeIcons.bullseye,
                      ),
                      const SizedBox(height: 10),
                      _buildGoalAndCoachingCard(
                        context: context,
                        mono: mono,
                        profile: profile,
                        trendWeightKg: trendWeightKg,
                        unitSystem: unitSystem,
                        previewTargets: liveAllocatedTargets,
                      ),
                      const SizedBox(height: 18),

                      const StudioSectionHeader(
                        title: 'Collaborative 7-Day Budget',
                        icon: FontAwesomeIcons.sliders,
                      ),
                      const SizedBox(height: 10),
                      _buildCollaborativeShifterCard(
                        context: context,
                        mono: mono,
                        latestProgram: latestProgram,
                        baseTargets: baseShifterTargets,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 1. Weekly Check-In Hero Card
  // ---------------------------------------------------------------------------

  Widget _buildWeeklyCheckInHeroCard({
    required BuildContext context,
    required MonoPalette mono,
    required double activeTdee,
    required double confidenceScore,
    required ExpenditureLog? lastCheckIn,
    required double weeklyVelocityKg,
    required String unitSystem,
  }) {
    final Color expAccent =
        mono.studioColors ? mono.accentExpenditure : mono.emphasis;
    final Color velAccent =
        mono.studioColors ? mono.accentWeightTrend : mono.primary;
    final int confidencePct = (confidenceScore * 100).round();
    final String lastCheckInLabel = lastCheckIn != null
        ? 'Last check-in · ${DateFormat('MMM d').format(AppDatabase.parseDateKey(lastCheckIn.dateKey))}'
        : 'Initial baseline · Ready for check-in';
    final double velDisplay =
        UnitFormatter.displayWeight(weeklyVelocityKg, unitSystem);
    final String weightUnit = UnitFormatter.weightUnit(unitSystem);

    return MonoCard(
      elevated: true,
      accentColor: mono.accentExpenditure,
      borderColor: mono.studioColors
          ? mono.accentExpenditure.withValues(alpha: 0.30)
          : mono.emphasis.withValues(alpha: 0.25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              FaBadge(
                icon: FontAwesomeIcons.chessKnight,
                size: 42,
                iconSize: 17,
                accentColor: mono.accentExpenditure,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Weekly Adaptive Check-In',
                      style: AppTypography.title(mono.emphasis),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      lastCheckInLabel,
                      style: AppTypography.caption(mono.secondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: mono.studioColors
                      ? expAccent.withValues(alpha: 0.14)
                      : mono.card,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: mono.studioColors
                        ? expAccent.withValues(alpha: 0.35)
                        : mono.border,
                    width: mono.borderWidth,
                  ),
                ),
                child: Text(
                  '$confidencePct% CONF',
                  style: AppTypography.microLabel(
                    mono.studioColors ? expAccent : mono.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'ADAPTIVE TDEE',
                      style: AppTypography.microLabel(mono.secondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          RollingNumber(
                            value: activeTdee,
                            style: AppTypography.displayHero(expAccent),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'kcal/d',
                            style: AppTypography.subtitle(mono.secondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      'TREND VELOCITY',
                      style: AppTypography.microLabel(mono.secondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        '${velDisplay > 0 ? '+' : ''}${velDisplay.toStringAsFixed(2)} $weightUnit/wk',
                        style: AppTypography.monoNumber(
                          velAccent,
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
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: confidenceScore,
              minHeight: 5,
              backgroundColor: mono.border,
              valueColor: AlwaysStoppedAnimation<Color>(expAccent),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: () => showWeeklyCheckInSheet(context, ref),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    FaIcon(
                      FontAwesomeIcons.wandMagicSparkles,
                      size: 14,
                      color: mono.onEmphasis,
                    ),
                    const SizedBox(width: 10),
                    const Text('Run Weekly Check-In'),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 2. Weekly Coaching Scorecard Card
  // ---------------------------------------------------------------------------

  Widget _buildWeeklyScorecardCard({
    required MonoPalette mono,
    required UserProfile? profile,
    required DateTime startDate,
    required DateTime endDate,
    required List<FoodLog> foodLogs,
    required List<StepLog> stepLogs,
    required List<WeightLog> weightLogsDesc,
    required int targetCalories,
    required String unitSystem,
  }) {
    final NumberFormat intFmt = NumberFormat('#,##0', 'en_US');
    final String weightUnit = UnitFormatter.weightUnit(unitSystem);

    final Map<String, double> kcalByDate = <String, double>{};
    for (final FoodLog log in foodLogs) {
      kcalByDate[log.dateKey] = (kcalByDate[log.dateKey] ?? 0.0) + log.calories;
    }
    final int loggedDays = kcalByDate.length.clamp(0, 7);
    final double totalKcal =
        kcalByDate.values.fold<double>(0.0, (double s, double v) => s + v);
    final int avgKcal = loggedDays > 0 ? (totalKcal / loggedDays).round() : 0;
    final int calDelta = avgKcal - targetCalories;

    int totalSteps = 0;
    int stepDays = 0;
    for (final StepLog log in stepLogs) {
      final int daySteps = log.sensorSteps + log.manualSteps;
      if (daySteps > 0) {
        totalSteps += daySteps;
        stepDays++;
      }
    }
    final int avgSteps = stepDays > 0 ? (totalSteps / stepDays).round() : 0;
    final int stepGoal = math.max(1000, profile?.dailyStepGoal ?? 10000);

    final double? trend7dShiftKg = _compute7DayTrendDeltaKg(weightLogsDesc);
    final double? trend7dShiftDisp = trend7dShiftKg != null
        ? UnitFormatter.displayWeight(trend7dShiftKg, unitSystem)
        : null;

    final String dateSpan =
        '${DateFormat('MMM d').format(startDate)} – ${DateFormat('MMM d').format(endDate)}';

    final Color foodAccent =
        mono.studioColors ? mono.accentHabitFood : mono.emphasis;
    final Color calAccent =
        mono.studioColors ? mono.accentEnergyBalance : mono.primary;
    final Color stepsAccent =
        mono.studioColors ? mono.accentSteps : mono.primary;
    final Color trendAccent =
        mono.studioColors ? mono.accentWeightTrend : mono.emphasis;

    return MonoCard(
      accentColor: mono.accentEnergyBalance,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              FaBadge(
                icon: FontAwesomeIcons.clipboardCheck,
                size: 38,
                iconSize: 15,
                accentColor: mono.accentEnergyBalance,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '7-Day Adherence & Output',
                      style: AppTypography.title(mono.emphasis),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      dateSpan,
                      style: AppTypography.caption(mono.secondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: mono.elevated,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: mono.border,
                    width: mono.borderWidth,
                  ),
                ),
                child: Text(
                  '7D ROLLUP',
                  style: AppTypography.microLabel(mono.secondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: _ScorecardMetricTile(
                  label: 'LOGGED DAYS',
                  value: '$loggedDays / 7',
                  subtext: '${((loggedDays / 7.0) * 100).round()}% intake adherence',
                  accentColor: foodAccent,
                  mono: mono,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ScorecardMetricTile(
                  label: '7D AVG CALORIES',
                  value: loggedDays > 0
                      ? '${intFmt.format(avgKcal)} kcal'
                      : '-- kcal',
                  subtext: loggedDays > 0
                      ? '${calDelta >= 0 ? '+' : ''}$calDelta vs ${intFmt.format(targetCalories)}'
                      : 'Target ${intFmt.format(targetCalories)} kcal',
                  accentColor: calAccent,
                  mono: mono,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: _ScorecardMetricTile(
                  label: 'AVG DAILY STEPS',
                  value: stepDays > 0 ? intFmt.format(avgSteps) : '--',
                  subtext: stepDays > 0
                      ? '${((avgSteps / stepGoal) * 100).round()}% of ${intFmt.format(stepGoal)}'
                      : 'Goal ${intFmt.format(stepGoal)} / day',
                  accentColor: stepsAccent,
                  mono: mono,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ScorecardMetricTile(
                  label: '7D TREND SHIFT',
                  value: trend7dShiftDisp != null
                      ? '${trend7dShiftDisp > 0 ? '+' : ''}${trend7dShiftDisp.toStringAsFixed(2)} $weightUnit'
                      : '-- $weightUnit',
                  subtext: trend7dShiftDisp != null
                      ? 'EWMA trend delta'
                      : 'Log 2+ weigh-ins',
                  accentColor: trendAccent,
                  mono: mono,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static double? _compute7DayTrendDeltaKg(List<WeightLog> logsDesc) {
    if (logsDesc.length < 2) return null;
    final WeightLog latest = logsDesc.first;
    final DateTime latestDate = AppDatabase.parseDateKey(latest.dateKey);
    final DateTime targetDate = latestDate.subtract(const Duration(days: 7));

    WeightLog? closest;
    int bestDist = 1 << 30;
    for (int i = 1; i < logsDesc.length; i++) {
      final WeightLog candidate = logsDesc[i];
      final DateTime cDate = AppDatabase.parseDateKey(candidate.dateKey);
      final int daysDiff = latestDate.difference(cDate).inDays;
      if (daysDiff < 2 || daysDiff > 14) continue;
      final int dist = (cDate.difference(targetDate).inDays).abs();
      if (dist < bestDist) {
        bestDist = dist;
        closest = candidate;
      }
    }
    if (closest == null) return null;
    return latest.trendWeightKg - closest.trendWeightKg;
  }

  // ---------------------------------------------------------------------------
  // 3. MacroFactor Goal Weight & Projected Arrival Forecaster Card
  // ---------------------------------------------------------------------------

  Widget _buildGoalForecasterCard({
    required MonoPalette mono,
    required UserProfile? profile,
    required double trendWeightKg,
    required String unitSystem,
    required DateTime today,
  }) {
    final double? goalWeightKg = profile?.goalWeightKg;
    final String weightUnit = UnitFormatter.weightUnit(unitSystem);
    final Color trendAccent =
        mono.studioColors ? mono.accentWeightTrend : mono.emphasis;

    final GoalTrajectoryProjection? projection = goalWeightKg != null
        ? TdeeEngine.estimateGoalTrajectory(
            currentTrendKg: trendWeightKg,
            goalWeightKg: goalWeightKg,
            weeklyRatePct:
                _goalType == 'maintain' ? 0.0 : _weeklyRateMagnitudePct,
            goalType: _goalType,
            asOfDate: today,
          )
        : null;

    return MonoCard(
      accentColor: mono.accentWeightTrend,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              FaBadge(
                icon: FontAwesomeIcons.flagCheckered,
                size: 38,
                iconSize: 15,
                accentColor: mono.accentWeightTrend,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Goal Weight & Arrival',
                      style: AppTypography.title(mono.emphasis),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'EWMA trend trajectory projection',
                      style: AppTypography.caption(mono.secondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StudioActionPill(
                label: goalWeightKg != null ? 'Edit Goal' : 'Set Goal',
                icon: FontAwesomeIcons.penToSquare,
                accentColor: mono.accentWeightTrend,
                onTap: () => _openGoalWeightEditor(
                  trendWeightKg: trendWeightKg,
                  currentGoalWeightKg: goalWeightKg,
                  unitSystem: unitSystem,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: mono.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: mono.border,
                      width: mono.borderWidth,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'CURRENT TREND',
                        style: AppTypography.microLabel(mono.secondary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          UnitFormatter.formatWeight(trendWeightKg, unitSystem),
                          style: AppTypography.monoNumber(
                            mono.primary,
                            size: 18,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '10d smoothed',
                        style: AppTypography.caption(mono.muted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: () => _openGoalWeightEditor(
                      trendWeightKg: trendWeightKg,
                      currentGoalWeightKg: goalWeightKg,
                      unitSystem: unitSystem,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: mono.elevated,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: goalWeightKg != null
                              ? trendAccent.withValues(alpha: 0.45)
                              : mono.border,
                          width: mono.borderWidth,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'GOAL WEIGHT',
                            style: AppTypography.microLabel(
                              goalWeightKg != null
                                  ? trendAccent
                                  : mono.secondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              goalWeightKg != null
                                  ? UnitFormatter.formatWeight(
                                      goalWeightKg,
                                      unitSystem,
                                    )
                                  : 'Not set',
                              style: AppTypography.monoNumber(
                                goalWeightKg != null
                                    ? trendAccent
                                    : mono.secondary,
                                size: 18,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            goalWeightKg != null
                                ? 'Tap to adjust'
                                : 'Tap to set target',
                            style: AppTypography.caption(mono.muted),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (projection == null) ...<Widget>[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: mono.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: mono.border,
                  width: mono.borderWidth,
                ),
              ),
              child: Row(
                children: <Widget>[
                  FaIcon(
                    FontAwesomeIcons.chartLine,
                    size: 14,
                    color: trendAccent,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Set a Goal Weight to forecast your arrival date and visualize your weight trajectory.',
                      style: AppTypography.caption(mono.secondary),
                    ),
                  ),
                ],
              ),
            ),
          ] else if (projection.isAchieved) ...<Widget>[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (mono.studioColors ? mono.accentCarbs : mono.emphasis)
                    .withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: (mono.studioColors ? mono.accentCarbs : mono.emphasis)
                      .withValues(alpha: 0.35),
                  width: mono.borderWidth,
                ),
              ),
              child: Row(
                children: <Widget>[
                  FaIcon(
                    FontAwesomeIcons.circleCheck,
                    size: 15,
                    color:
                        mono.studioColors ? mono.accentCarbs : mono.emphasis,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Goal Weight Reached — current trend is within ±${UnitFormatter.formatWeight(0.25, unitSystem)} of your target.',
                      style: AppTypography.caption(mono.primary),
                    ),
                  ),
                ],
              ),
            ),
          ] else if (!projection.isAlignedWithGoal) ...<Widget>[
            const SizedBox(height: 12),
            _buildMisalignmentBanner(
              mono: mono,
              projection: projection,
              unitSystem: unitSystem,
              weightUnit: weightUnit,
            ),
          ] else ...<Widget>[
            const SizedBox(height: 14),
            _buildProjectionSummaryAndChart(
              mono: mono,
              projection: projection,
              unitSystem: unitSystem,
              weightUnit: weightUnit,
              trendAccent: trendAccent,
              today: today,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMisalignmentBanner({
    required MonoPalette mono,
    required GoalTrajectoryProjection projection,
    required String unitSystem,
    required String weightUnit,
  }) {
    final double deltaDisp =
        UnitFormatter.displayWeight(projection.remainingDeltaKg, unitSystem);
    final Color warnColor =
        mono.studioColors ? mono.accentFat : mono.emphasis;

    final String message;
    if (_goalType == 'maintain') {
      message =
          'Goal Phase is Maintain while Goal Weight differs by '
          '${deltaDisp > 0 ? '+' : ''}${deltaDisp.toStringAsFixed(1)} $weightUnit. '
          'Switch to Lose or Gain to forecast an arrival date.';
    } else if (_goalType == 'lose' && projection.remainingDeltaKg > 0) {
      message =
          'Goal Weight is ${deltaDisp.abs().toStringAsFixed(1)} $weightUnit above '
          'Current Trend while Goal Phase is Lose. Switch to Gain/Reverse or lower Goal Weight.';
    } else if ((_goalType == 'gain' || _goalType == 'reverse') &&
        projection.remainingDeltaKg < 0) {
      message =
          'Goal Weight is ${deltaDisp.abs().toStringAsFixed(1)} $weightUnit below '
          'Current Trend while Goal Phase is ${_goalType == 'gain' ? 'Gain' : 'Reverse'}. '
          'Switch to Lose or raise Goal Weight.';
    } else {
      message =
          'Increase your weekly target rate above 0% to project an arrival date.';
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: warnColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: warnColor.withValues(alpha: 0.35),
          width: mono.borderWidth,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: FaIcon(
              FontAwesomeIcons.triangleExclamation,
              size: 14,
              color: warnColor,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: AppTypography.caption(mono.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectionSummaryAndChart({
    required MonoPalette mono,
    required GoalTrajectoryProjection projection,
    required String unitSystem,
    required String weightUnit,
    required Color trendAccent,
    required DateTime today,
  }) {
    final String arrivalText =
        DateFormat('MMM d, yyyy').format(projection.estimatedArrivalDate);
    final double weeks = projection.estimatedDays / 7.0;
    final double remainingDisp =
        UnitFormatter.displayWeight(projection.remainingDeltaKg, unitSystem);
    final double weeklyRateDisp =
        UnitFormatter.displayWeight(projection.weeklyRateKg, unitSystem);

    final double startDisp =
        UnitFormatter.displayWeight(projection.currentTrendKg, unitSystem);
    final double goalDisp =
        UnitFormatter.displayWeight(projection.goalWeightKg, unitSystem);
    final int totalDays = math.max(1, projection.estimatedDays);
    const int segments = 10;
    final List<FlSpot> trajectorySpots = <FlSpot>[
      for (int i = 0; i <= segments; i++)
        FlSpot(
          (totalDays * i) / segments,
          startDisp + ((goalDisp - startDisp) * i) / segments,
        ),
    ];

    final double rawMinY = math.min(startDisp, goalDisp);
    final double rawMaxY = math.max(startDisp, goalDisp);
    final double padY = math.max(0.5, (rawMaxY - rawMinY) * 0.22);
    final double chartMinY = rawMinY - padY;
    final double chartMaxY = rawMaxY + padY;
    final double spanY = math.max(0.5, chartMaxY - chartMinY);
    final double yInterval = math.max(0.2, spanY / 4.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: mono.elevated,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: trendAccent.withValues(alpha: 0.30),
              width: mono.borderWidth,
            ),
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
                          'ESTIMATED ARRIVAL',
                          style: AppTypography.microLabel(mono.secondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            arrivalText,
                            style: AppTypography.monoNumber(
                              trendAccent,
                              size: 17,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Text(
                          'TIME HORIZON',
                          style: AppTypography.microLabel(mono.secondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            '~${projection.estimatedDays}d / ${weeks.toStringAsFixed(1)} wks',
                            style: AppTypography.monoNumber(
                              mono.primary,
                              size: 13,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Divider(
                height: 1,
                thickness: mono.borderWidth,
                color: mono.border,
              ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Remaining: ${remainingDisp > 0 ? '+' : ''}${remainingDisp.toStringAsFixed(1)} $weightUnit',
                      style: AppTypography.caption(mono.secondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Rate: ${weeklyRateDisp > 0 ? '+' : ''}${weeklyRateDisp.toStringAsFixed(2)} $weightUnit/wk',
                      style: AppTypography.monoNumber(
                        mono.primary,
                        size: 11.5,
                        weight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 165,
          child: LineChart(
            LineChartData(
              minX: 0,
              maxX: totalDays.toDouble(),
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
                    y: goalDisp,
                    color: trendAccent.withValues(alpha: 0.70),
                    strokeWidth: 1.4,
                    dashArray: <int>[6, 4],
                    label: HorizontalLineLabel(
                      show: true,
                      alignment: Alignment.topRight,
                      padding: const EdgeInsets.only(right: 4, bottom: 2),
                      style: AppTypography.microLabel(trendAccent).copyWith(
                        fontSize: 9,
                      ),
                      labelResolver: (HorizontalLine _) =>
                          'GOAL ${goalDisp.toStringAsFixed(1)} $weightUnit',
                    ),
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
                      if ((value - meta.min).abs() < 0.01 ||
                          (value - meta.max).abs() < 0.01) {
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
                    reservedSize: 22,
                    interval: math.max(1.0, totalDays / 2.0),
                    getTitlesWidget: (double value, TitleMeta meta) {
                      final int dayOffset = value.round();
                      String label;
                      if (dayOffset <= 0) {
                        label = 'Today';
                      } else if ((dayOffset - totalDays).abs() <=
                          math.max(1, (totalDays * 0.1).round())) {
                        label = DateFormat('MMM d')
                            .format(projection.estimatedArrivalDate);
                      } else {
                        label = DateFormat('MMM d')
                            .format(today.add(Duration(days: dayOffset)));
                      }
                      return SideTitleWidget(
                        axisSide: meta.axisSide,
                        space: 5,
                        child: Text(
                          label,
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
                  spots: trajectorySpots,
                  isCurved: false,
                  color: trendAccent,
                  barWidth: 2.5,
                  isStrokeCapRound: true,
                  dashArray: <int>[7, 4],
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        trendAccent.withValues(alpha: 0.18),
                        trendAccent.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                  dotData: FlDotData(
                    show: true,
                    checkToShowDot: (FlSpot spot, LineChartBarData _) {
                      return spot.x == 0 || spot.x >= totalDays;
                    },
                    getDotPainter: (
                      FlSpot spot,
                      double percent,
                      LineChartBarData bar,
                      int index,
                    ) {
                      return FlDotCirclePainter(
                        radius: 4.0,
                        color: mono.emphasis,
                        strokeWidth: 2.0,
                        strokeColor: trendAccent,
                      );
                    },
                  ),
                ),
              ],
              lineTouchData: LineTouchData(
                handleBuiltInTouches: true,
                touchTooltipData: LineTouchTooltipData(
                  getTooltipColor: (LineBarSpot _) => mono.elevated,
                  tooltipBorder: BorderSide(
                    color: mono.border,
                    width: mono.borderWidth,
                  ),
                  tooltipRoundedRadius: 10,
                  getTooltipItems: (List<LineBarSpot> touchedSpots) {
                    return touchedSpots.map((LineBarSpot spot) {
                      final DateTime dt =
                          today.add(Duration(days: spot.x.round()));
                      return LineTooltipItem(
                        '${DateFormat('MMM d, yyyy').format(dt)}\n'
                        '${spot.y.toStringAsFixed(1)} $weightUnit',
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
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 4. Active Goal & Coaching Mode Card
  // ---------------------------------------------------------------------------

  Widget _buildGoalAndCoachingCard({
    required BuildContext context,
    required MonoPalette mono,
    required UserProfile? profile,
    required double trendWeightKg,
    required String unitSystem,
    required MacroTargets previewTargets,
  }) {
    final NumberFormat intFmt = NumberFormat('#,##0', 'en_US');
    final double projectedWeeklyKg =
        (previewTargets.dailyCaloricDelta * 7.0) / TdeeEngine.kcalPerKgTissue;
    final double projectedWeeklyDisplay =
        UnitFormatter.displayWeight(projectedWeeklyKg, unitSystem);
    final String weightUnit = UnitFormatter.weightUnit(unitSystem);
    final double proteinPerLb = _proteinPerKg / UnitFormatter.kgToLb;
    final double minProtein = _macroPreset == 'high_protein' ? 2.4 : 1.4;
    final int dailyDeltaKcal = previewTargets.dailyCaloricDelta.round();

    return MonoCard(
      accentColor: mono.accentProtein,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              FaBadge(
                icon: FontAwesomeIcons.bullseye,
                size: 38,
                iconSize: 15,
                accentColor: mono.accentProtein,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Active Goal & Coaching Mode',
                      style: AppTypography.title(mono.emphasis),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Configure phase, coaching style, and protein anchor',
                      style: AppTypography.caption(mono.secondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (_goalDirty) ...<Widget>[
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: mono.emphasis,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'EDITED',
                    style: AppTypography.microLabel(mono.onEmphasis),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),

          // Goal Chips
          Text('METABOLIC GOAL', style: AppTypography.microLabel(mono.secondary)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const <_StrategyChipItem>[
              _StrategyChipItem(
                id: 'lose',
                label: 'Lose',
                icon: FontAwesomeIcons.arrowTrendDown,
              ),
              _StrategyChipItem(
                id: 'maintain',
                label: 'Maintain',
                icon: FontAwesomeIcons.scaleBalanced,
              ),
              _StrategyChipItem(
                id: 'gain',
                label: 'Gain',
                icon: FontAwesomeIcons.arrowTrendUp,
              ),
              _StrategyChipItem(
                id: 'reverse',
                label: 'Reverse',
                icon: FontAwesomeIcons.arrowsRotate,
              ),
            ].map((_StrategyChipItem item) {
              final bool selected = _goalType == item.id;
              return ChoiceChip(
                label: Text(item.label),
                selected: selected,
                showCheckmark: false,
                avatar: FaIcon(
                  item.icon,
                  size: 12,
                  color: selected ? mono.onEmphasis : mono.secondary,
                ),
                onSelected: (_) => _selectGoal(item.id),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),

          // Weekly Rate Slider + Recommended Guardrail Zones
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: mono.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: mono.border, width: mono.borderWidth),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'TARGET WEEKLY RATE',
                        style: AppTypography.microLabel(mono.secondary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          _goalType == 'maintain'
                              ? '0.00% BW/wk'
                              : '${_goalType == 'lose' ? '-' : '+'}${_weeklyRateMagnitudePct.toStringAsFixed(2)}% BW/wk',
                          style: AppTypography.monoNumber(
                            mono.emphasis,
                            size: 14,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (_goalType != 'maintain') ...<Widget>[
                  _buildWeeklyRateSlider(),
                  _buildGoalRateZonesIndicator(mono),
                  const SizedBox(height: 8),
                ] else ...<Widget>[
                  const SizedBox(height: 6),
                  Text(
                    'Holding calories aligned with adaptive expenditure.',
                    style: AppTypography.caption(mono.secondary),
                  ),
                ],
                const SizedBox(height: 4),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Est. ${projectedWeeklyDisplay > 0 ? '+' : ''}${projectedWeeklyDisplay.toStringAsFixed(2)} $weightUnit/wk',
                        style: AppTypography.caption(mono.secondary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          '${dailyDeltaKcal > 0 ? '+' : ''}$dailyDeltaKcal kcal/day',
                          style: AppTypography.monoNumber(
                            mono.secondary,
                            size: 11.5,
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
          const SizedBox(height: 14),

          // Coaching Mode Chips
          Text('COACHING MODE', style: AppTypography.microLabel(mono.secondary)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const <_StrategyChipItem>[
              _StrategyChipItem(
                id: 'coached',
                label: 'Coached',
                icon: FontAwesomeIcons.wandMagicSparkles,
              ),
              _StrategyChipItem(
                id: 'collaborative',
                label: 'Collaborative',
                icon: FontAwesomeIcons.sliders,
              ),
              _StrategyChipItem(
                id: 'manual',
                label: 'Manual',
                icon: FontAwesomeIcons.compassDrafting,
              ),
            ].map((_StrategyChipItem item) {
              final bool selected = _coachingMode == item.id;
              return ChoiceChip(
                label: Text(item.label),
                selected: selected,
                showCheckmark: false,
                avatar: FaIcon(
                  item.icon,
                  size: 12,
                  color: selected ? mono.onEmphasis : mono.secondary,
                ),
                onSelected: (_) => _selectCoachingMode(item.id),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),

          // Macro Preset Chips
          Text('MACRO PRESET', style: AppTypography.microLabel(mono.secondary)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const <_StrategyChipItem>[
              _StrategyChipItem(
                id: 'balanced',
                label: 'Balanced',
                icon: FontAwesomeIcons.scaleBalanced,
              ),
              _StrategyChipItem(
                id: 'high_protein',
                label: 'High Protein',
                icon: FontAwesomeIcons.dumbbell,
              ),
              _StrategyChipItem(
                id: 'low_carb',
                label: 'Low Carb',
                icon: FontAwesomeIcons.fire,
              ),
              _StrategyChipItem(
                id: 'low_fat',
                label: 'Low Fat',
                icon: FontAwesomeIcons.bolt,
              ),
              _StrategyChipItem(
                id: 'keto',
                label: 'Keto',
                icon: FontAwesomeIcons.flask,
              ),
            ].map((_StrategyChipItem item) {
              final bool selected = _macroPreset == item.id;
              return ChoiceChip(
                label: Text(item.label),
                selected: selected,
                showCheckmark: false,
                avatar: FaIcon(
                  item.icon,
                  size: 12,
                  color: selected ? mono.onEmphasis : mono.secondary,
                ),
                onSelected: (_) => _selectMacroPreset(item.id),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),

          // Protein g/kg Slider
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: mono.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: mono.border, width: mono.borderWidth),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'PROTEIN TARGET',
                        style: AppTypography.microLabel(mono.secondary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          '${_proteinPerKg.toStringAsFixed(2)} g/kg · ${proteinPerLb.toStringAsFixed(2)} g/lb',
                          style: AppTypography.monoNumber(
                            mono.studioColors
                                ? mono.accentProtein
                                : mono.emphasis,
                            size: 13,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _proteinPerKg.clamp(minProtein, 2.8),
                  min: 1.4,
                  max: 2.8,
                  divisions: 28,
                  onChanged: (double v) {
                    final double snapped = (v * 20).round() / 20.0;
                    setState(() {
                      _proteinPerKg = snapped.clamp(minProtein, 2.8).toDouble();
                      _goalDirty = true;
                    });
                  },
                ),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Trend weight: ${UnitFormatter.formatWeight(trendWeightKg, unitSystem)}',
                        style: AppTypography.caption(mono.muted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          '${previewTargets.proteinG}g / day',
                          style: AppTypography.monoNumber(
                            mono.studioColors
                                ? mono.accentProtein
                                : mono.secondary,
                            size: 12,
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
          const SizedBox(height: 14),

          // Live Target Preview Strip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: mono.elevated,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: mono.border, width: mono.borderWidth),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'PLAN TARGET',
                        style: AppTypography.microLabel(mono.secondary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${intFmt.format(previewTargets.calories)} kcal',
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
                const SizedBox(width: 8),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        _MacroInlinePill(
                          prefix: 'P',
                          grams: previewTargets.proteinG,
                          color: mono.studioColors
                              ? mono.accentProtein
                              : mono.primary,
                        ),
                        const SizedBox(width: 6),
                        _MacroInlinePill(
                          prefix: 'C',
                          grams: previewTargets.carbsG,
                          color: mono.studioColors
                              ? mono.accentCarbs
                              : mono.primary,
                        ),
                        const SizedBox(width: 6),
                        _MacroInlinePill(
                          prefix: 'F',
                          grams: previewTargets.fatG,
                          color: mono.studioColors
                              ? mono.accentFat
                              : mono.primary,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Recalculate & Save Plan Button
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: _isSavingPlan
                  ? null
                  : () => _saveGoalAndPlan(
                        profile: profile,
                        allocatedTargets: previewTargets,
                      ),
              child: _isSavingPlan
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: mono.onEmphasis,
                      ),
                    )
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          FaIcon(
                            FontAwesomeIcons.calculator,
                            size: 14,
                            color: mono.onEmphasis,
                          ),
                          const SizedBox(width: 10),
                          const Text('Recalculate & Save Plan'),
                        ],
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalRateZonesIndicator(MonoPalette mono) {
    final double rate = _weeklyRateMagnitudePct;
    final int activeIdx;
    final String zoneContext;

    if (_goalType == 'lose') {
      if (rate <= 0.35) {
        activeIdx = 0;
        zoneContext =
            '0.1–0.3% BW/wk · Minimal hunger & lean-mass risk; steady, sustainable fat loss.';
      } else if (rate <= 0.85) {
        activeIdx = 1;
        zoneContext =
            '0.4–0.85% BW/wk · Optimal fat-loss pace balancing mobilization & muscle retention.';
      } else {
        activeIdx = 2;
        zoneContext =
            '>0.9% BW/wk · Aggressive guardrail: elevated lean-mass & recovery fatigue risk.';
      }
    } else if (_goalType == 'gain') {
      if (rate < 0.15) {
        activeIdx = 0;
        zoneContext =
            '<0.15% BW/wk · Ultra-lean surplus minimizing fat gain; slower scale trend.';
      } else if (rate <= 0.40) {
        activeIdx = 1;
        zoneContext =
            '0.15–0.4% BW/wk · Recommended hypertrophy surplus limiting excess fat gain.';
      } else {
        activeIdx = 2;
        zoneContext =
            '>0.4% BW/wk · Aggressive surplus: higher share of gain may be adipose tissue.';
      }
    } else {
      if (rate <= 0.10) {
        activeIdx = 0;
        zoneContext =
            '≤0.10% BW/wk · Gradual post-diet calorie restoration to stabilize expenditure.';
      } else if (rate <= 0.20) {
        activeIdx = 1;
        zoneContext =
            '0.11–0.20% BW/wk · Recommended reverse pace rebuilding TDEE cleanly.';
      } else {
        activeIdx = 2;
        zoneContext =
            '>0.20% BW/wk · Rapid surplus restoration; expect quicker glycogen & water rebound.';
      }
    }

    final List<({String label, Color color})> zones =
        <({String label, Color color})>[
      (
        label: 'Conservative',
        color: mono.studioColors ? mono.accentCarbs : mono.emphasis,
      ),
      (
        label: 'Recommended',
        color: mono.studioColors ? mono.accentEnergyBalance : mono.emphasis,
      ),
      (
        label: 'Aggressive',
        color: mono.studioColors ? mono.accentExpenditure : mono.emphasis,
      ),
    ];

    final Color activeColor = zones[activeIdx].color;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            for (int i = 0; i < zones.length; i++) ...<Widget>[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: i == activeIdx
                        ? zones[i].color.withValues(alpha: 0.16)
                        : mono.card,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: i == activeIdx
                          ? zones[i].color.withValues(alpha: 0.65)
                          : mono.border,
                      width: mono.borderWidth,
                    ),
                  ),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        zones[i].label,
                        maxLines: 1,
                        style: AppTypography.microLabel(
                          i == activeIdx ? zones[i].color : mono.muted,
                        ).copyWith(fontSize: 9.5, letterSpacing: 0.5),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 6),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: activeColor,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                zoneContext,
                style: AppTypography.caption(mono.secondary),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWeeklyRateSlider() {
    final double minRate;
    final double maxRate;
    final int divisions;

    switch (_goalType) {
      case 'lose':
        minRate = 0.25;
        maxRate = 1.25;
        divisions = 20;
        break;
      case 'gain':
        minRate = 0.10;
        maxRate = 0.50;
        divisions = 16;
        break;
      case 'reverse':
      default:
        minRate = 0.05;
        maxRate = 0.25;
        divisions = 8;
        break;
    }

    final double current = _weeklyRateMagnitudePct.clamp(minRate, maxRate);
    return Slider(
      value: current,
      min: minRate,
      max: maxRate,
      divisions: divisions,
      onChanged: (double v) {
        setState(() {
          _weeklyRateMagnitudePct = v;
          _goalDirty = true;
        });
      },
    );
  }

  // ---------------------------------------------------------------------------
  // 5. Collaborative 7-Day Calorie Shifter Card
  // ---------------------------------------------------------------------------

  Widget _buildCollaborativeShifterCard({
    required BuildContext context,
    required MonoPalette mono,
    required WeeklyProgram? latestProgram,
    required MacroTargets baseTargets,
  }) {
    final NumberFormat intFmt = NumberFormat('#,##0', 'en_US');
    final int todayWeekday = DateTime.now().weekday;

    final Map<int, MacroTargets> dayTargets = <int, MacroTargets>{
      for (int weekday = 1; weekday <= 7; weekday++)
        weekday: MacroAllocator.targetsForWeekday(
          baseTargets: baseTargets,
          multipliers: _multipliers,
          weekday: weekday,
        ),
    };

    final int weeklyBudgetKcal = dayTargets.values.fold<int>(
      0,
      (int sum, MacroTargets t) => sum + t.calories,
    );
    final int avgDailyKcal = (weeklyBudgetKcal / 7.0).round();

    final bool isUniformPreset = _matchesPreset(
      _multipliers,
      MacroAllocator.defaultDayMultipliers(),
    );
    final bool isWeekendPreset = _matchesPreset(
      _multipliers,
      MacroAllocator.weekendShiftPreset(),
    );
    final bool isTrainingPreset = _matchesPreset(
      _multipliers,
      MacroAllocator.trainingDayPreset(),
    );

    return MonoCard(
      accentColor: mono.accentCarbs,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              FaBadge(
                icon: FontAwesomeIcons.sliders,
                size: 38,
                iconSize: 15,
                accentColor: mono.accentCarbs,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Collaborative 7-Day Calorie Shifter',
                      style: AppTypography.title(mono.emphasis),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Drag any day; unlocked days auto-rebalance to lock weekly kcal.',
                      style: AppTypography.caption(mono.secondary),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (_scheduleDirty) ...<Widget>[
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: mono.emphasis,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'UNSAVED',
                    style: AppTypography.microLabel(mono.onEmphasis),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),

          // Quick Distribution Presets
          Text(
            'QUICK DISTRIBUTION PRESETS',
            style: AppTypography.microLabel(mono.secondary),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              ChoiceChip(
                label: const Text('Uniform (1.0x)'),
                selected: isUniformPreset,
                showCheckmark: false,
                avatar: FaIcon(
                  FontAwesomeIcons.equals,
                  size: 11,
                  color: isUniformPreset ? mono.onEmphasis : mono.secondary,
                ),
                onSelected: (_) => _applyMultiplierPreset(
                  MacroAllocator.defaultDayMultipliers(),
                ),
              ),
              ChoiceChip(
                label: const Text('Weekend (1.2x)'),
                selected: isWeekendPreset,
                showCheckmark: false,
                avatar: FaIcon(
                  FontAwesomeIcons.calendarWeek,
                  size: 11,
                  color: isWeekendPreset ? mono.onEmphasis : mono.secondary,
                ),
                onSelected: (_) => _applyMultiplierPreset(
                  MacroAllocator.weekendShiftPreset(),
                ),
              ),
              ChoiceChip(
                label: const Text('Training (1.06x)'),
                selected: isTrainingPreset,
                showCheckmark: false,
                avatar: FaIcon(
                  FontAwesomeIcons.dumbbell,
                  size: 11,
                  color: isTrainingPreset ? mono.onEmphasis : mono.secondary,
                ),
                onSelected: (_) => _applyMultiplierPreset(
                  MacroAllocator.trainingDayPreset(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 7 Interactive Weekday Rows (Mon .. Sun)
          ...List<Widget>.generate(7, (int idx) {
            final int weekday = idx + 1;
            final double mult = _multipliers[weekday] ?? 1.0;
            final bool isLocked = _lockedWeekdays.contains(weekday);
            final bool isToday = weekday == todayWeekday;
            final MacroTargets targets = dayTargets[weekday]!;

            return Padding(
              padding: EdgeInsets.only(bottom: weekday == 7 ? 0 : 10),
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
                decoration: BoxDecoration(
                  color: isToday ? mono.elevated : mono.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isToday
                        ? (mono.studioColors
                            ? mono.accentCarbs.withValues(alpha: 0.55)
                            : mono.emphasis.withValues(alpha: 0.45))
                        : mono.border,
                    width: mono.borderWidth,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        ConstrainedBox(
                          constraints: const BoxConstraints(minWidth: 46),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                UnitFormatter.weekdayShort(weekday),
                                style: AppTypography.title(
                                  isToday ? mono.emphasis : mono.primary,
                                ).copyWith(fontSize: 13.5),
                              ),
                              if (isToday) ...<Widget>[
                                const SizedBox(width: 4),
                                Container(
                                  width: 5,
                                  height: 5,
                                  decoration: BoxDecoration(
                                    color: mono.studioColors
                                        ? mono.accentCarbs
                                        : mono.emphasis,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        FaBadge(
                          icon: isLocked
                              ? FontAwesomeIcons.lock
                              : FontAwesomeIcons.lockOpen,
                          size: 30,
                          iconSize: 11,
                          inverted: isLocked,
                          borderRadius: 8,
                          onTap: () => _toggleDayLock(weekday),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: mono.card,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: mono.border,
                              width: mono.borderWidth,
                            ),
                          ),
                          child: Text(
                            '${mult.toStringAsFixed(2)}x',
                            style: AppTypography.monoNumber(
                              mono.primary,
                              size: 11,
                              weight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: <Widget>[
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: Text(
                                  '${intFmt.format(targets.calories)} kcal',
                                  style: AppTypography.monoNumber(
                                    mono.emphasis,
                                    size: 14,
                                    weight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: Text(
                                  'P ${targets.proteinG}g · C ${targets.carbsG}g · F ${targets.fatG}g',
                                  style: AppTypography.caption(mono.secondary),
                                  maxLines: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        trackHeight: 3.5,
                        thumbShape: const RoundSliderThumbShape(
                          enabledThumbRadius: 7,
                        ),
                        overlayShape: const RoundSliderOverlayShape(
                          overlayRadius: 15,
                        ),
                      ),
                      child: Slider(
                        value: mult.clamp(0.70, 1.40).toDouble(),
                        min: 0.70,
                        max: 1.40,
                        onChanged: isLocked
                            ? null
                            : (double val) =>
                                _onDayMultiplierChanged(weekday, val),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 14),

          // Weekly Budget Summary Footer
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: mono.elevated,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: mono.border, width: mono.borderWidth),
            ),
            child: Row(
              children: <Widget>[
                FaIcon(
                  FontAwesomeIcons.lock,
                  size: 13,
                  color: mono.secondary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '7-Day Weekly Budget: ${intFmt.format(weeklyBudgetKcal)} kcal '
                    '(Avg ${intFmt.format(avgDailyKcal)} kcal/day)',
                    style: AppTypography.monoNumber(
                      mono.primary,
                      size: 12.5,
                      weight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Save 7-Day Schedule Button
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: _isSavingSchedule
                  ? null
                  : () => _saveSevenDaySchedule(
                        latestProgram: latestProgram,
                        fallbackTargets: baseTargets,
                      ),
              child: _isSavingSchedule
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: mono.onEmphasis,
                      ),
                    )
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          FaIcon(
                            FontAwesomeIcons.floppyDisk,
                            size: 14,
                            color: mono.onEmphasis,
                          ),
                          const SizedBox(width: 10),
                          const Text('Save 7-Day Schedule'),
                        ],
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  bool _matchesPreset(Map<int, double> current, Map<int, double> target) {
    for (int d = 1; d <= 7; d++) {
      if (((current[d] ?? 1.0) - (target[d] ?? 1.0)).abs() > 0.015) {
        return false;
      }
    }
    return true;
  }
}

class _ScorecardMetricTile extends StatelessWidget {
  const _ScorecardMetricTile({
    required this.label,
    required this.value,
    required this.subtext,
    required this.accentColor,
    required this.mono,
  });

  final String label;
  final String value;
  final String subtext;
  final Color accentColor;
  final MonoPalette mono;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: mono.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: mono.border,
          width: mono.borderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: accentColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.microLabel(mono.secondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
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
          const SizedBox(height: 2),
          Text(
            subtext,
            style: AppTypography.caption(mono.muted),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _MacroInlinePill extends StatelessWidget {
  const _MacroInlinePill({
    required this.prefix,
    required this.grams,
    required this.color,
  });

  final String prefix;
  final int grams;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          '$prefix ${grams}g',
          style: AppTypography.monoNumber(
            color,
            size: 12.5,
            weight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _GoalWeightEditorSheet extends StatefulWidget {
  const _GoalWeightEditorSheet({
    required this.trendWeightKg,
    required this.currentGoalWeightKg,
    required this.unitSystem,
    required this.goalType,
    required this.onSave,
  });

  final double trendWeightKg;
  final double? currentGoalWeightKg;
  final String unitSystem;
  final String goalType;
  final Future<void> Function(double? kg) onSave;

  @override
  State<_GoalWeightEditorSheet> createState() => _GoalWeightEditorSheetState();
}

class _GoalWeightEditorSheetState extends State<_GoalWeightEditorSheet> {
  late final TextEditingController _controller;
  String? _errorText;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final double initialKg = widget.currentGoalWeightKg ??
        switch (widget.goalType) {
          'lose' => widget.trendWeightKg * 0.92,
          'gain' => widget.trendWeightKg * 1.05,
          _ => widget.trendWeightKg,
        };
    final double disp =
        UnitFormatter.displayWeight(initialKg, widget.unitSystem);
    _controller = TextEditingController(text: disp.toStringAsFixed(1));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _applyPresetKg(double kg) {
    HapticService.selection();
    final double disp = UnitFormatter.displayWeight(kg, widget.unitSystem);
    setState(() {
      _errorText = null;
      _controller.text = disp.toStringAsFixed(1);
    });
  }

  Future<void> _submit() async {
    if (_saving) return;
    final double? parsed = double.tryParse(_controller.text.trim());
    if (parsed == null || !parsed.isFinite) {
      setState(() => _errorText = 'Enter a valid numeric weight.');
      return;
    }
    final double kg = UnitFormatter.inputWeightToKg(parsed, widget.unitSystem);
    if (kg < 20.0 || kg > 300.0) {
      final String unit = UnitFormatter.weightUnit(widget.unitSystem);
      final double minD = UnitFormatter.displayWeight(20.0, widget.unitSystem);
      final double maxD = UnitFormatter.displayWeight(300.0, widget.unitSystem);
      setState(() => _errorText =
          'Goal weight must be between ${minD.round()} and ${maxD.round()} $unit.');
      return;
    }
    setState(() {
      _saving = true;
      _errorText = null;
    });
    HapticService.medium();
    try {
      await widget.onSave(kg);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _errorText = 'Could not save goal weight: $e';
        });
      }
    }
  }

  Future<void> _clearGoal() async {
    if (_saving) return;
    setState(() => _saving = true);
    HapticService.light();
    try {
      await widget.onSave(null);
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _errorText = 'Could not clear goal weight: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final String unit = UnitFormatter.weightUnit(widget.unitSystem);
    final Color accent =
        mono.studioColors ? mono.accentWeightTrend : mono.emphasis;

    final List<({String label, double kg})> presets =
        <({String label, double kg})>[
      (label: '-10%', kg: widget.trendWeightKg * 0.90),
      (label: '-5%', kg: widget.trendWeightKg * 0.95),
      (label: 'Current', kg: widget.trendWeightKg),
      (label: '+5%', kg: widget.trendWeightKg * 1.05),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'CURRENT TREND: ${UnitFormatter.formatWeight(widget.trendWeightKg, widget.unitSystem)}',
            style: AppTypography.microLabel(mono.secondary),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
            style: AppTypography.monoNumber(
              mono.emphasis,
              size: 22,
              weight: FontWeight.w700,
            ),
            decoration: InputDecoration(
              labelText: 'Goal Weight ($unit)',
              suffixText: unit,
            ),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 12),
          Text(
            'QUICK PRESETS',
            style: AppTypography.microLabel(mono.secondary),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: presets.map((({String label, double kg}) p) {
              final String formatted = UnitFormatter.formatWeight(
                p.kg,
                widget.unitSystem,
              );
              return ActionChip(
                label: Text('${p.label} · $formatted'),
                onPressed: _saving ? null : () => _applyPresetKg(p.kg),
              );
            }).toList(),
          ),
          if (_errorText != null) ...<Widget>[
            const SizedBox(height: 10),
            Text(
              _errorText!,
              style: AppTypography.caption(accent),
            ),
          ],
          const SizedBox(height: 18),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: _saving ? null : _submit,
              child: _saving
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: mono.onEmphasis,
                      ),
                    )
                  : const Text('Save Goal Weight'),
            ),
          ),
          if (widget.currentGoalWeightKg != null) ...<Widget>[
            const SizedBox(height: 10),
            SizedBox(
              height: 44,
              child: OutlinedButton(
                onPressed: _saving ? null : _clearGoal,
                child: const Text('Clear Goal Weight'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StrategyChipItem {
  const _StrategyChipItem({
    required this.id,
    required this.label,
    required this.icon,
  });

  final String id;
  final String label;
  final IconData icon;
}
