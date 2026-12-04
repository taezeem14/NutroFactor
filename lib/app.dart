import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:nutrofactor/core/database/app_database.dart';
import 'package:nutrofactor/core/providers/app_providers.dart';
import 'package:nutrofactor/core/services/haptic_service.dart';
import 'package:nutrofactor/core/theme/app_colors.dart';
import 'package:nutrofactor/core/theme/app_theme.dart';
import 'package:nutrofactor/core/theme/app_typography.dart';
import 'package:nutrofactor/core/widgets/fa_badge.dart';
import 'package:nutrofactor/core/widgets/mono_bottom_sheet.dart';
import 'package:nutrofactor/features/analytics/analytics_screen.dart';
import 'package:nutrofactor/features/dashboard/dashboard_screen.dart';
import 'package:nutrofactor/features/dashboard/widgets/expenditure_card.dart';
import 'package:nutrofactor/features/nutrition/ai_meal_parser_sheet.dart';
import 'package:nutrofactor/features/nutrition/barcode_scanner_screen.dart';
import 'package:nutrofactor/features/nutrition/food_log_screen.dart';
import 'package:nutrofactor/features/nutrition/food_search_sheet.dart';
import 'package:nutrofactor/features/nutrition/micronutrients_screen.dart';
import 'package:nutrofactor/features/nutrition/quick_add_sheet.dart';
import 'package:nutrofactor/features/nutrition/recipe_builder_screen.dart';
import 'package:nutrofactor/features/onboarding/onboarding_screen.dart';
import 'package:nutrofactor/features/strategy/strategy_screen.dart';
import 'package:nutrofactor/features/strategy/weekly_checkin_sheet.dart';
import 'package:nutrofactor/features/wellness/wellness_vault_screen.dart';

/// Root NutroFactor application managing local DB seeding, sensor/notification
/// startup, theme/high-contrast reactivity, and onboarding vs shell routing.
class NutroFactorApp extends ConsumerStatefulWidget {
  const NutroFactorApp({
    super.key,
    this.enableHardwareBootstrap = true,
  });

  /// Allows widget tests to bypass platform notification/pedometer channels.
  final bool enableHardwareBootstrap;

  @override
  ConsumerState<NutroFactorApp> createState() => _NutroFactorAppState();
}

class _NutroFactorAppState extends ConsumerState<NutroFactorApp>
    with WidgetsBindingObserver {
  bool _bootstrapped = false;
  String _lastTodayDateKey = AppDatabase.formatDateKey(DateTime.now());

  @override
  void initState() {
    super.initState();
    if (widget.enableHardwareBootstrap) {
      WidgetsBinding.instance.addObserver(this);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _bootstrap();
    });
  }

  @override
  void dispose() {
    if (widget.enableHardwareBootstrap) {
      WidgetsBinding.instance.removeObserver(this);
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final DateTime now = DateTime.now();
      final String currentTodayKey = AppDatabase.formatDateKey(now);
      if (currentTodayKey != _lastTodayDateKey) {
        if (ref.read(selectedDateKeyProvider) == _lastTodayDateKey) {
          ref.read(selectedDateProvider.notifier).state =
              DateTime(now.year, now.month, now.day);
        }
        _lastTodayDateKey = currentTodayKey;
      }
      if (widget.enableHardwareBootstrap) {
        ref.read(nutroActionsProvider).syncBackgroundSteps();
        ref.read(nutroActionsProvider).drainQuickTileWater();
        ref.read(nutroActionsProvider).syncHomeWidget();
      }
    }
  }

  Future<void> _bootstrap() async {
    if (_bootstrapped || !mounted) return;
    _bootstrapped = true;

    try {
      await ref.read(appDatabaseProvider).ensureStapleFoodsSeeded();
    } catch (_) {
      // Asset bundle may be stubbed in minimal widget tests; non-fatal.
    }

    if (!widget.enableHardwareBootstrap || !mounted) return;

    try {
      await ref.read(notificationServiceProvider).initialize();
      await ref.read(homeWidgetServiceProvider).initialize();
      final profile = await ref.read(profileDaoProvider).getProfile();
      if (profile != null && profile.onboardingCompleted) {
        await ref.read(nutroActionsProvider).drainQuickTileWater();
        await ref.read(nutroActionsProvider).syncHydrationReminders();
        await ref.read(nutroActionsProvider).startPedometerBridge();
      }
    } catch (_) {
      // Hardware channels degrade cleanly when unavailable.
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(userProfileStreamProvider);
    final profile = profileAsync.valueOrNull;
    final bool isDark = profile?.darkThemeMode ?? true;
    final bool highContrast = profile?.highContrastMode ?? false;
    final bool studioColors = profile?.studioColorMode ?? true;

    final ThemeData theme = isDark
        ? AppTheme.dark(
            highContrast: highContrast,
            studioColors: studioColors,
          )
        : AppTheme.light(
            highContrast: highContrast,
            studioColors: studioColors,
          );

    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        systemNavigationBarColor:
            isDark ? AppColors.obsidian : AppColors.lightSurface,
        systemNavigationBarIconBrightness:
            isDark ? Brightness.light : Brightness.dark,
      ),
    );

    return MaterialApp(
      title: 'NutroFactor',
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: profileAsync.when(
        loading: () => const _MonochromeBootScreen(),
        error: (_, __) => const OnboardingScreen(),
        data: (user) {
          if (user == null || !user.onboardingCompleted) {
            return const OnboardingScreen();
          }
          return NutroShellScreen(
            enableHardwareBootstrap: widget.enableHardwareBootstrap,
          );
        },
      ),
    );
  }
}

class _MonochromeBootScreen extends StatelessWidget {
  const _MonochromeBootScreen();

  @override
  Widget build(BuildContext context) {
    final mono = context.mono;
    return Scaffold(
      backgroundColor: mono.canvas,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            FaBadge(
              icon: FontAwesomeIcons.fireFlameCurved,
              size: 56,
              iconSize: 24,
              inverted: true,
              borderRadius: 16,
            ),
            const SizedBox(height: 16),
            Text(
              'NUTROFACTOR',
              style: AppTypography.headline(mono.emphasis).copyWith(
                letterSpacing: 3.0,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Initializing local metabolic engine...',
              style: AppTypography.bodyMuted(mono.secondary),
            ),
          ],
        ),
      ),
    );
  }
}

/// Primary 5-tab application shell with Quick Action Center FAB.
class NutroShellScreen extends ConsumerStatefulWidget {
  const NutroShellScreen({
    super.key,
    this.enableHardwareBootstrap = true,
  });

  /// Allows widget tests to bypass platform notification/pedometer channels.
  final bool enableHardwareBootstrap;

  @override
  ConsumerState<NutroShellScreen> createState() => _NutroShellScreenState();
}

class _NutroShellScreenState extends ConsumerState<NutroShellScreen>
    with SingleTickerProviderStateMixin {
  bool _shellBootstrapped = false;
  late final AnimationController _tabTransitionCtrl;
  late final Animation<double> _tabFadeAnim;
  late final Animation<Offset> _tabSlideAnim;

  @override
  void initState() {
    super.initState();
    _tabTransitionCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 165),
      value: 1.0,
    );
    final CurvedAnimation curved = CurvedAnimation(
      parent: _tabTransitionCtrl,
      curve: Curves.easeOutCubic,
    );
    _tabFadeAnim = Tween<double>(begin: 0.72, end: 1.0).animate(curved);
    _tabSlideAnim = Tween<Offset>(
      begin: const Offset(0.0, 0.012),
      end: Offset.zero,
    ).animate(curved);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ensureShellHardwareStarted();
    });
  }

  @override
  void dispose() {
    _tabTransitionCtrl.dispose();
    super.dispose();
  }

  Future<void> _ensureShellHardwareStarted() async {
    if (_shellBootstrapped || !widget.enableHardwareBootstrap || !mounted) {
      return;
    }
    _shellBootstrapped = true;
    try {
      await ref.read(nutroActionsProvider).syncHydrationReminders();
      await ref.read(nutroActionsProvider).startPedometerBridge();
    } catch (_) {
      // Hardware channels degrade cleanly when unavailable.
    }
  }

  @override
  Widget build(BuildContext context) {
    final mono = context.mono;
    ref.listen<int>(navTabIndexProvider, (int? prev, int next) {
      if (prev != next && mounted) {
        _tabTransitionCtrl.forward(from: 0.0);
      }
    });
    final activeIndex = ref.watch(navTabIndexProvider);
    final int clampedIndex = activeIndex.clamp(0, 4);
    final dateKey = ref.watch(selectedDateKeyProvider);
    final currentHour = DateTime.now().hour.clamp(0, 23);

    void openSearch() {
      showFoodSearchSheet(
        context,
        ref,
        dateKey: dateKey,
        hourSlot: currentHour,
      );
    }

    void openBarcode() {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => BarcodeScannerScreen(
            dateKey: dateKey,
            hourSlot: currentHour,
          ),
        ),
      );
    }

    void openAiMeal() {
      showAiMealParserSheet(
        context,
        ref,
        dateKey: dateKey,
        hourSlot: currentHour,
      );
    }

    void openQuickAdd() {
      showQuickAddSheet(
        context,
        ref,
        dateKey: dateKey,
        hourSlot: currentHour,
      );
    }

    void openCheckIn() {
      showWeeklyCheckInSheet(context, ref);
    }

    void openMicronutrients() {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const MicronutrientsScreen(),
        ),
      );
    }

    final screens = <Widget>[
      DashboardScreen(
        onQuickSearch: openSearch,
        onQuickBarcode: openBarcode,
        onQuickAiMeal: openAiMeal,
        onQuickAdd: openQuickAdd,
        onOpenCheckIn: openCheckIn,
        onOpenMicronutrients: openMicronutrients,
      ),
      const FoodLogScreen(),
      const AnalyticsScreen(),
      const StrategyScreen(),
      const WellnessVaultScreen(),
    ];

    return Scaffold(
      backgroundColor: mono.canvas,
      body: FadeTransition(
        opacity: _tabFadeAnim,
        child: SlideTransition(
          position: _tabSlideAnim,
          child: IndexedStack(
            index: clampedIndex,
            children: <Widget>[
              for (int i = 0; i < screens.length; i++)
                TickerMode(
                  enabled: i == clampedIndex,
                  child: RepaintBoundary(child: screens[i]),
                ),
            ],
          ),
        ),
      ),
      floatingActionButton: _QuickActionFab(
        key: const ValueKey<String>('quick_action_fab'),
        onPressed: () {
          HapticService.medium();
          _showQuickActionCenter(
            context: context,
            ref: ref,
            dateKey: dateKey,
            currentHour: currentHour,
            onSearch: openSearch,
            onBarcode: openBarcode,
            onAiMeal: openAiMeal,
            onQuickAdd: openQuickAdd,
            onCheckIn: openCheckIn,
            onMicronutrients: openMicronutrients,
          );
        },
      ),
      bottomNavigationBar: _MonoBottomNavBar(
        activeIndex: activeIndex,
        onSelect: (index) {
          HapticService.selection();
          ref.read(navTabIndexProvider.notifier).state = index;
        },
      ),
    );
  }

  Future<void> _showQuickActionCenter({
    required BuildContext context,
    required WidgetRef ref,
    required String dateKey,
    required int currentHour,
    required VoidCallback onSearch,
    required VoidCallback onBarcode,
    required VoidCallback onAiMeal,
    required VoidCallback onQuickAdd,
    required VoidCallback onCheckIn,
    required VoidCallback onMicronutrients,
  }) async {
    await showMonoBottomSheet<void>(
      context: context,
      title: 'Quick Action Center',
      subtitle: 'Log meals, biometrics, hydration, or run a check-in',
      builder: (sheetCtx) {
        final mono = sheetCtx.mono;

        void runAfterClose(VoidCallback action) {
          Navigator.of(sheetCtx).pop();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) action();
          });
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'NUTRITION LOGGING',
                style: AppTypography.microLabel(mono.secondary),
              ),
              const SizedBox(height: 10),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 2.35,
                children: <Widget>[
                  _QuickActionTile(
                    icon: FontAwesomeIcons.magnifyingGlass,
                    label: 'Search Foods',
                    subtitle: '624+ local & OFF',
                    inverted: true,
                    onTap: () => runAfterClose(onSearch),
                  ),
                  _QuickActionTile(
                    icon: FontAwesomeIcons.barcode,
                    label: 'Scan Barcode',
                    subtitle: 'Camera & lookup',
                    onTap: () => runAfterClose(onBarcode),
                  ),
                  _QuickActionTile(
                    icon: FontAwesomeIcons.wandMagicSparkles,
                    label: 'AI Meal Parser',
                    subtitle: 'Offline NLP text',
                    onTap: () => runAfterClose(onAiMeal),
                  ),
                  _QuickActionTile(
                    icon: FontAwesomeIcons.calculator,
                    label: 'Quick Macros',
                    subtitle: 'Direct P / C / F',
                    onTap: () => runAfterClose(onQuickAdd),
                  ),
                  _QuickActionTile(
                    icon: FontAwesomeIcons.kitchenSet,
                    label: 'Recipe Builder',
                    subtitle: 'Multi-ingredient',
                    onTap: () => runAfterClose(() {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => RecipeBuilderScreen(
                            dateKey: dateKey,
                            hourSlot: currentHour,
                          ),
                        ),
                      );
                    }),
                  ),
                  _QuickActionTile(
                    icon: FontAwesomeIcons.capsules,
                    label: 'Micronutrients',
                    subtitle: '20-nutrient RDAs',
                    onTap: () => runAfterClose(onMicronutrients),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                'BIOMETRICS & WELLNESS',
                style: AppTypography.microLabel(mono.secondary),
              ),
              const SizedBox(height: 10),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 2.35,
                children: <Widget>[
                  _QuickActionTile(
                    icon: FontAwesomeIcons.weightScale,
                    label: 'Log Weight',
                    subtitle: 'Updates EWMA trend',
                    onTap: () => runAfterClose(() {
                      showWeightLogSheet(context, ref);
                    }),
                  ),
                  _QuickActionTile(
                    icon: FontAwesomeIcons.chessKnight,
                    label: 'Weekly Check-In',
                    subtitle: 'Adaptive TDEE update',
                    onTap: () => runAfterClose(onCheckIn),
                  ),
                  _QuickActionTile(
                    icon: FontAwesomeIcons.glassWater,
                    label: '+500 ml Water',
                    subtitle: 'Instant hydration',
                    onTap: () {
                      Navigator.of(sheetCtx).pop();
                      HapticService.light();
                      ref.read(nutroActionsProvider).logWater(
                            volumeMl: 500,
                            beverageType: 'water',
                            dateKey: dateKey,
                          );
                    },
                  ),
                  _QuickActionTile(
                    icon: FontAwesomeIcons.shoePrints,
                    label: '+1,000 Steps',
                    subtitle: 'Manual walk boost',
                    onTap: () {
                      Navigator.of(sheetCtx).pop();
                      HapticService.light();
                      ref.read(nutroActionsProvider).addManualSteps(
                            1000,
                            dateKey: dateKey,
                          );
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _QuickActionFab extends StatelessWidget {
  const _QuickActionFab({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final mono = context.mono;
    return SizedBox(
      width: 54,
      height: 54,
      child: Material(
        color: mono.emphasis,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: mono.border, width: mono.borderWidth),
        ),
        elevation: 6,
        shadowColor: Colors.black.withValues(alpha: 0.55),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onPressed,
          child: Center(
            child: FaIcon(
              FontAwesomeIcons.plus,
              size: 20,
              color: mono.onEmphasis,
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
    this.inverted = false,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final mono = context.mono;
    return Material(
      color: inverted ? mono.emphasis : mono.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: inverted ? mono.emphasis : mono.border,
          width: mono.borderWidth,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: <Widget>[
              FaIcon(
                icon,
                size: 16,
                color: inverted ? mono.onEmphasis : mono.emphasis,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.subtitle(
                        inverted ? mono.onEmphasis : mono.primary,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption(
                        inverted
                            ? mono.onEmphasis.withValues(alpha: 0.72)
                            : mono.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonoBottomNavBar extends StatelessWidget {
  const _MonoBottomNavBar({
    required this.activeIndex,
    required this.onSelect,
  });

  final int activeIndex;
  final ValueChanged<int> onSelect;

  static const List<({IconData icon, String label})> _tabs =
      <({IconData icon, String label})>[
    (icon: FontAwesomeIcons.gaugeHigh, label: 'Home'),
    (icon: FontAwesomeIcons.utensils, label: 'Food'),
    (icon: FontAwesomeIcons.chartLine, label: 'Analytics'),
    (icon: FontAwesomeIcons.chessKnight, label: 'Strategy'),
    (icon: FontAwesomeIcons.heartPulse, label: 'Wellness'),
  ];

  @override
  Widget build(BuildContext context) {
    final mono = context.mono;
    return Container(
      decoration: BoxDecoration(
        color: mono.surface,
        border: Border(
          top: BorderSide(color: mono.border, width: mono.borderWidth),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: List<Widget>.generate(_tabs.length, (index) {
              final tab = _tabs[index];
              final selected = index == activeIndex;
              return Expanded(
                child: InkWell(
                  onTap: () => onSelect(index),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      AnimatedScale(
                        scale: selected ? 1.0 : 0.94,
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOutCubic,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          curve: Curves.easeOutCubic,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? mono.emphasis.withValues(alpha: 0.14)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                            border: selected && mono.isHighContrast
                                ? Border.all(color: mono.emphasis, width: 1.2)
                                : null,
                          ),
                          child: FaIcon(
                            tab.icon,
                            size: 17,
                            color: selected ? mono.emphasis : mono.muted,
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        tab.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption(
                          selected ? mono.emphasis : mono.muted,
                        ).copyWith(
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
