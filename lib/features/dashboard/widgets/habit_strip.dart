import 'package:drift/drift.dart' show Value;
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

/// Tactile monochrome supplement adherence strip (`Creatine`, `Electrolytes`,
/// `Multivitamin`, `Omega-3`) plus interactive biofeedback summary chip opening
/// the sleep/energy/hunger/stress modal sheet.
class HabitStrip extends ConsumerWidget {
  const HabitStrip({super.key});

  Future<void> _toggleHabit(
    WidgetRef ref, {
    required String dateKey,
    bool? creatine,
    bool? electrolytes,
    bool? multivitamin,
    bool? omega3,
  }) async {
    await HapticService.selection();
    await ref.read(wellnessDaoProvider).upsertDailyHabit(
          DailyHabitsCompanion(
            dateKey: Value<String>(dateKey),
            creatine: creatine != null
                ? Value<bool>(creatine)
                : const Value<bool>.absent(),
            electrolytes: electrolytes != null
                ? Value<bool>(electrolytes)
                : const Value<bool>.absent(),
            multivitamin: multivitamin != null
                ? Value<bool>(multivitamin)
                : const Value<bool>.absent(),
            omega3: omega3 != null
                ? Value<bool>(omega3)
                : const Value<bool>.absent(),
          ),
        );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MonoPalette mono = context.mono;
    final String dateKey = ref.watch(selectedDateKeyProvider);
    final DailyHabit? habit = ref.watch(selectedDayHabitProvider).valueOrNull;

    final bool creatine = habit?.creatine ?? false;
    final bool electrolytes = habit?.electrolytes ?? false;
    final bool multivitamin = habit?.multivitamin ?? false;
    final bool omega3 = habit?.omega3 ?? false;

    final double sleepHours = habit?.sleepHours ?? 7.5;
    final int energyScore = habit?.energyScore ?? 3;
    final int hungerScore = habit?.hungerScore ?? 3;
    final int stressScore = habit?.stressScore ?? 3;

    final int completedCount =
        (creatine ? 1 : 0) +
        (electrolytes ? 1 : 0) +
        (multivitamin ? 1 : 0) +
        (omega3 ? 1 : 0);

    return MonoCard(
      padding: const EdgeInsets.all(16),
      accentColor: mono.accentHabitWeigh,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              FaBadge(
                icon: FontAwesomeIcons.capsules,
                size: 34,
                iconSize: 14,
                accentColor: mono.accentHabitWeigh,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Daily Protocol',
                      style: AppTypography.title(mono.primary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      '$completedCount of 4 supplements logged',
                      style: AppTypography.caption(mono.secondary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: _BiofeedbackChip(
                  sleepHours: sleepHours,
                  energyScore: energyScore,
                  onTap: () {
                    HapticService.selection();
                    _showBiofeedbackSheet(
                      context,
                      dateKey: dateKey,
                      initialSleep: sleepHours,
                      initialEnergy: energyScore,
                      initialHunger: hungerScore,
                      initialStress: stressScore,
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              _HabitPillToggle(
                label: 'Creatine',
                icon: FontAwesomeIcons.bolt,
                active: creatine,
                onTap: () => _toggleHabit(
                  ref,
                  dateKey: dateKey,
                  creatine: !creatine,
                ),
              ),
              _HabitPillToggle(
                label: 'Electrolytes',
                icon: FontAwesomeIcons.droplet,
                active: electrolytes,
                onTap: () => _toggleHabit(
                  ref,
                  dateKey: dateKey,
                  electrolytes: !electrolytes,
                ),
              ),
              _HabitPillToggle(
                label: 'Multivitamin',
                icon: FontAwesomeIcons.capsules,
                active: multivitamin,
                onTap: () => _toggleHabit(
                  ref,
                  dateKey: dateKey,
                  multivitamin: !multivitamin,
                ),
              ),
              _HabitPillToggle(
                label: 'Omega-3',
                icon: FontAwesomeIcons.fish,
                active: omega3,
                onTap: () => _toggleHabit(
                  ref,
                  dateKey: dateKey,
                  omega3: !omega3,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HabitPillToggle extends StatelessWidget {
  const _HabitPillToggle({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final BorderRadius radius = BorderRadius.circular(999);

    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          color: active ? mono.emphasis : mono.elevated,
          borderRadius: radius,
          border: Border.all(
            color: active ? mono.emphasis : mono.border,
            width: mono.borderWidth,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          splashColor: (active ? mono.onEmphasis : mono.primary)
              .withValues(alpha: 0.1),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                FaIcon(
                  active ? FontAwesomeIcons.check : icon,
                  size: 11.5,
                  color: active ? mono.onEmphasis : mono.secondary,
                ),
                const SizedBox(width: 7),
                Text(
                  label,
                  style: AppTypography.subtitle(
                    active ? mono.onEmphasis : mono.primary,
                  ).copyWith(
                    fontSize: 12.5,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BiofeedbackChip extends StatelessWidget {
  const _BiofeedbackChip({
    required this.sleepHours,
    required this.energyScore,
    required this.onTap,
  });

  final double sleepHours;
  final int energyScore;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final BorderRadius radius = BorderRadius.circular(10);

    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          color: mono.elevated,
          borderRadius: radius,
          border: Border.all(color: mono.border, width: mono.borderWidth),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                FaIcon(
                  FontAwesomeIcons.moon,
                  size: 10,
                  color: mono.secondary,
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    'Sleep ${sleepHours.toStringAsFixed(1)}h · Energy $energyScore/5',
                    style: AppTypography.caption(mono.primary).copyWith(
                      fontWeight: FontWeight.w600,
                      fontFeatures: AppTypography.tabularFigures,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _showBiofeedbackSheet(
  BuildContext context, {
  required String dateKey,
  required double initialSleep,
  required int initialEnergy,
  required int initialHunger,
  required int initialStress,
}) {
  return showMonoBottomSheet<void>(
    context: context,
    title: 'Daily Biofeedback',
    subtitle: 'Track sleep duration, energy, hunger & stress signals',
    builder: (BuildContext sheetContext) {
      return _BiofeedbackSheetContent(
        dateKey: dateKey,
        initialSleep: initialSleep,
        initialEnergy: initialEnergy,
        initialHunger: initialHunger,
        initialStress: initialStress,
      );
    },
  );
}

class _BiofeedbackSheetContent extends ConsumerStatefulWidget {
  const _BiofeedbackSheetContent({
    required this.dateKey,
    required this.initialSleep,
    required this.initialEnergy,
    required this.initialHunger,
    required this.initialStress,
  });

  final String dateKey;
  final double initialSleep;
  final int initialEnergy;
  final int initialHunger;
  final int initialStress;

  @override
  ConsumerState<_BiofeedbackSheetContent> createState() =>
      _BiofeedbackSheetContentState();
}

class _BiofeedbackSheetContentState
    extends ConsumerState<_BiofeedbackSheetContent> {
  late double _sleepHours;
  late int _energy;
  late int _hunger;
  late int _stress;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _sleepHours = widget.initialSleep.clamp(3.0, 12.0).toDouble();
    _energy = widget.initialEnergy.clamp(1, 5);
    _hunger = widget.initialHunger.clamp(1, 5);
    _stress = widget.initialStress.clamp(1, 5);
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref.read(wellnessDaoProvider).upsertDailyHabit(
            DailyHabitsCompanion(
              dateKey: Value<String>(widget.dateKey),
              sleepHours: Value<double>(_sleepHours),
              energyScore: Value<int>(_energy),
              hungerScore: Value<int>(_hunger),
              stressScore: Value<int>(_stress),
            ),
          );
      await HapticService.medium();
      if (!mounted) return;
      Navigator.of(context).pop();
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              FaIcon(FontAwesomeIcons.moon, size: 13, color: mono.secondary),
              const SizedBox(width: 8),
              Text(
                'SLEEP DURATION',
                style: AppTypography.microLabel(mono.secondary),
              ),
              const Spacer(),
              Text(
                '${_sleepHours.toStringAsFixed(1)} hrs',
                style: AppTypography.monoNumber(
                  mono.emphasis,
                  size: 18,
                  weight: FontWeight.w700,
                ),
              ),
            ],
          ),
          Slider(
            value: _sleepHours,
            min: 3.0,
            max: 12.0,
            divisions: 18,
            onChanged: (double v) {
              HapticService.selection();
              setState(() => _sleepHours = v);
            },
          ),
          const SizedBox(height: 14),
          _RatingSelectorRow(
            icon: FontAwesomeIcons.batteryFull,
            label: 'ENERGY',
            lowLabel: 'Low',
            highLabel: 'Peak',
            value: _energy,
            onChanged: (int v) {
              HapticService.selection();
              setState(() => _energy = v);
            },
          ),
          const SizedBox(height: 14),
          _RatingSelectorRow(
            icon: FontAwesomeIcons.utensils,
            label: 'HUNGER',
            lowLabel: 'Satiated',
            highLabel: 'High',
            value: _hunger,
            onChanged: (int v) {
              HapticService.selection();
              setState(() => _hunger = v);
            },
          ),
          const SizedBox(height: 14),
          _RatingSelectorRow(
            icon: FontAwesomeIcons.brain,
            label: 'STRESS',
            lowLabel: 'Calm',
            highLabel: 'High',
            value: _stress,
            onChanged: (int v) {
              HapticService.selection();
              setState(() => _stress = v);
            },
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _saving ? null : _save,
              icon: FaIcon(
                FontAwesomeIcons.check,
                size: 14,
                color: mono.onEmphasis,
              ),
              label: Text(_saving ? 'Saving...' : 'Save Biofeedback'),
            ),
          ),
        ],
      ),
    );
  }
}

class _RatingSelectorRow extends StatelessWidget {
  const _RatingSelectorRow({
    required this.icon,
    required this.label,
    required this.lowLabel,
    required this.highLabel,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final String lowLabel;
  final String highLabel;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            FaIcon(icon, size: 12, color: mono.secondary),
            const SizedBox(width: 8),
            Text(label, style: AppTypography.microLabel(mono.secondary)),
            const Spacer(),
            Text(
              '$lowLabel  ·  $highLabel',
              style: AppTypography.caption(mono.muted).copyWith(fontSize: 10.5),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            for (int score = 1; score <= 5; score++)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(right: score == 5 ? 0 : 8),
                  child: GestureDetector(
                    onTap: () => onChanged(score),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      height: 40,
                      decoration: BoxDecoration(
                        color: score == value ? mono.emphasis : mono.card,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: score == value ? mono.emphasis : mono.border,
                          width: mono.borderWidth,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '$score',
                          style: AppTypography.monoNumber(
                            score == value ? mono.onEmphasis : mono.primary,
                            size: 14,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
