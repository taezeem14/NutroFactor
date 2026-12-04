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

/// 11-site anthropometric measurement tracker with live US Navy Body Fat %,
/// Fat/Lean mass breakdown, grouped anatomical comparison tables,
/// unit-system awareness, and check-in delta history.
class BodyMetricsScreen extends ConsumerWidget {
  const BodyMetricsScreen({super.key});

  static bool hasAnyCircumference(BodyMeasurement m) {
    return m.neckCm != null ||
        m.shouldersCm != null ||
        m.chestCm != null ||
        m.waistCm != null ||
        m.hipsCm != null ||
        m.leftArmCm != null ||
        m.rightArmCm != null ||
        m.forearmCm != null ||
        m.leftThighCm != null ||
        m.rightThighCm != null ||
        m.calfCm != null ||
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
      subtitle: '11-site tape circumferences & live US Navy BF% solver',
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
      backgroundColor: mono.canvas,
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
          final BodyMeasurement? baseline =
              entries.length > 1 ? entries.last : null;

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
                accentColor: mono.accentWeightTrend,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        FaBadge(
                          icon: FontAwesomeIcons.rulerCombined,
                          inverted: true,
                          accentColor: mono.accentWeightTrend,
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
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                latest != null
                                    ? 'Last check-in · ${_formatDateLabel(latest.dateKey)}'
                                    : 'No anthropometric check-in yet',
                                style: AppTypography.caption(mono.secondary),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        if (bfDelta != null) ...<Widget>[
                          const SizedBox(width: 8),
                          _DeltaPill(
                            text:
                                '${bfDelta >= 0 ? '+' : ''}${bfDelta.toStringAsFixed(1)}%',
                            accentColor: bfDelta <= 0
                                ? mono.accentCarbs
                                : mono.accentExpenditure,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Flexible(
                          flex: 0,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: latestBf != null
                                ? RollingNumber(
                                    value: latestBf,
                                    decimals: 1,
                                    suffix: '%',
                                    useCommas: false,
                                    style:
                                        AppTypography.displayHero(mono.emphasis),
                                  )
                                : Text(
                                    '--.-%',
                                    style: AppTypography.displayHero(mono.muted),
                                  ),
                          ),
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

              // Grouped Anatomical Tape Measurement Comparison Table
              _TapeComparisonSection(
                latest: latest,
                prior: prior,
                baseline: baseline,
                hasMultipleEntries: entries.length > 2,
                unitSystem: unitSystem,
                onLogTap: () => _openLogSheet(context, initial: latest),
              ),

              const SizedBox(height: 18),

              // History Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'CHECK-IN HISTORY',
                      style: AppTypography.microLabel(mono.muted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    flex: 0,
                    child: Text(
                      '${entries.length} ${entries.length == 1 ? 'entry' : 'entries'}',
                      style: AppTypography.monoNumber(
                        mono.secondary,
                        size: 11,
                        weight: FontWeight.w500,
                      ),
                    ),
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
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Track circumference shifts across all 11 anatomical sites to detect recomposition even when scale weight plateaus.',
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
                              const FaBadge(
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
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      _siteCountSummary(entry),
                                      style: AppTypography.caption(
                                        mono.secondary,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Edit',
                                visualDensity: VisualDensity.compact,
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
                                visualDensity: VisualDensity.compact,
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

  static String _formatShortDate(String? dateKey) {
    if (dateKey == null) return '--';
    try {
      final DateTime dt = AppDatabase.parseDateKey(dateKey);
      return DateFormat('MMM d').format(dt);
    } catch (_) {
      return dateKey;
    }
  }

  static String _siteCountSummary(BodyMeasurement m) {
    final List<String> logged = <String>[
      if (m.neckCm != null) 'Neck',
      if (m.shouldersCm != null) 'Shoulders',
      if (m.chestCm != null) 'Chest',
      if (m.waistCm != null) 'Waist',
      if (m.hipsCm != null) 'Hips',
      if (m.leftArmCm != null) 'L Arm',
      if (m.rightArmCm != null) 'R Arm',
      if (m.forearmCm != null) 'Forearm',
      if (m.leftThighCm != null) 'L Thigh',
      if (m.rightThighCm != null) 'R Thigh',
      if (m.calfCm != null) 'Calf',
    ];
    if (logged.isEmpty) return 'No tape sites logged';
    if (logged.length <= 4) return logged.join(' · ');
    return '${logged.length} of 11 sites logged';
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
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppTypography.monoNumber(
                mono.emphasis,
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

class _DeltaPill extends StatelessWidget {
  const _DeltaPill({
    required this.text,
    this.accentColor,
  });

  final String text;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final Color color = accentColor ?? mono.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: color.withValues(alpha: 0.34),
          width: mono.borderWidth,
        ),
      ),
      child: Text(
        text,
        style: AppTypography.caption(color).copyWith(
          fontWeight: FontWeight.w700,
          fontFeatures: AppTypography.tabularFigures,
        ),
      ),
    );
  }
}

// =============================================================================
// Grouped Anatomical Tape Measurement Comparison Table
// =============================================================================

class _TapeSiteSpec {
  const _TapeSiteSpec({
    required this.label,
    required this.latestCm,
    required this.compareCm,
  });

  final String label;
  final double? latestCm;
  final double? compareCm;
}

class _TapeComparisonSection extends StatefulWidget {
  const _TapeComparisonSection({
    required this.latest,
    required this.prior,
    required this.baseline,
    required this.hasMultipleEntries,
    required this.unitSystem,
    required this.onLogTap,
  });

  final BodyMeasurement? latest;
  final BodyMeasurement? prior;
  final BodyMeasurement? baseline;
  final bool hasMultipleEntries;
  final String unitSystem;
  final VoidCallback onLogTap;

  @override
  State<_TapeComparisonSection> createState() => _TapeComparisonSectionState();
}

class _TapeComparisonSectionState extends State<_TapeComparisonSection> {
  bool _compareBaseline = false;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final BodyMeasurement? latest = widget.latest;
    final BodyMeasurement? compare =
        _compareBaseline && widget.hasMultipleEntries
            ? widget.baseline
            : widget.prior;
    final String unit = UnitFormatter.lengthUnit(widget.unitSystem);

    final String latestDateLabel = latest != null
        ? BodyMetricsScreen._formatShortDate(latest.dateKey)
        : 'Latest';
    final String compareDateLabel = compare != null
        ? BodyMetricsScreen._formatShortDate(compare.dateKey)
        : (_compareBaseline ? 'Baseline' : 'Prior');

    final List<_TapeSiteSpec> upperBody = <_TapeSiteSpec>[
      _TapeSiteSpec(
        label: 'Neck',
        latestCm: latest?.neckCm,
        compareCm: compare?.neckCm,
      ),
      _TapeSiteSpec(
        label: 'Shoulders',
        latestCm: latest?.shouldersCm,
        compareCm: compare?.shouldersCm,
      ),
      _TapeSiteSpec(
        label: 'Chest',
        latestCm: latest?.chestCm,
        compareCm: compare?.chestCm,
      ),
      _TapeSiteSpec(
        label: 'Waist',
        latestCm: latest?.waistCm,
        compareCm: compare?.waistCm,
      ),
      _TapeSiteSpec(
        label: 'Hips',
        latestCm: latest?.hipsCm,
        compareCm: compare?.hipsCm,
      ),
    ];

    final List<_TapeSiteSpec> arms = <_TapeSiteSpec>[
      _TapeSiteSpec(
        label: 'Left Arm',
        latestCm: latest?.leftArmCm,
        compareCm: compare?.leftArmCm,
      ),
      _TapeSiteSpec(
        label: 'Right Arm',
        latestCm: latest?.rightArmCm,
        compareCm: compare?.rightArmCm,
      ),
      _TapeSiteSpec(
        label: 'Forearm',
        latestCm: latest?.forearmCm,
        compareCm: compare?.forearmCm,
      ),
    ];

    final List<_TapeSiteSpec> legs = <_TapeSiteSpec>[
      _TapeSiteSpec(
        label: 'Left Thigh',
        latestCm: latest?.leftThighCm,
        compareCm: compare?.leftThighCm,
      ),
      _TapeSiteSpec(
        label: 'Right Thigh',
        latestCm: latest?.rightThighCm,
        compareCm: compare?.rightThighCm,
      ),
      _TapeSiteSpec(
        label: 'Calf',
        latestCm: latest?.calfCm,
        compareCm: compare?.calfCm,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // Comparison Header Card
        MonoCard(
          accentColor: mono.accentWeightTrend,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  FaBadge(
                    icon: FontAwesomeIcons.rulerHorizontal,
                    size: 34,
                    iconSize: 14,
                    accentColor: mono.accentWeightTrend,
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Easily Compare Tape Measurements',
                          style: AppTypography.title(mono.primary),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '11 anatomical sites ($unit) · $latestDateLabel vs $compareDateLabel',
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
                  if (widget.hasMultipleEntries)
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: mono.elevated,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: mono.border,
                            width: mono.borderWidth,
                          ),
                        ),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: _CompareTogglePill(
                                label: 'vs Previous',
                                selected: !_compareBaseline,
                                onTap: () {
                                  if (_compareBaseline) {
                                    HapticService.selection();
                                    setState(() => _compareBaseline = false);
                                  }
                                },
                              ),
                            ),
                            Expanded(
                              child: _CompareTogglePill(
                                label: 'vs Baseline',
                                selected: _compareBaseline,
                                onTap: () {
                                  if (!_compareBaseline) {
                                    HapticService.selection();
                                    setState(() => _compareBaseline = true);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: Text(
                        latest == null
                            ? 'Log your first check-in to unlock comparisons'
                            : compare == null
                                ? 'Log one more check-in to see directional deltas'
                                : 'Comparing latest vs prior check-in',
                        style: AppTypography.caption(mono.secondary),
                      ),
                    ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    onPressed: widget.onLogTap,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    icon: FaIcon(
                      FontAwesomeIcons.plus,
                      size: 11,
                      color: mono.primary,
                    ),
                    label: Text(
                      latest == null ? 'Log' : 'Update',
                      style: AppTypography.caption(mono.primary).copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Group 1: Upper Body
        _AnatomicalGroupCard(
          groupTitle: 'Upper Body',
          icon: FontAwesomeIcons.user,
          accentColor: mono.accentEnergyBalance,
          latestDateLabel: latestDateLabel,
          compareDateLabel: compareDateLabel,
          sites: upperBody,
          unitSystem: widget.unitSystem,
        ),
        const SizedBox(height: 10),

        // Group 2: Arms
        _AnatomicalGroupCard(
          groupTitle: 'Arms',
          icon: FontAwesomeIcons.dumbbell,
          accentColor: mono.accentExpenditure,
          latestDateLabel: latestDateLabel,
          compareDateLabel: compareDateLabel,
          sites: arms,
          unitSystem: widget.unitSystem,
        ),
        const SizedBox(height: 10),

        // Group 3: Legs
        _AnatomicalGroupCard(
          groupTitle: 'Legs',
          icon: FontAwesomeIcons.personWalking,
          accentColor: mono.accentCarbs,
          latestDateLabel: latestDateLabel,
          compareDateLabel: compareDateLabel,
          sites: legs,
          unitSystem: widget.unitSystem,
        ),
      ],
    );
  }
}

class _CompareTogglePill extends StatelessWidget {
  const _CompareTogglePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? mono.emphasis : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: AppTypography.caption(
              selected ? mono.onEmphasis : mono.secondary,
            ).copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _AnatomicalGroupCard extends StatelessWidget {
  const _AnatomicalGroupCard({
    required this.groupTitle,
    required this.icon,
    required this.accentColor,
    required this.latestDateLabel,
    required this.compareDateLabel,
    required this.sites,
    required this.unitSystem,
  });

  final String groupTitle;
  final IconData icon;
  final Color accentColor;
  final String latestDateLabel;
  final String compareDateLabel;
  final List<_TapeSiteSpec> sites;
  final String unitSystem;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final String unit = UnitFormatter.lengthUnit(unitSystem);

    return MonoCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Group Section Header + Table Column Headers
          Row(
            children: <Widget>[
              Expanded(
                flex: 4,
                child: Row(
                  children: <Widget>[
                    FaIcon(icon, size: 12, color: accentColor),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        groupTitle.toUpperCase(),
                        style: AppTypography.microLabel(mono.primary).copyWith(
                          letterSpacing: 1.0,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 3,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    compareDateLabel.toUpperCase(),
                    style: AppTypography.microLabel(mono.muted).copyWith(
                      fontSize: 9,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                flex: 3,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    latestDateLabel.toUpperCase(),
                    style: AppTypography.microLabel(mono.secondary).copyWith(
                      fontSize: 9,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                flex: 3,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    'CHANGE',
                    style: AppTypography.microLabel(mono.muted).copyWith(
                      fontSize: 9,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Divider(color: mono.border, height: 1),

          for (int i = 0; i < sites.length; i++) ...<Widget>[
            _AnatomicalComparisonRow(
              spec: sites[i],
              unit: unit,
              unitSystem: unitSystem,
            ),
            if (i < sites.length - 1)
              Divider(
                color: mono.border.withValues(alpha: 0.55),
                height: 1,
              ),
          ],
        ],
      ),
    );
  }
}

class _AnatomicalComparisonRow extends StatelessWidget {
  const _AnatomicalComparisonRow({
    required this.spec,
    required this.unit,
    required this.unitSystem,
  });

  final _TapeSiteSpec spec;
  final String unit;
  final String unitSystem;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final String compareText = spec.compareCm != null
        ? UnitFormatter.formatLength(spec.compareCm!, unitSystem)
        : '--';
    final String latestText = spec.latestCm != null
        ? UnitFormatter.formatLength(spec.latestCm!, unitSystem)
        : '--';

    final double? deltaCm = spec.latestCm != null && spec.compareCm != null
        ? spec.latestCm! - spec.compareCm!
        : null;
    final double? deltaDisp = deltaCm != null
        ? UnitFormatter.displayLength(deltaCm, unitSystem)
        : null;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: <Widget>[
          Expanded(
            flex: 4,
            child: Text(
              spec.label,
              style: AppTypography.subtitle(mono.primary).copyWith(
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            flex: 3,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                compareText,
                style: AppTypography.monoNumber(
                  spec.compareCm != null ? mono.secondary : mono.muted,
                  size: 12.5,
                  weight: FontWeight.w500,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 3,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                latestText,
                style: AppTypography.monoNumber(
                  spec.latestCm != null ? mono.emphasis : mono.muted,
                  size: 13,
                  weight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            flex: 3,
            child: Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: _DirectionalDeltaChip(
                  deltaDisplay: deltaDisp,
                  unit: unit,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DirectionalDeltaChip extends StatelessWidget {
  const _DirectionalDeltaChip({
    required this.deltaDisplay,
    required this.unit,
  });

  final double? deltaDisplay;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    if (deltaDisplay == null) {
      return Text(
        '--',
        style: AppTypography.monoNumber(
          mono.muted,
          size: 12,
          weight: FontWeight.w500,
        ),
      );
    }

    if (deltaDisplay!.abs() < 0.05) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: mono.elevated,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: mono.border, width: mono.borderWidth),
        ),
        child: Text(
          '0.0 $unit',
          style: AppTypography.monoNumber(
            mono.secondary,
            size: 10.5,
            weight: FontWeight.w600,
          ),
        ),
      );
    }

    final bool isPositive = deltaDisplay! > 0;
    final Color chipColor =
        isPositive ? mono.accentEnergyBalance : mono.accentExpenditure;
    final String arrow = isPositive ? '↗' : '↘';
    final String sign = isPositive ? '+' : '';
    final String label = '$arrow $sign${deltaDisplay!.toStringAsFixed(1)} $unit';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: chipColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: chipColor.withValues(alpha: 0.34),
          width: mono.borderWidth,
        ),
      ),
      child: Text(
        label,
        style: AppTypography.monoNumber(
          chipColor,
          size: 10.5,
          weight: FontWeight.w700,
        ),
      ),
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
            children: <Widget>[
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.microLabel(mono.muted).copyWith(
                    fontSize: 9.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (delta != null) ...<Widget>[
                const SizedBox(width: 6),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      delta!,
                      style: AppTypography.caption(mono.secondary).copyWith(
                        fontSize: 10.5,
                        fontFeatures: AppTypography.tabularFigures,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppTypography.monoNumber(
                mono.emphasis,
                size: 16,
                weight: FontWeight.w700,
              ),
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
  late final TextEditingController _shouldersCtrl;
  late final TextEditingController _chestCtrl;
  late final TextEditingController _waistCtrl;
  late final TextEditingController _hipsCtrl;
  late final TextEditingController _leftArmCtrl;
  late final TextEditingController _rightArmCtrl;
  late final TextEditingController _forearmCtrl;
  late final TextEditingController _leftThighCtrl;
  late final TextEditingController _rightThighCtrl;
  late final TextEditingController _calfCtrl;

  @override
  void initState() {
    super.initState();
    _dateKey = widget.initial?.dateKey ??
        AppDatabase.formatDateKey(DateTime.now());
    _neckCtrl = TextEditingController();
    _shouldersCtrl = TextEditingController();
    _chestCtrl = TextEditingController();
    _waistCtrl = TextEditingController();
    _hipsCtrl = TextEditingController();
    _leftArmCtrl = TextEditingController();
    _rightArmCtrl = TextEditingController();
    _forearmCtrl = TextEditingController();
    _leftThighCtrl = TextEditingController();
    _rightThighCtrl = TextEditingController();
    _calfCtrl = TextEditingController();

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
    _shouldersCtrl.dispose();
    _chestCtrl.dispose();
    _waistCtrl.dispose();
    _hipsCtrl.dispose();
    _leftArmCtrl.dispose();
    _rightArmCtrl.dispose();
    _forearmCtrl.dispose();
    _leftThighCtrl.dispose();
    _rightThighCtrl.dispose();
    _calfCtrl.dispose();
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
    _shouldersCtrl.text = fmt(m?.shouldersCm);
    _chestCtrl.text = fmt(m?.chestCm);
    _waistCtrl.text = fmt(m?.waistCm);
    _hipsCtrl.text = fmt(m?.hipsCm);
    _leftArmCtrl.text = fmt(m?.leftArmCm);
    _rightArmCtrl.text = fmt(m?.rightArmCm);
    _forearmCtrl.text = fmt(m?.forearmCm);
    _leftThighCtrl.text = fmt(m?.leftThighCm);
    _rightThighCtrl.text = fmt(m?.rightThighCm);
    _calfCtrl.text = fmt(m?.calfCm);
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
    final double? shouldersCm = _parseCm(_shouldersCtrl, unitSystem);
    final double? chestCm = _parseCm(_chestCtrl, unitSystem);
    final double? waistCm = _parseCm(_waistCtrl, unitSystem);
    final double? hipsCm = _parseCm(_hipsCtrl, unitSystem);
    final double? leftArmCm = _parseCm(_leftArmCtrl, unitSystem);
    final double? rightArmCm = _parseCm(_rightArmCtrl, unitSystem);
    final double? forearmCm = _parseCm(_forearmCtrl, unitSystem);
    final double? leftThighCm = _parseCm(_leftThighCtrl, unitSystem);
    final double? rightThighCm = _parseCm(_rightThighCtrl, unitSystem);
    final double? calfCm = _parseCm(_calfCtrl, unitSystem);

    final bool anyProvided = neckCm != null ||
        shouldersCm != null ||
        chestCm != null ||
        waistCm != null ||
        hipsCm != null ||
        leftArmCm != null ||
        rightArmCm != null ||
        forearmCm != null ||
        leftThighCm != null ||
        rightThighCm != null ||
        calfCm != null;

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
            shouldersCm: Value<double?>(shouldersCm),
            chestCm: Value<double?>(chestCm),
            waistCm: Value<double?>(waistCm),
            hipsCm: Value<double?>(hipsCm),
            leftArmCm: Value<double?>(leftArmCm),
            rightArmCm: Value<double?>(rightArmCm),
            forearmCm: Value<double?>(forearmCm),
            leftThighCm: Value<double?>(leftThighCm),
            rightThighCm: Value<double?>(rightThighCm),
            calfCm: Value<double?>(calfCm),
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
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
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
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          previewBf != null
                              ? '${previewBf.toStringAsFixed(1)}%'
                              : '--.-%',
                          style: AppTypography.displayMetric(
                            previewBf != null ? mono.emphasis : mono.muted,
                          ),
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
                const SizedBox(width: 10),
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

          // Upper Body (5 sites)
          Text(
            'UPPER BODY',
            style: AppTypography.microLabel(mono.muted),
          ),
          const SizedBox(height: 8),
          _InputRowPair(
            leftLabel: 'Neck ($unit)',
            leftController: _neckCtrl,
            rightLabel: 'Shoulders ($unit)',
            rightController: _shouldersCtrl,
          ),
          const SizedBox(height: 10),
          _InputRowPair(
            leftLabel: 'Chest ($unit)',
            leftController: _chestCtrl,
            rightLabel: 'Waist ($unit)',
            rightController: _waistCtrl,
          ),
          const SizedBox(height: 10),
          _DecimalField(
            label: sex.toLowerCase() == 'female'
                ? 'Hips ($unit) *'
                : 'Hips ($unit)',
            controller: _hipsCtrl,
          ),

          const SizedBox(height: 16),

          // Arms (3 sites)
          Text(
            'ARMS',
            style: AppTypography.microLabel(mono.muted),
          ),
          const SizedBox(height: 8),
          _InputRowPair(
            leftLabel: 'Left Arm ($unit)',
            leftController: _leftArmCtrl,
            rightLabel: 'Right Arm ($unit)',
            rightController: _rightArmCtrl,
          ),
          const SizedBox(height: 10),
          _DecimalField(
            label: 'Forearm ($unit)',
            controller: _forearmCtrl,
          ),

          const SizedBox(height: 16),

          // Legs (3 sites)
          Text(
            'LEGS',
            style: AppTypography.microLabel(mono.muted),
          ),
          const SizedBox(height: 8),
          _InputRowPair(
            leftLabel: 'Left Thigh ($unit)',
            leftController: _leftThighCtrl,
            rightLabel: 'Right Thigh ($unit)',
            rightController: _rightThighCtrl,
          ),
          const SizedBox(height: 10),
          _DecimalField(
            label: 'Calf ($unit)',
            controller: _calfCtrl,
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
