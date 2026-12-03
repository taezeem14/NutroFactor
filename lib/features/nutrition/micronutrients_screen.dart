import 'package:drift/drift.dart' hide Column;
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
import 'package:nutrofactor/core/widgets/rolling_number.dart';
import 'package:nutrofactor/features/expenditure/macro_allocator.dart';

/// Full 20+ Micronutrient, Electrolyte, Macro & Cofactor Dashboard for the selected day.
class MicronutrientsScreen extends ConsumerWidget {
  const MicronutrientsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MonoPalette mono = context.mono;
    final DateTime selectedDate = ref.watch(selectedDateProvider);
    final String dateKey = ref.watch(selectedDateKeyProvider);
    final DailyMacroTotals totals = ref.watch(selectedDayMacroTotalsProvider);
    final MacroTargets targets = ref.watch(effectiveDayTargetsProvider);
    final int effectiveWaterMl = ref.watch(selectedDayEffectiveWaterMlProvider);
    final int waterGoalMl = ref.watch(effectiveWaterGoalMlProvider);
    final DailyHabit? habit = ref.watch(selectedDayHabitProvider).valueOrNull;
    final UserProfile? profile =
        ref.watch(userProfileStreamProvider).valueOrNull;

    final bool isFemale =
        (profile?.sex ?? 'male').toLowerCase().trim() == 'female';
    final String unitSystem = profile?.unitSystem ?? 'metric';

    double micro(String key) => totals.micros[key] ?? 0.0;

    // Sex-adjusted reference daily intakes (NIH / Dietary Reference Intakes)
    final double fiberRda = isFemale ? 25.0 : 38.0;
    const double sugarLimit = 50.0;
    final double satFatLimit = (targets.calories * 0.10 / 9.0).clamp(15.0, 35.0);
    const double sodiumLimit = 2300.0;
    final double potassiumRda = isFemale ? 2600.0 : 3400.0;
    final double magnesiumRda = isFemale ? 320.0 : 420.0;
    const double calciumRda = 1000.0;
    final double ironRda = isFemale ? 18.0 : 8.0;
    final double zincRda = isFemale ? 8.0 : 11.0;
    final double vitARda = isFemale ? 700.0 : 900.0;
    final double vitCRda = isFemale ? 75.0 : 90.0;
    const double vitDRda = 15.0;
    const double vitB12Rda = 2.4;

    final List<_NutrientMetric> macroMetrics = <_NutrientMetric>[
      _NutrientMetric(
        name: 'Calories',
        consumed: totals.calories,
        target: targets.calories.toDouble(),
        unit: 'kcal',
        decimals: 0,
      ),
      _NutrientMetric(
        name: 'Protein',
        consumed: totals.proteinG,
        target: targets.proteinG.toDouble(),
        unit: 'g',
        decimals: 1,
      ),
      _NutrientMetric(
        name: 'Carbohydrates',
        consumed: totals.carbsG,
        target: targets.carbsG.toDouble(),
        unit: 'g',
        decimals: 1,
      ),
      _NutrientMetric(
        name: 'Total Fat',
        consumed: totals.fatG,
        target: targets.fatG.toDouble(),
        unit: 'g',
        decimals: 1,
      ),
      _NutrientMetric(
        name: 'Dietary Fiber',
        consumed: totals.fiberG,
        target: fiberRda,
        unit: 'g',
        decimals: 1,
      ),
      _NutrientMetric(
        name: 'Total Sugars',
        consumed: micro('sugarG'),
        target: sugarLimit,
        unit: 'g',
        decimals: 1,
        isUpperLimit: true,
      ),
      _NutrientMetric(
        name: 'Saturated Fat',
        consumed: micro('satFatG'),
        target: satFatLimit,
        unit: 'g',
        decimals: 1,
        isUpperLimit: true,
      ),
    ];

    final List<_NutrientMetric> mineralMetrics = <_NutrientMetric>[
      _NutrientMetric(
        name: 'Sodium',
        consumed: micro('sodiumMg'),
        target: sodiumLimit,
        unit: 'mg',
        decimals: 0,
        isUpperLimit: true,
      ),
      _NutrientMetric(
        name: 'Potassium',
        consumed: micro('potassiumMg'),
        target: potassiumRda,
        unit: 'mg',
        decimals: 0,
      ),
      _NutrientMetric(
        name: 'Magnesium',
        consumed: micro('magnesiumMg'),
        target: magnesiumRda,
        unit: 'mg',
        decimals: 0,
      ),
      _NutrientMetric(
        name: 'Calcium',
        consumed: micro('calciumMg'),
        target: calciumRda,
        unit: 'mg',
        decimals: 0,
      ),
      _NutrientMetric(
        name: 'Iron',
        consumed: micro('ironMg'),
        target: ironRda,
        unit: 'mg',
        decimals: 1,
      ),
      _NutrientMetric(
        name: 'Zinc',
        consumed: micro('zincMg'),
        target: zincRda,
        unit: 'mg',
        decimals: 1,
      ),
    ];

    final List<_NutrientMetric> vitaminMetrics = <_NutrientMetric>[
      _NutrientMetric(
        name: 'Vitamin A',
        consumed: micro('vitAMcg'),
        target: vitARda,
        unit: 'mcg',
        decimals: 0,
      ),
      _NutrientMetric(
        name: 'Vitamin C',
        consumed: micro('vitCMg'),
        target: vitCRda,
        unit: 'mg',
        decimals: 1,
      ),
      _NutrientMetric(
        name: 'Vitamin D',
        consumed: micro('vitDMcg'),
        target: vitDRda,
        unit: 'mcg',
        decimals: 1,
      ),
      _NutrientMetric(
        name: 'Vitamin B12',
        consumed: micro('vitB12Mcg'),
        target: vitB12Rda,
        unit: 'mcg',
        decimals: 1,
      ),
    ];

    // Overall sufficiency score across non-limit tracked targets + hydration
    final List<double> scoreComponents = <double>[
      for (final _NutrientMetric m in <_NutrientMetric>[
        ...macroMetrics,
        ...mineralMetrics,
        ...vitaminMetrics,
      ])
        if (!m.isUpperLimit && m.target > 0)
          (m.consumed / m.target).clamp(0.0, 1.0),
      if (waterGoalMl > 0) (effectiveWaterMl / waterGoalMl).clamp(0.0, 1.0),
    ];
    final double sufficiencyPct = scoreComponents.isEmpty
        ? 0.0
        : (scoreComponents.fold<double>(0.0, (double a, double b) => a + b) /
                scoreComponents.length) *
            100.0;

    final int targetsMetCount = <_NutrientMetric>[
      ...macroMetrics,
      ...mineralMetrics,
      ...vitaminMetrics,
    ].where((_NutrientMetric m) {
      if (m.target <= 0) return false;
      return m.isUpperLimit
          ? m.consumed <= m.target
          : m.consumed >= m.target * 0.8;
    }).length;

    Future<void> toggleHabitField({
      bool? creatine,
      bool? electrolytes,
      bool? multivitamin,
      bool? omega3,
    }) async {
      HapticService.selection();
      await ref.read(wellnessDaoProvider).upsertDailyHabit(
            DailyHabitsCompanion(
              dateKey: Value<String>(dateKey),
              creatine: Value<bool>(creatine ?? habit?.creatine ?? false),
              electrolytes:
                  Value<bool>(electrolytes ?? habit?.electrolytes ?? false),
              multivitamin:
                  Value<bool>(multivitamin ?? habit?.multivitamin ?? false),
              omega3: Value<bool>(omega3 ?? habit?.omega3 ?? false),
            ),
          );
    }

    return Scaffold(
      backgroundColor: mono.surface,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            HapticService.light();
            Navigator.of(context).maybePop();
          },
          icon: FaIcon(
            FontAwesomeIcons.arrowLeft,
            size: 16,
            color: mono.primary,
          ),
        ),
        title: const Text('Micronutrients'),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: mono.card,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: mono.border,
                    width: mono.borderWidth,
                  ),
                ),
                child: Text(
                  DateFormat('EEE, MMM d').format(selectedDate),
                  style: AppTypography.caption(mono.primary),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: <Widget>[
          // Sufficiency Hero Card
          MonoCard(
            elevated: true,
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'NUTRIENT SUFFICIENCY',
                        style: AppTypography.microLabel(mono.secondary),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: <Widget>[
                          RollingNumber(
                            value: sufficiencyPct,
                            decimals: 0,
                            suffix: '%',
                            style: AppTypography.displayHero(mono.emphasis),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '$targetsMetCount/17 on track',
                            style: AppTypography.caption(mono.secondary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${totals.itemCount} logged ${totals.itemCount == 1 ? 'entry' : 'entries'} · ${isFemale ? 'Female' : 'Male'} DRI targets',
                        style: AppTypography.bodyMuted(mono.secondary),
                      ),
                    ],
                  ),
                ),
                const FaBadge(
                  icon: FontAwesomeIcons.capsules,
                  size: 48,
                  iconSize: 20,
                  inverted: true,
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Section 1: Macros & Fibre
          _SectionCard(
            title: 'MACROS & FIBRE',
            icon: FontAwesomeIcons.fireFlameCurved,
            metrics: macroMetrics,
          ),

          const SizedBox(height: 14),

          // Section 2: Electrolytes & Minerals
          _SectionCard(
            title: 'ELECTROLYTES & MINERALS',
            icon: FontAwesomeIcons.boltLightning,
            metrics: mineralMetrics,
          ),

          const SizedBox(height: 14),

          // Section 3: Vitamins
          _SectionCard(
            title: 'VITAMINS',
            icon: FontAwesomeIcons.sun,
            metrics: vitaminMetrics,
          ),

          const SizedBox(height: 14),

          // Section 4: Wellness & Hydration Cofactors
          MonoCard(
            header: Row(
              children: <Widget>[
                const FaBadge(
                  icon: FontAwesomeIcons.droplet,
                  size: 30,
                  iconSize: 13,
                ),
                const SizedBox(width: 10),
                Text(
                  'WELLNESS & HYDRATION COFACTORS',
                  style: AppTypography.microLabel(mono.primary),
                ),
              ],
            ),
            showHeaderDivider: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                // Effective Hydration Row with quick +250ml action
                _HydrationProgressRow(
                  effectiveMl: effectiveWaterMl,
                  goalMl: waterGoalMl,
                  unitSystem: unitSystem,
                  onQuickAdd: () async {
                    HapticService.medium();
                    await ref.read(nutroActionsProvider).logWater(
                          volumeMl: 250,
                          beverageType: 'water',
                          dateKey: dateKey,
                        );
                  },
                ),
                const SizedBox(height: 14),
                Divider(
                  height: 1,
                  thickness: mono.borderWidth,
                  color: mono.border,
                ),
                const SizedBox(height: 12),
                Text(
                  'DAILY COFACTOR STACK',
                  style: AppTypography.microLabel(mono.secondary),
                ),
                const SizedBox(height: 10),
                _CofactorToggleRow(
                  icon: FontAwesomeIcons.dumbbell,
                  label: 'Creatine Monohydrate',
                  subtitle: '5g daily cellular ATP saturation',
                  checked: habit?.creatine ?? false,
                  onToggle: () => toggleHabitField(
                    creatine: !(habit?.creatine ?? false),
                  ),
                ),
                const SizedBox(height: 8),
                _CofactorToggleRow(
                  icon: FontAwesomeIcons.bolt,
                  label: 'Electrolytes',
                  subtitle: 'Sodium, potassium & magnesium retention',
                  checked: habit?.electrolytes ?? false,
                  onToggle: () => toggleHabitField(
                    electrolytes: !(habit?.electrolytes ?? false),
                  ),
                ),
                const SizedBox(height: 8),
                _CofactorToggleRow(
                  icon: FontAwesomeIcons.pills,
                  label: 'Multivitamin',
                  subtitle: 'Broad-spectrum micronutrient insurance',
                  checked: habit?.multivitamin ?? false,
                  onToggle: () => toggleHabitField(
                    multivitamin: !(habit?.multivitamin ?? false),
                  ),
                ),
                const SizedBox(height: 8),
                _CofactorToggleRow(
                  icon: FontAwesomeIcons.fish,
                  label: 'Omega-3 EPA/DHA',
                  subtitle: 'Essential fatty acids & recovery support',
                  checked: habit?.omega3 ?? false,
                  onToggle: () => toggleHabitField(
                    omega3: !(habit?.omega3 ?? false),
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

class _NutrientMetric {
  const _NutrientMetric({
    required this.name,
    required this.consumed,
    required this.target,
    required this.unit,
    required this.decimals,
    this.isUpperLimit = false,
  });

  final String name;
  final double consumed;
  final double target;
  final String unit;
  final int decimals;
  final bool isUpperLimit;
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.metrics,
  });

  final String title;
  final IconData icon;
  final List<_NutrientMetric> metrics;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return MonoCard(
      header: Row(
        children: <Widget>[
          FaBadge(icon: icon, size: 30, iconSize: 13),
          const SizedBox(width: 10),
          Text(title, style: AppTypography.microLabel(mono.primary)),
          const Spacer(),
          Text(
            '${metrics.length} tracked',
            style: AppTypography.caption(mono.muted),
          ),
        ],
      ),
      showHeaderDivider: true,
      child: Column(
        children: List<Widget>.generate(metrics.length, (int i) {
          return Padding(
            padding: EdgeInsets.only(bottom: i == metrics.length - 1 ? 0 : 12),
            child: _NutrientRow(metric: metrics[i]),
          );
        }),
      ),
    );
  }
}

class _NutrientRow extends StatelessWidget {
  const _NutrientRow({required this.metric});

  final _NutrientMetric metric;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final double ratio =
        metric.target > 0 ? (metric.consumed / metric.target) : 0.0;
    final int pct = (ratio * 100).round();
    final double clampedFill = ratio.clamp(0.0, 1.0);
    final bool overLimit = metric.isUpperLimit && ratio > 1.0;

    final String consumedText = metric.consumed.toStringAsFixed(metric.decimals);
    final String targetText = metric.target.toStringAsFixed(metric.decimals);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Row(
                children: <Widget>[
                  Flexible(
                    child: Text(
                      metric.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.subtitle(mono.primary),
                    ),
                  ),
                  if (metric.isUpperLimit) ...<Widget>[
                    const SizedBox(width: 6),
                    Text(
                      overLimit ? 'OVER LIMIT' : 'LIMIT',
                      style: AppTypography.microLabel(
                        overLimit ? mono.emphasis : mono.muted,
                      ).copyWith(fontSize: 8.5),
                    ),
                  ],
                ],
              ),
            ),
            Text(
              '$consumedText / $targetText ${metric.unit}',
              style: AppTypography.monoNumber(
                mono.secondary,
                size: 12,
                weight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 48,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
              decoration: BoxDecoration(
                color: (pct >= 100 || overLimit)
                    ? mono.emphasis
                    : mono.elevated,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: (pct >= 100 || overLimit)
                      ? mono.emphasis
                      : mono.border,
                  width: mono.borderWidth,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                '$pct%',
                style: AppTypography.monoNumber(
                  (pct >= 100 || overLimit) ? mono.onEmphasis : mono.primary,
                  size: 10.5,
                  weight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            height: 5,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                ColoredBox(color: mono.border),
                Align(
                  alignment: Alignment.centerLeft,
                  child: AnimatedFractionallySizedBox(
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOutCubic,
                    widthFactor: clampedFill,
                    child: ColoredBox(
                      color: overLimit
                          ? mono.emphasis
                          : (ratio >= 0.8 ? mono.emphasis : mono.secondary),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HydrationProgressRow extends StatelessWidget {
  const _HydrationProgressRow({
    required this.effectiveMl,
    required this.goalMl,
    required this.unitSystem,
    required this.onQuickAdd,
  });

  final int effectiveMl;
  final int goalMl;
  final String unitSystem;
  final VoidCallback onQuickAdd;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final double ratio = goalMl > 0 ? effectiveMl / goalMl : 0.0;
    final int pct = (ratio * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Effective Hydration',
                    style: AppTypography.subtitle(mono.primary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${UnitFormatter.formatVolume(effectiveMl, unitSystem)} / ${UnitFormatter.formatVolume(goalMl, unitSystem)} ($pct%)',
                    style: AppTypography.monoNumber(
                      mono.secondary,
                      size: 12,
                      weight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            InkWell(
              onTap: onQuickAdd,
              borderRadius: BorderRadius.circular(8),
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
                      FontAwesomeIcons.plus,
                      size: 10,
                      color: mono.emphasis,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '250 ml',
                      style: AppTypography.caption(mono.primary)
                          .copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            height: 6,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                ColoredBox(color: mono.border),
                Align(
                  alignment: Alignment.centerLeft,
                  child: AnimatedFractionallySizedBox(
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOutCubic,
                    widthFactor: ratio.clamp(0.0, 1.0),
                    child: ColoredBox(color: mono.emphasis),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CofactorToggleRow extends StatelessWidget {
  const _CofactorToggleRow({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.checked,
    required this.onToggle,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final bool checked;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return InkWell(
      onTap: onToggle,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: checked ? mono.elevated : mono.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: checked ? mono.emphasis : mono.border,
            width: mono.borderWidth,
          ),
        ),
        child: Row(
          children: <Widget>[
            FaBadge(
              icon: icon,
              size: 32,
              iconSize: 13,
              inverted: checked,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    label,
                    style: AppTypography.subtitle(mono.primary)
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    subtitle,
                    style: AppTypography.caption(mono.secondary),
                  ),
                ],
              ),
            ),
            FaIcon(
              checked
                  ? FontAwesomeIcons.solidCircleCheck
                  : FontAwesomeIcons.square,
              size: 18,
              color: checked ? mono.emphasis : mono.muted,
            ),
          ],
        ),
      ),
    );
  }
}
