import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../expenditure/tdee_engine.dart';

/// 8-site anthropometric measurement tracker with live US Navy Body Fat %,
/// Fat/Lean mass breakdown, unit-system awareness, and delta history.
class BodyMetricsScreen extends ConsumerWidget {
  const BodyMetricsScreen({super.key});

  static bool hasAnyCircumference(BodyMeasurement m) {
    return m.neckCm != null ||
        m.chestCm != null ||
        m.waistCm != null ||
        m.hipsCm != null ||
        m.leftArmCm != null ||
        m.rightArmCm != null ||
        m.leftThighCm != null ||
        m.rightThighCm != null ||
        m.navyBodyFatPct != null;
  }

  static double? resolveNavyBf(
    BodyMeasurement m, {
    required String sex,
    required double heightCm,
  }) {
    if (m.neckCm != null && m.waistCm != null) {
      final double? live = TdeeEngine.calculateNavyBodyFatPct(
        sex: sex,
        heightCm: heightCm,
        neckCm: m.neckCm!,
        waistCm: m.waistCm!,
        hipsCm: m.hipsCm,
      );
      if (live != null) return live;
    }
    return m.navyBodyFatPct;
  }

  Future<void> _openLogSheet(
    BuildContext context, {
    BodyMeasurement? initial,
  }) async {
    HapticService.light();
    await showMonoBottomSheet<void>(
      context: context,
      title: initial == null ? 'Log Measurements' : 'Edit Measurements',
      subtitle: '8-site tape circumferences & live US Navy BF% solver',
      builder: (BuildContext _) => _LogMeasurementsSheet(initial: initial),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    BodyMeasurement entry,
  ) async {
    HapticService.medium();
    final MonoPalette mono = context.mono;
    final bool hasPhotos = (entry.frontPhotoPath?.isNotEmpty ?? false) ||
        (entry.sidePhotoPath?.isNotEmpty ?? false) ||
        (entry.backPhotoPath?.isNotEmpty ?? false);

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(
            'Delete Check-In?',
            style: AppTypography.headline(mono.primary),
          ),
          content: Text(
            hasPhotos
                ? 'Delete measurements for ${entry.dateKey}? This entry also references progress vault photos for that date.'
                : 'Remove body measurement check-in for ${entry.dateKey}? This action cannot be undone.',
            style: AppTypography.body(mono.secondary),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await ref.read(metricsDaoProvider).deleteBodyMeasurement(entry.id);
      HapticService.light();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Deleted check-in (${entry.dateKey}).')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MonoPalette mono = context.mono;
    final UserProfile? profile = ref.watch(userProfileStreamProvider).valueOrNull;
    final String unitSystem = profile?.unitSystem ?? 'metric';
    final String sex = profile?.sex ?? 'male';
    final double heightCm = profile?.heightCm ?? 175.0;
    final double trendWeightKg = ref.watch(latestTrendWeightKgProvider);
    final AsyncValue<List<BodyMeasurement>> measurementsAsync =
        ref.watch(bodyMeasurementsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: Center(
          child: FaBadge(
            icon: FontAwesomeIcons.arrowLeft,
            size: 36,
            iconSize: 15,
            onTap: () {
              HapticService.light();
              Navigator.of(context).maybePop();
            },
          ),
        ),
        title: const Text('Body Measurements'),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: InkWell(
              onTap: () => _openLogSheet(context),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: mono.emphasis,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    FaIcon(
                      FontAwesomeIcons.plus,
                      size: 12,
                      color: mono.onEmphasis,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Log',
                      style: AppTypography.subtitle(mono.onEmphasis).copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: measurementsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object err, StackTrace _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Failed to load body measurements: $err',
              style: AppTypography.body(mono.secondary),
            ),
          ),
        ),
        data: (List<BodyMeasurement> allRows) {
          final List<BodyMeasurement> entries =
              allRows.where(hasAnyCircumference).toList();
          final BodyMeasurement? latest =
              entries.isNotEmpty ? entries.first : null;
          final BodyMeasurement? prior =
              entries.length > 1 ? entries[1] : null;

          final double? latestBf = latest != null
              ? resolveNavyBf(latest, sex: sex, heightCm: heightCm)
              : null;
          final double? priorBf = prior != null
              ? resolveNavyBf(prior, sex: sex, heightCm: heightCm)
              : null;
          final double? bfDelta =
              latestBf != null && priorBf != null ? latestBf - priorBf : null;

          final double? fatMassKg =
              latestBf != null ? trendWeightKg * (latestBf / 100.0) : null;
          final double? leanMassKg =
              fatMassKg != null ? trendWeightKg - fatMassKg : null;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: <Widget>[
              // Hero US Navy Body Fat % Card
              MonoCard(
                elevated: true,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        const FaBadge(
                          icon: FontAwesomeIcons.rulerCombined,
                          inverted: true,
                          size: 38,
                          iconSize: 16,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'US NAVY BODY FAT ESTIMATE',
                                style: AppTypography.microLabel(mono.muted),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                latest != null
                                    ? 'Last check-in · ${_formatDateLabel(latest.dateKey)}'
                                    : 'No anthropometric check-in yet',
                                style: AppTypography.caption(mono.secondary),
                              ),
                            ],
                          ),
                        ),
                        if (bfDelta != null)
                          _DeltaPill(
                            text:
                                '${bfDelta >= 0 ? '+' : ''}${bfDelta.toStringAsFixed(1)}%',
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        if (latestBf != null)
                          RollingNumber(
                            value: latestBf,
                            decimals: 1,
                            suffix: '%',
                            useCommas: false,
                            style: AppTypography.displayHero(mono.emphasis),
                          )
                        else
                          Text(
                            '--.-%',
                            style: AppTypography.displayHero(mono.muted),
                          ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Text(
                              latestBf != null
                                  ? '${sex.toLowerCase() == 'female' ? 'Female' : 'Male'} · Height ${UnitFormatter.formatLength(heightCm, unitSystem, decimals: 0)}'
                                  : sex.toLowerCase() == 'female'
                                      ? 'Log Neck, Waist & Hips to compute US Navy BF%'
                                      : 'Log Neck & Waist to compute US Navy BF%',
                              style: AppTypography.caption(mono.secondary),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Divider(color: mono.border, height: 1),
                    const SizedBox(height: 14),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _CompositionStat(
                            label: 'TREND WEIGHT',
                            value: UnitFormatter.formatWeight(
                              trendWeightKg,
                              unitSystem,
                            ),
                            icon: FontAwesomeIcons.weightScale,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _CompositionStat(
                            label: 'LEAN MASS',
                            value: leanMassKg != null
                                ? UnitFormatter.formatWeight(
                                    leanMassKg,
                                    unitSystem,
                                  )
                                : '--',
                            icon: FontAwesomeIcons.dumbbell,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _CompositionStat(
                            label: 'FAT MASS',
                            value: fatMassKg != null
                                ? UnitFormatter.formatWeight(
                                    fatMassKg,
                                    unitSystem,
                                  )
                                : '--',
                            icon: FontAwesomeIcons.layerGroup,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // 8-Site Circumference Summary Card
              MonoCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                '8-SITE CIRCUMFERENCES',
                                style: AppTypography.microLabel(mono.muted),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Tape Measurements (${UnitFormatter.lengthUnit(unitSystem)})',
                                style: AppTypography.title(mono.primary),
                              ),
                            ],
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () =>
                              _openLogSheet(context, initial: latest),
                          icon: FaIcon(
                            FontAwesomeIcons.plus,
                            size: 12,
                            color: mono.primary,
                          ),
                          label: const Text('Log Measurements'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _SiteSummaryGrid(
                      latest: latest,
                      prior: prior,
                      unitSystem: unitSystem,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // History Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    'CHECK-IN HISTORY',
                    style: AppTypography.microLabel(mono.muted),
                  ),
                  Text(
                    '${entries.length} ${entries.length == 1 ? 'entry' : 'entries'}',
                    style: AppTypography.caption(mono.secondary),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              if (entries.isEmpty)
                MonoCard(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: <Widget>[
                      const FaBadge(
                        icon: FontAwesomeIcons.rulerHorizontal,
                        size: 46,
                        iconSize: 18,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Start Your Measurement Baseline',
                        style: AppTypography.title(mono.primary),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Track circumference shifts across all 8 anatomical sites to detect recomposition even when scale weight plateaus.',
                        textAlign: TextAlign.center,
                        style: AppTypography.bodyMuted(mono.secondary),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () => _openLogSheet(context),
                        icon: FaIcon(
                          FontAwesomeIcons.plus,
                          size: 13,
                          color: mono.onEmphasis,
                        ),
                        label: const Text('Log Measurements'),
                      ),
                    ],
                  ),
                )
              else
                ...List<Widget>.generate(entries.length, (int index) {
                  final BodyMeasurement entry = entries[index];
                  final BodyMeasurement? prev =
                      index + 1 < entries.length ? entries[index + 1] : null;
                  final double? entryBf = resolveNavyBf(
                    entry,
                    sex: sex,
                    heightCm: heightCm,
                  );
                  final double? prevBf = prev != null
                      ? resolveNavyBf(prev, sex: sex, heightCm: heightCm)
                      : null;
                  final double? deltaBf = entryBf != null && prevBf != null
                      ? entryBf - prevBf
                      : null;
                  final double? deltaWaistCm =
                      entry.waistCm != null && prev?.waistCm != null
                          ? entry.waistCm! - prev!.waistCm!
                          : null;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: MonoCard(
                      padding: const EdgeInsets.all(14),
                      onTap: () => _openLogSheet(context, initial: entry),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              FaBadge(
                                icon: FontAwesomeIcons.calendarDay,
                                size: 34,
                                iconSize: 13,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      _formatDateLabel(entry.dateKey),
                                      style: AppTypography.title(mono.primary)
                                          .copyWith(fontSize: 15),
                                    ),
                                    Text(
                                      _siteCountSummary(entry),
                                      style: AppTypography.caption(
                                        mono.secondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Edit',
                                onPressed: () =>
                                    _openLogSheet(context, initial: entry),
                                icon: FaIcon(
                                  FontAwesomeIcons.penToSquare,
                                  size: 14,
                                  color: mono.secondary,
                                ),
                              ),
                              IconButton(
                                tooltip: 'Delete',
                                onPressed: () =>
                                    _confirmDelete(context, ref, entry),
                                icon: FaIcon(
                                  FontAwesomeIcons.trashCan,
                                  size: 14,
                                  color: mono.secondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: _HistoryMetricChip(
                                  label: 'WAIST',
                                  value: entry.waistCm != null
                                      ? UnitFormatter.formatLength(
                                          entry.waistCm!,
                                          unitSystem,
                                        )
                                      : '--',
                                  delta: deltaWaistCm != null
                                      ? _formatSignedLengthDelta(
                                          deltaWaistCm,
                                          unitSystem,
                                        )
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _HistoryMetricChip(
                                  label: 'US NAVY BF%',
                                  value: entryBf != null
                                      ? '${entryBf.toStringAsFixed(1)}%'
                                      : '--',
                                  delta: deltaBf != null
                                      ? '${deltaBf >= 0 ? '+' : ''}${deltaBf.toStringAsFixed(1)}%'
                                      : null,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }

  static String _formatDateLabel(String dateKey) {
    try {
      final DateTime dt = AppDatabase.parseDateKey(dateKey);
      return DateFormat('EEE, MMM d, y').format(dt);
    } catch (_) {
      return dateKey;
    }
  }

  static String _siteCountSummary(BodyMeasurement m) {
    final List<String> logged = <String>[
      if (m.neckCm != null) 'Neck',
      if (m.chestCm != null) 'Chest',
      if (m.waistCm != null) 'Waist',
      if (m.hipsCm != null) 'Hips',
      if (m.leftArmCm != null) 'L Arm',
      if (m.rightArmCm != null) 'R Arm',
      if (m.leftThighCm != null) 'L Thigh',
      if (m.rightThighCm != null) 'R Thigh',
    ];
    if (logged.isEmpty) return 'No tape sites logged';
    if (logged.length <= 4) return logged.join(' · ');
    return '${logged.length} of 8 sites logged';
  }

  static String _formatSignedLengthDelta(double deltaCm, String unitSystem) {
    final double display = UnitFormatter.displayLength(deltaCm, unitSystem);
    final String sign = display >= 0 ? '+' : '';
    return '$sign${display.toStringAsFixed(1)} ${UnitFormatter.lengthUnit(unitSystem)}';
  }
}

class _CompositionStat extends StatelessWidget {
  const _CompositionStat({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: mono.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: mono.border, width: mono.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              FaIcon(icon, size: 11, color: mono.muted),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.microLabel(mono.muted).copyWith(
                    fontSize: 9,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTypography.monoNumber(
              mono.emphasis,
              size: 15,
              weight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _DeltaPill extends StatelessWidget {
  const _DeltaPill({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: mono.card,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: mono.border, width: mono.borderWidth),
      ),
      child: Text(
        text,
        style: AppTypography.caption(mono.primary).copyWith(
          fontWeight: FontWeight.w700,
          fontFeatures: AppTypography.tabularFigures,
        ),
      ),
    );
  }
}

class _SiteSummaryGrid extends StatelessWidget {
  const _SiteSummaryGrid({
    required this.latest,
    required this.prior,
    required this.unitSystem,
  });

  final BodyMeasurement? latest;
  final BodyMeasurement? prior;
  final String unitSystem;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final List<({String label, double? current, double? previous})> sites =
        <({String label, double? current, double? previous})>[
      (label: 'Neck', current: latest?.neckCm, previous: prior?.neckCm),
      (label: 'Chest', current: latest?.chestCm, previous: prior?.chestCm),
      (label: 'Waist', current: latest?.waistCm, previous: prior?.waistCm),
      (label: 'Hips', current: latest?.hipsCm, previous: prior?.hipsCm),
      (
        label: 'Left Arm',
        current: latest?.leftArmCm,
        previous: prior?.leftArmCm,
      ),
      (
        label: 'Right Arm',
        current: latest?.rightArmCm,
        previous: prior?.rightArmCm,
      ),
      (
        label: 'Left Thigh',
        current: latest?.leftThighCm,
        previous: prior?.leftThighCm,
      ),
      (
        label: 'Right Thigh',
        current: latest?.rightThighCm,
        previous: prior?.rightThighCm,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: sites.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 2.35,
      ),
      itemBuilder: (BuildContext context, int index) {
        final ({String label, double? current, double? previous}) site =
            sites[index];
        final double? deltaCm = site.current != null && site.previous != null
            ? site.current! - site.previous!
            : null;
        final double? deltaDisplay = deltaCm != null
            ? UnitFormatter.displayLength(deltaCm, unitSystem)
            : null;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: mono.elevated,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: mono.border, width: mono.borderWidth),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    site.label.toUpperCase(),
                    style: AppTypography.microLabel(mono.muted).copyWith(
                      fontSize: 9.5,
                    ),
                  ),
                  if (deltaDisplay != null && deltaDisplay.abs() >= 0.05)
                    Text(
                      '${deltaDisplay >= 0 ? '+' : ''}${deltaDisplay.toStringAsFixed(1)}',
                      style: AppTypography.caption(mono.secondary).copyWith(
                        fontSize: 10,
                        fontFeatures: AppTypography.tabularFigures,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                site.current != null
                    ? UnitFormatter.formatLength(site.current!, unitSystem)
                    : '--',
                style: AppTypography.monoNumber(
                  site.current != null ? mono.emphasis : mono.muted,
                  size: 16,
                  weight: FontWeight.w700,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HistoryMetricChip extends StatelessWidget {
  const _HistoryMetricChip({
    required this.label,
    required this.value,
    this.delta,
  });

  final String label;
  final String value;
  final String? delta;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: mono.elevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: mono.border, width: mono.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                label,
                style: AppTypography.microLabel(mono.muted).copyWith(
                  fontSize: 9.5,
                ),
              ),
              if (delta != null)
                Text(
                  delta!,
                  style: AppTypography.caption(mono.secondary).copyWith(
                    fontSize: 10.5,
                    fontFeatures: AppTypography.tabularFigures,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTypography.monoNumber(
              mono.emphasis,
              size: 16,
              weight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _LogMeasurementsSheet extends ConsumerStatefulWidget {
  const _LogMeasurementsSheet({this.initial});

  final BodyMeasurement? initial;

  @override
  ConsumerState<_LogMeasurementsSheet> createState() =>
      _LogMeasurementsSheetState();
}

class _LogMeasurementsSheetState extends ConsumerState<_LogMeasurementsSheet> {
  late String _dateKey;
  bool _syncWeightBodyFat = true;
  bool _saving = false;
  bool _controllersInitialized = false;

  late final TextEditingController _neckCtrl;
  late final TextEditingController _chestCtrl;
  late final TextEditingController _waistCtrl;
  late final TextEditingController _hipsCtrl;
  late final TextEditingController _leftArmCtrl;
  late final TextEditingController _rightArmCtrl;
  late final TextEditingController _leftThighCtrl;
  late final TextEditingController _rightThighCtrl;

  @override
  void initState() {
    super.initState();
    _dateKey = widget.initial?.dateKey ??
        AppDatabase.formatDateKey(DateTime.now());
    _neckCtrl = TextEditingController();
    _chestCtrl = TextEditingController();
    _waistCtrl = TextEditingController();
    _hipsCtrl = TextEditingController();
    _leftArmCtrl = TextEditingController();
    _rightArmCtrl = TextEditingController();
    _leftThighCtrl = TextEditingController();
    _rightThighCtrl = TextEditingController();

    for (final TextEditingController c in <TextEditingController>[
      _neckCtrl,
      _waistCtrl,
      _hipsCtrl,
    ]) {
      c.addListener(_onLiveInputChanged);
    }
  }

  @override
  void dispose() {
    _neckCtrl.dispose();
    _chestCtrl.dispose();
    _waistCtrl.dispose();
    _hipsCtrl.dispose();
    _leftArmCtrl.dispose();
    _rightArmCtrl.dispose();
    _leftThighCtrl.dispose();
    _rightThighCtrl.dispose();
    super.dispose();
  }

  void _onLiveInputChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  void _populateFrom(BodyMeasurement? m, String unitSystem) {
    String fmt(double? cm) {
      if (cm == null) return '';
      return UnitFormatter.displayLength(cm, unitSystem).toStringAsFixed(1);
    }

    _neckCtrl.text = fmt(m?.neckCm);
    _chestCtrl.text = fmt(m?.chestCm);
    _waistCtrl.text = fmt(m?.waistCm);
    _hipsCtrl.text = fmt(m?.hipsCm);
    _leftArmCtrl.text = fmt(m?.leftArmCm);
    _rightArmCtrl.text = fmt(m?.rightArmCm);
    _leftThighCtrl.text = fmt(m?.leftThighCm);
    _rightThighCtrl.text = fmt(m?.rightThighCm);
  }

  double? _parseCm(TextEditingController ctrl, String unitSystem) {
    final String raw = ctrl.text.trim().replaceAll(',', '.');
    if (raw.isEmpty) return null;
    final double? val = double.tryParse(raw);
    if (val == null || val <= 0) return null;
    return UnitFormatter.inputLengthToCm(val, unitSystem);
  }

  Future<void> _pickDate(String unitSystem) async {
    final DateTime initialDate = AppDatabase.parseDateKey(_dateKey);
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate.isAfter(now) ? now : initialDate,
      firstDate: DateTime(2018),
      lastDate: now,
    );
    if (picked == null || !mounted) return;
    final String nextKey = AppDatabase.formatDateKey(picked);
    final BodyMeasurement? existing =
        await ref.read(metricsDaoProvider).getMeasurementForDate(nextKey);
    if (!mounted) return;
    setState(() {
      _dateKey = nextKey;
      if (existing != null) {
        _populateFrom(existing, unitSystem);
      }
    });
  }

  Future<void> _save({
    required String unitSystem,
    required String sex,
    required double heightCm,
    required double trendWeightKg,
  }) async {
    if (_saving) return;

    final double? neckCm = _parseCm(_neckCtrl, unitSystem);
    final double? chestCm = _parseCm(_chestCtrl, unitSystem);
    final double? waistCm = _parseCm(_waistCtrl, unitSystem);
    final double? hipsCm = _parseCm(_hipsCtrl, unitSystem);
    final double? leftArmCm = _parseCm(_leftArmCtrl, unitSystem);
    final double? rightArmCm = _parseCm(_rightArmCtrl, unitSystem);
    final double? leftThighCm = _parseCm(_leftThighCtrl, unitSystem);
    final double? rightThighCm = _parseCm(_rightThighCtrl, unitSystem);

    final bool anyProvided = neckCm != null ||
        chestCm != null ||
        waistCm != null ||
        hipsCm != null ||
        leftArmCm != null ||
        rightArmCm != null ||
        leftThighCm != null ||
        rightThighCm != null;

    if (!anyProvided) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter at least one site measurement before saving.'),
        ),
      );
      return;
    }

    setState(() => _saving = true);

    final double? navyBf = (neckCm != null && waistCm != null)
        ? TdeeEngine.calculateNavyBodyFatPct(
            sex: sex,
            heightCm: heightCm,
            neckCm: neckCm,
            waistCm: waistCm,
            hipsCm: hipsCm,
          )
        : null;

    await ref.read(metricsDaoProvider).upsertBodyMeasurement(
          BodyMeasurementsCompanion(
            dateKey: Value<String>(_dateKey),
            neckCm: Value<double?>(neckCm),
            chestCm: Value<double?>(chestCm),
            waistCm: Value<double?>(waistCm),
            hipsCm: Value<double?>(hipsCm),
            leftArmCm: Value<double?>(leftArmCm),
            rightArmCm: Value<double?>(rightArmCm),
            leftThighCm: Value<double?>(leftThighCm),
            rightThighCm: Value<double?>(rightThighCm),
            navyBodyFatPct: Value<double?>(navyBf),
          ),
        );

    if (_syncWeightBodyFat && navyBf != null) {
      final List<WeightLog> weights =
          ref.read(weightLogsStreamProvider).valueOrNull ??
              const <WeightLog>[];
      WeightLog? sameDayWeight;
      for (final WeightLog w in weights) {
        if (w.dateKey == _dateKey) {
          sameDayWeight = w;
          break;
        }
      }
      final double anchorWeightKg = sameDayWeight?.rawWeightKg ??
          ref.read(latestWeightLogProvider)?.rawWeightKg ??
          trendWeightKg;
      await ref.read(nutroActionsProvider).logWeight(
            dateKey: _dateKey,
            rawWeightKg: anchorWeightKg,
            bodyFatPct: double.parse(navyBf.toStringAsFixed(1)),
          );
    }

    HapticService.medium();
    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            navyBf != null
                ? 'Saved check-in (${navyBf.toStringAsFixed(1)}% US Navy BF%).'
                : 'Saved body measurements for $_dateKey.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final UserProfile? profile = ref.watch(userProfileStreamProvider).valueOrNull;
    final String unitSystem = profile?.unitSystem ?? 'metric';
    final String sex = profile?.sex ?? 'male';
    final double heightCm = profile?.heightCm ?? 175.0;
    final double trendWeightKg = ref.watch(latestTrendWeightKgProvider);
    final String unit = UnitFormatter.lengthUnit(unitSystem);

    if (!_controllersInitialized) {
      _controllersInitialized = true;
      _populateFrom(widget.initial, unitSystem);
    }

    final double? neckCm = _parseCm(_neckCtrl, unitSystem);
    final double? waistCm = _parseCm(_waistCtrl, unitSystem);
    final double? hipsCm = _parseCm(_hipsCtrl, unitSystem);

    final double? previewBf = (neckCm != null && waistCm != null)
        ? TdeeEngine.calculateNavyBodyFatPct(
            sex: sex,
            heightCm: heightCm,
            neckCm: neckCm,
            waistCm: waistCm,
            hipsCm: hipsCm,
          )
        : null;
    final double? previewFatKg =
        previewBf != null ? trendWeightKg * (previewBf / 100.0) : null;
    final double? previewLeanKg =
        previewFatKg != null ? trendWeightKg - previewFatKg : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Date Selector Row
          InkWell(
            onTap: () => _pickDate(unitSystem),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: mono.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: mono.border, width: mono.borderWidth),
              ),
              child: Row(
                children: <Widget>[
                  FaIcon(
                    FontAwesomeIcons.calendarDay,
                    size: 14,
                    color: mono.secondary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      BodyMetricsScreen._formatDateLabel(_dateKey),
                      style: AppTypography.subtitle(mono.primary),
                    ),
                  ),
                  Text(
                    'Change Date',
                    style: AppTypography.caption(mono.emphasis),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 14),

          // Live US Navy BF% Preview Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: mono.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: previewBf != null ? mono.emphasis : mono.border,
                width: mono.borderWidth,
              ),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'LIVE US NAVY BF% PREVIEW',
                        style: AppTypography.microLabel(mono.muted),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        previewBf != null
                            ? '${previewBf.toStringAsFixed(1)}%'
                            : '--.-%',
                        style: AppTypography.displayMetric(
                          previewBf != null ? mono.emphasis : mono.muted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        previewBf != null &&
                                previewLeanKg != null &&
                                previewFatKg != null
                            ? 'Lean ${UnitFormatter.formatWeight(previewLeanKg, unitSystem)} · Fat ${UnitFormatter.formatWeight(previewFatKg, unitSystem)}'
                            : sex.toLowerCase() == 'female'
                                ? 'Requires Neck, Waist & Hips (Waist+Hips > Neck)'
                                : 'Requires Neck & Waist (Waist > Neck)',
                        style: AppTypography.caption(mono.secondary),
                      ),
                    ],
                  ),
                ),
                FaBadge(
                  icon: FontAwesomeIcons.rulerCombined,
                  inverted: previewBf != null,
                  size: 40,
                  iconSize: 16,
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 8-Site Numeric Inputs (2-column pairs)
          _InputRowPair(
            leftLabel: 'Neck ($unit)',
            leftController: _neckCtrl,
            rightLabel: 'Chest ($unit)',
            rightController: _chestCtrl,
          ),
          const SizedBox(height: 10),
          _InputRowPair(
            leftLabel: 'Waist ($unit)',
            leftController: _waistCtrl,
            rightLabel: sex.toLowerCase() == 'female'
                ? 'Hips ($unit) *'
                : 'Hips ($unit)',
            rightController: _hipsCtrl,
          ),
          const SizedBox(height: 10),
          _InputRowPair(
            leftLabel: 'Left Arm ($unit)',
            leftController: _leftArmCtrl,
            rightLabel: 'Right Arm ($unit)',
            rightController: _rightArmCtrl,
          ),
          const SizedBox(height: 10),
          _InputRowPair(
            leftLabel: 'Left Thigh ($unit)',
            leftController: _leftThighCtrl,
            rightLabel: 'Right Thigh ($unit)',
            rightController: _rightThighCtrl,
          ),

          const SizedBox(height: 14),

          // Sync BF% to WeightLogs toggle
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: mono.card,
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
                        'Sync BF% to Weight Log',
                        style: AppTypography.subtitle(mono.primary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Refines Katch-McArdle BMR & adaptive expenditure',
                        style: AppTypography.caption(mono.secondary),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _syncWeightBodyFat,
                  onChanged: (bool val) {
                    HapticService.selection();
                    setState(() => _syncWeightBodyFat = val);
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          ElevatedButton.icon(
            onPressed: _saving
                ? null
                : () => _save(
                      unitSystem: unitSystem,
                      sex: sex,
                      heightCm: heightCm,
                      trendWeightKg: trendWeightKg,
                    ),
            icon: FaIcon(
              FontAwesomeIcons.check,
              size: 14,
              color: mono.onEmphasis,
            ),
            label: Text(_saving ? 'Saving...' : 'Save Measurements'),
          ),
        ],
      ),
    );
  }
}

class _InputRowPair extends StatelessWidget {
  const _InputRowPair({
    required this.leftLabel,
    required this.leftController,
    required this.rightLabel,
    required this.rightController,
  });

  final String leftLabel;
  final TextEditingController leftController;
  final String rightLabel;
  final TextEditingController rightController;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _DecimalField(
            label: leftLabel,
            controller: leftController,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _DecimalField(
            label: rightLabel,
            controller: rightController,
          ),
        ),
      ],
    );
  }
}

class _DecimalField extends StatelessWidget {
  const _DecimalField({
    required this.label,
    required this.controller,
  });

  final String label;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: <TextInputFormatter>[
        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
      ],
      style: AppTypography.monoNumber(mono.primary, size: 15),
      decoration: InputDecoration(
        labelText: label,
        hintText: '0.0',
      ),
    );
  }
}
