import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:nutrofactor/core/database/app_database.dart';
import 'package:nutrofactor/core/providers/app_providers.dart';
import 'package:nutrofactor/core/services/haptic_service.dart';
import 'package:nutrofactor/core/theme/app_colors.dart';
import 'package:nutrofactor/core/theme/app_typography.dart';
import 'package:nutrofactor/core/widgets/mono_bottom_sheet.dart';
import 'package:nutrofactor/core/widgets/mono_card.dart';
import 'package:nutrofactor/core/widgets/rolling_number.dart';
import 'package:nutrofactor/core/widgets/studio_chrome.dart';
import 'package:nutrofactor/features/expenditure/macro_allocator.dart';

/// Displays the Quick Add direct calorie & macro entry bottom sheet.
Future<void> showQuickAddSheet(
  BuildContext context,
  WidgetRef ref, {
  required String dateKey,
  required int hourSlot,
}) async {
  await showMonoBottomSheet<void>(
    context: context,
    title: 'Quick Add Macros',
    subtitle: 'Log calories & macros directly to ${hourSlot.toString().padLeft(2, '0')}:00',
    maxHeightFactor: 0.90,
    builder: (BuildContext ctx) => _QuickAddSheetBody(
      dateKey: dateKey,
      initialHourSlot: hourSlot,
    ),
  );
}

class _QuickAddSheetBody extends ConsumerStatefulWidget {
  const _QuickAddSheetBody({
    required this.dateKey,
    required this.initialHourSlot,
  });

  final String dateKey;
  final int initialHourSlot;

  @override
  ConsumerState<_QuickAddSheetBody> createState() => _QuickAddSheetBodyState();
}

class _QuickAddSheetBodyState extends ConsumerState<_QuickAddSheetBody> {
  final TextEditingController _nameCtrl =
      TextEditingController(text: 'Quick Add Meal');
  final TextEditingController _proteinCtrl = TextEditingController();
  final TextEditingController _carbsCtrl = TextEditingController();
  final TextEditingController _fatCtrl = TextEditingController();
  final TextEditingController _fiberCtrl = TextEditingController();
  final TextEditingController _caloriesCtrl = TextEditingController();

  late int _hourSlot;
  late String _mealLabel;
  bool _manualCalories = false;
  bool _calorieFirstMode = false;
  bool _isSaving = false;

  static const List<String> _mealLabels = <String>[
    'Breakfast',
    'Lunch',
    'Dinner',
    'Snack',
    'Pre-Workout',
    'Post-Workout',
  ];

  static const List<String> _quickNames = <String>[
    'Quick Add Meal',
    'Restaurant Meal',
    'Protein Shake',
    'Home Cooked Plate',
  ];

  @override
  void initState() {
    super.initState();
    _hourSlot = widget.initialHourSlot.clamp(0, 23);
    _mealLabel = _defaultMealLabel(_hourSlot);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _proteinCtrl.dispose();
    _carbsCtrl.dispose();
    _fatCtrl.dispose();
    _fiberCtrl.dispose();
    _caloriesCtrl.dispose();
    super.dispose();
  }

  double _parse(TextEditingController ctrl) {
    final double? val = double.tryParse(ctrl.text.trim());
    if (val == null || !val.isFinite || val < 0) return 0.0;
    return val;
  }

  double get _computedMacroKcal =>
      (_parse(_proteinCtrl) * 4.0) +
      (_parse(_carbsCtrl) * 4.0) +
      (_parse(_fatCtrl) * 9.0);

  double get _effectiveKcal =>
      (_manualCalories || _calorieFirstMode)
          ? _parse(_caloriesCtrl)
          : _computedMacroKcal;

  void _solveCalorieFirst() {
    final double totalKcal = _parse(_caloriesCtrl);
    final double protein = _parse(_proteinCtrl);
    final double remKcal = (totalKcal - (protein * 4.0)).clamp(0.0, totalKcal);
    final double carbs = (remKcal * 0.60) / 4.0;
    final double fat = (remKcal * 0.40) / 9.0;
    _carbsCtrl.text = carbs > 0 ? carbs.toStringAsFixed(1) : '0';
    _fatCtrl.text = fat > 0 ? fat.toStringAsFixed(1) : '0';
    setState(() {});
  }

  void _onMacroChanged({bool isProtein = false}) {
    if (_calorieFirstMode) {
      if (isProtein) {
        _solveCalorieFirst();
        return;
      } else {
        // User manually adjusted carbs or fat: switch to macro-driven mode.
        _calorieFirstMode = false;
      }
    }
    if (!_manualCalories) {
      final double kcal = _computedMacroKcal;
      _caloriesCtrl.text = kcal > 0 ? kcal.round().toString() : '';
    }
    setState(() {});
  }

  void _fillRemaining(MacroTargets targets, DailyMacroTotals totals) {
    final double remP =
        (targets.proteinG - totals.proteinG).clamp(0.0, 500.0);
    final double remC =
        (targets.carbsG - totals.carbsG).clamp(0.0, 1000.0);
    final double remF = (targets.fatG - totals.fatG).clamp(0.0, 500.0);
    final double remKcal =
        (targets.calories - totals.calories).clamp(0.0, 10000.0);

    if (remP <= 0 && remC <= 0 && remF <= 0 && remKcal <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Daily calorie and macro targets are already met.'),
        ),
      );
      return;
    }

    HapticService.selection();
    final double macroKcal = remP * 4.0 + remC * 4.0 + remF * 9.0;
    setState(() {
      _calorieFirstMode = false;
      _proteinCtrl.text = remP.toStringAsFixed(1);
      _carbsCtrl.text = remC.toStringAsFixed(1);
      _fatCtrl.text = remF.toStringAsFixed(1);
      final double targetKcal = remKcal > 0 ? remKcal : macroKcal;
      _caloriesCtrl.text = targetKcal > 0 ? targetKcal.round().toString() : '';
      _manualCalories = (targetKcal - macroKcal).abs() > 5.0;
    });
  }

  Future<void> _submit() async {
    final double kcal = _effectiveKcal;
    final double protein = _parse(_proteinCtrl);
    final double carbs = _parse(_carbsCtrl);
    final double fat = _parse(_fatCtrl);
    final double fiber = _parse(_fiberCtrl);

    if (kcal <= 0 && protein <= 0 && carbs <= 0 && fat <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter calories or at least one macronutrient value.'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final String name = _nameCtrl.text.trim().isEmpty
          ? 'Quick Add'
          : _nameCtrl.text.trim();

      await ref.read(nutritionDaoProvider).insertFoodLog(
            FoodLogsCompanion.insert(
              dateKey: widget.dateKey,
              hourSlot: _hourSlot,
              mealLabel: Value<String>(_mealLabel),
              foodItemId: const Value<int?>.absent(),
              foodNameSnapshot: name,
              quantityG: 100.0,
              calories: double.parse(kcal.toStringAsFixed(1)),
              proteinG: double.parse(protein.toStringAsFixed(1)),
              carbsG: double.parse(carbs.toStringAsFixed(1)),
              fatG: double.parse(fat.toStringAsFixed(1)),
              fiberG: Value<double>(double.parse(fiber.toStringAsFixed(1))),
            ),
          );

      await ref.read(nutroActionsProvider).refreshExpenditure();
      await ref.read(nutroActionsProvider).syncHomeWidget();
      HapticService.medium();

      if (mounted) {
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final MacroTargets targets = ref.watch(effectiveDayTargetsProvider);
    final DailyMacroTotals totals = ref.watch(selectedDayMacroTotalsProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // Live energy header card
          MonoCard(
            accentColor: mono.accentExpenditure,
            backgroundColor: mono.card,
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        _calorieFirstMode
                            ? 'CALORIE-FIRST (60% C / 40% F)'
                            : _manualCalories
                                ? 'MANUAL CALORIES'
                                : 'AUTO CALORIES (4P + 4C + 9F)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.microLabel(mono.secondary),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: <Widget>[
                          RollingNumber(
                            value: _effectiveKcal,
                            decimals: 0,
                            style: AppTypography.displayMetric(
                              mono.studioColors
                                  ? mono.accentExpenditure
                                  : mono.emphasis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'kcal',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.subtitle(mono.secondary),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    HapticService.selection();
                    setState(() {
                      _calorieFirstMode = false;
                      _manualCalories = !_manualCalories;
                      if (!_manualCalories) {
                        final double kcal = _computedMacroKcal;
                        _caloriesCtrl.text =
                            kcal > 0 ? kcal.round().toString() : '';
                      }
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _manualCalories && !_calorieFirstMode
                          ? mono.emphasis
                          : mono.elevated,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _manualCalories && !_calorieFirstMode
                            ? mono.emphasis
                            : mono.border,
                        width: mono.borderWidth,
                      ),
                    ),
                    child: Text(
                      _manualCalories && !_calorieFirstMode ? 'Manual' : 'Auto',
                      style: AppTypography.caption(
                        _manualCalories && !_calorieFirstMode
                            ? mono.onEmphasis
                            : mono.primary,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // MacroFactor Smart Helpers: Fill Remaining & Calorie-First Auto-Solve
          Row(
            children: <Widget>[
              Expanded(
                child: StudioActionPill(
                  label: 'Fill Remaining',
                  icon: FontAwesomeIcons.bullseye,
                  accentColor: mono.accentCarbs,
                  onTap: () => _fillRemaining(targets, totals),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StudioActionPill(
                  label: 'Calorie-First',
                  icon: FontAwesomeIcons.wandMagicSparkles,
                  accentColor: mono.accentExpenditure,
                  filled: _calorieFirstMode,
                  onTap: () {
                    HapticService.selection();
                    setState(() {
                      _calorieFirstMode = !_calorieFirstMode;
                      if (_calorieFirstMode) {
                        _manualCalories = true;
                        if (_parse(_caloriesCtrl) <= 0 &&
                            _computedMacroKcal > 0) {
                          _caloriesCtrl.text =
                              _computedMacroKcal.round().toString();
                        }
                        _solveCalorieFirst();
                      }
                    });
                  },
                ),
              ),
            ],
          ),

          if (_calorieFirstMode) ...<Widget>[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: mono.card,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: mono.studioColors
                      ? mono.accentExpenditure.withValues(alpha: 0.4)
                      : mono.border,
                  width: mono.borderWidth,
                ),
              ),
              child: Text(
                'Enter Calories & Protein g — remaining kcal automatically distributes 60% Carbs / 40% Fat.',
                style: AppTypography.caption(mono.secondary),
              ),
            ),
          ],

          const SizedBox(height: 14),

          // Name input + quick presets
          TextField(
            controller: _nameCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Entry Name',
              hintText: 'e.g., Restaurant Biryani',
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 30,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _quickNames.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (BuildContext ctx, int idx) {
                final String preset = _quickNames[idx];
                return GestureDetector(
                  onTap: () {
                    HapticService.selection();
                    setState(() => _nameCtrl.text = preset);
                  },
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
                    alignment: Alignment.center,
                    child: Text(
                      preset,
                      style: AppTypography.caption(mono.secondary),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 14),

          // Calories direct override field
          TextField(
            controller: _caloriesCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: AppTypography.monoNumber(mono.emphasis, size: 16),
            onChanged: (String value) {
              if (_calorieFirstMode) {
                _solveCalorieFirst();
              } else {
                setState(() {
                  _manualCalories = value.trim().isNotEmpty;
                });
              }
            },
            decoration: InputDecoration(
              labelText: 'Calories (kcal)',
              hintText: _calorieFirstMode
                  ? 'Enter total calories to solve C & F'
                  : 'Auto-computed from P / C / F',
              prefixIcon: Padding(
                padding: const EdgeInsets.all(14),
                child: FaIcon(
                  FontAwesomeIcons.fireFlameCurved,
                  size: 14,
                  color: mono.studioColors
                      ? mono.accentExpenditure
                      : mono.secondary,
                ),
              ),
              suffixText: 'kcal',
            ),
          ),

          const SizedBox(height: 12),

          // Macro 2x2 grid
          Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: _proteinCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  style: AppTypography.monoNumber(
                    mono.studioColors ? mono.accentProtein : mono.primary,
                    size: 15,
                  ),
                  onChanged: (_) => _onMacroChanged(isProtein: true),
                  decoration: const InputDecoration(
                    labelText: 'Protein',
                    hintText: '0',
                    suffixText: 'g',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _carbsCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  style: AppTypography.monoNumber(
                    mono.studioColors ? mono.accentCarbs : mono.primary,
                    size: 15,
                  ),
                  onChanged: (_) => _onMacroChanged(),
                  decoration: InputDecoration(
                    labelText: _calorieFirstMode ? 'Carbs (60%)' : 'Carbs',
                    hintText: '0',
                    suffixText: 'g',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: _fatCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  style: AppTypography.monoNumber(
                    mono.studioColors ? mono.accentFat : mono.primary,
                    size: 15,
                  ),
                  onChanged: (_) => _onMacroChanged(),
                  decoration: InputDecoration(
                    labelText: _calorieFirstMode ? 'Fat (40%)' : 'Fat',
                    hintText: '0',
                    suffixText: 'g',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _fiberCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  style: AppTypography.monoNumber(mono.primary, size: 15),
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Fiber',
                    hintText: '0',
                    suffixText: 'g',
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Hour slot selector
          Text(
            'TIME SLOT',
            style: AppTypography.microLabel(mono.secondary),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 24,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (BuildContext ctx, int hour) {
                final bool selected = hour == _hourSlot;
                return GestureDetector(
                  onTap: () {
                    HapticService.selection();
                    setState(() {
                      _hourSlot = hour;
                      _mealLabel = _defaultMealLabel(hour);
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: selected ? mono.emphasis : mono.card,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: selected ? mono.emphasis : mono.border,
                        width: mono.borderWidth,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${hour.toString().padLeft(2, '0')}:00',
                      style: AppTypography.monoNumber(
                        selected ? mono.onEmphasis : mono.secondary,
                        size: 12,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 12),

          // Meal label chips
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: _mealLabels.map((String label) {
              final bool selected = label == _mealLabel;
              return GestureDetector(
                onTap: () {
                  HapticService.selection();
                  setState(() => _mealLabel = label);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? mono.emphasis : mono.card,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: selected ? mono.emphasis : mono.border,
                      width: mono.borderWidth,
                    ),
                  ),
                  child: Text(
                    label,
                    style: AppTypography.caption(
                      selected ? mono.onEmphasis : mono.secondary,
                    ).copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 18),

          ElevatedButton.icon(
            onPressed: _isSaving ? null : _submit,
            icon: FaIcon(
              FontAwesomeIcons.check,
              size: 14,
              color: mono.onEmphasis,
            ),
            label: Text(
              _isSaving ? 'Logging...' : 'Log Quick Add (${_effectiveKcal.round()} kcal)',
            ),
          ),
        ],
      ),
    );
  }

  static String _defaultMealLabel(int hour) {
    if (hour >= 5 && hour <= 10) return 'Breakfast';
    if (hour >= 11 && hour <= 14) return 'Lunch';
    if (hour >= 15 && hour <= 17) return 'Snack';
    if (hour >= 18 && hour <= 21) return 'Dinner';
    return 'Late Meal';
  }
}
