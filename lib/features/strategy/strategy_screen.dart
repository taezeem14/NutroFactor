import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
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
import '../../core/widgets/mono_card.dart';
import '../../core/widgets/rolling_number.dart';
import '../expenditure/macro_allocator.dart';
import '../expenditure/tdee_engine.dart';
import 'weekly_checkin_sheet.dart';

/// Main Strategy & Adaptive Coaching screen hosting:
/// 1. Weekly Adaptive TDEE Check-In Hero Card
/// 2. Active Goal, Coaching Mode & Macro Allocation Editor
/// 3. Collaborative 7-Day Calorie Shifter with locked weekly energy budget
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

    return Scaffold(
      backgroundColor: mono.surface,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Strategy', style: AppTypography.headline(mono.emphasis)),
            Text(
              'Adaptive TDEE & Weekly Allocation',
              style: AppTypography.caption(mono.secondary),
            ),
          ],
        ),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: FaBadge(
              icon: FontAwesomeIcons.wandMagicSparkles,
              size: 38,
              iconSize: 15,
              inverted: true,
              onTap: () => showWeeklyCheckInSheet(context, ref),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: mono.emphasis,
        backgroundColor: mono.elevated,
        onRefresh: () async {
          HapticService.light();
          await ref.read(nutroActionsProvider).refreshExpenditure();
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 104),
          children: <Widget>[
            _buildWeeklyCheckInHeroCard(
              context: context,
              mono: mono,
              activeTdee: activeTdee,
              confidenceScore: confidenceScore,
              lastCheckIn: lastCheckIn,
              weeklyVelocityKg: weeklyVelocityKg,
              unitSystem: unitSystem,
            ),
            const SizedBox(height: 16),
            _buildGoalAndCoachingCard(
              context: context,
              mono: mono,
              profile: profile,
              trendWeightKg: trendWeightKg,
              unitSystem: unitSystem,
              previewTargets: liveAllocatedTargets,
            ),
            const SizedBox(height: 16),
            _buildCollaborativeShifterCard(
              context: context,
              mono: mono,
              latestProgram: latestProgram,
              baseTargets: baseShifterTargets,
            ),
          ],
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
    final int confidencePct = (confidenceScore * 100).round();
    final String lastCheckInLabel = lastCheckIn != null
        ? 'Last check-in · ${DateFormat('MMM d').format(AppDatabase.parseDateKey(lastCheckIn.dateKey))}'
        : 'Initial baseline · Ready for check-in';
    final double velDisplay =
        UnitFormatter.displayWeight(weeklyVelocityKg, unitSystem);
    final String weightUnit = UnitFormatter.weightUnit(unitSystem);

    return MonoCard(
      elevated: true,
      borderColor: mono.emphasis.withValues(alpha: 0.25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const FaBadge(
                icon: FontAwesomeIcons.chessKnight,
                size: 42,
                iconSize: 17,
                inverted: true,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Weekly Adaptive Check-In',
                      style: AppTypography.title(mono.emphasis),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      lastCheckInLabel,
                      style: AppTypography.caption(mono.secondary),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: mono.card,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: mono.border,
                    width: mono.borderWidth,
                  ),
                ),
                child: Text(
                  '$confidencePct% CONF',
                  style: AppTypography.microLabel(mono.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'ADAPTIVE TDEE',
                      style: AppTypography.microLabel(mono.secondary),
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
                            style: AppTypography.displayHero(mono.emphasis),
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    'TREND VELOCITY',
                    style: AppTypography.microLabel(mono.secondary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${velDisplay > 0 ? '+' : ''}${velDisplay.toStringAsFixed(2)} $weightUnit/wk',
                    style: AppTypography.monoNumber(
                      mono.primary,
                      size: 16,
                      weight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Confidence bar
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: confidenceScore,
              minHeight: 5,
              backgroundColor: mono.border,
              valueColor: AlwaysStoppedAnimation<Color>(mono.emphasis),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: () => showWeeklyCheckInSheet(context, ref),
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
                  const Flexible(
                    child: Text(
                      'Run Weekly Check-In',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 2. Active Goal & Coaching Mode Card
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const FaBadge(
                icon: FontAwesomeIcons.bullseye,
                size: 38,
                iconSize: 15,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Active Goal & Coaching Mode',
                      style: AppTypography.title(mono.emphasis),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Configure phase, coaching style, and protein anchor',
                      style: AppTypography.caption(mono.secondary),
                    ),
                  ],
                ),
              ),
              if (_goalDirty)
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

          // Weekly Rate Slider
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
                    Text(
                      '${dailyDeltaKcal > 0 ? '+' : ''}$dailyDeltaKcal kcal/day',
                      style: AppTypography.caption(mono.secondary),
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
                            mono.emphasis,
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
                    Text(
                      '${previewTargets.proteinG}g / day',
                      style: AppTypography.caption(mono.secondary),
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
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${intFmt.format(previewTargets.calories)} kcal',
                        style: AppTypography.monoNumber(
                          mono.emphasis,
                          size: 18,
                          weight: FontWeight.w700,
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
                    child: Text(
                      'P ${previewTargets.proteinG}g · C ${previewTargets.carbsG}g · F ${previewTargets.fatG}g',
                      style: AppTypography.monoNumber(
                        mono.primary,
                        size: 13,
                        weight: FontWeight.w600,
                      ),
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
  // 3. Collaborative 7-Day Calorie Shifter Card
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const FaBadge(
                icon: FontAwesomeIcons.sliders,
                size: 38,
                iconSize: 15,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Collaborative 7-Day Calorie Shifter',
                      style: AppTypography.title(mono.emphasis),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Drag any day; unlocked days auto-rebalance to lock weekly kcal.',
                      style: AppTypography.caption(mono.secondary),
                    ),
                  ],
                ),
              ),
              if (_scheduleDirty)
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
                label: const Text('Weekend High (1.2x)'),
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
                label: const Text('Training Days (1.06x)'),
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
                        ? mono.emphasis.withValues(alpha: 0.45)
                        : mono.border,
                    width: mono.borderWidth,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        SizedBox(
                          width: 44,
                          child: Row(
                            children: <Widget>[
                              Text(
                                UnitFormatter.weekdayShort(weekday),
                                style: AppTypography.title(
                                  isToday ? mono.emphasis : mono.primary,
                                ).copyWith(fontSize: 14),
                              ),
                              if (isToday) ...<Widget>[
                                const SizedBox(width: 4),
                                Container(
                                  width: 5,
                                  height: 5,
                                  decoration: BoxDecoration(
                                    color: mono.emphasis,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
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
                        const SizedBox(width: 8),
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
                              Text(
                                '${intFmt.format(targets.calories)} kcal',
                                style: AppTypography.monoNumber(
                                  mono.emphasis,
                                  size: 14,
                                  weight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'P ${targets.proteinG}g · C ${targets.carbsG}g · F ${targets.fatG}g',
                                style: AppTypography.caption(mono.secondary),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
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
