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
import '../../core/widgets/mono_bottom_sheet.dart';
import '../../core/widgets/mono_card.dart';
import '../../core/widgets/rolling_number.dart';
import '../expenditure/macro_allocator.dart';
import '../expenditure/tdee_engine.dart';

/// Opens the interactive MacroFactor-style Weekly Adaptive Check-In wizard.
///
/// Runs a non-destructive TDEE preview (`isCheckIn: false`) first, presents
/// expenditure shift, 14-day trend velocity vs goal rate, current vs proposed
/// macro allocations, and scientific rationale, and only commits `isCheckIn: true`
/// and the updated `WeeklyProgram` (preserving 7-day multipliers) when accepted.
Future<void> showWeeklyCheckInSheet(BuildContext context, WidgetRef ref) async {
  HapticService.light();
  final bool? applied = await showMonoBottomSheet<bool>(
    context: context,
    title: 'Weekly Adaptive Check-In',
    subtitle: 'Bayesian TDEE & macro recalibration',
    maxHeightFactor: 0.92,
    builder: (BuildContext sheetContext) {
      return const _WeeklyCheckInSheetBody();
    },
  );

  if (applied == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Weekly check-in applied. Macro targets updated.'),
      ),
    );
  }
}

class _CheckInPreviewBundle {
  const _CheckInPreviewBundle({
    required this.profile,
    required this.latestProgram,
    required this.tdeeResult,
    required this.recommendation,
    required this.targetWeeklyVelocityKg,
    required this.preservedMultipliers,
  });

  final UserProfile profile;
  final WeeklyProgram? latestProgram;
  final TdeeUpdateResult tdeeResult;
  final WeeklyCheckInRecommendation recommendation;
  final double targetWeeklyVelocityKg;
  final Map<int, double> preservedMultipliers;
}

class _WeeklyCheckInSheetBody extends ConsumerStatefulWidget {
  const _WeeklyCheckInSheetBody();

  @override
  ConsumerState<_WeeklyCheckInSheetBody> createState() =>
      _WeeklyCheckInSheetBodyState();
}

class _WeeklyCheckInSheetBodyState
    extends ConsumerState<_WeeklyCheckInSheetBody> {
  _CheckInPreviewBundle? _bundle;
  String? _errorMessage;
  bool _isLoading = true;
  bool _isApplying = false;

  @override
  void initState() {
    super.initState();
    _loadPreview();
  }

  Future<void> _loadPreview() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final ProfileDao profileDao = ref.read(profileDaoProvider);
      final ExpenditureDao expenditureDao = ref.read(expenditureDaoProvider);
      final UserProfile? profile = await profileDao.getProfile();

      if (profile == null) {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
          _errorMessage =
              'Complete your profile setup before running a weekly check-in.';
        });
        return;
      }

      final DateTime now = DateTime.now();
      final DateTime today = DateTime(now.year, now.month, now.day);
      final String todayKey = AppDatabase.formatDateKey(today);

      final List<WeightLog> allWeights = await expenditureDao.getWeightLogsAsc();
      final List<ExpenditureLog> allExp =
          await expenditureDao.getExpenditureLogsAsc();
      final WeeklyProgram? latestProgram =
          await expenditureDao.getLatestProgram();

      final double trendWeightKg =
          allWeights.isNotEmpty ? allWeights.last.trendWeightKg : 75.0;

      double? latestBodyFatPct;
      for (int i = allWeights.length - 1; i >= 0; i--) {
        final double? bf = allWeights[i].bodyFatPct;
        if (bf != null && bf > 0) {
          latestBodyFatPct = bf;
          break;
        }
      }

      final double coldStartTdee = TdeeEngine.calculateColdStartTdee(
        weightKg: trendWeightKg,
        heightCm: profile.heightCm,
        age: profile.age,
        sex: profile.sex,
        activityMultiplier: profile.activityMultiplier,
        bodyFatPct: latestBodyFatPct,
      );

      ExpenditureLog? priorExpenditure;
      for (int i = allExp.length - 1; i >= 0; i--) {
        if (allExp[i].dateKey.compareTo(todayKey) < 0) {
          priorExpenditure = allExp[i];
          break;
        }
      }
      final double previousTdee = priorExpenditure?.expenditureKcal ??
          (allExp.isNotEmpty ? allExp.last.expenditureKcal : coldStartTdee);

      final List<WeightPoint> weightPoints = allWeights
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

      // Run preview solver first (isCheckIn: false) without overwriting WeeklyProgram.
      final TdeeUpdateResult tdeeResult =
          await expenditureDao.recalculateAndStoreTdee(
        profile: profile,
        asOfDate: today,
        isCheckIn: false,
      );

      final MacroTargets previousTargets = latestProgram != null
          ? MacroTargets(
              calories: latestProgram.baseCalories,
              proteinG: latestProgram.proteinG,
              carbsG: latestProgram.carbsG,
              fatG: latestProgram.fatG,
              dailyCaloricDelta: latestProgram.baseCalories - previousTdee,
              floorApplied: false,
            )
          : MacroAllocator.allocate(
              tdeeKcal: previousTdee,
              trendWeightKg: trendWeightKg,
              sex: profile.sex,
              age: profile.age,
              goalType: profile.goalType,
              targetWeeklyRatePct: profile.targetWeeklyRatePct,
              macroPreset: profile.macroPreset,
              proteinPerKg: profile.proteinPerKg,
            );

      final WeeklyCheckInRecommendation recommendation =
          MacroAllocator.buildWeeklyCheckIn(
        previousTdee: previousTdee,
        newTdee: tdeeResult.expenditureKcal,
        confidenceScore: tdeeResult.confidenceScore,
        weeklyWeightDeltaKg: weeklyVelocityKg,
        trendWeightKg: trendWeightKg,
        sex: profile.sex,
        age: profile.age,
        goalType: profile.goalType,
        targetWeeklyRatePct: profile.targetWeeklyRatePct,
        macroPreset: profile.macroPreset,
        proteinPerKg: profile.proteinPerKg,
        previousTargets: previousTargets,
      );

      final double signedGoalRatePct = switch (profile.goalType) {
        'maintain' => 0.0,
        'lose' => -profile.targetWeeklyRatePct.abs(),
        'gain' => profile.targetWeeklyRatePct.abs(),
        'reverse' =>
            profile.targetWeeklyRatePct.abs().clamp(0.0, 0.25).toDouble(),
        _ => 0.0,
      };
      final double targetWeeklyVelocityKg =
          trendWeightKg * (signedGoalRatePct / 100.0);

      final Map<int, double> preservedMultipliers =
          parseDayMultipliersJson(latestProgram?.dayMultipliersJson);

      if (!mounted) return;
      setState(() {
        _bundle = _CheckInPreviewBundle(
          profile: profile,
          latestProgram: latestProgram,
          tdeeResult: tdeeResult,
          recommendation: recommendation,
          targetWeeklyVelocityKg: targetWeeklyVelocityKg,
          preservedMultipliers: preservedMultipliers,
        );
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Unable to compute check-in preview: $error';
      });
    }
  }

  Future<void> _acceptAndApply() async {
    final _CheckInPreviewBundle? bundle = _bundle;
    if (bundle == null || _isApplying) return;

    setState(() => _isApplying = true);
    HapticService.medium();

    try {
      final ExpenditureDao expenditureDao = ref.read(expenditureDaoProvider);
      final DateTime now = DateTime.now();
      final DateTime today = DateTime(now.year, now.month, now.day);
      final DateTime weekStart = today.subtract(
        Duration(days: today.weekday - DateTime.monday),
      );
      final String weekStartKey = AppDatabase.formatDateKey(weekStart);

      // 1. Commit ExpenditureLog with isCheckIn: true.
      await expenditureDao.recalculateAndStoreTdee(
        profile: bundle.profile,
        asOfDate: today,
        isCheckIn: true,
      );

      // 2. Save updated WeeklyProgram while preserving current 7-day multipliers.
      final MacroTargets rec = bundle.recommendation.recommendedTargets;
      await expenditureDao.saveWeeklyProgram(
        WeeklyProgramsCompanion(
          weekStartDateKey: Value(weekStartKey),
          baseCalories: Value(rec.calories),
          proteinG: Value(rec.proteinG),
          carbsG: Value(rec.carbsG),
          fatG: Value(rec.fatG),
          dayMultipliersJson: Value(
            encodeDayMultipliersJson(bundle.preservedMultipliers),
          ),
        ),
      );

      await ref.read(nutroActionsProvider).syncHomeWidget();

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _isApplying = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to apply check-in: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;

    if (_isLoading) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: mono.studioColors
                    ? mono.accentExpenditure
                    : mono.emphasis,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Solving 14-day adaptive energy balance...',
              style: AppTypography.subtitle(mono.secondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    if (_errorMessage != null || _bundle == null) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            MonoCard(
              backgroundColor: mono.card,
              child: Row(
                children: <Widget>[
                  FaBadge(
                    icon: FontAwesomeIcons.triangleExclamation,
                    size: 38,
                    iconSize: 15,
                    accentColor: mono.accentFat,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _errorMessage ?? 'Check-in data unavailable.',
                      style: AppTypography.body(mono.primary),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            OutlinedButton(
              onPressed: () {
                HapticService.light();
                Navigator.of(context).pop(false);
              },
              child: const Text('Close'),
            ),
          ],
        ),
      );
    }

    final _CheckInPreviewBundle bundle = _bundle!;
    final WeeklyCheckInRecommendation rec = bundle.recommendation;
    final TdeeUpdateResult tdeeResult = bundle.tdeeResult;
    final String unitSystem = bundle.profile.unitSystem;
    final String weightUnit = UnitFormatter.weightUnit(unitSystem);

    final Color expAccent =
        mono.studioColors ? mono.accentExpenditure : mono.emphasis;
    final Color velAccent =
        mono.studioColors ? mono.accentWeightTrend : mono.emphasis;

    final int tdeeDeltaRounded = rec.tdeeDelta.round();
    final String tdeeDeltaLabel = tdeeDeltaRounded == 0
        ? 'Steady (0 kcal)'
        : '${tdeeDeltaRounded > 0 ? '+' : ''}$tdeeDeltaRounded kcal';
    final IconData tdeeDeltaIcon = tdeeDeltaRounded > 0
        ? FontAwesomeIcons.arrowTrendUp
        : (tdeeDeltaRounded < 0
            ? FontAwesomeIcons.arrowTrendDown
            : FontAwesomeIcons.equals);
    final int confidencePct =
        (rec.confidenceScore.clamp(0.0, 1.0) * 100).round();

    final double actualVelDisplay =
        UnitFormatter.displayWeight(rec.weeklyWeightDeltaKg, unitSystem);
    final double targetVelDisplay =
        UnitFormatter.displayWeight(bundle.targetWeeklyVelocityKg, unitSystem);
    final double rolling14dDeltaDisplay =
        UnitFormatter.displayWeight(tdeeResult.rolling14dWeightDeltaKg, unitSystem);
    final NumberFormat intFmt = NumberFormat('#,##0', 'en_US');

    final String velocityStatus = _velocityStatusLabel(
      goalType: bundle.profile.goalType,
      actualKg: rec.weeklyWeightDeltaKg,
      targetKg: bundle.targetWeeklyVelocityKg,
      confidence: rec.confidenceScore,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // 1. TDEE Shift Hero Card
                MonoCard(
                  backgroundColor: mono.card,
                  accentColor: mono.accentExpenditure,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              'ADAPTIVE EXPENDITURE SHIFT',
                              style: AppTypography.microLabel(mono.secondary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: mono.elevated,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: mono.studioColors
                                    ? expAccent.withValues(alpha: 0.35)
                                    : mono.border,
                                width: mono.borderWidth,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                FaIcon(
                                  FontAwesomeIcons.shieldHalved,
                                  size: 10,
                                  color: expAccent,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  '$confidencePct% CONF',
                                  style: AppTypography.microLabel(
                                    mono.studioColors ? expAccent : mono.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'PREVIOUS',
                                  style: AppTypography.microLabel(mono.muted),
                                ),
                                const SizedBox(height: 2),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    intFmt.format(rec.previousTdee.round()),
                                    style: AppTypography.monoNumber(
                                      mono.secondary,
                                      size: 24,
                                      weight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Text(
                                  'kcal / day',
                                  style: AppTypography.caption(mono.muted),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: FaIcon(
                              FontAwesomeIcons.arrowRightLong,
                              size: 16,
                              color: expAccent,
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: <Widget>[
                                Text(
                                  'UPDATED',
                                  style: AppTypography.microLabel(
                                    mono.secondary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerRight,
                                  child: RollingNumber(
                                    value: rec.newTdee,
                                    initialValue: rec.previousTdee,
                                    style: AppTypography.monoNumber(
                                      expAccent,
                                      size: 26,
                                      weight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                Text(
                                  'kcal / day',
                                  style: AppTypography.caption(mono.secondary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: <Widget>[
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: mono.studioColors
                                    ? expAccent.withValues(alpha: 0.16)
                                    : mono.emphasis,
                                borderRadius: BorderRadius.circular(999),
                                border: mono.studioColors
                                    ? Border.all(
                                        color: expAccent.withValues(alpha: 0.45),
                                        width: mono.borderWidth,
                                      )
                                    : null,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  FaIcon(
                                    tdeeDeltaIcon,
                                    size: 11,
                                    color: mono.studioColors
                                        ? expAccent
                                        : mono.onEmphasis,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      tdeeDeltaLabel,
                                      style: AppTypography.monoNumber(
                                        mono.studioColors
                                            ? expAccent
                                            : mono.onEmphasis,
                                        size: 12,
                                        weight: FontWeight.w700,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '${tdeeResult.validNutritionDays} intake · ${tdeeResult.weighInDays} weigh-ins',
                              textAlign: TextAlign.right,
                              style: AppTypography.caption(mono.secondary),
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

                // 2. 14-Day Trend Weight Velocity vs Goal Rate
                MonoCard(
                  backgroundColor: mono.card,
                  accentColor: mono.accentWeightTrend,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              'TREND VELOCITY VS GOAL',
                              style: AppTypography.microLabel(mono.secondary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: velAccent.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: velAccent.withValues(alpha: 0.35),
                                  width: mono.borderWidth,
                                ),
                              ),
                              child: Text(
                                velocityStatus.toUpperCase(),
                                style: AppTypography.microLabel(velAccent),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _VelocityStatTile(
                              label: 'ACTUAL PACE',
                              value:
                                  '${actualVelDisplay > 0 ? '+' : ''}${actualVelDisplay.toStringAsFixed(2)} $weightUnit/wk',
                              accentColor: velAccent,
                              emphasis: true,
                              mono: mono,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _VelocityStatTile(
                              label: 'GOAL RATE',
                              value:
                                  '${targetVelDisplay > 0 ? '+' : ''}${targetVelDisplay.toStringAsFixed(2)} $weightUnit/wk',
                              accentColor: mono.primary,
                              emphasis: false,
                              mono: mono,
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
                      const SizedBox(height: 10),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              '14d Avg: ${tdeeResult.rolling14dIntakeKcal > 0 ? '${intFmt.format(tdeeResult.rolling14dIntakeKcal.round())} kcal' : '—'}',
                              style: AppTypography.monoNumber(
                                mono.secondary,
                                size: 11.5,
                                weight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              '14d Shift: ${rolling14dDeltaDisplay > 0 ? '+' : ''}${rolling14dDeltaDisplay.toStringAsFixed(2)} $weightUnit',
                              style: AppTypography.monoNumber(
                                mono.secondary,
                                size: 11.5,
                                weight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.right,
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

                // 3. Side-by-side Current vs Recommended Calorie & Macro Cards
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: _TargetComparisonCard(
                        header: 'CURRENT',
                        targets: rec.previousTargets,
                        baselineTargets: null,
                        highlighted: false,
                        mono: mono,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _TargetComparisonCard(
                        header: 'RECOMMENDED',
                        targets: rec.recommendedTargets,
                        baselineTargets: rec.previousTargets,
                        highlighted: true,
                        mono: mono,
                      ),
                    ),
                  ],
                ),
                if (rec.recommendedTargets.floorApplied) ...<Widget>[
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      FaIcon(
                        FontAwesomeIcons.shieldHalved,
                        size: 12,
                        color: expAccent,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Calorie safety floor enforced (${rec.recommendedTargets.calories} kcal/day minimum).',
                          style: AppTypography.caption(mono.secondary),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),

                // 4. Science Rationale Card
                MonoCard(
                  backgroundColor: mono.card,
                  accentColor: mono.accentProtein,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          FaBadge(
                            icon: FontAwesomeIcons.flask,
                            size: 32,
                            iconSize: 13,
                            accentColor: mono.accentProtein,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'COACHING RATIONALE',
                              style: AppTypography.microLabel(mono.primary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        rec.rationale,
                        style: AppTypography.body(mono.secondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Sticky Action Footer
        Container(
          decoration: BoxDecoration(
            color: mono.elevated,
            border: Border(
              top: BorderSide(color: mono.border, width: mono.borderWidth),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _isApplying ? null : _acceptAndApply,
                  child: _isApplying
                      ? SizedBox(
                          width: 20,
                          height: 20,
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
                                FontAwesomeIcons.check,
                                size: 14,
                                color: mono.onEmphasis,
                              ),
                              const SizedBox(width: 10),
                              const Text('Accept & Apply Check-In'),
                            ],
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 46,
                child: OutlinedButton(
                  onPressed: _isApplying
                      ? null
                      : () {
                          HapticService.light();
                          Navigator.of(context).pop(false);
                        },
                  child: const Text(
                    'Keep Current Targets',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _velocityStatusLabel({
    required String goalType,
    required double actualKg,
    required double targetKg,
    required double confidence,
  }) {
    if (confidence < 0.35) return 'Building Baseline';
    final double diff = actualKg - targetKg;
    if (diff.abs() <= 0.12) return 'On Target';
    if (goalType == 'lose') {
      return actualKg < targetKg ? 'Faster Than Goal' : 'Slower Than Goal';
    }
    if (goalType == 'gain' || goalType == 'reverse') {
      return actualKg > targetKg ? 'Faster Than Goal' : 'Slower Than Goal';
    }
    return actualKg > 0.12 ? 'Trending Up' : 'Trending Down';
  }
}

class _VelocityStatTile extends StatelessWidget {
  const _VelocityStatTile({
    required this.label,
    required this.value,
    required this.accentColor,
    required this.emphasis,
    required this.mono,
  });

  final String label;
  final String value;
  final Color accentColor;
  final bool emphasis;
  final MonoPalette mono;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: mono.elevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: emphasis
              ? accentColor.withValues(alpha: 0.42)
              : mono.border,
          width: mono.borderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: AppTypography.microLabel(mono.secondary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppTypography.monoNumber(
                emphasis ? accentColor : mono.primary,
                size: 15,
                weight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TargetComparisonCard extends StatelessWidget {
  const _TargetComparisonCard({
    required this.header,
    required this.targets,
    required this.baselineTargets,
    required this.highlighted,
    required this.mono,
  });

  final String header;
  final MacroTargets targets;
  final MacroTargets? baselineTargets;
  final bool highlighted;
  final MonoPalette mono;

  @override
  Widget build(BuildContext context) {
    final NumberFormat intFmt = NumberFormat('#,##0', 'en_US');
    final Color expAccent =
        mono.studioColors ? mono.accentExpenditure : mono.emphasis;
    final Color proteinColor =
        mono.studioColors ? mono.accentProtein : mono.primary;
    final Color carbsColor =
        mono.studioColors ? mono.accentCarbs : mono.primary;
    final Color fatColor = mono.studioColors ? mono.accentFat : mono.primary;

    final int? kcalDelta = baselineTargets == null
        ? null
        : targets.calories - baselineTargets!.calories;
    final int? proteinDelta = baselineTargets == null
        ? null
        : targets.proteinG - baselineTargets!.proteinG;
    final int? carbsDelta = baselineTargets == null
        ? null
        : targets.carbsG - baselineTargets!.carbsG;
    final int? fatDelta = baselineTargets == null
        ? null
        : targets.fatG - baselineTargets!.fatG;

    return MonoCard(
      backgroundColor: highlighted ? mono.elevated : mono.card,
      accentColor: highlighted ? mono.accentExpenditure : null,
      borderColor: highlighted
          ? (mono.studioColors
              ? expAccent.withValues(alpha: 0.55)
              : mono.emphasis)
          : mono.border,
      borderWidth: highlighted ? (mono.borderWidth + 0.4) : mono.borderWidth,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            header,
            style: AppTypography.microLabel(
              highlighted ? expAccent : mono.secondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              '${intFmt.format(targets.calories)} kcal',
              style: AppTypography.monoNumber(
                highlighted ? mono.emphasis : mono.primary,
                size: 19,
                weight: FontWeight.w700,
              ),
            ),
          ),
          if (kcalDelta != null)
            Text(
              _formatDelta(kcalDelta, 'kcal'),
              style: AppTypography.monoNumber(
                mono.secondary,
                size: 11,
                weight: FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            )
          else
            Text(
              'Active baseline',
              style: AppTypography.caption(mono.muted),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          const SizedBox(height: 12),
          Divider(
            height: 1,
            thickness: mono.borderWidth,
            color: mono.border,
          ),
          const SizedBox(height: 10),
          _MacroDiffRow(
            label: 'Protein',
            value: '${targets.proteinG}g',
            delta: proteinDelta == null ? null : _formatDelta(proteinDelta, 'g'),
            dotColor: proteinColor,
            highlighted: highlighted,
            mono: mono,
          ),
          const SizedBox(height: 7),
          _MacroDiffRow(
            label: 'Carbs',
            value: '${targets.carbsG}g',
            delta: carbsDelta == null ? null : _formatDelta(carbsDelta, 'g'),
            dotColor: carbsColor,
            highlighted: highlighted,
            mono: mono,
          ),
          const SizedBox(height: 7),
          _MacroDiffRow(
            label: 'Fat',
            value: '${targets.fatG}g',
            delta: fatDelta == null ? null : _formatDelta(fatDelta, 'g'),
            dotColor: fatColor,
            highlighted: highlighted,
            mono: mono,
          ),
        ],
      ),
    );
  }

  String _formatDelta(int delta, String unit) {
    if (delta == 0) return 'No change';
    return '${delta > 0 ? '+' : ''}$delta $unit';
  }
}

class _MacroDiffRow extends StatelessWidget {
  const _MacroDiffRow({
    required this.label,
    required this.value,
    required this.delta,
    required this.dotColor,
    required this.highlighted,
    required this.mono,
  });

  final String label;
  final String value;
  final String? delta;
  final Color dotColor;
  final bool highlighted;
  final MonoPalette mono;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: dotColor,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            label,
            style: AppTypography.caption(mono.secondary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  value,
                  style: AppTypography.monoNumber(
                    highlighted ? mono.emphasis : mono.primary,
                    size: 13,
                    weight: FontWeight.w700,
                  ),
                ),
                if (delta != null && delta != 'No change') ...<Widget>[
                  const SizedBox(width: 4),
                  Text(
                    delta!,
                    style: AppTypography.monoNumber(
                      mono.secondary,
                      size: 11,
                      weight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
