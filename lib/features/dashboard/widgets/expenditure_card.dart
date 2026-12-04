import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import 'package:nutrofactor/core/widgets/rolling_number.dart';
import 'package:nutrofactor/core/widgets/studio_chrome.dart';
import 'package:nutrofactor/features/expenditure/tdee_engine.dart';

/// Dashboard telemetry card surfacing live Adaptive Expenditure (TDEE),
/// solver confidence, 7-day TDEE delta, EWMA Trend Weight vs latest Raw Scale
/// Weight, and direct "+ Weigh In" and "Check-In" triggers.
class ExpenditureCard extends ConsumerWidget {
  const ExpenditureCard({
    super.key,
    this.onOpenCheckIn,
  });

  final VoidCallback? onOpenCheckIn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MonoPalette mono = context.mono;
    final UserProfile? profile = ref.watch(userProfileStreamProvider).valueOrNull;
    final List<ExpenditureLog> expLogs =
        ref.watch(expenditureLogsStreamProvider).valueOrNull ??
            const <ExpenditureLog>[];
    final List<WeightLog> weightLogs =
        ref.watch(weightLogsStreamProvider).valueOrNull ?? const <WeightLog>[];
    final ExpenditureLog? latestExp = ref.watch(latestExpenditureLogProvider);
    final WeightLog? latestWeight = ref.watch(latestWeightLogProvider);
    final double trendWeightKg = ref.watch(latestTrendWeightKgProvider);
    final String unitSystem = profile?.unitSystem ?? 'metric';

    final double currentTdee = latestExp?.expenditureKcal ??
        (profile != null
            ? TdeeEngine.calculateColdStartTdee(
                weightKg: trendWeightKg,
                heightCm: profile.heightCm,
                age: profile.age,
                sex: profile.sex,
                activityMultiplier: profile.activityMultiplier,
              )
            : 2250.0);

    final int confidencePct =
        ((latestExp?.confidenceScore ?? 0.0).clamp(0.0, 1.0) * 100.0).round();

    final double? tdee7dDelta = _compute7DayTdeeDelta(expLogs);
    final double? trend7dDeltaKg = _compute7DayTrendDeltaKg(weightLogs);

    final String scaleSubtitle;
    if (latestWeight == null) {
      scaleSubtitle = 'No weigh-ins yet';
    } else {
      final DateTime loggedDate = AppDatabase.parseDateKey(latestWeight.dateKey);
      final DateTime now = DateTime.now();
      final DateTime today = DateTime(now.year, now.month, now.day);
      final int daysAgo = today.difference(loggedDate).inDays;
      if (daysAgo == 0) {
        scaleSubtitle = 'Logged today';
      } else if (daysAgo == 1) {
        scaleSubtitle = 'Yesterday';
      } else if (daysAgo > 1 && daysAgo < 7) {
        scaleSubtitle = '${daysAgo}d ago';
      } else {
        scaleSubtitle = DateFormat('MMM d').format(loggedDate);
      }
    }

    return MonoCard(
      padding: const EdgeInsets.all(16),
      accentColor: mono.accentExpenditure,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              FaBadge(
                icon: FontAwesomeIcons.fireFlameCurved,
                size: 36,
                iconSize: 15,
                accentColor: mono.accentExpenditure,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Adaptive Expenditure',
                      style: AppTypography.title(mono.primary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      'Rolling 14-day energy balance',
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
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                    decoration: BoxDecoration(
                      color: mono.elevated,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: confidencePct >= 70 ? mono.primary : mono.border,
                        width: mono.borderWidth,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        FaIcon(
                          FontAwesomeIcons.gaugeHigh,
                          size: 10,
                          color: mono.primary,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '$confidencePct% CONF',
                          style: AppTypography.microLabel(mono.primary).copyWith(
                            fontSize: 9.5,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      RollingNumber(
                        value: currentTdee,
                        decimals: 0,
                        style: AppTypography.monoNumber(
                          mono.studioColors
                              ? mono.accentExpenditure
                              : mono.emphasis,
                          size: 32,
                          weight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          'kcal/day',
                          style: AppTypography.subtitle(mono.secondary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                flex: 0,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _DeltaPill(deltaKcal: tdee7dDelta),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: _WeightMetricTile(
                  icon: FontAwesomeIcons.waveSquare,
                  label: 'EWMA TREND',
                  accentColor: mono.accentWeightTrend,
                  valueText: latestWeight != null
                      ? UnitFormatter.formatWeight(trendWeightKg, unitSystem)
                      : '-- ${UnitFormatter.weightUnit(unitSystem)}',
                  subtext: trend7dDeltaKg != null
                      ? '${trend7dDeltaKg >= 0 ? '+' : ''}${UnitFormatter.displayWeight(trend7dDeltaKg, unitSystem).toStringAsFixed(1)} ${UnitFormatter.weightUnit(unitSystem)} / 7d'
                      : 'Smoothed baseline',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _WeightMetricTile(
                  icon: FontAwesomeIcons.weightScale,
                  label: 'SCALE WEIGHT',
                  valueText: latestWeight != null
                      ? UnitFormatter.formatWeight(
                          latestWeight.rawWeightKg,
                          unitSystem,
                        )
                      : '-- ${UnitFormatter.weightUnit(unitSystem)}',
                  subtext: scaleSubtitle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                flex: 3,
                child: SizedBox(
                  height: 44,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      HapticService.light();
                      showWeightLogSheet(context, ref);
                    },
                    icon: FaIcon(
                      FontAwesomeIcons.plus,
                      size: 13,
                      color: mono.onEmphasis,
                    ),
                    label: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Weigh In', maxLines: 1),
                    ),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 44,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      HapticService.light();
                      if (onOpenCheckIn != null) {
                        onOpenCheckIn!();
                      } else {
                        ref.read(navTabIndexProvider.notifier).state = 3;
                      }
                    },
                    icon: FaIcon(
                      FontAwesomeIcons.clipboardCheck,
                      size: 13,
                      color: mono.primary,
                    ),
                    label: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Check-In', maxLines: 1),
                    ),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static double? _compute7DayTdeeDelta(List<ExpenditureLog> logsDesc) {
    if (logsDesc.length < 2) return null;
    final ExpenditureLog latest = logsDesc.first;
    final DateTime latestDate = AppDatabase.parseDateKey(latest.dateKey);
    final DateTime targetDate = latestDate.subtract(const Duration(days: 7));

    ExpenditureLog? closest;
    int bestDist = 1 << 30;
    for (int i = 1; i < logsDesc.length; i++) {
      final ExpenditureLog candidate = logsDesc[i];
      final DateTime cDate = AppDatabase.parseDateKey(candidate.dateKey);
      final int daysDiff = latestDate.difference(cDate).inDays;
      if (daysDiff < 1 || daysDiff > 14) continue;
      final int dist = (cDate.difference(targetDate).inDays).abs();
      if (dist < bestDist) {
        bestDist = dist;
        closest = candidate;
      }
    }
    if (closest == null) return null;
    return latest.expenditureKcal - closest.expenditureKcal;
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
}

class _DeltaPill extends StatelessWidget {
  const _DeltaPill({required this.deltaKcal});

  final double? deltaKcal;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    if (deltaKcal == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: mono.elevated,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: mono.border, width: mono.borderWidth),
        ),
        child: Text(
          '7d Baseline',
          style: AppTypography.caption(mono.secondary),
        ),
      );
    }

    final int rounded = deltaKcal!.round();
    final IconData icon = rounded > 5
        ? FontAwesomeIcons.arrowTrendUp
        : (rounded < -5
            ? FontAwesomeIcons.arrowTrendDown
            : FontAwesomeIcons.minus);
    final String sign = rounded > 0 ? '+' : '';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: mono.elevated,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: mono.border, width: mono.borderWidth),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          FaIcon(icon, size: 10, color: mono.primary),
          const SizedBox(width: 5),
          Text(
            '$sign$rounded kcal · 7d',
            style: AppTypography.caption(mono.primary).copyWith(
              fontWeight: FontWeight.w600,
              fontFeatures: AppTypography.tabularFigures,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeightMetricTile extends StatelessWidget {
  const _WeightMetricTile({
    required this.icon,
    required this.label,
    required this.valueText,
    required this.subtext,
    this.accentColor,
  });

  final IconData icon;
  final String label;
  final String valueText;
  final String subtext;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final Color? effectiveAccent =
        (accentColor != null && mono.studioColors) ? accentColor : null;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: mono.elevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: effectiveAccent != null
              ? effectiveAccent.withValues(alpha: 0.35)
              : mono.border,
          width: mono.borderWidth,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              FaIcon(
                icon,
                size: 11,
                color: effectiveAccent ?? mono.secondary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.microLabel(mono.secondary).copyWith(
                    fontSize: 9.5,
                  ),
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
              valueText,
              style: AppTypography.monoNumber(
                effectiveAccent ?? mono.emphasis,
                size: 17,
                weight: FontWeight.w700,
              ),
              maxLines: 1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtext,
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

/// Opens the monochrome scale weigh-in modal bottom sheet wired directly to
/// [NutroActions.logWeight].
Future<void> showWeightLogSheet(BuildContext context, WidgetRef ref) {
  final DateTime selectedDate = ref.read(selectedDateProvider);
  final String formattedDate = DateFormat('EEE, MMM d').format(selectedDate);

  return showMonoBottomSheet<void>(
    context: context,
    title: 'Log Scale Weight',
    subtitle: 'Updates EWMA trend & adaptive expenditure · $formattedDate',
    builder: (BuildContext sheetContext) {
      return const _WeightLogSheetContent();
    },
  );
}

class _WeightLogSheetContent extends ConsumerStatefulWidget {
  const _WeightLogSheetContent();

  @override
  ConsumerState<_WeightLogSheetContent> createState() =>
      _WeightLogSheetContentState();
}

class _WeightLogSheetContentState
    extends ConsumerState<_WeightLogSheetContent> {
  late final TextEditingController _weightController;
  late final TextEditingController _bodyFatController;
  late final TextEditingController _noteController;

  String? _errorText;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final UserProfile? profile = ref.read(userProfileStreamProvider).valueOrNull;
    final WeightLog? latest = ref.read(latestWeightLogProvider);
    final String unitSystem = profile?.unitSystem ?? 'metric';

    final double initialWeightDisplay = latest != null
        ? UnitFormatter.displayWeight(latest.rawWeightKg, unitSystem)
        : UnitFormatter.displayWeight(75.0, unitSystem);

    _weightController = TextEditingController(
      text: initialWeightDisplay.toStringAsFixed(1),
    );
    _bodyFatController = TextEditingController(
      text: latest?.bodyFatPct != null
          ? latest!.bodyFatPct!.toStringAsFixed(1)
          : '',
    );
    _noteController = TextEditingController();
  }

  @override
  void dispose() {
    _weightController.dispose();
    _bodyFatController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _nudgeWeight(double delta) {
    HapticService.selection();
    final double current =
        double.tryParse(_weightController.text.trim()) ?? 75.0;
    final double updated = (current + delta).clamp(20.0, 700.0).toDouble();
    setState(() {
      _weightController.text = updated.toStringAsFixed(1);
      _errorText = null;
    });
  }

  Future<void> _submit() async {
    final UserProfile? profile = ref.read(userProfileStreamProvider).valueOrNull;
    final String unitSystem = profile?.unitSystem ?? 'metric';
    final double? rawInput = double.tryParse(_weightController.text.trim());

    if (rawInput == null || rawInput <= 0) {
      setState(() => _errorText = 'Enter a valid scale weight.');
      return;
    }

    final double weightKg =
        UnitFormatter.inputWeightToKg(rawInput, unitSystem);
    if (weightKg < 25.0 || weightKg > 350.0) {
      setState(
        () => _errorText =
            'Weight must be between ${UnitFormatter.formatWeight(25, unitSystem, decimals: 0)} and ${UnitFormatter.formatWeight(350, unitSystem, decimals: 0)}.',
      );
      return;
    }

    double? bodyFatPct;
    final String bfRaw = _bodyFatController.text.trim();
    if (bfRaw.isNotEmpty) {
      final double? parsedBf = double.tryParse(bfRaw);
      if (parsedBf == null || parsedBf < 3.0 || parsedBf > 65.0) {
        setState(() => _errorText = 'Body fat % must be between 3% and 65%.');
        return;
      }
      bodyFatPct = parsedBf;
    }

    final String noteTrimmed = _noteController.text.trim();

    setState(() {
      _saving = true;
      _errorText = null;
    });

    try {
      await ref.read(nutroActionsProvider).logWeight(
            rawWeightKg: double.parse(weightKg.toStringAsFixed(2)),
            bodyFatPct: bodyFatPct,
            note: noteTrimmed.isEmpty ? null : noteTrimmed,
          );
      await HapticService.medium();
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Logged ${UnitFormatter.formatWeight(weightKg, unitSystem)} · Trend & TDEE updated',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _errorText = 'Failed to save weigh-in: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final UserProfile? profile = ref.watch(userProfileStreamProvider).valueOrNull;
    final String unitSystem = profile?.unitSystem ?? 'metric';
    final String unitLabel = UnitFormatter.weightUnit(unitSystem);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          StudioSectionHeader(
            title: 'Scale Weight ($unitLabel)',
            icon: FontAwesomeIcons.weightScale,
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _weightController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
            style: AppTypography.displayMetric(mono.emphasis),
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              suffixText: unitLabel,
              suffixStyle: AppTypography.title(mono.secondary),
              hintText: unitLabel == 'lb' ? '165.0' : '75.0',
            ),
            onChanged: (_) {
              if (_errorText != null) {
                setState(() => _errorText = null);
              }
            },
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              for (final double delta in const <double>[-0.5, -0.1, 0.1, 0.5])
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: delta == 0.5 ? 0 : 8,
                    ),
                    child: OutlinedButton(
                      onPressed: _saving ? null : () => _nudgeWeight(delta),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 38),
                        padding: EdgeInsets.zero,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${delta > 0 ? '+' : ''}${delta.toStringAsFixed(1)}',
                          style: AppTypography.monoNumber(mono.primary, size: 13),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'BODY FAT % (OPT.)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.microLabel(mono.secondary),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _bodyFatController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      ],
                      style: AppTypography.monoNumber(mono.primary, size: 15),
                      decoration: const InputDecoration(
                        hintText: '15.0',
                        suffixText: '%',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'NOTE (OPTIONAL)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.microLabel(mono.secondary),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _noteController,
                      style: AppTypography.body(mono.primary),
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'Morning fasted',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_errorText != null) ...<Widget>[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: mono.card,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: mono.emphasis,
                  width: mono.borderWidth,
                ),
              ),
              child: Text(
                _errorText!,
                style: AppTypography.caption(mono.emphasis),
              ),
            ),
          ],
          const SizedBox(height: 18),
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _saving ? null : _submit,
              icon: _saving
                  ? SizedBox(
                      width: 15,
                      height: 15,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: mono.onEmphasis,
                      ),
                    )
                  : FaIcon(
                      FontAwesomeIcons.check,
                      size: 14,
                      color: mono.onEmphasis,
                    ),
              label: Text(_saving ? 'Saving...' : 'Save Weigh-In'),
            ),
          ),
        ],
      ),
    );
  }
}
