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
import 'package:nutrofactor/core/widgets/mono_card.dart';
import 'package:nutrofactor/features/dashboard/widgets/dashboard_range_providers.dart';
import 'package:nutrofactor/features/expenditure/macro_allocator.dart';
import 'package:nutrofactor/features/expenditure/tdee_engine.dart';

/// Swipeable 2-page Studio carousel surfacing 7-day Weekly Nutrition segmented
/// macro pill bars and 7-day Energy Balance (Intake vs Expenditure).
class PrimaryFocusCarousel extends ConsumerStatefulWidget {
  const PrimaryFocusCarousel({super.key});

  @override
  ConsumerState<PrimaryFocusCarousel> createState() =>
      _PrimaryFocusCarouselState();
}

class _PrimaryFocusCarouselState extends ConsumerState<PrimaryFocusCarousel> {
  late final PageController _pageController;
  int _pageIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    final int clamped = index.clamp(0, 1);
    if (clamped == _pageIndex) return;
    HapticService.selection();
    _pageController.animateToPage(
      clamped,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _openAnalytics() {
    HapticService.light();
    ref.read(navTabIndexProvider.notifier).state = 2;
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final DateTime selectedDate = ref.watch(selectedDateProvider);
    final window = buildDashboardDateWindow(selectedDate, 7);

    final List<FoodLog> rangeFoodLogs =
        ref.watch(foodLogsRangeProvider(window.range)).valueOrNull ??
            const <FoodLog>[];
    final List<ExpenditureLog> expLogs =
        ref.watch(expenditureLogsStreamProvider).valueOrNull ??
            const <ExpenditureLog>[];
    final ExpenditureLog? latestExp = ref.watch(latestExpenditureLogProvider);
    final WeeklyProgram? program =
        ref.watch(latestProgramStreamProvider).valueOrNull;
    final UserProfile? profile =
        ref.watch(userProfileStreamProvider).valueOrNull;
    final MacroTargets fallbackTargets = ref.watch(effectiveDayTargetsProvider);
    final double trendWeightKg = ref.watch(latestTrendWeightKgProvider);

    final double baselineTdee = latestExp?.expenditureKcal ??
        (profile != null
            ? TdeeEngine.calculateColdStartTdee(
                weightKg: trendWeightKg,
                heightCm: profile.heightCm,
                age: profile.age,
                sex: profile.sex,
                activityMultiplier: profile.activityMultiplier,
              )
            : 2250.0);

    final Map<String, _DayNutritionBucket> nutritionByDate =
        <String, _DayNutritionBucket>{};
    for (final FoodLog log in rangeFoodLogs) {
      final _DayNutritionBucket bucket = nutritionByDate.putIfAbsent(
        log.dateKey,
        () => _DayNutritionBucket(),
      );
      bucket.calories += log.calories;
      bucket.proteinG += log.proteinG;
      bucket.carbsG += log.carbsG;
      bucket.fatG += log.fatG;
    }

    final Map<String, double> expByDate = <String, double>{
      for (final ExpenditureLog e in expLogs) e.dateKey: e.expenditureKcal,
    };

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

    final List<_DailyFocusDatum> days = <_DailyFocusDatum>[];
    for (int i = 0; i < window.dates.length; i++) {
      final DateTime d = window.dates[i];
      final String key = window.keys[i];
      final _DayNutritionBucket bucket =
          nutritionByDate[key] ?? _DayNutritionBucket();
      final MacroTargets dayTarget = programBase != null
          ? MacroAllocator.targetsForWeekday(
              baseTargets: programBase,
              multipliers: multipliers,
              weekday: d.weekday,
            )
          : fallbackTargets;
      final double dayTdee = expByDate[key] ?? baselineTdee;

      days.add(
        _DailyFocusDatum(
          date: d,
          dateKey: key,
          calories: bucket.calories,
          proteinG: bucket.proteinG,
          carbsG: bucket.carbsG,
          fatG: bucket.fatG,
          targetCalories: dayTarget.calories.toDouble(),
          expenditureKcal: dayTdee,
        ),
      );
    }

    final Color activeAccent = _pageIndex == 0
        ? mono.accentEnergyBalance
        : mono.accentExpenditure;

    return MonoCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      accentColor: activeAccent,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              FaBadge(
                icon: _pageIndex == 0
                    ? FontAwesomeIcons.chartColumn
                    : FontAwesomeIcons.fireFlameCurved,
                size: 32,
                iconSize: 13,
                accentColor: activeAccent,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Primary Focus',
                      style: AppTypography.title(mono.primary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      _pageIndex == 0
                          ? 'Weekly Nutrition · 7 days'
                          : 'Energy Balance · 7 days',
                      style: AppTypography.caption(mono.secondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              _PagerArrowButton(
                icon: FontAwesomeIcons.arrowLeft,
                enabled: _pageIndex > 0,
                onTap: () => _goToPage(_pageIndex - 1),
              ),
              const SizedBox(width: 6),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  _PageDot(active: _pageIndex == 0, accent: activeAccent),
                  const SizedBox(width: 4),
                  _PageDot(active: _pageIndex == 1, accent: activeAccent),
                ],
              ),
              const SizedBox(width: 6),
              _PagerArrowButton(
                icon: FontAwesomeIcons.arrowRight,
                enabled: _pageIndex < 1,
                onTap: () => _goToPage(_pageIndex + 1),
              ),
              const SizedBox(width: 6),
              FaBadge(
                icon: FontAwesomeIcons.upRightAndDownLeftFromCenter,
                size: 28,
                iconSize: 11,
                borderRadius: 8,
                onTap: _openAnalytics,
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 220,
            child: PageView(
              controller: _pageController,
              onPageChanged: (int index) {
                HapticService.selection();
                setState(() => _pageIndex = index);
              },
              children: <Widget>[
                _WeeklyNutritionPage(days: days),
                _EnergyBalancePage(days: days),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyNutritionPage extends StatelessWidget {
  const _WeeklyNutritionPage({required this.days});

  final List<_DailyFocusDatum> days;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final List<_DailyFocusDatum> loggedDays =
        days.where((_DailyFocusDatum d) => d.calories > 0).toList();
    final double avgCalories = loggedDays.isEmpty
        ? 0.0
        : loggedDays.fold<double>(0.0, (double s, _DailyFocusDatum d) => s + d.calories) /
            loggedDays.length;
    final double avgTarget = days.isEmpty
        ? 2000.0
        : days.fold<double>(0.0, (double s, _DailyFocusDatum d) => s + d.targetCalories) /
            days.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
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
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          'AVG ',
                          style: AppTypography.microLabel(mono.secondary)
                              .copyWith(fontSize: 9),
                        ),
                        Text(
                          '${avgCalories.round()}',
                          style: AppTypography.monoNumber(
                            mono.emphasis,
                            size: 12.5,
                            weight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          ' / ${avgTarget.round()} kcal',
                          style: AppTypography.caption(mono.secondary).copyWith(
                            fontSize: 10.5,
                            fontFeatures: AppTypography.tabularFigures,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              flex: 0,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    _LegendDot(
                      label: 'Cal',
                      color: mono.emphasis,
                      outlined: true,
                    ),
                    const SizedBox(width: 7),
                    _LegendDot(label: 'P', color: mono.accentProtein),
                    const SizedBox(width: 7),
                    _LegendDot(label: 'F', color: mono.accentFat),
                    const SizedBox(width: 7),
                    _LegendDot(label: 'C', color: mono.accentCarbs),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: CustomPaint(
            painter: _WeeklyNutritionPainter(
              days: days,
              proteinColor: mono.accentProtein,
              fatColor: mono.accentFat,
              carbsColor: mono.accentCarbs,
              fallbackFillColor: mono.accentEnergyBalance,
              targetLineColor: mono.secondary,
              trackColor: mono.elevated,
              borderColor: mono.border,
            ),
            child: const SizedBox.expand(),
          ),
        ),
        const SizedBox(height: 8),
        _WeekdayAxisRow(
          days: days,
          activeColor: mono.emphasis,
          mutedColor: mono.secondary,
        ),
      ],
    );
  }
}

class _EnergyBalancePage extends StatelessWidget {
  const _EnergyBalancePage({required this.days});

  final List<_DailyFocusDatum> days;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final List<_DailyFocusDatum> loggedDays =
        days.where((_DailyFocusDatum d) => d.calories > 0).toList();
    final List<_DailyFocusDatum> sample =
        loggedDays.isNotEmpty ? loggedDays : days;

    final double avgIntake = sample.isEmpty
        ? 0.0
        : sample.fold<double>(0.0, (double s, _DailyFocusDatum d) => s + d.calories) /
            sample.length;
    final double avgExp = sample.isEmpty
        ? 0.0
        : sample.fold<double>(
                0.0,
                (double s, _DailyFocusDatum d) => s + d.expenditureKcal,
              ) /
            sample.length;
    final double netBalance = loggedDays.isEmpty ? 0.0 : avgIntake - avgExp;
    final int netRounded = netBalance.round();
    final String netSign = netRounded > 0 ? '+' : '';
    final String netKind = loggedDays.isEmpty
        ? 'No intake'
        : (netRounded <= -25
            ? 'Deficit'
            : (netRounded >= 25 ? 'Surplus' : 'Balanced'));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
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
                  alignment: Alignment.centerLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        'NET ',
                        style: AppTypography.microLabel(mono.secondary)
                            .copyWith(fontSize: 9),
                      ),
                      Text(
                        loggedDays.isEmpty
                            ? '--'
                            : '$netSign$netRounded kcal/d',
                        style: AppTypography.monoNumber(
                          netRounded <= 0
                              ? mono.accentEnergyBalance
                              : mono.accentExpenditure,
                          size: 12.5,
                          weight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '· $netKind',
                        style: AppTypography.caption(mono.secondary)
                            .copyWith(fontSize: 10.5),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              flex: 0,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    _LegendDot(
                      label: 'Intake',
                      color: mono.accentEnergyBalance,
                    ),
                    const SizedBox(width: 8),
                    _LegendDot(label: 'TDEE', color: mono.accentExpenditure),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: CustomPaint(
            painter: _EnergyBalancePainter(
              days: days,
              intakeColor: mono.accentEnergyBalance,
              expenditureColor: mono.accentExpenditure,
              trackColor: mono.elevated,
              gridColor: mono.border,
            ),
            child: const SizedBox.expand(),
          ),
        ),
        const SizedBox(height: 8),
        _WeekdayAxisRow(
          days: days,
          activeColor: mono.emphasis,
          mutedColor: mono.secondary,
        ),
      ],
    );
  }
}

class _WeekdayAxisRow extends StatelessWidget {
  const _WeekdayAxisRow({
    required this.days,
    required this.activeColor,
    required this.mutedColor,
  });

  final List<_DailyFocusDatum> days;
  final Color activeColor;
  final Color mutedColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (int i = 0; i < days.length; i++)
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  UnitFormatter.weekdayShort(days[i].date.weekday)
                      .substring(0, 1),
                  style: AppTypography.microLabel(
                    i == days.length - 1 ? activeColor : mutedColor,
                  ).copyWith(
                    fontSize: 10,
                    fontWeight:
                        i == days.length - 1 ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.label,
    required this.color,
    this.outlined = false,
  });

  final String label;
  final Color color;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: outlined ? Colors.transparent : color,
            shape: BoxShape.circle,
            border: outlined ? Border.all(color: color, width: 1.5) : null,
          ),
        ),
        const SizedBox(width: 3.5),
        Text(
          label,
          style: AppTypography.caption(mono.secondary).copyWith(
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _PagerArrowButton extends StatelessWidget {
  const _PagerArrowButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final BorderRadius radius = BorderRadius.circular(8);

    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: Ink(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: mono.elevated,
          borderRadius: radius,
          border: Border.all(color: mono.border, width: mono.borderWidth),
        ),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: radius,
          child: Center(
            child: FaIcon(
              icon,
              size: 10,
              color: enabled ? mono.primary : mono.muted,
            ),
          ),
        ),
      ),
    );
  }
}

class _PageDot extends StatelessWidget {
  const _PageDot({required this.active, required this.accent});

  final bool active;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: active ? 14 : 6,
      height: 6,
      decoration: BoxDecoration(
        color: active ? accent : mono.border,
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}

class _WeeklyNutritionPainter extends CustomPainter {
  const _WeeklyNutritionPainter({
    required this.days,
    required this.proteinColor,
    required this.fatColor,
    required this.carbsColor,
    required this.fallbackFillColor,
    required this.targetLineColor,
    required this.trackColor,
    required this.borderColor,
  });

  final List<_DailyFocusDatum> days;
  final Color proteinColor;
  final Color fatColor;
  final Color carbsColor;
  final Color fallbackFillColor;
  final Color targetLineColor;
  final Color trackColor;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (days.isEmpty || size.height <= 4 || size.width <= 4) return;

    double maxVal = 1500.0;
    for (final _DailyFocusDatum d in days) {
      maxVal = math.max(maxVal, math.max(d.calories, d.targetCalories));
    }
    maxVal *= 1.12;

    // Horizontal subtle baseline & mid-grid
    final Paint gridPaint = Paint()
      ..color = borderColor.withValues(alpha: 0.55)
      ..strokeWidth = 1.0;
    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      gridPaint,
    );
    canvas.drawLine(
      Offset(0, size.height * 0.5),
      Offset(size.width, size.height * 0.5),
      gridPaint..color = borderColor.withValues(alpha: 0.25),
    );

    final double colW = size.width / days.length;
    final double barW = math.min(24.0, colW * 0.54);

    for (int i = 0; i < days.length; i++) {
      final _DailyFocusDatum day = days[i];
      final double cx = colW * i + colW / 2;
      final double left = cx - barW / 2;

      // Full-height subtle pill track
      final RRect trackRRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, 0, barW, size.height),
        Radius.circular(barW / 2),
      );
      canvas.drawRRect(trackRRect, Paint()..color = trackColor);

      final double pKcal = math.max(0.0, day.proteinG * 4.0);
      final double fKcal = math.max(0.0, day.fatG * 9.0);
      final double cKcal = math.max(0.0, day.carbsG * 4.0);
      final double macroSum = pKcal + fKcal + cKcal;

      final double totalKcal = day.calories > 0 ? day.calories : macroSum;
      if (totalKcal > 1.0) {
        final double totalBarH =
            ((totalKcal / maxVal).clamp(0.03, 1.0) * size.height).toDouble();

        if (macroSum > 1.0) {
          final List<({double share, Color color})> segs =
              <({double share, Color color})>[
            if (pKcal > 0) (share: pKcal / macroSum, color: proteinColor),
            if (fKcal > 0) (share: fKcal / macroSum, color: fatColor),
            if (cKcal > 0) (share: cKcal / macroSum, color: carbsColor),
          ];
          const double gap = 2.0;
          final double usableH =
              math.max(4.0, totalBarH - gap * math.max(0, segs.length - 1));
          double cursorBottom = size.height;

          for (final seg in segs) {
            final double segH = math.max(3.5, usableH * seg.share);
            final double top = math.max(0.0, cursorBottom - segH);
            final RRect segRect = RRect.fromRectAndRadius(
              Rect.fromLTWH(left, top, barW, cursorBottom - top),
              Radius.circular(barW / 2),
            );
            canvas.drawRRect(segRect, Paint()..color = seg.color);
            cursorBottom = top - gap;
            if (cursorBottom <= 0) break;
          }
        } else {
          final RRect fallbackRect = RRect.fromRectAndRadius(
            Rect.fromLTWH(
              left,
              size.height - totalBarH,
              barW,
              totalBarH,
            ),
            Radius.circular(barW / 2),
          );
          canvas.drawRRect(
            fallbackRect,
            Paint()..color = fallbackFillColor,
          );
        }
      }

      // Per-day calorie target tick line across column
      final double targetY =
          size.height * (1.0 - (day.targetCalories / maxVal).clamp(0.05, 0.98));
      final Paint tickPaint = Paint()
        ..color = targetLineColor.withValues(alpha: 0.78)
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(left - 3, targetY),
        Offset(left + barW + 3, targetY),
        tickPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WeeklyNutritionPainter oldDelegate) {
    return oldDelegate.days != days ||
        oldDelegate.proteinColor != proteinColor ||
        oldDelegate.fatColor != fatColor ||
        oldDelegate.carbsColor != carbsColor ||
        oldDelegate.targetLineColor != targetLineColor;
  }
}

class _EnergyBalancePainter extends CustomPainter {
  const _EnergyBalancePainter({
    required this.days,
    required this.intakeColor,
    required this.expenditureColor,
    required this.trackColor,
    required this.gridColor,
  });

  final List<_DailyFocusDatum> days;
  final Color intakeColor;
  final Color expenditureColor;
  final Color trackColor;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (days.isEmpty || size.height <= 4 || size.width <= 4) return;

    double maxVal = 1800.0;
    for (final _DailyFocusDatum d in days) {
      maxVal = math.max(maxVal, math.max(d.calories, d.expenditureKcal));
    }
    maxVal *= 1.14;

    final Paint gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.4)
      ..strokeWidth = 1.0;
    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      gridPaint,
    );

    final double colW = size.width / days.length;
    final double barW = math.min(22.0, colW * 0.50);
    final List<Offset> expPoints = <Offset>[];

    for (int i = 0; i < days.length; i++) {
      final _DailyFocusDatum day = days[i];
      final double cx = colW * i + colW / 2;
      final double left = cx - barW / 2;

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left, 0, barW, size.height),
          Radius.circular(barW / 2),
        ),
        Paint()..color = trackColor,
      );

      if (day.calories > 0) {
        final double barH =
            ((day.calories / maxVal).clamp(0.03, 1.0) * size.height).toDouble();
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(left, size.height - barH, barW, barH),
            Radius.circular(barW / 2),
          ),
          Paint()..color = intakeColor,
        );
      }

      final double expY = size.height *
          (1.0 - (day.expenditureKcal / maxVal).clamp(0.05, 0.96));
      expPoints.add(Offset(cx, expY));
    }

    // Stepped / smooth expenditure dashed line
    final Paint linePaint = Paint()
      ..color = expenditureColor
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < expPoints.length - 1; i++) {
      _drawDashedSegment(canvas, expPoints[i], expPoints[i + 1], linePaint);
    }

    final Paint dotFill = Paint()..color = expenditureColor;
    for (final Offset pt in expPoints) {
      canvas.drawCircle(pt, 3.2, dotFill);
    }
  }

  void _drawDashedSegment(Canvas canvas, Offset a, Offset b, Paint paint) {
    final double dist = (b - a).distance;
    if (dist <= 0.1) return;
    const double dash = 5.0;
    const double gap = 3.5;
    double cursor = 0.0;
    while (cursor < dist) {
      final double end = math.min(dist, cursor + dash);
      final Offset p1 = Offset.lerp(a, b, cursor / dist)!;
      final Offset p2 = Offset.lerp(a, b, end / dist)!;
      canvas.drawLine(p1, p2, paint);
      cursor += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _EnergyBalancePainter oldDelegate) {
    return oldDelegate.days != days ||
        oldDelegate.intakeColor != intakeColor ||
        oldDelegate.expenditureColor != expenditureColor;
  }
}

class _DayNutritionBucket {
  double calories = 0.0;
  double proteinG = 0.0;
  double carbsG = 0.0;
  double fatG = 0.0;
}

class _DailyFocusDatum {
  const _DailyFocusDatum({
    required this.date,
    required this.dateKey,
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.targetCalories,
    required this.expenditureKcal,
  });

  final DateTime date;
  final String dateKey;
  final double calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double targetCalories;
  final double expenditureKcal;
}
