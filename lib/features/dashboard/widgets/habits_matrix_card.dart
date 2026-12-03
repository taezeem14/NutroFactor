import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:nutrofactor/core/database/app_database.dart';
import 'package:nutrofactor/core/providers/app_providers.dart';
import 'package:nutrofactor/core/theme/app_colors.dart';
import 'package:nutrofactor/core/theme/app_typography.dart';
import 'package:nutrofactor/core/widgets/fa_badge.dart';
import 'package:nutrofactor/core/widgets/mono_card.dart';
import 'package:nutrofactor/features/dashboard/widgets/dashboard_range_providers.dart';

/// 2x2 responsive 30-day micro-heatmap matrix summarizing daily adherence across
/// Weigh-In, Food Logging, Steps Goal, and Hydration habits.
class HabitsMatrixCard extends ConsumerWidget {
  const HabitsMatrixCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MonoPalette mono = context.mono;
    final DateTime selectedDate = ref.watch(selectedDateProvider);
    final window = buildDashboardDateWindow(selectedDate, 30);

    final UserProfile? profile =
        ref.watch(userProfileStreamProvider).valueOrNull;
    final int stepGoal = math.max(1000, profile?.dailyStepGoal ?? 10000);
    final int waterGoalMl = math.max(500, ref.watch(effectiveWaterGoalMlProvider));

    final List<WeightLog> weights =
        ref.watch(weightLogsStreamProvider).valueOrNull ?? const <WeightLog>[];
    final List<FoodLog> foodLogs =
        ref.watch(foodLogsRangeProvider(window.range)).valueOrNull ??
            const <FoodLog>[];
    final List<StepLog> stepLogs =
        ref.watch(stepLogsRangeProvider(window.range)).valueOrNull ??
            const <StepLog>[];
    final List<WaterLog> waterLogs =
        ref.watch(waterLogsRangeProvider(window.range)).valueOrNull ??
            const <WaterLog>[];

    final Set<String> weightDates = <String>{
      for (final WeightLog w in weights) w.dateKey,
    };

    final Set<String> foodDates = <String>{
      for (final FoodLog f in foodLogs) f.dateKey,
    };

    final Map<String, int> stepsByDate = <String, int>{
      for (final StepLog s in stepLogs)
        s.dateKey: s.sensorSteps + s.manualSteps,
    };

    final Map<String, int> waterByDate = <String, int>{};
    for (final WaterLog w in waterLogs) {
      waterByDate[w.dateKey] = (waterByDate[w.dateKey] ?? 0) + w.effectiveHydrationMl;
    }

    final List<double> weighCells = <double>[
      for (final String k in window.keys) weightDates.contains(k) ? 1.0 : 0.0,
    ];
    final List<double> foodCells = <double>[
      for (final String k in window.keys) foodDates.contains(k) ? 1.0 : 0.0,
    ];
    final List<double> stepCells = <double>[
      for (final String k in window.keys)
        ((stepsByDate[k] ?? 0) / stepGoal).clamp(0.0, 1.0).toDouble(),
    ];
    final List<double> waterCells = <double>[
      for (final String k in window.keys)
        ((waterByDate[k] ?? 0) / waterGoalMl).clamp(0.0, 1.0).toDouble(),
    ];

    return MonoCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              FaBadge(
                icon: FontAwesomeIcons.tableCells,
                size: 32,
                iconSize: 13,
                accentColor: mono.accentHabitWeigh,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Habits',
                      style: AppTypography.title(mono.primary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Last 30 Days',
                      style: AppTypography.caption(mono.secondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: _HabitHeatmapTile(
                  title: 'Weigh-In',
                  icon: FontAwesomeIcons.weightScale,
                  accent: mono.accentHabitWeigh,
                  intensities: weighCells,
                  streak: _computeStreak(weighCells, threshold: 0.8),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _HabitHeatmapTile(
                  title: 'Food Logging',
                  icon: FontAwesomeIcons.utensils,
                  accent: mono.accentHabitFood,
                  intensities: foodCells,
                  streak: _computeStreak(foodCells, threshold: 0.8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: _HabitHeatmapTile(
                  title: 'Steps Goal',
                  icon: FontAwesomeIcons.personWalking,
                  accent: mono.accentSteps,
                  intensities: stepCells,
                  streak: _computeStreak(stepCells, threshold: 0.8),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _HabitHeatmapTile(
                  title: 'Hydration',
                  icon: FontAwesomeIcons.droplet,
                  accent: mono.accentHydration,
                  intensities: waterCells,
                  streak: _computeStreak(waterCells, threshold: 0.8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static int _computeStreak(
    List<double> intensities, {
    required double threshold,
  }) {
    if (intensities.isEmpty) return 0;
    int idx = intensities.length - 1;
    if (intensities[idx] < threshold) {
      if (idx - 1 >= 0 && intensities[idx - 1] >= threshold) {
        idx--;
      } else {
        return 0;
      }
    }
    int streak = 0;
    while (idx >= 0 && intensities[idx] >= threshold) {
      streak++;
      idx--;
    }
    return streak;
  }
}

class _HabitHeatmapTile extends StatelessWidget {
  const _HabitHeatmapTile({
    required this.title,
    required this.icon,
    required this.accent,
    required this.intensities,
    required this.streak,
  });

  final String title;
  final IconData icon;
  final Color accent;
  final List<double> intensities;
  final int streak;

  Color _cellColor(MonoPalette mono, double intensity) {
    if (intensity >= 1.0) {
      return accent;
    }
    if (intensity >= 0.8) {
      return accent.withValues(alpha: 0.82);
    }
    if (intensity >= 0.5) {
      return accent.withValues(alpha: 0.36);
    }
    return mono.border.withValues(alpha: 0.55);
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: mono.elevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: mono.border, width: mono.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              FaIcon(icon, size: 11, color: accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.subtitle(mono.primary).copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            children: <Widget>[
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: streak > 0
                        ? accent.withValues(alpha: 0.14)
                        : mono.card,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: streak > 0
                          ? accent.withValues(alpha: 0.35)
                          : mono.border,
                      width: 0.8,
                    ),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${streak}d streak',
                      style: AppTypography.monoNumber(
                        streak > 0 ? accent : mono.muted,
                        size: 10,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          // 5 rows x 6 columns = 30-day micro-heatmap
          for (int row = 0; row < 5; row++) ...<Widget>[
            Row(
              children: <Widget>[
                for (int col = 0; col < 6; col++) ...<Widget>[
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: _cellColor(
                            mono,
                            (row * 6 + col) < intensities.length
                                ? intensities[row * 6 + col]
                                : 0.0,
                          ),
                          borderRadius: BorderRadius.circular(3.5),
                        ),
                      ),
                    ),
                  ),
                  if (col < 5) const SizedBox(width: 3),
                ],
              ],
            ),
            if (row < 4) const SizedBox(height: 3),
          ],
        ],
      ),
    );
  }
}
