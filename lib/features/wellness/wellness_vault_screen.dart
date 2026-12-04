import 'dart:io';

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
import '../../core/widgets/studio_chrome.dart';
import 'body_metrics_screen.dart';
import 'fasting_timer_card.dart';
import 'photo_vault_screen.dart';
import 'settings_screen.dart';

/// Main Wellness & Vault tab combining the live intermittent fasting dial,
/// 11-site body measurements & photo vault navigation tiles, daily biofeedback
/// & supplement tracker, and local data backup shortcuts.
class WellnessVaultScreen extends ConsumerStatefulWidget {
  const WellnessVaultScreen({super.key});

  @override
  ConsumerState<WellnessVaultScreen> createState() =>
      _WellnessVaultScreenState();
}

class _WellnessVaultScreenState extends ConsumerState<WellnessVaultScreen> {
  bool _exporting = false;

  Future<void> _openSettings() async {
    HapticService.light();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => const SettingsScreen(),
      ),
    );
  }

  Future<void> _openBodyMetrics() async {
    HapticService.light();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => const BodyMetricsScreen(),
      ),
    );
  }

  Future<void> _openPhotoVault() async {
    HapticService.light();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => const PhotoVaultScreen(),
      ),
    );
  }

  Future<void> _quickExportJson() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    HapticService.medium();
    try {
      await ref.read(backupServiceProvider).exportAndShareJson();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Full JSON backup ready to share.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('JSON export failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _quickExportCsv() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    HapticService.medium();
    try {
      await ref.read(backupServiceProvider).exportAndShareCsv();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('CSV logs export ready to share.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('CSV export failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  static int _countExistingVaultPhotos(List<BodyMeasurement> rows) {
    int count = 0;
    for (final BodyMeasurement row in rows) {
      for (final String? path in <String?>[
        row.frontPhotoPath,
        row.sidePhotoPath,
        row.backPhotoPath,
      ]) {
        if (path != null && path.isNotEmpty && File(path).existsSync()) {
          count++;
        }
      }
    }
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final UserProfile? profile = ref.watch(userProfileStreamProvider).valueOrNull;
    final List<BodyMeasurement> measurements =
        ref.watch(bodyMeasurementsStreamProvider).valueOrNull ??
            const <BodyMeasurement>[];

    final String unitSystem = profile?.unitSystem ?? 'metric';
    final String sex = profile?.sex ?? 'male';
    final double heightCm = profile?.heightCm ?? 175.0;
    final bool hasPin =
        profile?.pinHash != null && profile!.pinHash!.trim().isNotEmpty;

    BodyMeasurement? latestMetrics;
    for (final BodyMeasurement row in measurements) {
      if (BodyMetricsScreen.hasAnyCircumference(row)) {
        latestMetrics = row;
        break;
      }
    }
    final double? latestBf = latestMetrics != null
        ? BodyMetricsScreen.resolveNavyBf(
            latestMetrics,
            sex: sex,
            heightCm: heightCm,
          )
        : null;
    final int photoCount = _countExistingVaultPhotos(measurements);

    final Color weightTrendTint =
        mono.studioColors ? mono.accentWeightTrend : mono.emphasis;
    final Color vaultTint =
        mono.studioColors ? mono.accentCarbs : mono.emphasis;

    return Scaffold(
      backgroundColor: mono.canvas,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
          children: <Widget>[
            // Unified Studio Header
            StudioPageHeader(
              eyebrow: 'WELLNESS & VAULT',
              title: 'Biofeedback & Privacy',
              icon: FontAwesomeIcons.heartPulse,
              accentColor: mono.accentHydration,
              actions: <Widget>[
                FaBadge(
                  icon: FontAwesomeIcons.gear,
                  size: 40,
                  iconSize: 16,
                  onTap: _openSettings,
                ),
              ],
            ),

            const SizedBox(height: 16),

            // 1. Live Intermittent Fasting Card
            const FastingTimerCard(),

            const SizedBox(height: 14),

            // 2. 2-Column Feature Grid (Body Measurements & Photo Vault)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(
                    child: MonoCard(
                      accentColor: mono.accentWeightTrend,
                      padding: const EdgeInsets.all(15),
                      onTap: _openBodyMetrics,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              FaBadge(
                                icon: FontAwesomeIcons.rulerCombined,
                                size: 36,
                                iconSize: 15,
                                accentColor: mono.accentWeightTrend,
                              ),
                              FaIcon(
                                FontAwesomeIcons.chevronRight,
                                size: 12,
                                color: mono.muted,
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Body Metrics',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.title(mono.primary).copyWith(
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 4),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              latestBf != null
                                  ? '${latestBf.toStringAsFixed(1)}% Navy BF'
                                  : 'US Navy BF%',
                              style: AppTypography.monoNumber(
                                latestBf != null
                                    ? weightTrendTint
                                    : mono.secondary,
                                size: 16,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            latestMetrics?.waistCm != null
                                ? 'Waist ${UnitFormatter.formatLength(latestMetrics!.waistCm!, unitSystem)}'
                                : 'Log 11 tape sites',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption(mono.secondary),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: MonoCard(
                      accentColor: mono.accentCarbs,
                      padding: const EdgeInsets.all(15),
                      onTap: _openPhotoVault,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              FaBadge(
                                icon: hasPin
                                    ? FontAwesomeIcons.lock
                                    : FontAwesomeIcons.cameraRetro,
                                inverted: hasPin,
                                accentColor: mono.accentCarbs,
                                size: 36,
                                iconSize: 15,
                              ),
                              FaIcon(
                                FontAwesomeIcons.chevronRight,
                                size: 12,
                                color: mono.muted,
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Photo Vault',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.title(mono.primary).copyWith(
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 4),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '$photoCount ${photoCount == 1 ? 'Photo' : 'Photos'}',
                              style: AppTypography.monoNumber(
                                vaultTint,
                                size: 16,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            hasPin ? 'PIN Locked · Local' : 'Unlocked · Local',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.caption(mono.secondary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // 3. Daily Biofeedback & Supplement Card
            const _DailyBiofeedbackCard(),

            const SizedBox(height: 16),

            // 4. Quick Data Backup & Settings Strip
            const StudioSectionHeader(
              title: 'LOCAL DATA OWNERSHIP & PREFERENCES',
              icon: FontAwesomeIcons.database,
            ),
            const SizedBox(height: 8),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(
                    child: _QuickActionTile(
                      icon: FontAwesomeIcons.fileExport,
                      label: 'JSON Backup',
                      sublabel: 'All 11 tables',
                      busy: _exporting,
                      onTap: _quickExportJson,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickActionTile(
                      icon: FontAwesomeIcons.fileCsv,
                      label: 'CSV Logs',
                      sublabel: 'Spreadsheets',
                      busy: _exporting,
                      onTap: _quickExportCsv,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickActionTile(
                      icon: FontAwesomeIcons.sliders,
                      label: 'Settings',
                      sublabel: 'PIN & Alerts',
                      busy: false,
                      onTap: _openSettings,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.sublabel,
    required this.busy,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String sublabel;
  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return MonoCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      onTap: busy ? null : onTap,
      child: Column(
        children: <Widget>[
          FaBadge(icon: icon, size: 34, iconSize: 13),
          const SizedBox(height: 8),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTypography.caption(mono.primary).copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sublabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTypography.caption(mono.muted).copyWith(fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _DailyBiofeedbackCard extends ConsumerStatefulWidget {
  const _DailyBiofeedbackCard();

  @override
  ConsumerState<_DailyBiofeedbackCard> createState() =>
      _DailyBiofeedbackCardState();
}

class _DailyBiofeedbackCardState extends ConsumerState<_DailyBiofeedbackCard> {
  String? _draftDateKey;
  double? _draftSleep;
  double? _draftHunger;
  double? _draftEnergy;
  double? _draftStress;

  void _syncDraftDate(String dateKey) {
    if (_draftDateKey != dateKey) {
      _draftDateKey = dateKey;
      _draftSleep = null;
      _draftHunger = null;
      _draftEnergy = null;
      _draftStress = null;
    }
  }

  Future<void> _saveHabit(DailyHabitsCompanion companion) async {
    await ref.read(wellnessDaoProvider).upsertDailyHabit(companion);
  }

  static String _formatDayHeading(String dateKey) {
    final String todayKey = AppDatabase.formatDateKey(DateTime.now());
    if (dateKey == todayKey) return 'Today';
    try {
      return DateFormat('EEE, MMM d').format(AppDatabase.parseDateKey(dateKey));
    } catch (_) {
      return dateKey;
    }
  }

  static String _ratingLabel(int score, {required bool invertGood}) {
    if (invertGood) {
      return switch (score) {
        1 => '1 · Minimal',
        2 => '2 · Low',
        3 => '3 · Moderate',
        4 => '4 · Elevated',
        _ => '5 · High',
      };
    }
    return switch (score) {
      1 => '1 · Drained',
      2 => '2 · Low',
      3 => '3 · Steady',
      4 => '4 · Strong',
      _ => '5 · Peak',
    };
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final String dateKey = ref.watch(selectedDateKeyProvider);
    final DailyHabit? habit = ref.watch(selectedDayHabitProvider).valueOrNull;

    _syncDraftDate(dateKey);

    final bool creatine = habit?.creatine ?? false;
    final bool electrolytes = habit?.electrolytes ?? false;
    final bool multivitamin = habit?.multivitamin ?? false;
    final bool omega3 = habit?.omega3 ?? false;

    final double sleepHours =
        (_draftSleep ?? habit?.sleepHours ?? 7.5).clamp(3.0, 12.0).toDouble();
    final int hungerScore =
        (_draftHunger ?? (habit?.hungerScore ?? 3).toDouble())
            .round()
            .clamp(1, 5);
    final int energyScore =
        (_draftEnergy ?? (habit?.energyScore ?? 3).toDouble())
            .round()
            .clamp(1, 5);
    final int stressScore =
        (_draftStress ?? (habit?.stressScore ?? 3).toDouble())
            .round()
            .clamp(1, 5);

    final int suppsChecked = (creatine ? 1 : 0) +
        (electrolytes ? 1 : 0) +
        (multivitamin ? 1 : 0) +
        (omega3 ? 1 : 0);

    return MonoCard(
      accentColor: mono.accentHydration,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Header
          Row(
            children: <Widget>[
              FaBadge(
                icon: FontAwesomeIcons.capsules,
                size: 36,
                iconSize: 15,
                accentColor: mono.accentHydration,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'DAILY BIOFEEDBACK & SUPPLEMENTS',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.microLabel(mono.muted),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatDayHeading(dateKey),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.title(mono.primary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                flex: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: suppsChecked == 4 ? mono.emphasis : mono.elevated,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: suppsChecked == 4 ? mono.emphasis : mono.border,
                      width: mono.borderWidth,
                    ),
                  ),
                  child: Text(
                    '$suppsChecked/4 Stack',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.monoNumber(
                      suppsChecked == 4 ? mono.onEmphasis : mono.primary,
                      size: 11,
                      weight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // 4 Interactive Supplement Toggles (2x2 Grid)
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 2.75,
            children: <Widget>[
              _SupplementToggleTile(
                label: 'Creatine',
                icon: FontAwesomeIcons.bolt,
                checked: creatine,
                onTap: () {
                  HapticService.selection();
                  _saveHabit(
                    DailyHabitsCompanion(
                      dateKey: Value<String>(dateKey),
                      creatine: Value<bool>(!creatine),
                    ),
                  );
                },
              ),
              _SupplementToggleTile(
                label: 'Electrolytes',
                icon: FontAwesomeIcons.droplet,
                checked: electrolytes,
                onTap: () {
                  HapticService.selection();
                  _saveHabit(
                    DailyHabitsCompanion(
                      dateKey: Value<String>(dateKey),
                      electrolytes: Value<bool>(!electrolytes),
                    ),
                  );
                },
              ),
              _SupplementToggleTile(
                label: 'Multivitamin',
                icon: FontAwesomeIcons.capsules,
                checked: multivitamin,
                onTap: () {
                  HapticService.selection();
                  _saveHabit(
                    DailyHabitsCompanion(
                      dateKey: Value<String>(dateKey),
                      multivitamin: Value<bool>(!multivitamin),
                    ),
                  );
                },
              ),
              _SupplementToggleTile(
                label: 'Omega-3',
                icon: FontAwesomeIcons.fish,
                checked: omega3,
                onTap: () {
                  HapticService.selection();
                  _saveHabit(
                    DailyHabitsCompanion(
                      dateKey: Value<String>(dateKey),
                      omega3: Value<bool>(!omega3),
                    ),
                  );
                },
              ),
            ],
          ),

          const SizedBox(height: 16),
          Divider(color: mono.border, height: 1),
          const SizedBox(height: 14),

          // Sleep Hours Slider (3-12h)
          _BioSliderRow(
            icon: FontAwesomeIcons.moon,
            label: 'Sleep Duration',
            valueText: '${sleepHours.toStringAsFixed(1)} h',
            value: sleepHours,
            min: 3.0,
            max: 12.0,
            divisions: 18,
            onChanged: (double v) {
              setState(() => _draftSleep = (v * 2).round() / 2.0);
            },
            onChangeEnd: (double v) async {
              final double snapped = (v * 2).round() / 2.0;
              HapticService.selection();
              await _saveHabit(
                DailyHabitsCompanion(
                  dateKey: Value<String>(dateKey),
                  sleepHours: Value<double>(snapped),
                ),
              );
              if (mounted) setState(() => _draftSleep = null);
            },
          ),

          const SizedBox(height: 4),

          // Hunger Slider (1-5)
          _BioSliderRow(
            icon: FontAwesomeIcons.utensils,
            label: 'Hunger',
            valueText: _ratingLabel(hungerScore, invertGood: true),
            value: hungerScore.toDouble(),
            min: 1,
            max: 5,
            divisions: 4,
            onChanged: (double v) {
              setState(() => _draftHunger = v);
            },
            onChangeEnd: (double v) async {
              final int rounded = v.round().clamp(1, 5);
              HapticService.selection();
              await _saveHabit(
                DailyHabitsCompanion(
                  dateKey: Value<String>(dateKey),
                  hungerScore: Value<int>(rounded),
                ),
              );
              if (mounted) setState(() => _draftHunger = null);
            },
          ),

          const SizedBox(height: 4),

          // Energy Slider (1-5)
          _BioSliderRow(
            icon: FontAwesomeIcons.batteryThreeQuarters,
            label: 'Energy',
            valueText: _ratingLabel(energyScore, invertGood: false),
            value: energyScore.toDouble(),
            min: 1,
            max: 5,
            divisions: 4,
            onChanged: (double v) {
              setState(() => _draftEnergy = v);
            },
            onChangeEnd: (double v) async {
              final int rounded = v.round().clamp(1, 5);
              HapticService.selection();
              await _saveHabit(
                DailyHabitsCompanion(
                  dateKey: Value<String>(dateKey),
                  energyScore: Value<int>(rounded),
                ),
              );
              if (mounted) setState(() => _draftEnergy = null);
            },
          ),

          const SizedBox(height: 4),

          // Stress Slider (1-5)
          _BioSliderRow(
            icon: FontAwesomeIcons.brain,
            label: 'Stress',
            valueText: _ratingLabel(stressScore, invertGood: true),
            value: stressScore.toDouble(),
            min: 1,
            max: 5,
            divisions: 4,
            onChanged: (double v) {
              setState(() => _draftStress = v);
            },
            onChangeEnd: (double v) async {
              final int rounded = v.round().clamp(1, 5);
              HapticService.selection();
              await _saveHabit(
                DailyHabitsCompanion(
                  dateKey: Value<String>(dateKey),
                  stressScore: Value<int>(rounded),
                ),
              );
              if (mounted) setState(() => _draftStress = null);
            },
          ),
        ],
      ),
    );
  }
}

class _SupplementToggleTile extends StatelessWidget {
  const _SupplementToggleTile({
    required this.label,
    required this.icon,
    required this.checked,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool checked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(11),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
          color: checked ? mono.emphasis : mono.elevated,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: checked ? mono.emphasis : mono.border,
            width: mono.borderWidth,
          ),
        ),
        child: Row(
          children: <Widget>[
            FaIcon(
              checked ? FontAwesomeIcons.check : icon,
              size: 13,
              color: checked ? mono.onEmphasis : mono.secondary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.subtitle(
                  checked ? mono.onEmphasis : mono.primary,
                ).copyWith(fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BioSliderRow extends StatelessWidget {
  const _BioSliderRow({
    required this.icon,
    required this.label,
    required this.valueText,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
    required this.onChangeEnd,
  });

  final IconData icon;
  final String label;
  final String valueText;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onChangeEnd;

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
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.subtitle(mono.primary),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  valueText,
                  maxLines: 1,
                  style: AppTypography.monoNumber(
                    mono.emphasis,
                    size: 12,
                    weight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
          ),
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
            onChangeEnd: onChangeEnd,
          ),
        ),
      ],
    );
  }
}
