import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'package:nutrofactor/core/database/app_database.dart';
import 'package:nutrofactor/core/providers/app_providers.dart';
import 'package:nutrofactor/core/services/haptic_service.dart';
import 'package:nutrofactor/core/theme/app_colors.dart';
import 'package:nutrofactor/core/theme/app_typography.dart';
import 'package:nutrofactor/core/widgets/fa_badge.dart';
import 'package:nutrofactor/core/widgets/mono_card.dart';
import 'package:nutrofactor/features/dashboard/widgets/configure_dashboard_sheet.dart';
import 'package:nutrofactor/features/dashboard/widgets/expenditure_card.dart';
import 'package:nutrofactor/features/dashboard/widgets/habit_strip.dart';
import 'package:nutrofactor/features/dashboard/widgets/habits_matrix_card.dart';
import 'package:nutrofactor/features/dashboard/widgets/hydration_card.dart';
import 'package:nutrofactor/features/dashboard/widgets/insights_grid_card.dart';
import 'package:nutrofactor/features/dashboard/widgets/macro_rings_hero.dart';
import 'package:nutrofactor/features/dashboard/widgets/pinned_nutrients_card.dart';
import 'package:nutrofactor/features/dashboard/widgets/primary_focus_carousel.dart';
import 'package:nutrofactor/features/dashboard/widgets/step_counter_card.dart';
import 'package:nutrofactor/features/expenditure/macro_allocator.dart';
import 'package:nutrofactor/features/wellness/fasting_stage.dart';

/// Primary obsidian monochromatic Dashboard Command Center unifying live
/// calorie/macro rings, quick logging actions, active fasting status, adaptive
/// expenditure & weigh-in logging, hardware step ring, animated wave hydration,
/// and daily supplement/biofeedback tracking.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({
    super.key,
    this.onQuickSearch,
    this.onQuickBarcode,
    this.onQuickAiMeal,
    this.onQuickAdd,
    this.onOpenCheckIn,
    this.onOpenMicronutrients,
  });

  final VoidCallback? onQuickSearch;
  final VoidCallback? onQuickBarcode;
  final VoidCallback? onQuickAiMeal;
  final VoidCallback? onQuickAdd;
  final VoidCallback? onOpenCheckIn;
  final VoidCallback? onOpenMicronutrients;

  void _triggerOrNavigate(
    WidgetRef ref,
    VoidCallback? callback,
    int fallbackTabIndex,
  ) {
    HapticService.light();
    if (callback != null) {
      callback();
    } else {
      ref.read(navTabIndexProvider.notifier).state = fallbackTabIndex;
    }
  }

  void _shiftDate(WidgetRef ref, int deltaDays) {
    HapticService.selection();
    final DateTime current = ref.read(selectedDateProvider);
    ref.read(selectedDateProvider.notifier).state = DateTime(
      current.year,
      current.month,
      current.day + deltaDays,
    );
  }

  void _jumpToToday(WidgetRef ref) {
    HapticService.selection();
    final DateTime now = DateTime.now();
    ref.read(selectedDateProvider.notifier).state = DateTime(
      now.year,
      now.month,
      now.day,
    );
  }

  Future<void> _pickDate(BuildContext context, WidgetRef ref) async {
    HapticService.selection();
    final DateTime current = ref.read(selectedDateProvider);
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(now.year - 3),
      lastDate: DateTime(now.year + 1),
    );
    if (picked != null) {
      ref.read(selectedDateProvider.notifier).state = DateTime(
        picked.year,
        picked.month,
        picked.day,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MonoPalette mono = context.mono;
    final UserProfile? profile = ref.watch(userProfileStreamProvider).valueOrNull;
    final DateTime selectedDate = ref.watch(selectedDateProvider);
    final DailyMacroTotals macroTotals =
        ref.watch(selectedDayMacroTotalsProvider);
    final MacroTargets targets = ref.watch(effectiveDayTargetsProvider);
    final WeeklyProgram? program =
        ref.watch(latestProgramStreamProvider).valueOrNull;
    final FastingSession? activeFast =
        ref.watch(activeFastingSessionStreamProvider).valueOrNull;
    final DashboardLayoutConfig layout = ref.watch(dashboardLayoutProvider);
    final List<String> visibleModules = layout.visibleOrder;

    final Map<int, double> multipliers =
        parseDayMultipliersJson(program?.dayMultipliersJson);
    final double dayMultiplier = multipliers[selectedDate.weekday] ?? 1.0;

    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final bool isToday = selectedDate == today;
    final String dateLabel = _formatSelectedDate(selectedDate, today);
    final String greeting = _buildGreeting(profile?.name ?? '');

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: <Widget>[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 108),
            sliver: SliverList(
              delegate: SliverChildListDelegate(
                <Widget>[
                  // Top Header: Brand Mark, Greeting, Quick Check-In badge.
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      const FaBadge(
                        icon: FontAwesomeIcons.cubes,
                        size: 40,
                        iconSize: 16,
                        inverted: true,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'NUTROFACTOR',
                              style: AppTypography.microLabel(mono.secondary)
                                  .copyWith(letterSpacing: 1.8),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              greeting,
                              style: AppTypography.headline(mono.primary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      FaBadge(
                        icon: FontAwesomeIcons.sliders,
                        size: 40,
                        iconSize: 15,
                        accentColor: mono.accentWeightTrend,
                        onTap: () {
                          HapticService.light();
                          showConfigureDashboardSheet(context, ref);
                        },
                      ),
                      const SizedBox(width: 8),
                      FaBadge(
                        icon: FontAwesomeIcons.clipboardCheck,
                        size: 40,
                        iconSize: 16,
                        accentColor: mono.accentExpenditure,
                        onTap: () => _triggerOrNavigate(ref, onOpenCheckIn, 3),
                      ),
                    ],
                  ).animate().fadeIn(
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOutCubic,
                      ),
                  const SizedBox(height: 14),

                  // Date Switcher Bar
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: mono.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: mono.border,
                        width: mono.borderWidth,
                      ),
                    ),
                    child: Row(
                      children: <Widget>[
                        _DateArrowButton(
                          icon: FontAwesomeIcons.chevronLeft,
                          onTap: () => _shiftDate(ref, -1),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _pickDate(context, ref),
                            behavior: HitTestBehavior.opaque,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                FaIcon(
                                  FontAwesomeIcons.calendarDay,
                                  size: 12,
                                  color: mono.secondary,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    dateLabel,
                                    style: AppTypography.subtitle(mono.primary)
                                        .copyWith(fontWeight: FontWeight.w600),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (!isToday) ...<Widget>[
                                  const SizedBox(width: 8),
                                  GestureDetector(
                                    onTap: () => _jumpToToday(ref),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: mono.emphasis,
                                        borderRadius:
                                            BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        'TODAY',
                                        style: AppTypography.microLabel(
                                          mono.onEmphasis,
                                        ).copyWith(fontSize: 8.5),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        _DateArrowButton(
                          icon: FontAwesomeIcons.chevronRight,
                          onTap: () => _shiftDate(ref, 1),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(
                        duration: const Duration(milliseconds: 240),
                        delay: const Duration(milliseconds: 25),
                      ),

                  // Live Active Fasting Slim Banner (conditional)
                  if (activeFast != null) ...<Widget>[
                    const SizedBox(height: 12),
                    _ActiveFastingBanner(
                      session: activeFast,
                      onTap: () {
                        HapticService.light();
                        ref.read(navTabIndexProvider.notifier).state = 4;
                      },
                    ).animate().fadeIn(
                          duration: const Duration(milliseconds: 260),
                        ),
                  ],

                  const SizedBox(height: 14),

                  // Dynamic modular dashboard sections ordered by user priority
                  for (int i = 0; i < visibleModules.length; i++) ...<Widget>[
                    _buildModuleSection(
                      context: context,
                      ref: ref,
                      moduleId: visibleModules[i],
                      macroTotals: macroTotals,
                      targets: targets,
                      dayMultiplier: dayMultiplier,
                    )
                        .animate()
                        .fadeIn(
                          duration: const Duration(milliseconds: 240),
                          delay: Duration(milliseconds: (i * 35).clamp(0, 210)),
                          curve: Curves.easeOutCubic,
                        )
                        .slideY(
                          begin: 0.025,
                          end: 0,
                          duration: const Duration(milliseconds: 240),
                          delay: Duration(milliseconds: (i * 35).clamp(0, 210)),
                          curve: Curves.easeOutCubic,
                        ),
                    if (i < visibleModules.length - 1)
                      const SizedBox(height: 12),
                  ],

                  if (visibleModules.isEmpty)
                    MonoCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: <Widget>[
                          FaBadge(
                            icon: FontAwesomeIcons.sliders,
                            size: 40,
                            iconSize: 16,
                            accentColor: mono.accentWeightTrend,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'All dashboard cards are hidden',
                            style: AppTypography.title(mono.primary),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tap below to restore or prioritize modules.',
                            style: AppTypography.caption(mono.secondary),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 16),

                  // Subtle footer pill to customize or restore hidden modules
                  Center(
                    child: Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                      clipBehavior: Clip.antiAlias,
                      child: Ink(
                        decoration: BoxDecoration(
                          color: mono.card,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: mono.border,
                            width: mono.borderWidth,
                          ),
                        ),
                        child: InkWell(
                          onTap: () {
                            HapticService.light();
                            showConfigureDashboardSheet(context, ref);
                          },
                          borderRadius: BorderRadius.circular(999),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                FaIcon(
                                  FontAwesomeIcons.sliders,
                                  size: 11,
                                  color: mono.secondary,
                                ),
                                const SizedBox(width: 7),
                                Text(
                                  'Customize Dashboard',
                                  style: AppTypography.caption(mono.primary)
                                      .copyWith(fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModuleSection({
    required BuildContext context,
    required WidgetRef ref,
    required String moduleId,
    required DailyMacroTotals macroTotals,
    required MacroTargets targets,
    required double dayMultiplier,
  }) {
    return switch (moduleId) {
      'primary_focus' => const PrimaryFocusCarousel(),
      'insights' => const InsightsGridCard(),
      'pinned_nutrients' => const PinnedNutrientsCard(),
      'macro_rings' => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            MacroRingsHero(
              consumed: macroTotals,
              targets: targets,
              dayMultiplier: dayMultiplier,
              onTapMicros: () =>
                  _triggerOrNavigate(ref, onOpenMicronutrients, 1),
            ),
            const SizedBox(height: 12),
            _QuickLogActionBar(
              onSearch: () => _triggerOrNavigate(ref, onQuickSearch, 1),
              onBarcode: () => _triggerOrNavigate(ref, onQuickBarcode, 1),
              onAiMeal: () => _triggerOrNavigate(ref, onQuickAiMeal, 1),
              onQuickAdd: () => _triggerOrNavigate(ref, onQuickAdd, 1),
              onMicros: () => _triggerOrNavigate(ref, onOpenMicronutrients, 1),
            ),
          ],
        ),
      'expenditure' => ExpenditureCard(onOpenCheckIn: onOpenCheckIn),
      'steps' => const StepCounterCard(),
      'hydration' => const HydrationCard(),
      'habits' => const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            HabitStrip(),
            SizedBox(height: 12),
            HabitsMatrixCard(),
          ],
        ),
      _ => const SizedBox.shrink(),
    };
  }

  static String _buildGreeting(String name) {
    final int hour = DateTime.now().hour;
    final String salutation = hour < 12
        ? 'Good morning'
        : (hour < 17 ? 'Good afternoon' : 'Good evening');
    final String trimmed = name.trim();
    if (trimmed.isEmpty) return salutation;
    return '$salutation, $trimmed';
  }

  static String _formatSelectedDate(DateTime date, DateTime today) {
    final int diff = date.difference(today).inDays;
    final String formatted = DateFormat('EEE, MMM d').format(date);
    if (diff == 0) return 'Today · $formatted';
    if (diff == -1) return 'Yesterday · $formatted';
    if (diff == 1) return 'Tomorrow · $formatted';
    return formatted;
  }
}

class _DateArrowButton extends StatelessWidget {
  const _DateArrowButton({
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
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
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: mono.elevated,
          borderRadius: radius,
          border: Border.all(color: mono.border, width: mono.borderWidth),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Center(
            child: FaIcon(icon, size: 12, color: mono.primary),
          ),
        ),
      ),
    );
  }
}

class _QuickLogActionBar extends StatelessWidget {
  const _QuickLogActionBar({
    required this.onSearch,
    required this.onBarcode,
    required this.onAiMeal,
    required this.onQuickAdd,
    required this.onMicros,
  });

  final VoidCallback onSearch;
  final VoidCallback onBarcode;
  final VoidCallback onAiMeal;
  final VoidCallback onQuickAdd;
  final VoidCallback onMicros;

  @override
  Widget build(BuildContext context) {
    return MonoCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _QuickActionItem(
              icon: FontAwesomeIcons.magnifyingGlass,
              label: 'Search',
              onTap: onSearch,
            ),
          ),
          Expanded(
            child: _QuickActionItem(
              icon: FontAwesomeIcons.barcode,
              label: 'Scan',
              onTap: onBarcode,
            ),
          ),
          Expanded(
            child: _QuickActionItem(
              icon: FontAwesomeIcons.wandMagicSparkles,
              label: 'AI Meal',
              onTap: onAiMeal,
            ),
          ),
          Expanded(
            child: _QuickActionItem(
              icon: FontAwesomeIcons.calculator,
              label: 'Quick Add',
              onTap: onQuickAdd,
            ),
          ),
          Expanded(
            child: _QuickActionItem(
              icon: FontAwesomeIcons.capsules,
              label: 'Micros',
              onTap: onMicros,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionItem extends StatelessWidget {
  const _QuickActionItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final BorderRadius radius = BorderRadius.circular(12);

    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        splashColor: mono.primary.withValues(alpha: 0.08),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: mono.elevated,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: mono.border,
                    width: mono.borderWidth,
                  ),
                ),
                child: Center(
                  child: FaIcon(icon, size: 14, color: mono.primary),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: AppTypography.caption(mono.secondary).copyWith(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActiveFastingBanner extends StatefulWidget {
  const _ActiveFastingBanner({
    required this.session,
    required this.onTap,
  });

  final FastingSession session;
  final VoidCallback onTap;

  @override
  State<_ActiveFastingBanner> createState() => _ActiveFastingBannerState();
}

class _ActiveFastingBannerState extends State<_ActiveFastingBanner> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final Duration rawElapsed =
        DateTime.now().difference(widget.session.startedAt);
    final Duration elapsed =
        rawElapsed.isNegative ? Duration.zero : rawElapsed;
    final FastingStage stage = FastingStage.stageForElapsed(elapsed);
    final int targetSeconds =
        (widget.session.targetHours > 0 ? widget.session.targetHours : 16) *
            3600;
    final double progress =
        (elapsed.inSeconds / targetSeconds).clamp(0.0, 1.0).toDouble();

    final int hours = elapsed.inHours;
    final int minutes = elapsed.inMinutes % 60;

    return MonoCard(
      onTap: widget.onTap,
      elevated: true,
      borderColor: mono.primary.withValues(alpha: 0.45),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              FaIcon(
                FontAwesomeIcons.clock,
                size: 13,
                color: mono.emphasis,
              ),
              const SizedBox(width: 9),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: mono.emphasis,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'FASTING · ${widget.session.protocol}',
                  style: AppTypography.microLabel(mono.onEmphasis).copyWith(
                    fontSize: 9,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  stage.name,
                  style: AppTypography.subtitle(mono.primary).copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '${hours}h ${minutes.toString().padLeft(2, '0')}m / ${widget.session.targetHours}h',
                style: AppTypography.monoNumber(mono.emphasis, size: 12.5),
              ),
              const SizedBox(width: 6),
              FaIcon(
                FontAwesomeIcons.chevronRight,
                size: 10,
                color: mono.secondary,
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 3.5,
              backgroundColor: mono.border,
              valueColor: AlwaysStoppedAnimation<Color>(mono.emphasis),
            ),
          ),
        ],
      ),
    );
  }
}
