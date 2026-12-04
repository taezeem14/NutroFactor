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
import 'package:nutrofactor/core/widgets/studio_chrome.dart';

/// Opens the Studio Dashboard configurator bottom sheet for toggling
/// Studio accent colors, reordering cards, and hiding/showing modules.
Future<void> showConfigureDashboardSheet(BuildContext context, WidgetRef ref) {
  return showMonoBottomSheet<void>(
    context: context,
    title: 'Configure Dashboard',
    subtitle: 'Prioritize cards, toggle visibility & Studio colors',
    builder: (BuildContext sheetContext) {
      return const _ConfigureDashboardSheetContent();
    },
  );
}

class _ConfigureDashboardSheetContent extends ConsumerWidget {
  const _ConfigureDashboardSheetContent();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MonoPalette mono = context.mono;
    final UserProfile? profile =
        ref.watch(userProfileStreamProvider).valueOrNull;
    final bool studioColors = profile?.studioColorMode ?? true;
    final DashboardLayoutConfig layout = ref.watch(dashboardLayoutProvider);
    final NutroActions actions = ref.read(nutroActionsProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: mono.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: mono.border, width: mono.borderWidth),
            ),
            child: Row(
              children: <Widget>[
                FaBadge(
                  icon: FontAwesomeIcons.palette,
                  size: 34,
                  iconSize: 14,
                  accentColor: mono.accentWeightTrend,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'MacroFactor Studio Colors',
                        style: AppTypography.subtitle(mono.primary)
                            .copyWith(fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        studioColors
                            ? 'Scientific data-viz accents active'
                            : 'Pure monochrome grayscale active',
                        style: AppTypography.caption(mono.secondary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Switch.adaptive(
                  value: studioColors,
                  onChanged: (bool value) {
                    HapticService.selection();
                    ref.read(profileDaoProvider).setStudioColorMode(value);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          StudioSectionHeader(
            title: 'Prioritize & Visibility',
            icon: FontAwesomeIcons.sliders,
            trailing: Text(
              '${layout.visibleOrder.length}/${layout.order.length} visible',
              style: AppTypography.caption(mono.muted).copyWith(
                fontFeatures: AppTypography.tabularFigures,
              ),
            ),
          ),
          const SizedBox(height: 10),
          for (int i = 0; i < layout.order.length; i++) ...<Widget>[
            _ModuleConfigTile(
              meta: _moduleMeta(layout.order[i], mono),
              visible: layout.isVisible(layout.order[i]),
              canMoveUp: i > 0,
              canMoveDown: i < layout.order.length - 1,
              onMoveUp: () {
                HapticService.selection();
                actions.moveDashboardModule(layout.order[i], -1);
              },
              onMoveDown: () {
                HapticService.selection();
                actions.moveDashboardModule(layout.order[i], 1);
              },
              onToggleVisible: (bool visible) {
                HapticService.selection();
                actions.toggleDashboardModule(layout.order[i], visible);
              },
            ),
            if (i < layout.order.length - 1) const SizedBox(height: 8),
          ],
          const SizedBox(height: 16),
          SizedBox(
            height: 44,
            child: OutlinedButton.icon(
              onPressed: () {
                HapticService.medium();
                actions.saveDashboardLayout(DashboardLayoutConfig.defaults);
              },
              icon: FaIcon(
                FontAwesomeIcons.rotateLeft,
                size: 13,
                color: mono.primary,
              ),
              label: const Text(
                'Reset Default Order',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static _DashboardModuleMeta _moduleMeta(String id, MonoPalette mono) {
    return switch (id) {
      'primary_focus' => _DashboardModuleMeta(
          id: id,
          title: 'Primary Focus',
          subtitle: '7-day nutrition & energy balance carousel',
          icon: FontAwesomeIcons.chartColumn,
          accent: mono.accentEnergyBalance,
        ),
      'insights' => _DashboardModuleMeta(
          id: id,
          title: 'Insights & Analytics',
          subtitle: '4-up 7-day trend sparklines',
          icon: FontAwesomeIcons.chartLine,
          accent: mono.accentWeightTrend,
        ),
      'pinned_nutrients' => _DashboardModuleMeta(
          id: id,
          title: 'Pinned Nutrients',
          subtitle: 'Custom macro & micronutrient bars',
          icon: FontAwesomeIcons.thumbtack,
          accent: mono.accentProtein,
        ),
      'macro_rings' => _DashboardModuleMeta(
          id: id,
          title: 'Macro Rings',
          subtitle: 'Concentric calorie & macro dial + quick log',
          icon: FontAwesomeIcons.bullseye,
          accent: mono.accentCarbs,
        ),
      'expenditure' => _DashboardModuleMeta(
          id: id,
          title: 'Adaptive Expenditure',
          subtitle: 'TDEE solver, trend weight & weigh-in',
          icon: FontAwesomeIcons.fireFlameCurved,
          accent: mono.accentExpenditure,
        ),
      'steps' => _DashboardModuleMeta(
          id: id,
          title: 'Live Step Engine',
          subtitle: 'Always-active pedometer ring & telemetry',
          icon: FontAwesomeIcons.personWalking,
          accent: mono.accentSteps,
        ),
      'hydration' => _DashboardModuleMeta(
          id: id,
          title: 'Smart Hydration',
          subtitle: 'Animated wave vessel & beverage quick-log',
          icon: FontAwesomeIcons.droplet,
          accent: mono.accentHydration,
        ),
      'habits' => _DashboardModuleMeta(
          id: id,
          title: 'Daily Protocol & Habits',
          subtitle: 'Supplements, biofeedback & 30d heatmaps',
          icon: FontAwesomeIcons.tableCells,
          accent: mono.accentHabitWeigh,
        ),
      _ => _DashboardModuleMeta(
          id: id,
          title: id,
          subtitle: 'Dashboard module',
          icon: FontAwesomeIcons.cubes,
          accent: mono.primary,
        ),
    };
  }
}

class _ModuleConfigTile extends StatelessWidget {
  const _ModuleConfigTile({
    required this.meta,
    required this.visible,
    required this.canMoveUp,
    required this.canMoveDown,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onToggleVisible,
  });

  final _DashboardModuleMeta meta;
  final bool visible;
  final bool canMoveUp;
  final bool canMoveDown;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final ValueChanged<bool> onToggleVisible;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: mono.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: visible ? mono.border : mono.border.withValues(alpha: 0.5),
          width: mono.borderWidth,
        ),
      ),
      child: Row(
        children: <Widget>[
          FaBadge(
            icon: meta.icon,
            size: 32,
            iconSize: 13,
            accentColor: meta.accent,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  meta.title,
                  style: AppTypography.subtitle(
                    visible ? mono.primary : mono.muted,
                  ).copyWith(fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  meta.subtitle,
                  style: AppTypography.caption(mono.muted)
                      .copyWith(fontSize: 10.5),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          _MoveOrderButton(
            icon: FontAwesomeIcons.arrowUp,
            enabled: canMoveUp,
            onTap: onMoveUp,
          ),
          const SizedBox(width: 4),
          _MoveOrderButton(
            icon: FontAwesomeIcons.arrowDown,
            enabled: canMoveDown,
            onTap: onMoveDown,
          ),
          const SizedBox(width: 4),
          Switch.adaptive(
            value: visible,
            onChanged: onToggleVisible,
          ),
        ],
      ),
    );
  }
}

class _MoveOrderButton extends StatelessWidget {
  const _MoveOrderButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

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
          color: mono.elevated,
          borderRadius: radius,
          border: Border.all(color: mono.border, width: mono.borderWidth),
        ),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: radius,
          child: Center(
            child: FaIcon(
              icon,
              size: 11,
              color: enabled ? mono.primary : mono.muted.withValues(alpha: 0.45),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardModuleMeta {
  const _DashboardModuleMeta({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
}
