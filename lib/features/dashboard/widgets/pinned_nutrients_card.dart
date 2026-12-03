import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:nutrofactor/core/database/app_database.dart';
import 'package:nutrofactor/core/providers/app_providers.dart';
import 'package:nutrofactor/core/services/haptic_service.dart';
import 'package:nutrofactor/core/theme/app_colors.dart';
import 'package:nutrofactor/core/theme/app_typography.dart';
import 'package:nutrofactor/core/widgets/fa_badge.dart';
import 'package:nutrofactor/core/widgets/mono_bottom_sheet.dart';
import 'package:nutrofactor/core/widgets/mono_card.dart';
import 'package:nutrofactor/features/expenditure/macro_allocator.dart';

/// Supported nutrient keys for the Pinned Nutrients dashboard module.
const List<String> allSupportedNutrientKeys = <String>[
  'calories',
  'proteinG',
  'carbsG',
  'fatG',
  'fiberG',
  'sugarG',
  'satFatG',
  'sodiumMg',
  'potassiumMg',
  'magnesiumMg',
  'calciumMg',
  'ironMg',
  'zincMg',
  'vitAMcg',
  'vitCMg',
  'vitDMcg',
  'vitB12Mcg',
];

/// Studio card rendering customizable macro and micronutrient target bars
/// pinned by the user, with live toggle & reorder sheet.
class PinnedNutrientsCard extends ConsumerWidget {
  const PinnedNutrientsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MonoPalette mono = context.mono;
    final List<String> pinnedKeys = ref.watch(pinnedNutrientsProvider);
    final DailyMacroTotals totals = ref.watch(selectedDayMacroTotalsProvider);
    final MacroTargets targets = ref.watch(effectiveDayTargetsProvider);
    final UserProfile? profile =
        ref.watch(userProfileStreamProvider).valueOrNull;

    final List<String> validKeys = pinnedKeys
        .where((String k) => allSupportedNutrientKeys.contains(k))
        .toList(growable: false);
    final List<String> displayKeys =
        validKeys.isEmpty ? defaultPinnedNutrients : validKeys;

    return MonoCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              FaBadge(
                icon: FontAwesomeIcons.thumbtack,
                size: 32,
                iconSize: 13,
                accentColor: mono.accentProtein,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Pinned Nutrients',
                      style: AppTypography.title(mono.primary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${displayKeys.length} tracked · Daily targets',
                      style: AppTypography.caption(mono.secondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  HapticService.light();
                  _showCustomizePinnedSheet(context, ref);
                },
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: mono.elevated,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: mono.border,
                      width: mono.borderWidth,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      FaIcon(
                        FontAwesomeIcons.sliders,
                        size: 10,
                        color: mono.secondary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Customize',
                        style: AppTypography.caption(mono.primary).copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (int i = 0; i < displayKeys.length; i++) ...<Widget>[
            _PinnedNutrientRow(
              spec: _resolveNutrientSpec(
                key: displayKeys[i],
                totals: totals,
                targets: targets,
                profile: profile,
                mono: mono,
              ),
            ),
            if (i < displayKeys.length - 1) const SizedBox(height: 11),
          ],
        ],
      ),
    );
  }
}

class _PinnedNutrientRow extends StatelessWidget {
  const _PinnedNutrientRow({required this.spec});

  final _NutrientSpec spec;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final String consumedText = spec.decimals == 0
        ? spec.consumed.round().toString()
        : spec.consumed.toStringAsFixed(spec.decimals);
    final String targetText = spec.decimals == 0
        ? spec.target.round().toString()
        : spec.target.toStringAsFixed(spec.decimals);
    final double ratio =
        spec.target > 0 ? (spec.consumed / spec.target) : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                spec.label,
                style: AppTypography.subtitle(mono.primary).copyWith(
                  fontSize: 12.5,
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
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      consumedText,
                      style: AppTypography.monoNumber(
                        mono.emphasis,
                        size: 12.5,
                        weight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      ' / $targetText ${spec.unit}',
                      style: AppTypography.caption(mono.secondary).copyWith(
                        fontSize: 11,
                        fontFeatures: AppTypography.tabularFigures,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        SizedBox(
          height: 11,
          width: double.infinity,
          child: CustomPaint(
            painter: _NutrientTargetBarPainter(
              ratio: ratio,
              fillColor: spec.color,
              trackColor: mono.elevated,
              tickColor: mono.primary,
              borderColor: mono.border,
            ),
          ),
        ),
      ],
    );
  }
}

class _NutrientTargetBarPainter extends CustomPainter {
  const _NutrientTargetBarPainter({
    required this.ratio,
    required this.fillColor,
    required this.trackColor,
    required this.tickColor,
    required this.borderColor,
  });

  final double ratio;
  final Color fillColor;
  final Color trackColor;
  final Color tickColor;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    const double barHeight = 7.0;
    final double top = (size.height - barHeight) / 2;
    final RRect trackRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, top, size.width, barHeight),
      const Radius.circular(999),
    );
    canvas.drawRRect(trackRect, Paint()..color = trackColor);
    canvas.drawRRect(
      trackRect,
      Paint()
        ..color = borderColor.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );

    const double targetFraction = 0.86;
    final double fillFraction;
    if (ratio <= 1.0) {
      fillFraction = (ratio.clamp(0.0, 1.0) * targetFraction).toDouble();
    } else {
      final double overshoot = ((ratio - 1.0) * 0.28).clamp(0.0, 0.14);
      fillFraction = targetFraction + overshoot;
    }

    final double fillW = size.width * fillFraction;
    if (fillW > 1.0) {
      canvas.save();
      canvas.clipRRect(trackRect);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, top, math.max(barHeight, fillW), barHeight),
          const Radius.circular(999),
        ),
        Paint()..color = fillColor,
      );
      canvas.restore();
    }

    // Crisp vertical target tick mark
    final double tickX = size.width * targetFraction;
    canvas.drawLine(
      Offset(tickX, 0.5),
      Offset(tickX, size.height - 0.5),
      Paint()
        ..color = tickColor.withValues(alpha: 0.8)
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _NutrientTargetBarPainter oldDelegate) {
    return oldDelegate.ratio != ratio ||
        oldDelegate.fillColor != fillColor ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.tickColor != tickColor;
  }
}

Future<void> _showCustomizePinnedSheet(BuildContext context, WidgetRef ref) {
  return showMonoBottomSheet<void>(
    context: context,
    title: 'Customize Pinned Nutrients',
    subtitle: 'Pin & reorder any of the 17 tracked nutrients',
    trailing: TextButton(
      onPressed: () {
        HapticService.selection();
        ref
            .read(nutroActionsProvider)
            .setPinnedNutrients(defaultPinnedNutrients);
      },
      child: const Text('Reset'),
    ),
    builder: (BuildContext sheetContext) {
      return const _CustomizePinnedSheetContent();
    },
  );
}

class _CustomizePinnedSheetContent extends ConsumerWidget {
  const _CustomizePinnedSheetContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MonoPalette mono = context.mono;
    final List<String> pinned = ref.watch(pinnedNutrientsProvider);
    final DailyMacroTotals totals = ref.watch(selectedDayMacroTotalsProvider);
    final MacroTargets targets = ref.watch(effectiveDayTargetsProvider);
    final UserProfile? profile =
        ref.watch(userProfileStreamProvider).valueOrNull;

    final List<String> orderedPinned = pinned
        .where((String k) => allSupportedNutrientKeys.contains(k))
        .toList();
    final List<String> unpinned = allSupportedNutrientKeys
        .where((String k) => !orderedPinned.contains(k))
        .toList();

    void saveList(List<String> next) {
      if (next.isEmpty) return;
      ref.read(nutroActionsProvider).setPinnedNutrients(next);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'PINNED (${orderedPinned.length})',
            style: AppTypography.microLabel(mono.secondary),
          ),
          const SizedBox(height: 8),
          for (int i = 0; i < orderedPinned.length; i++) ...<Widget>[
            _CustomizeNutrientTile(
              spec: _resolveNutrientSpec(
                key: orderedPinned[i],
                totals: totals,
                targets: targets,
                profile: profile,
                mono: mono,
              ),
              isPinned: true,
              canMoveUp: i > 0,
              canMoveDown: i < orderedPinned.length - 1,
              canUnpin: orderedPinned.length > 1,
              onMoveUp: () {
                HapticService.selection();
                final List<String> next = List<String>.of(orderedPinned);
                final String moved = next.removeAt(i);
                next.insert(i - 1, moved);
                saveList(next);
              },
              onMoveDown: () {
                HapticService.selection();
                final List<String> next = List<String>.of(orderedPinned);
                final String moved = next.removeAt(i);
                next.insert(i + 1, moved);
                saveList(next);
              },
              onToggle: () {
                if (orderedPinned.length <= 1) return;
                HapticService.selection();
                final List<String> next = List<String>.of(orderedPinned)
                  ..removeAt(i);
                saveList(next);
              },
            ),
            const SizedBox(height: 8),
          ],
          if (unpinned.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              'AVAILABLE TO PIN (${unpinned.length})',
              style: AppTypography.microLabel(mono.secondary),
            ),
            const SizedBox(height: 8),
            for (final String key in unpinned) ...<Widget>[
              _CustomizeNutrientTile(
                spec: _resolveNutrientSpec(
                  key: key,
                  totals: totals,
                  targets: targets,
                  profile: profile,
                  mono: mono,
                ),
                isPinned: false,
                canMoveUp: false,
                canMoveDown: false,
                canUnpin: true,
                onMoveUp: null,
                onMoveDown: null,
                onToggle: () {
                  HapticService.selection();
                  saveList(<String>[...orderedPinned, key]);
                },
              ),
              const SizedBox(height: 8),
            ],
          ],
        ],
      ),
    );
  }
}

class _CustomizeNutrientTile extends StatelessWidget {
  const _CustomizeNutrientTile({
    required this.spec,
    required this.isPinned,
    required this.canMoveUp,
    required this.canMoveDown,
    required this.canUnpin,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onToggle,
  });

  final _NutrientSpec spec;
  final bool isPinned;
  final bool canMoveUp;
  final bool canMoveDown;
  final bool canUnpin;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final String targetStr = spec.decimals == 0
        ? spec.target.round().toString()
        : spec.target.toStringAsFixed(spec.decimals);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: mono.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isPinned ? spec.color.withValues(alpha: 0.45) : mono.border,
          width: mono.borderWidth,
        ),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: spec.color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  spec.label,
                  style: AppTypography.subtitle(mono.primary).copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Target $targetStr ${spec.unit}',
                  style: AppTypography.caption(mono.muted).copyWith(
                    fontSize: 10.5,
                    fontFeatures: AppTypography.tabularFigures,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (isPinned) ...<Widget>[
            _SmallIconButton(
              icon: FontAwesomeIcons.arrowUp,
              enabled: canMoveUp && onMoveUp != null,
              onTap: onMoveUp,
            ),
            const SizedBox(width: 4),
            _SmallIconButton(
              icon: FontAwesomeIcons.arrowDown,
              enabled: canMoveDown && onMoveDown != null,
              onTap: onMoveDown,
            ),
            const SizedBox(width: 6),
          ],
          _SmallIconButton(
            icon: isPinned ? FontAwesomeIcons.minus : FontAwesomeIcons.plus,
            enabled: isPinned ? canUnpin : true,
            highlighted: !isPinned,
            accent: spec.color,
            onTap: onToggle,
          ),
        ],
      ),
    );
  }
}

class _SmallIconButton extends StatelessWidget {
  const _SmallIconButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
    this.highlighted = false,
    this.accent,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback? onTap;
  final bool highlighted;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final BorderRadius radius = BorderRadius.circular(8);
    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: Ink(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: highlighted
              ? (accent ?? mono.emphasis).withValues(alpha: 0.16)
              : mono.elevated,
          borderRadius: radius,
          border: Border.all(
            color: highlighted
                ? (accent ?? mono.emphasis).withValues(alpha: 0.45)
                : mono.border,
            width: mono.borderWidth,
          ),
        ),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: radius,
          child: Center(
            child: FaIcon(
              icon,
              size: 11,
              color: enabled
                  ? (highlighted ? (accent ?? mono.primary) : mono.primary)
                  : mono.muted.withValues(alpha: 0.4),
            ),
          ),
        ),
      ),
    );
  }
}

class _NutrientSpec {
  const _NutrientSpec({
    required this.key,
    required this.label,
    required this.consumed,
    required this.target,
    required this.unit,
    required this.decimals,
    required this.color,
  });

  final String key;
  final String label;
  final double consumed;
  final double target;
  final String unit;
  final int decimals;
  final Color color;
}

_NutrientSpec _resolveNutrientSpec({
  required String key,
  required DailyMacroTotals totals,
  required MacroTargets targets,
  required UserProfile? profile,
  required MonoPalette mono,
}) {
  final bool isFemale =
      (profile?.sex ?? 'male').toLowerCase().trim() == 'female';
  double micro(String k) => totals.micros[k] ?? 0.0;

  return switch (key) {
    'calories' => _NutrientSpec(
        key: key,
        label: 'Calories',
        consumed: totals.calories,
        target: targets.calories.toDouble(),
        unit: 'kcal',
        decimals: 0,
        color: mono.accentExpenditure,
      ),
    'proteinG' => _NutrientSpec(
        key: key,
        label: 'Protein',
        consumed: totals.proteinG,
        target: targets.proteinG.toDouble(),
        unit: 'g',
        decimals: 0,
        color: mono.accentProtein,
      ),
    'carbsG' => _NutrientSpec(
        key: key,
        label: 'Carbohydrates',
        consumed: totals.carbsG,
        target: targets.carbsG.toDouble(),
        unit: 'g',
        decimals: 0,
        color: mono.accentCarbs,
      ),
    'fatG' => _NutrientSpec(
        key: key,
        label: 'Total Fat',
        consumed: totals.fatG,
        target: targets.fatG.toDouble(),
        unit: 'g',
        decimals: 0,
        color: mono.accentFat,
      ),
    'fiberG' => _NutrientSpec(
        key: key,
        label: 'Dietary Fiber',
        consumed: totals.fiberG,
        target: isFemale ? 25.0 : 38.0,
        unit: 'g',
        decimals: 0,
        color: mono.accentCarbs,
      ),
    'sugarG' => _NutrientSpec(
        key: key,
        label: 'Total Sugars',
        consumed: micro('sugarG'),
        target: 50.0,
        unit: 'g',
        decimals: 0,
        color: mono.accentFat,
      ),
    'satFatG' => _NutrientSpec(
        key: key,
        label: 'Saturated Fat',
        consumed: micro('satFatG'),
        target: (targets.calories * 0.10 / 9.0).clamp(15.0, 35.0),
        unit: 'g',
        decimals: 0,
        color: mono.accentFat,
      ),
    'sodiumMg' => _NutrientSpec(
        key: key,
        label: 'Sodium',
        consumed: micro('sodiumMg'),
        target: 2300.0,
        unit: 'mg',
        decimals: 0,
        color: mono.accentExpenditure,
      ),
    'potassiumMg' => _NutrientSpec(
        key: key,
        label: 'Potassium',
        consumed: micro('potassiumMg'),
        target: isFemale ? 2600.0 : 3400.0,
        unit: 'mg',
        decimals: 0,
        color: mono.accentHydration,
      ),
    'magnesiumMg' => _NutrientSpec(
        key: key,
        label: 'Magnesium',
        consumed: micro('magnesiumMg'),
        target: isFemale ? 320.0 : 420.0,
        unit: 'mg',
        decimals: 0,
        color: mono.accentWeightTrend,
      ),
    'calciumMg' => _NutrientSpec(
        key: key,
        label: 'Calcium',
        consumed: micro('calciumMg'),
        target: 1000.0,
        unit: 'mg',
        decimals: 0,
        color: mono.accentProtein,
      ),
    'ironMg' => _NutrientSpec(
        key: key,
        label: 'Iron',
        consumed: micro('ironMg'),
        target: isFemale ? 18.0 : 8.0,
        unit: 'mg',
        decimals: 1,
        color: mono.accentExpenditure,
      ),
    'zincMg' => _NutrientSpec(
        key: key,
        label: 'Zinc',
        consumed: micro('zincMg'),
        target: isFemale ? 8.0 : 11.0,
        unit: 'mg',
        decimals: 1,
        color: mono.accentProtein,
      ),
    'vitAMcg' => _NutrientSpec(
        key: key,
        label: 'Vitamin A',
        consumed: micro('vitAMcg'),
        target: isFemale ? 700.0 : 900.0,
        unit: 'mcg',
        decimals: 0,
        color: mono.accentFat,
      ),
    'vitCMg' => _NutrientSpec(
        key: key,
        label: 'Vitamin C',
        consumed: micro('vitCMg'),
        target: isFemale ? 75.0 : 90.0,
        unit: 'mg',
        decimals: 0,
        color: mono.accentCarbs,
      ),
    'vitDMcg' => _NutrientSpec(
        key: key,
        label: 'Vitamin D',
        consumed: micro('vitDMcg'),
        target: 15.0,
        unit: 'mcg',
        decimals: 1,
        color: mono.accentFat,
      ),
    'vitB12Mcg' => _NutrientSpec(
        key: key,
        label: 'Vitamin B12',
        consumed: micro('vitB12Mcg'),
        target: 2.4,
        unit: 'mcg',
        decimals: 1,
        color: mono.accentWeightTrend,
      ),
    _ => _NutrientSpec(
        key: key,
        label: key,
        consumed: micro(key),
        target: 100.0,
        unit: '',
        decimals: 0,
        color: mono.accentProtein,
      ),
  };
}
