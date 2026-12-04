import 'dart:async';

import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:nutrofactor/core/database/app_database.dart';
import 'package:nutrofactor/core/providers/app_providers.dart';
import 'package:nutrofactor/core/services/haptic_service.dart';
import 'package:nutrofactor/core/services/recipe_share_service.dart';
import 'package:nutrofactor/core/theme/app_colors.dart';
import 'package:nutrofactor/core/theme/app_typography.dart';
import 'package:nutrofactor/core/widgets/fa_badge.dart';
import 'package:nutrofactor/core/widgets/mono_bottom_sheet.dart';
import 'package:nutrofactor/core/widgets/mono_card.dart';
import 'package:nutrofactor/core/widgets/rolling_number.dart';
import 'package:nutrofactor/core/widgets/studio_chrome.dart';
import 'package:nutrofactor/features/expenditure/macro_allocator.dart';
import 'package:nutrofactor/features/nutrition/data/openfoodfacts_api.dart';
import 'package:nutrofactor/features/nutrition/recipe_builder_screen.dart';
import 'package:nutrofactor/features/nutrition/recipe_share_sheet.dart';

/// Displays the interactive monochromatic Food Search bottom sheet with
/// Local DB, Favorites, Recipes, and Online OpenFoodFacts tabs.
Future<void> showFoodSearchSheet(
  BuildContext context,
  WidgetRef ref, {
  required String dateKey,
  required int hourSlot,
}) async {
  await showMonoBottomSheet<void>(
    context: context,
    title: 'Food Search',
    subtitle: 'Log to ${hourSlot.toString().padLeft(2, '0')}:00 · $dateKey',
    maxHeightFactor: 0.94,
    trailing: _CreateCustomFoodPill(
      onTap: () async {
        HapticService.light();
        final FoodItem? created = await showCreateCustomFoodSheet(context, ref);
        if (created != null && context.mounted) {
          await showLogPortionSheet(
            context,
            ref,
            item: created,
            dateKey: dateKey,
            hourSlot: hourSlot,
          );
        }
      },
    ),
    builder: (BuildContext ctx) => _FoodSearchSheetBody(
      dateKey: dateKey,
      hourSlot: hourSlot,
    ),
  );
}

/// Displays the Portion & Macro Confirmation sheet for logging [item] into Drift.
///
/// Returns `true` when the item is logged, `false` otherwise.
Future<bool> showLogPortionSheet(
  BuildContext context,
  WidgetRef ref, {
  required FoodItem item,
  required String dateKey,
  required int hourSlot,
  double? initialGrams,
  String? initialMealLabel,
}) async {
  final bool? logged = await showMonoBottomSheet<bool>(
    context: context,
    title: item.name,
    subtitle: item.brand != null && item.brand!.isNotEmpty
        ? '${item.brand} · ${item.servingLabel}'
        : '${item.category} · ${item.servingLabel}',
    maxHeightFactor: 0.90,
    builder: (BuildContext ctx) => _LogPortionSheetBody(
      item: item,
      dateKey: dateKey,
      initialHourSlot: hourSlot,
      initialGrams: initialGrams,
      initialMealLabel: initialMealLabel,
    ),
  );
  return logged ?? false;
}

/// Displays a monochrome modal to create and store a custom [FoodItem] in Drift.
Future<FoodItem?> showCreateCustomFoodSheet(
  BuildContext context,
  WidgetRef ref, {
  String? initialBarcode,
  String? initialName,
}) {
  return showMonoBottomSheet<FoodItem?>(
    context: context,
    title: 'Create Custom Food',
    subtitle: initialBarcode != null
        ? 'Linked to barcode $initialBarcode'
        : 'Saved locally to your offline food catalog',
    maxHeightFactor: 0.92,
    builder: (BuildContext ctx) => _CreateCustomFoodBody(
      initialBarcode: initialBarcode,
      initialName: initialName,
    ),
  );
}

enum _SearchTab { local, favorites, recipes, online }

class _FoodSearchSheetBody extends ConsumerStatefulWidget {
  const _FoodSearchSheetBody({
    required this.dateKey,
    required this.hourSlot,
  });

  final String dateKey;
  final int hourSlot;

  @override
  ConsumerState<_FoodSearchSheetBody> createState() =>
      _FoodSearchSheetBodyState();
}

class _FoodSearchSheetBodyState extends ConsumerState<_FoodSearchSheetBody> {
  final TextEditingController _searchCtrl = TextEditingController();
  Timer? _debounce;

  _SearchTab _activeTab = _SearchTab.local;
  List<FoodItem> _localItems = <FoodItem>[];
  List<FoodItem> _frequentItems = <FoodItem>[];
  List<FoodItemsCompanion> _onlineItems = <FoodItemsCompanion>[];
  bool _loading = true;
  bool _onlineLoading = false;
  bool _onlineHasSearched = false;
  bool _isOffline = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentTab();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    if (_activeTab == _SearchTab.online) {
      setState(() {});
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 110), () {
      _loadCurrentTab();
    });
  }

  Future<void> _loadCurrentTab() async {
    final NutritionDao dao = ref.read(nutritionDaoProvider);
    final String query = _searchCtrl.text.trim();

    if (_activeTab == _SearchTab.online) {
      if (query.isEmpty) {
        if (mounted) {
          setState(() {
            _onlineItems = <FoodItemsCompanion>[];
            _onlineHasSearched = false;
            _onlineLoading = false;
            _loading = false;
          });
        }
        return;
      }
      await _searchOnline(query);
      return;
    }

    if (mounted) setState(() => _loading = true);

    List<FoodItem> items;
    List<FoodItem> frequent = _frequentItems;
    switch (_activeTab) {
      case _SearchTab.local:
        items = await dao.searchFoodItems(query, limit: 60);
        if (query.isEmpty) {
          frequent = await dao.getFrequentFoods(limit: 10);
        }
        break;
      case _SearchTab.favorites:
        final List<FoodItem> favs = await dao.getFavoriteFoods();
        items = _filterList(favs, query);
        break;
      case _SearchTab.recipes:
        final List<FoodItem> recipes = await dao.getRecipes();
        items = _filterList(recipes, query);
        break;
      case _SearchTab.online:
        items = const <FoodItem>[];
        break;
    }

    if (!mounted) return;
    setState(() {
      _localItems = items;
      _frequentItems = frequent;
      _loading = false;
    });
  }

  Future<void> _quickLogFrequent(FoodItem item) async {
    HapticService.medium();
    final double grams =
        item.defaultServingG > 0 ? item.defaultServingG : 100.0;
    final int hour = widget.hourSlot.clamp(0, 23);
    final String mealLabel = switch (hour) {
      >= 5 && <= 10 => 'Breakfast',
      >= 11 && <= 14 => 'Lunch',
      >= 15 && <= 17 => 'Snack',
      >= 18 && <= 21 => 'Dinner',
      _ => 'Late Meal',
    };
    await ref.read(nutritionDaoProvider).logFoodItem(
          item: item,
          dateKey: widget.dateKey,
          hourSlot: hour,
          mealLabel: mealLabel,
          quantityG: grams,
        );
    await ref.read(nutroActionsProvider).refreshExpenditure();
    await ref.read(nutroActionsProvider).syncHomeWidget();
    if (!mounted) return;
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Logged "${item.name}" (${grams.round()}g).'),
      ),
    );
    Navigator.of(context).pop();
  }

  Future<void> _shareRecipeItem(FoodItem item) async {
    HapticService.light();
    final SharedRecipePayload payload = await RecipeShareService.fromRecipeFoodItem(
      item,
      ref.read(nutritionDaoProvider),
    );
    if (!mounted) return;
    await showRecipeShareSheet(context, payload: payload);
  }

  Future<void> _importRecipeFromSheet() async {
    HapticService.light();
    final FoodItem? imported = await showRecipeImportSheet(
      context,
      ref,
      dateKey: widget.dateKey,
      hourSlot: widget.hourSlot,
    );
    if (!mounted) return;
    if (imported != null) {
      await _loadCurrentTab();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Imported recipe "${imported.name}".')),
      );
    } else {
      await ref.read(nutroActionsProvider).syncHomeWidget();
    }
  }

  Future<void> _searchOnline(String query) async {
    final String trimmed = query.trim();
    if (trimmed.isEmpty) return;

    final OpenFoodFactsApi api = ref.read(openFoodFactsApiProvider);
    setState(() {
      _onlineLoading = true;
      _onlineHasSearched = true;
      _isOffline = false;
    });

    final bool connected = await api.hasConnectivity();
    if (!connected) {
      if (!mounted) return;
      setState(() {
        _isOffline = true;
        _onlineLoading = false;
        _onlineItems = <FoodItemsCompanion>[];
      });
      return;
    }

    final List<FoodItemsCompanion> results =
        await api.searchProducts(trimmed, pageSize: 25);
    if (!mounted) return;
    setState(() {
      _onlineItems = results;
      _onlineLoading = false;
    });
  }

  List<FoodItem> _filterList(List<FoodItem> source, String query) {
    final String norm = query.trim().toLowerCase();
    if (norm.isEmpty) return source;
    final List<String> tokens =
        norm.split(RegExp(r'\s+')).where((String t) => t.isNotEmpty).toList();
    return source.where((FoodItem item) {
      final String hay =
          '${item.name} ${item.brand ?? ''} ${item.category}'.toLowerCase();
      return tokens.every((String t) => hay.contains(t));
    }).toList();
  }

  Future<void> _toggleFavorite(FoodItem item) async {
    HapticService.selection();
    await ref
        .read(nutritionDaoProvider)
        .toggleFavorite(item.id, !item.isFavorite);
    await _loadCurrentTab();
  }

  Future<void> _selectLocalItem(FoodItem item) async {
    HapticService.light();
    final bool logged = await showLogPortionSheet(
      context,
      ref,
      item: item,
      dateKey: widget.dateKey,
      hourSlot: widget.hourSlot,
    );
    if (logged && mounted) {
      Navigator.of(context).pop();
    } else if (mounted) {
      await _loadCurrentTab();
    }
  }

  Future<void> _selectOnlineCompanion(FoodItemsCompanion companion) async {
    HapticService.light();
    final NutritionDao dao = ref.read(nutritionDaoProvider);
    final int id = await dao.upsertFoodItem(companion);
    final FoodItem? cached = await dao.getFoodItemById(id);
    if (cached == null || !mounted) return;

    final bool logged = await showLogPortionSheet(
      context,
      ref,
      item: cached,
      dateKey: widget.dateKey,
      hourSlot: widget.hourSlot,
    );
    if (logged && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
          child: Column(
            children: <Widget>[
              // Search input
              TextField(
                controller: _searchCtrl,
                textInputAction: TextInputAction.search,
                onChanged: _onQueryChanged,
                onSubmitted: (String value) {
                  if (_activeTab == _SearchTab.online) {
                    _searchOnline(value);
                  } else {
                    _loadCurrentTab();
                  }
                },
                decoration: InputDecoration(
                  hintText: _activeTab == _SearchTab.online
                      ? 'Search OpenFoodFacts packaged products...'
                      : 'Search foods, staples, brands...',
                  prefixIcon: Padding(
                    padding: const EdgeInsets.all(14),
                    child: FaIcon(
                      FontAwesomeIcons.magnifyingGlass,
                      size: 14,
                      color: mono.secondary,
                    ),
                  ),
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      if (_searchCtrl.text.isNotEmpty)
                        IconButton(
                          tooltip: 'Clear search',
                          onPressed: () {
                            HapticService.selection();
                            _searchCtrl.clear();
                            _loadCurrentTab();
                          },
                          icon: FaIcon(
                            FontAwesomeIcons.xmark,
                            size: 13,
                            color: mono.secondary,
                          ),
                        ),
                      if (_activeTab == _SearchTab.online)
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: InkWell(
                            onTap: () => _searchOnline(_searchCtrl.text),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: mono.emphasis,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Search',
                                style: AppTypography.caption(mono.onEmphasis)
                                    .copyWith(fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // 4-tab switcher
              Row(
                children: <Widget>[
                  _TabChip(
                    label: 'Local DB',
                    selected: _activeTab == _SearchTab.local,
                    onTap: () {
                      HapticService.selection();
                      setState(() => _activeTab = _SearchTab.local);
                      _loadCurrentTab();
                    },
                  ),
                  const SizedBox(width: 6),
                  _TabChip(
                    label: 'Favorites',
                    selected: _activeTab == _SearchTab.favorites,
                    onTap: () {
                      HapticService.selection();
                      setState(() => _activeTab = _SearchTab.favorites);
                      _loadCurrentTab();
                    },
                  ),
                  const SizedBox(width: 6),
                  _TabChip(
                    label: 'Recipes',
                    selected: _activeTab == _SearchTab.recipes,
                    onTap: () {
                      HapticService.selection();
                      setState(() => _activeTab = _SearchTab.recipes);
                      _loadCurrentTab();
                    },
                  ),
                  const SizedBox(width: 6),
                  _TabChip(
                    label: 'Online OFF',
                    selected: _activeTab == _SearchTab.online,
                    onTap: () {
                      HapticService.selection();
                      setState(() => _activeTab = _SearchTab.online);
                      _loadCurrentTab();
                    },
                  ),
                ],
              ),
            ],
          ),
        ),

        Divider(height: 1, thickness: mono.borderWidth, color: mono.border),

        // Results area
        Expanded(
          child: _activeTab == _SearchTab.online
              ? _buildOnlineList(mono)
              : _buildLocalList(mono),
        ),
      ],
    );
  }

  Widget _buildLocalList(MonoPalette mono) {
    if (_loading) {
      return Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: mono.emphasis,
          ),
        ),
      );
    }

    if (_localItems.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              FaBadge(
                icon: _activeTab == _SearchTab.favorites
                    ? FontAwesomeIcons.star
                    : _activeTab == _SearchTab.recipes
                        ? FontAwesomeIcons.kitchenSet
                        : FontAwesomeIcons.utensils,
                size: 46,
                iconSize: 18,
              ),
              const SizedBox(height: 12),
              Text(
                _activeTab == _SearchTab.favorites
                    ? 'No favorite foods yet'
                    : _activeTab == _SearchTab.recipes
                        ? 'No saved recipes yet'
                        : 'No local matches found',
                style: AppTypography.title(mono.primary),
              ),
              const SizedBox(height: 6),
              Text(
                _activeTab == _SearchTab.favorites
                    ? 'Tap the star icon on any food to pin it here.'
                    : _activeTab == _SearchTab.recipes
                        ? 'Combine ingredients into reusable multi-serving recipes.'
                        : 'Try searching Online OpenFoodFacts or create a custom food.',
                textAlign: TextAlign.center,
                style: AppTypography.bodyMuted(mono.secondary),
              ),
              const SizedBox(height: 16),
              if (_activeTab == _SearchTab.recipes)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: <Widget>[
                    StudioActionPill(
                      label: 'Import Code / QR',
                      icon: FontAwesomeIcons.qrcode,
                      accentColor: mono.accentCarbs,
                      onTap: _importRecipeFromSheet,
                    ),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final NavigatorState nav = Navigator.of(context);
                        await nav.push<FoodItem?>(
                          MaterialPageRoute<FoodItem?>(
                            builder: (_) => RecipeBuilderScreen(
                              dateKey: widget.dateKey,
                              hourSlot: widget.hourSlot,
                            ),
                          ),
                        );
                        if (mounted) await _loadCurrentTab();
                      },
                      icon: FaIcon(
                        FontAwesomeIcons.plus,
                        size: 13,
                        color: mono.onEmphasis,
                      ),
                      label: const Text('Build New Recipe'),
                    ),
                  ],
                )
              else if (_activeTab == _SearchTab.local)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: <Widget>[
                    OutlinedButton.icon(
                      onPressed: () {
                        setState(() => _activeTab = _SearchTab.online);
                        _searchOnline(_searchCtrl.text);
                      },
                      icon: FaIcon(
                        FontAwesomeIcons.cloudArrowDown,
                        size: 13,
                        color: mono.primary,
                      ),
                      label: const Text('Search Online OFF'),
                    ),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final FoodItem? created =
                            await showCreateCustomFoodSheet(
                          context,
                          ref,
                          initialName: _searchCtrl.text.trim(),
                        );
                        if (created != null && mounted) {
                          await _selectLocalItem(created);
                        }
                      },
                      icon: FaIcon(
                        FontAwesomeIcons.plus,
                        size: 13,
                        color: mono.onEmphasis,
                      ),
                      label: const Text('Create Custom Food'),
                    ),
                  ],
                ),
            ],
          ),
        ),
      );
    }

    final bool showFrequentStrip = _activeTab == _SearchTab.local &&
        _searchCtrl.text.trim().isEmpty &&
        _frequentItems.isNotEmpty;
    final bool hasHeaderRow =
        _activeTab == _SearchTab.recipes || showFrequentStrip;

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      itemCount: _localItems.length + (hasHeaderRow ? 1 : 0),
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (BuildContext ctx, int index) {
        if (_activeTab == _SearchTab.recipes && index == 0) {
          return Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await Navigator.of(context).push<FoodItem?>(
                      MaterialPageRoute<FoodItem?>(
                        builder: (_) => RecipeBuilderScreen(
                          dateKey: widget.dateKey,
                          hourSlot: widget.hourSlot,
                        ),
                      ),
                    );
                    if (mounted) await _loadCurrentTab();
                  },
                  icon: FaIcon(
                    FontAwesomeIcons.kitchenSet,
                    size: 13,
                    color: mono.primary,
                  ),
                  label: const FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Build Recipe'),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              StudioActionPill(
                label: 'Import Code / QR',
                icon: FontAwesomeIcons.qrcode,
                accentColor: mono.accentCarbs,
                onTap: _importRecipeFromSheet,
              ),
            ],
          );
        }

        if (showFrequentStrip && index == 0) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              StudioSectionHeader(
                title: 'Recent & Frequent (1-Tap Log)',
                icon: FontAwesomeIcons.clockRotateLeft,
                trailing: Text(
                  '${_frequentItems.length} staples',
                  style: AppTypography.caption(mono.muted),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 84,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _frequentItems.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (BuildContext fCtx, int fIdx) {
                    final FoodItem freq = _frequentItems[fIdx];
                    final double factor = freq.defaultServingG / 100.0;
                    final double fKcal = freq.kcalPer100g * factor;
                    final double fP = freq.proteinPer100g * factor;
                    return SizedBox(
                      width: 176,
                      child: MonoCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        accentColor: mono.accentProtein,
                        onTap: () => _selectLocalItem(freq),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    freq.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.subtitle(mono.primary)
                                        .copyWith(fontWeight: FontWeight.w600),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Tooltip(
                                  message: '1-Tap Log',
                                  child: InkWell(
                                    onTap: () => _quickLogFrequent(freq),
                                    borderRadius: BorderRadius.circular(7),
                                    child: Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        color: mono.elevated,
                                        borderRadius: BorderRadius.circular(7),
                                        border: Border.all(
                                          color: mono.border,
                                          width: mono.borderWidth,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: FaIcon(
                                        FontAwesomeIcons.plus,
                                        size: 10,
                                        color: mono.studioColors
                                            ? mono.accentCarbs
                                            : mono.emphasis,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              '${freq.defaultServingG.round()}g · ${fKcal.round()} kcal · ${fP.toStringAsFixed(0)}g P',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.monoNumber(
                                mono.secondary,
                                size: 10.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              const StudioSectionHeader(
                title: 'All Local Foods',
                icon: FontAwesomeIcons.utensils,
              ),
            ],
          );
        }

        final int itemIdx = hasHeaderRow ? index - 1 : index;
        final FoodItem item = _localItems[itemIdx];
        final double factor = item.defaultServingG / 100.0;
        final double servingKcal = item.kcalPer100g * factor;
        final double servingP = item.proteinPer100g * factor;
        final double servingC = item.carbsPer100g * factor;
        final double servingF = item.fatPer100g * factor;

        return MonoCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          onTap: () => _selectLocalItem(item),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.title(mono.primary)
                                .copyWith(fontSize: 14),
                          ),
                        ),
                        if (item.isRecipe) ...<Widget>[
                          const SizedBox(width: 6),
                          const _TinyTag(label: 'RECIPE'),
                        ] else if (item.isCustom) ...<Widget>[
                          const SizedBox(width: 6),
                          const _TinyTag(label: 'CUSTOM'),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.brand != null && item.brand!.isNotEmpty
                          ? '${item.brand} · ${item.servingLabel}'
                          : '${item.servingLabel} · ${item.category}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption(mono.secondary),
                    ),
                    const SizedBox(height: 5),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          _MacroDot(color: mono.accentProtein),
                          const SizedBox(width: 3),
                          Text(
                            'P ${servingP.toStringAsFixed(1)}g',
                            style: AppTypography.monoNumber(
                              mono.secondary,
                              size: 11,
                              weight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 7),
                          _MacroDot(color: mono.accentCarbs),
                          const SizedBox(width: 3),
                          Text(
                            'C ${servingC.toStringAsFixed(1)}g',
                            style: AppTypography.monoNumber(
                              mono.secondary,
                              size: 11,
                              weight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 7),
                          _MacroDot(color: mono.accentFat),
                          const SizedBox(width: 3),
                          Text(
                            'F ${servingF.toStringAsFixed(1)}g',
                            style: AppTypography.monoNumber(
                              mono.secondary,
                              size: 11,
                              weight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    '${servingKcal.round()}',
                    style: AppTypography.monoNumber(
                      mono.studioColors ? mono.accentExpenditure : mono.emphasis,
                      size: 17,
                      weight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'kcal',
                    style: AppTypography.caption(mono.muted),
                  ),
                ],
              ),
              if (item.isRecipe) ...<Widget>[
                const SizedBox(width: 2),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Share Recipe QR / Code',
                  onPressed: () => _shareRecipeItem(item),
                  icon: FaIcon(
                    FontAwesomeIcons.qrcode,
                    size: 14,
                    color: mono.studioColors ? mono.accentCarbs : mono.primary,
                  ),
                ),
              ],
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: item.isFavorite ? 'Remove favorite' : 'Add favorite',
                onPressed: () => _toggleFavorite(item),
                icon: FaIcon(
                  item.isFavorite
                      ? FontAwesomeIcons.solidStar
                      : FontAwesomeIcons.star,
                  size: 15,
                  color: item.isFavorite ? mono.emphasis : mono.muted,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOnlineList(MonoPalette mono) {
    if (_onlineLoading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: mono.emphasis,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Querying OpenFoodFacts...',
              style: AppTypography.bodyMuted(mono.secondary),
            ),
          ],
        ),
      );
    }

    if (_isOffline) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const FaBadge(
                icon: FontAwesomeIcons.wifi,
                size: 46,
                iconSize: 18,
              ),
              const SizedBox(height: 12),
              Text(
                'Device is Offline',
                style: AppTypography.title(mono.primary),
              ),
              const SizedBox(height: 6),
              Text(
                'Online OpenFoodFacts lookups require an internet connection. Your 600+ staple Local DB works completely offline.',
                textAlign: TextAlign.center,
                style: AppTypography.bodyMuted(mono.secondary),
              ),
            ],
          ),
        ),
      );
    }

    if (!_onlineHasSearched) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const FaBadge(
                icon: FontAwesomeIcons.cloudArrowDown,
                size: 46,
                iconSize: 18,
              ),
              const SizedBox(height: 12),
              Text(
                'Search OpenFoodFacts Global DB',
                style: AppTypography.title(mono.primary),
              ),
              const SizedBox(height: 6),
              Text(
                'Type a packaged product or brand name above and tap Search. Selected products are cached locally for offline reuse.',
                textAlign: TextAlign.center,
                style: AppTypography.bodyMuted(mono.secondary),
              ),
            ],
          ),
        ),
      );
    }

    if (_onlineItems.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                'No packaged products found.',
                style: AppTypography.title(mono.primary),
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: () async {
                  final FoodItem? created = await showCreateCustomFoodSheet(
                    context,
                    ref,
                    initialName: _searchCtrl.text.trim(),
                  );
                  if (created != null && mounted) {
                    await _selectLocalItem(created);
                  }
                },
                icon: FaIcon(
                  FontAwesomeIcons.plus,
                  size: 13,
                  color: mono.onEmphasis,
                ),
                label: const Text('Create Custom Food'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      itemCount: _onlineItems.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (BuildContext ctx, int idx) {
        final FoodItemsCompanion comp = _onlineItems[idx];
        final String name = comp.name.value;
        final String? brand = comp.brand.present ? comp.brand.value : null;
        final double defaultG =
            comp.defaultServingG.present ? comp.defaultServingG.value : 100.0;
        final String servingLabel =
            comp.servingLabel.present ? comp.servingLabel.value : '100g';
        final double factor = defaultG / 100.0;
        final double kcal = comp.kcalPer100g.value * factor;
        final double protein = comp.proteinPer100g.value * factor;
        final double carbs = comp.carbsPer100g.value * factor;
        final double fat = comp.fatPer100g.value * factor;

        return MonoCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          onTap: () => _selectOnlineCompanion(comp),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.title(mono.primary)
                          .copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      brand != null && brand.isNotEmpty
                          ? '$brand · $servingLabel'
                          : servingLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption(mono.secondary),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          _MacroDot(color: mono.accentProtein),
                          const SizedBox(width: 3),
                          Text(
                            'P ${protein.toStringAsFixed(1)}g',
                            style: AppTypography.monoNumber(
                              mono.secondary,
                              size: 11,
                              weight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 7),
                          _MacroDot(color: mono.accentCarbs),
                          const SizedBox(width: 3),
                          Text(
                            'C ${carbs.toStringAsFixed(1)}g',
                            style: AppTypography.monoNumber(
                              mono.secondary,
                              size: 11,
                              weight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 7),
                          _MacroDot(color: mono.accentFat),
                          const SizedBox(width: 3),
                          Text(
                            'F ${fat.toStringAsFixed(1)}g',
                            style: AppTypography.monoNumber(
                              mono.secondary,
                              size: 11,
                              weight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    '${kcal.round()}',
                    style: AppTypography.monoNumber(
                      mono.studioColors ? mono.accentExpenditure : mono.emphasis,
                      size: 17,
                      weight: FontWeight.w700,
                    ),
                  ),
                  Text('kcal', style: AppTypography.caption(mono.muted)),
                ],
              ),
              const SizedBox(width: 8),
              FaIcon(
                FontAwesomeIcons.cloudArrowDown,
                size: 14,
                color: mono.secondary,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LogPortionSheetBody extends ConsumerStatefulWidget {
  const _LogPortionSheetBody({
    required this.item,
    required this.dateKey,
    required this.initialHourSlot,
    this.initialGrams,
    this.initialMealLabel,
  });

  final FoodItem item;
  final String dateKey;
  final int initialHourSlot;
  final double? initialGrams;
  final String? initialMealLabel;

  @override
  ConsumerState<_LogPortionSheetBody> createState() =>
      _LogPortionSheetBodyState();
}

class _LogPortionSheetBodyState extends ConsumerState<_LogPortionSheetBody> {
  late double _grams;
  bool _byServings = false;
  late int _hourSlot;
  late String _mealLabel;
  late bool _isFavorite;
  bool _isLogging = false;
  late final TextEditingController _amountCtrl;

  static const List<double> _multipliers = <double>[0.5, 1.0, 1.5, 2.0];
  static const List<String> _mealLabels = <String>[
    'Breakfast',
    'Lunch',
    'Dinner',
    'Snack',
    'Pre-Workout',
    'Post-Workout',
  ];

  @override
  void initState() {
    super.initState();
    _grams = widget.initialGrams ??
        (widget.item.defaultServingG > 0 ? widget.item.defaultServingG : 100.0);
    _hourSlot = widget.initialHourSlot.clamp(0, 23);
    _mealLabel = widget.initialMealLabel ?? _defaultMealLabel(_hourSlot);
    _isFavorite = widget.item.isFavorite;
    _amountCtrl = TextEditingController(text: _formatNumber(_grams));
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  double get _baseServingG =>
      widget.item.defaultServingG > 0 ? widget.item.defaultServingG : 100.0;

  void _setGrams(double g) {
    final double clamped = g.clamp(1.0, 10000.0);
    setState(() {
      _grams = clamped;
      _amountCtrl.text = _byServings
          ? _formatNumber(_grams / _baseServingG)
          : _formatNumber(_grams);
    });
  }

  void _switchMode(bool servingsMode) {
    if (_byServings == servingsMode) return;
    HapticService.selection();
    setState(() {
      _byServings = servingsMode;
      _amountCtrl.text = _byServings
          ? _formatNumber(_grams / _baseServingG)
          : _formatNumber(_grams);
    });
  }

  Future<void> _logFood() async {
    if (_grams <= 0) return;
    setState(() => _isLogging = true);
    try {
      await ref.read(nutritionDaoProvider).logFoodItem(
            item: widget.item,
            dateKey: widget.dateKey,
            hourSlot: _hourSlot,
            mealLabel: _mealLabel,
            quantityG: _grams,
          );
      await ref.read(nutroActionsProvider).refreshExpenditure();
      await ref.read(nutroActionsProvider).syncHomeWidget();
      HapticService.medium();
      if (mounted) {
        Navigator.of(context).pop<bool>(true);
      }
    } finally {
      if (mounted) setState(() => _isLogging = false);
    }
  }

  void _fitRemainingKcal(MacroTargets targets, DailyMacroTotals totals) {
    final double remKcal =
        (targets.calories - totals.calories).clamp(0.0, 10000.0);
    if (widget.item.kcalPer100g <= 0 || remKcal <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            remKcal <= 0
                ? 'Daily calorie target already reached.'
                : 'This food has 0 kcal per 100g.',
          ),
        ),
      );
      return;
    }
    HapticService.selection();
    final double g =
        (remKcal / (widget.item.kcalPer100g / 100.0)).clamp(1.0, 5000.0);
    _setGrams(g);
  }

  void _fitRemainingProtein(MacroTargets targets, DailyMacroTotals totals) {
    final double remProtein =
        (targets.proteinG - totals.proteinG).clamp(0.0, 500.0);
    if (widget.item.proteinPer100g <= 0 || remProtein <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            remProtein <= 0
                ? 'Daily protein target already reached.'
                : 'This food has 0g protein per 100g.',
          ),
        ),
      );
      return;
    }
    HapticService.selection();
    final double g =
        (remProtein / (widget.item.proteinPer100g / 100.0)).clamp(1.0, 5000.0);
    _setGrams(g);
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final MacroTargets targets = ref.watch(effectiveDayTargetsProvider);
    final DailyMacroTotals totals = ref.watch(selectedDayMacroTotalsProvider);
    final double factor = _grams / 100.0;
    final double kcal = widget.item.kcalPer100g * factor;
    final double protein = widget.item.proteinPer100g * factor;
    final double carbs = widget.item.carbsPer100g * factor;
    final double fat = widget.item.fatPer100g * factor;
    final double fiber = widget.item.fiberPer100g * factor;
    final double? proteinEfficiency = widget.item.kcalPer100g > 0
        ? widget.item.proteinPer100g / (widget.item.kcalPer100g / 100.0)
        : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // Live scaled macro summary card
          MonoCard(
            accentColor: mono.accentExpenditure,
            backgroundColor: mono.card,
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
                            'PORTION ENERGY',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.microLabel(mono.secondary),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: <Widget>[
                              RollingNumber(
                                value: kcal,
                                decimals: 0,
                                style: AppTypography.displayMetric(
                                  mono.studioColors
                                      ? mono.accentExpenditure
                                      : mono.emphasis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  'kcal',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.subtitle(mono.secondary),
                                ),
                              ),
                            ],
                          ),
                          if (proteinEfficiency != null) ...<Widget>[
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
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
                                  _MacroDot(color: mono.accentProtein),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      '${proteinEfficiency.toStringAsFixed(1)} g / 100 kcal',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.monoNumber(
                                        mono.primary,
                                        size: 10.5,
                                        weight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () async {
                            HapticService.selection();
                            final bool next = !_isFavorite;
                            setState(() => _isFavorite = next);
                            await ref
                                .read(nutritionDaoProvider)
                                .toggleFavorite(widget.item.id, next);
                          },
                          icon: FaIcon(
                            _isFavorite
                                ? FontAwesomeIcons.solidStar
                                : FontAwesomeIcons.star,
                            size: 16,
                            color: _isFavorite ? mono.emphasis : mono.muted,
                          ),
                        ),
                        Text(
                          '${_grams.round()} g',
                          style: AppTypography.monoNumber(
                            mono.secondary,
                            size: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _PortionMacroBox(
                        label: 'PROTEIN',
                        value: '${protein.toStringAsFixed(1)}g',
                        dotColor: mono.accentProtein,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _PortionMacroBox(
                        label: 'CARBS',
                        value: '${carbs.toStringAsFixed(1)}g',
                        dotColor: mono.accentCarbs,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _PortionMacroBox(
                        label: 'FAT',
                        value: '${fat.toStringAsFixed(1)}g',
                        dotColor: mono.accentFat,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _PortionMacroBox(
                        label: 'FIBER',
                        value: '${fiber.toStringAsFixed(1)}g',
                        dotColor: mono.accentHydration,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // MacroFactor Smart Remaining Solvers
          Row(
            children: <Widget>[
              Expanded(
                child: StudioActionPill(
                  label: 'Fit Remaining kcal',
                  icon: FontAwesomeIcons.fireFlameCurved,
                  accentColor: mono.accentExpenditure,
                  onTap: () => _fitRemainingKcal(targets, totals),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StudioActionPill(
                  label: 'Fit Remaining Protein',
                  icon: FontAwesomeIcons.bullseye,
                  accentColor: mono.accentProtein,
                  onTap: () => _fitRemainingProtein(targets, totals),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Grams vs Servings toggle
          Row(
            children: <Widget>[
              _TabChip(
                label: 'Grams (g)',
                selected: !_byServings,
                onTap: () => _switchMode(false),
              ),
              const SizedBox(width: 8),
              _TabChip(
                label: 'Servings (${_baseServingG.round()}g)',
                selected: _byServings,
                onTap: () => _switchMode(true),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Quantity input + steppers
          Row(
            children: <Widget>[
              _StepButton(
                label: _byServings ? '-0.5' : '-10g',
                onTap: () {
                  HapticService.selection();
                  final double delta = _byServings ? _baseServingG * 0.5 : 10.0;
                  _setGrams(_grams - delta);
                },
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _amountCtrl,
                  textAlign: TextAlign.center,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  style: AppTypography.monoNumber(
                    mono.emphasis,
                    size: 18,
                    weight: FontWeight.w700,
                  ),
                  decoration: InputDecoration(
                    suffixText: _byServings ? 'srv' : 'g',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                  ),
                  onChanged: (String val) {
                    final double? parsed = double.tryParse(val.trim());
                    if (parsed != null && parsed > 0) {
                      setState(() {
                        _grams = _byServings
                            ? (parsed * _baseServingG).clamp(1.0, 10000.0)
                            : parsed.clamp(1.0, 10000.0);
                      });
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              _StepButton(
                label: _byServings ? '+0.5' : '+10g',
                onTap: () {
                  HapticService.selection();
                  final double delta = _byServings ? _baseServingG * 0.5 : 10.0;
                  _setGrams(_grams + delta);
                },
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Quick multiplier chips
          Row(
            children: _multipliers.map((double mult) {
              final double targetG = _baseServingG * mult;
              final bool isSelected = (_grams - targetG).abs() < 0.8;
              final String multLabel =
                  mult == mult.roundToDouble() ? '${mult.round()}x' : '${mult}x';
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: mult == _multipliers.last ? 0 : 6,
                  ),
                  child: GestureDetector(
                    onTap: () {
                      HapticService.selection();
                      _setGrams(targetG);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? mono.emphasis : mono.card,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(
                          color: isSelected ? mono.emphasis : mono.border,
                          width: mono.borderWidth,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '$multLabel (${targetG.round()}g)',
                          style: AppTypography.caption(
                            isSelected ? mono.onEmphasis : mono.secondary,
                          ).copyWith(fontWeight: FontWeight.w600, fontSize: 10),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 16),

          // Hour slot selector
          Text(
            'HOUR SLOT',
            style: AppTypography.microLabel(mono.secondary),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 34,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: 24,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (BuildContext ctx, int hour) {
                final bool selected = hour == _hourSlot;
                return GestureDetector(
                  onTap: () {
                    HapticService.selection();
                    setState(() {
                      _hourSlot = hour;
                      _mealLabel = _defaultMealLabel(hour);
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: selected ? mono.emphasis : mono.card,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: selected ? mono.emphasis : mono.border,
                        width: mono.borderWidth,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${hour.toString().padLeft(2, '0')}:00',
                      style: AppTypography.monoNumber(
                        selected ? mono.onEmphasis : mono.secondary,
                        size: 12,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 12),

          // Meal labels
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: _mealLabels.map((String label) {
              final bool selected = label == _mealLabel;
              return GestureDetector(
                onTap: () {
                  HapticService.selection();
                  setState(() => _mealLabel = label);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? mono.emphasis : mono.card,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: selected ? mono.emphasis : mono.border,
                      width: mono.borderWidth,
                    ),
                  ),
                  child: Text(
                    label,
                    style: AppTypography.caption(
                      selected ? mono.onEmphasis : mono.secondary,
                    ).copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 18),

          ElevatedButton.icon(
            onPressed: _isLogging ? null : _logFood,
            icon: FaIcon(
              FontAwesomeIcons.check,
              size: 14,
              color: mono.onEmphasis,
            ),
            label: Text(
              _isLogging ? 'Logging...' : 'Log Food (${kcal.round()} kcal)',
            ),
          ),
        ],
      ),
    );
  }

  static String _formatNumber(double val) {
    if ((val - val.roundToDouble()).abs() < 0.05) {
      return val.round().toString();
    }
    return val.toStringAsFixed(1);
  }

  static String _defaultMealLabel(int hour) {
    if (hour >= 5 && hour <= 10) return 'Breakfast';
    if (hour >= 11 && hour <= 14) return 'Lunch';
    if (hour >= 15 && hour <= 17) return 'Snack';
    if (hour >= 18 && hour <= 21) return 'Dinner';
    return 'Late Meal';
  }
}

class _CreateCustomFoodBody extends ConsumerStatefulWidget {
  const _CreateCustomFoodBody({
    this.initialBarcode,
    this.initialName,
  });

  final String? initialBarcode;
  final String? initialName;

  @override
  ConsumerState<_CreateCustomFoodBody> createState() =>
      _CreateCustomFoodBodyState();
}

class _CreateCustomFoodBodyState extends ConsumerState<_CreateCustomFoodBody> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _brandCtrl = TextEditingController();
  final TextEditingController _barcodeCtrl = TextEditingController();
  final TextEditingController _servingGCtrl =
      TextEditingController(text: '100');
  final TextEditingController _servingLabelCtrl =
      TextEditingController(text: '1 serving (100g)');
  final TextEditingController _kcalCtrl = TextEditingController();
  final TextEditingController _proteinCtrl = TextEditingController();
  final TextEditingController _carbsCtrl = TextEditingController();
  final TextEditingController _fatCtrl = TextEditingController();
  final TextEditingController _fiberCtrl = TextEditingController();
  final TextEditingController _sugarCtrl = TextEditingController();
  final TextEditingController _sodiumCtrl = TextEditingController();
  final TextEditingController _potassiumCtrl = TextEditingController();

  bool _valuesArePerServing = false;
  bool _showMicros = false;
  bool _saving = false;
  String _category = 'Custom';

  static const List<String> _categories = <String>[
    'Custom',
    'Poultry & Meat',
    'Eggs & Dairy',
    'Grains, Breads & Carbs',
    'Indian & South Asian Staples',
    'Packaged Food',
    'Supplements',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialName != null) _nameCtrl.text = widget.initialName!;
    if (widget.initialBarcode != null) {
      _barcodeCtrl.text = widget.initialBarcode!;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _brandCtrl.dispose();
    _barcodeCtrl.dispose();
    _servingGCtrl.dispose();
    _servingLabelCtrl.dispose();
    _kcalCtrl.dispose();
    _proteinCtrl.dispose();
    _carbsCtrl.dispose();
    _fatCtrl.dispose();
    _fiberCtrl.dispose();
    _sugarCtrl.dispose();
    _sodiumCtrl.dispose();
    _potassiumCtrl.dispose();
    super.dispose();
  }

  double _num(TextEditingController ctrl, {double fallback = 0.0}) {
    final double? v = double.tryParse(ctrl.text.trim());
    if (v == null || !v.isFinite || v < 0) return fallback;
    return v;
  }

  Future<void> _save() async {
    final String name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a food name.')),
      );
      return;
    }

    final double servingG = _num(_servingGCtrl, fallback: 100.0);
    final double safeServingG = servingG > 0 ? servingG : 100.0;
    final double normFactor =
        _valuesArePerServing ? (100.0 / safeServingG) : 1.0;

    final double protein = _num(_proteinCtrl) * normFactor;
    final double carbs = _num(_carbsCtrl) * normFactor;
    final double fat = _num(_fatCtrl) * normFactor;
    final double fiber = _num(_fiberCtrl) * normFactor;
    final double sugar = _num(_sugarCtrl) * normFactor;
    final double sodium = _num(_sodiumCtrl) * normFactor;
    final double potassium = _num(_potassiumCtrl) * normFactor;

    double kcal = _num(_kcalCtrl) * normFactor;
    if (kcal <= 0) {
      kcal = protein * 4.0 + carbs * 4.0 + fat * 9.0;
    }

    double r2(double v) => double.parse(v.toStringAsFixed(2));

    setState(() => _saving = true);
    try {
      final NutritionDao dao = ref.read(nutritionDaoProvider);
      final String? brand =
          _brandCtrl.text.trim().isEmpty ? null : _brandCtrl.text.trim();
      final String? barcode =
          _barcodeCtrl.text.trim().isEmpty ? null : _barcodeCtrl.text.trim();
      final String servingLabel = _servingLabelCtrl.text.trim().isEmpty
          ? '${safeServingG.round()}g'
          : _servingLabelCtrl.text.trim();

      final int id = await dao.upsertFoodItem(
        FoodItemsCompanion.insert(
          barcode: Value<String?>(barcode),
          name: name,
          brand: Value<String?>(brand),
          category: Value<String>(_category),
          defaultServingG: Value<double>(r2(safeServingG)),
          servingLabel: Value<String>(servingLabel),
          kcalPer100g: r2(kcal),
          proteinPer100g: r2(protein),
          carbsPer100g: r2(carbs),
          fatPer100g: r2(fat),
          fiberPer100g: Value<double>(r2(fiber)),
          sugarPer100g: Value<double>(r2(sugar)),
          sodiumMgPer100g: Value<double>(r2(sodium)),
          potassiumMgPer100g: Value<double>(r2(potassium)),
          isCustom: const Value<bool>(true),
        ),
      );
      final FoodItem? created = await dao.getFoodItemById(id);
      HapticService.medium();
      if (mounted) {
        Navigator.of(context).pop<FoodItem?>(created);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          TextField(
            controller: _nameCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Food Name *',
              hintText: 'e.g., Amul High Protein Milkshake',
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: _brandCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Brand (optional)',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _barcodeCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Barcode (optional)',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 32,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (BuildContext ctx, int idx) {
                final String cat = _categories[idx];
                final bool sel = cat == _category;
                return GestureDetector(
                  onTap: () {
                    HapticService.selection();
                    setState(() => _category = cat);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: sel ? mono.emphasis : mono.card,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: sel ? mono.emphasis : mono.border,
                        width: mono.borderWidth,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      cat,
                      style: AppTypography.caption(
                        sel ? mono.onEmphasis : mono.secondary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _servingGCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Serving Weight',
                    suffixText: 'g',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 3,
                child: TextField(
                  controller: _servingLabelCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Serving Label',
                    hintText: '1 bar (60g)',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              _TabChip(
                label: 'Values Per 100g',
                selected: !_valuesArePerServing,
                onTap: () {
                  HapticService.selection();
                  setState(() => _valuesArePerServing = false);
                },
              ),
              const SizedBox(width: 8),
              _TabChip(
                label: 'Values Per Serving',
                selected: _valuesArePerServing,
                onTap: () {
                  HapticService.selection();
                  setState(() => _valuesArePerServing = true);
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _kcalCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Calories (auto-calculated if blank)',
              suffixText: 'kcal',
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: _proteinCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Protein',
                    suffixText: 'g',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _carbsCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Carbs',
                    suffixText: 'g',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: _fatCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Fat',
                    suffixText: 'g',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _fiberCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Fiber',
                    suffixText: 'g',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () {
              HapticService.selection();
              setState(() => _showMicros = !_showMicros);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: <Widget>[
                  FaIcon(
                    _showMicros
                        ? FontAwesomeIcons.chevronUp
                        : FontAwesomeIcons.chevronDown,
                    size: 11,
                    color: mono.secondary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'OPTIONAL SUGAR & ELECTROLYTES',
                    style: AppTypography.microLabel(mono.secondary),
                  ),
                ],
              ),
            ),
          ),
          if (_showMicros) ...<Widget>[
            const SizedBox(height: 6),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _sugarCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Sugar',
                      suffixText: 'g',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _sodiumCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Sodium',
                      suffixText: 'mg',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _potassiumCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Potassium',
                      suffixText: 'mg',
                    ),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: _saving ? null : _save,
            icon: FaIcon(
              FontAwesomeIcons.check,
              size: 14,
              color: mono.onEmphasis,
            ),
            label: Text(_saving ? 'Saving...' : 'Save Custom Food'),
          ),
        ],
      ),
    );
  }
}

class _CreateCustomFoodPill extends StatelessWidget {
  const _CreateCustomFoodPill({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: mono.card,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: mono.border, width: mono.borderWidth),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            FaIcon(FontAwesomeIcons.plus, size: 11, color: mono.emphasis),
            const SizedBox(width: 5),
            Text(
              'Custom',
              style: AppTypography.caption(mono.primary)
                  .copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabChip extends StatelessWidget {
  const _TabChip({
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
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: selected ? mono.emphasis : mono.card,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: selected ? mono.emphasis : mono.border,
              width: mono.borderWidth,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption(
              selected ? mono.onEmphasis : mono.secondary,
            ).copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}

class _TinyTag extends StatelessWidget {
  const _TinyTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: mono.elevated,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: mono.border, width: mono.borderWidth),
      ),
      child: Text(
        label,
        style: AppTypography.microLabel(mono.secondary).copyWith(fontSize: 8.5),
      ),
    );
  }
}

class _PortionMacroBox extends StatelessWidget {
  const _PortionMacroBox({
    required this.label,
    required this.value,
    this.dotColor,
  });

  final String label;
  final String value;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      decoration: BoxDecoration(
        color: mono.elevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: mono.border, width: mono.borderWidth),
      ),
      child: Column(
        children: <Widget>[
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: AppTypography.monoNumber(
                mono.emphasis,
                size: 14,
                weight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (dotColor != null) ...<Widget>[
                  _MacroDot(color: dotColor!),
                  const SizedBox(width: 4),
                ],
                Text(
                  label,
                  style: AppTypography.microLabel(mono.secondary)
                      .copyWith(fontSize: 9),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MacroDot extends StatelessWidget {
  const _MacroDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 46,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: mono.card,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: mono.border, width: mono.borderWidth),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: AppTypography.monoNumber(
            mono.primary,
            size: 13,
            weight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
