import 'dart:convert';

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
import 'package:nutrofactor/features/nutrition/recipe_share_sheet.dart';

/// Mutable ingredient draft used inside [RecipeBuilderScreen].
class RecipeIngredientDraft {
  RecipeIngredientDraft({
    this.foodItemId,
    required this.name,
    required this.grams,
    required this.kcalPer100g,
    required this.proteinPer100g,
    required this.carbsPer100g,
    required this.fatPer100g,
    this.fiberPer100g = 0.0,
    this.sugarPer100g = 0.0,
    this.satFatPer100g = 0.0,
    this.sodiumMgPer100g = 0.0,
    this.potassiumMgPer100g = 0.0,
    this.magnesiumMgPer100g = 0.0,
    this.calciumMgPer100g = 0.0,
    this.ironMgPer100g = 0.0,
    this.zincMgPer100g = 0.0,
    this.vitAMcgPer100g = 0.0,
    this.vitCMgPer100g = 0.0,
    this.vitDMcgPer100g = 0.0,
    this.vitB12McgPer100g = 0.0,
  });

  factory RecipeIngredientDraft.fromFoodItem(FoodItem item, {double? grams}) {
    return RecipeIngredientDraft(
      foodItemId: item.id,
      name: item.name,
      grams: grams ?? item.defaultServingG,
      kcalPer100g: item.kcalPer100g,
      proteinPer100g: item.proteinPer100g,
      carbsPer100g: item.carbsPer100g,
      fatPer100g: item.fatPer100g,
      fiberPer100g: item.fiberPer100g,
      sugarPer100g: item.sugarPer100g,
      satFatPer100g: item.satFatPer100g,
      sodiumMgPer100g: item.sodiumMgPer100g,
      potassiumMgPer100g: item.potassiumMgPer100g,
      magnesiumMgPer100g: item.magnesiumMgPer100g,
      calciumMgPer100g: item.calciumMgPer100g,
      ironMgPer100g: item.ironMgPer100g,
      zincMgPer100g: item.zincMgPer100g,
      vitAMcgPer100g: item.vitAMcgPer100g,
      vitCMgPer100g: item.vitCMgPer100g,
      vitDMcgPer100g: item.vitDMcgPer100g,
      vitB12McgPer100g: item.vitB12McgPer100g,
    );
  }

  /// Creates an ingredient draft from an existing [FoodLog] (including quick-add logs).
  factory RecipeIngredientDraft.fromFoodLog(FoodLog log) {
    final double safeG = log.quantityG > 0.0 ? log.quantityG : 100.0;
    final double scale = 100.0 / safeG;
    final Map<String, double> micros = <String, double>{};
    if (log.microsJson.isNotEmpty && log.microsJson != '{}') {
      try {
        final Object? decoded = jsonDecode(log.microsJson);
        if (decoded is Map<String, dynamic>) {
          for (final MapEntry<String, dynamic> e in decoded.entries) {
            if (e.value is num) {
              micros[e.key] = (e.value as num).toDouble();
            }
          }
        }
      } catch (_) {
        // Ignore malformed custom micro JSON.
      }
    }

    return RecipeIngredientDraft(
      foodItemId: log.foodItemId,
      name: log.foodNameSnapshot,
      grams: safeG,
      kcalPer100g: log.calories * scale,
      proteinPer100g: log.proteinG * scale,
      carbsPer100g: log.carbsG * scale,
      fatPer100g: log.fatG * scale,
      fiberPer100g: log.fiberG * scale,
      sugarPer100g: (micros['sugarG'] ?? 0.0) * scale,
      satFatPer100g: (micros['satFatG'] ?? 0.0) * scale,
      sodiumMgPer100g: (micros['sodiumMg'] ?? 0.0) * scale,
      potassiumMgPer100g: (micros['potassiumMg'] ?? 0.0) * scale,
      magnesiumMgPer100g: (micros['magnesiumMg'] ?? 0.0) * scale,
      calciumMgPer100g: (micros['calciumMg'] ?? 0.0) * scale,
      ironMgPer100g: (micros['ironMg'] ?? 0.0) * scale,
      zincMgPer100g: (micros['zincMg'] ?? 0.0) * scale,
      vitAMcgPer100g: (micros['vitAMcg'] ?? 0.0) * scale,
      vitCMgPer100g: (micros['vitCMg'] ?? 0.0) * scale,
      vitDMcgPer100g: (micros['vitDMcg'] ?? 0.0) * scale,
      vitB12McgPer100g: (micros['vitB12Mcg'] ?? 0.0) * scale,
    );
  }

  final int? foodItemId;
  final String name;
  double grams;
  final double kcalPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatPer100g;
  final double fiberPer100g;
  final double sugarPer100g;
  final double satFatPer100g;
  final double sodiumMgPer100g;
  final double potassiumMgPer100g;
  final double magnesiumMgPer100g;
  final double calciumMgPer100g;
  final double ironMgPer100g;
  final double zincMgPer100g;
  final double vitAMcgPer100g;
  final double vitCMgPer100g;
  final double vitDMcgPer100g;
  final double vitB12McgPer100g;

  double get calories => kcalPer100g * grams / 100.0;
  double get proteinG => proteinPer100g * grams / 100.0;
  double get carbsG => carbsPer100g * grams / 100.0;
  double get fatG => fatPer100g * grams / 100.0;
  double get fiberG => fiberPer100g * grams / 100.0;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'foodItemId': foodItemId,
        'name': name,
        'grams': double.parse(grams.toStringAsFixed(1)),
        'kcalPer100g': kcalPer100g,
        'proteinPer100g': proteinPer100g,
        'carbsPer100g': carbsPer100g,
        'fatPer100g': fatPer100g,
        'fiberPer100g': fiberPer100g,
      };
}

enum _NutritionPreviewMode { perServing, per100g, batch }

/// Fullscreen custom multi-ingredient Recipe Builder backed by Drift `FoodItems`.
class RecipeBuilderScreen extends ConsumerStatefulWidget {
  const RecipeBuilderScreen({
    super.key,
    this.dateKey,
    this.hourSlot,
    this.existingRecipe,
    this.initialIngredients,
    this.initialRecipeName,
  });

  final String? dateKey;
  final int? hourSlot;
  final FoodItem? existingRecipe;
  final List<RecipeIngredientDraft>? initialIngredients;
  final String? initialRecipeName;

  @override
  ConsumerState<RecipeBuilderScreen> createState() =>
      _RecipeBuilderScreenState();
}

class _RecipeBuilderScreenState extends ConsumerState<RecipeBuilderScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _yieldController = TextEditingController();
  final List<RecipeIngredientDraft> _ingredients = <RecipeIngredientDraft>[];

  int _servings = 1;
  bool _manualYieldEdited = false;
  bool _isSaving = false;
  _NutritionPreviewMode _previewMode = _NutritionPreviewMode.perServing;

  @override
  void initState() {
    super.initState();
    if (widget.initialRecipeName != null) {
      _nameController.text = widget.initialRecipeName!;
    }
    if (widget.initialIngredients != null &&
        widget.initialIngredients!.isNotEmpty) {
      _ingredients.addAll(widget.initialIngredients!);
      final double rawSum = _sumRawWeight();
      _yieldController.text = _formatNum(rawSum);
    }
    if (widget.existingRecipe != null) {
      _loadExistingRecipe(widget.existingRecipe!);
    }
  }

  Future<void> _loadExistingRecipe(FoodItem recipe) async {
    _nameController.text = recipe.name;
    final String? rawJson = recipe.recipeIngredientsJson;
    if (rawJson != null && rawJson.isNotEmpty) {
      try {
        final Object? decoded = jsonDecode(rawJson);
        if (decoded is Map<String, dynamic>) {
          final double? yieldG = (decoded['yieldWeightG'] as num?)?.toDouble();
          final int? servings = (decoded['servings'] as num?)?.toInt();
          if (yieldG != null && yieldG > 0) {
            _yieldController.text = _formatNum(yieldG);
            _manualYieldEdited = true;
          }
          if (servings != null && servings >= 1) {
            _servings = servings;
          }
          final dynamic list = decoded['ingredients'];
          if (list is List<dynamic>) {
            final NutritionDao dao = ref.read(nutritionDaoProvider);
            final List<RecipeIngredientDraft> loaded =
                <RecipeIngredientDraft>[];
            for (final dynamic item in list) {
              if (item is! Map<String, dynamic>) continue;
              final int? id = (item['foodItemId'] as num?)?.toInt();
              final double grams =
                  (item['grams'] as num?)?.toDouble() ?? 100.0;
              if (id != null) {
                final FoodItem? dbItem = await dao.getFoodItemById(id);
                if (dbItem != null) {
                  loaded.add(
                    RecipeIngredientDraft.fromFoodItem(dbItem, grams: grams),
                  );
                  continue;
                }
              }
              loaded.add(
                RecipeIngredientDraft(
                  foodItemId: id,
                  name: (item['name'] ?? 'Ingredient').toString(),
                  grams: grams,
                  kcalPer100g:
                      (item['kcalPer100g'] as num?)?.toDouble() ?? 0.0,
                  proteinPer100g:
                      (item['proteinPer100g'] as num?)?.toDouble() ?? 0.0,
                  carbsPer100g:
                      (item['carbsPer100g'] as num?)?.toDouble() ?? 0.0,
                  fatPer100g: (item['fatPer100g'] as num?)?.toDouble() ?? 0.0,
                  fiberPer100g:
                      (item['fiberPer100g'] as num?)?.toDouble() ?? 0.0,
                  sugarPer100g:
                      (item['sugarPer100g'] as num?)?.toDouble() ?? 0.0,
                  satFatPer100g:
                      (item['satFatPer100g'] as num?)?.toDouble() ?? 0.0,
                  sodiumMgPer100g:
                      (item['sodiumMgPer100g'] as num?)?.toDouble() ?? 0.0,
                  potassiumMgPer100g:
                      (item['potassiumMgPer100g'] as num?)?.toDouble() ?? 0.0,
                  magnesiumMgPer100g:
                      (item['magnesiumMgPer100g'] as num?)?.toDouble() ?? 0.0,
                  calciumMgPer100g:
                      (item['calciumMgPer100g'] as num?)?.toDouble() ?? 0.0,
                  ironMgPer100g:
                      (item['ironMgPer100g'] as num?)?.toDouble() ?? 0.0,
                  zincMgPer100g:
                      (item['zincMgPer100g'] as num?)?.toDouble() ?? 0.0,
                  vitAMcgPer100g:
                      (item['vitAMcgPer100g'] as num?)?.toDouble() ?? 0.0,
                  vitCMgPer100g:
                      (item['vitCMgPer100g'] as num?)?.toDouble() ?? 0.0,
                  vitDMcgPer100g:
                      (item['vitDMcgPer100g'] as num?)?.toDouble() ?? 0.0,
                  vitB12McgPer100g:
                      (item['vitB12McgPer100g'] as num?)?.toDouble() ?? 0.0,
                ),
              );
            }
            if (mounted && loaded.isNotEmpty) {
              setState(() {
                _ingredients
                  ..clear()
                  ..addAll(loaded);
              });
            }
          }
        }
      } catch (_) {
        // Ignore malformed legacy recipe JSON gracefully.
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _yieldController.dispose();
    super.dispose();
  }

  double _sumRawWeight() {
    return _ingredients.fold<double>(
      0.0,
      (double sum, RecipeIngredientDraft ing) => sum + ing.grams,
    );
  }

  double get _effectiveYieldG {
    final double? parsed = double.tryParse(_yieldController.text.trim());
    if (parsed != null && parsed > 0.0) return parsed;
    final double rawSum = _sumRawWeight();
    return rawSum > 0.0 ? rawSum : 100.0;
  }

  void _syncYieldFromRawIfAuto() {
    if (!_manualYieldEdited) {
      final double rawSum = _sumRawWeight();
      _yieldController.text = rawSum > 0 ? _formatNum(rawSum) : '';
    }
  }

  _BatchTotals _computeBatchTotals() {
    double kcal = 0;
    double protein = 0;
    double carbs = 0;
    double fat = 0;
    double fiber = 0;
    double sugar = 0;
    double satFat = 0;
    double sodium = 0;
    double potassium = 0;
    double magnesium = 0;
    double calcium = 0;
    double iron = 0;
    double zinc = 0;
    double vitA = 0;
    double vitC = 0;
    double vitD = 0;
    double vitB12 = 0;

    for (final RecipeIngredientDraft ing in _ingredients) {
      final double f = ing.grams / 100.0;
      kcal += ing.kcalPer100g * f;
      protein += ing.proteinPer100g * f;
      carbs += ing.carbsPer100g * f;
      fat += ing.fatPer100g * f;
      fiber += ing.fiberPer100g * f;
      sugar += ing.sugarPer100g * f;
      satFat += ing.satFatPer100g * f;
      sodium += ing.sodiumMgPer100g * f;
      potassium += ing.potassiumMgPer100g * f;
      magnesium += ing.magnesiumMgPer100g * f;
      calcium += ing.calciumMgPer100g * f;
      iron += ing.ironMgPer100g * f;
      zinc += ing.zincMgPer100g * f;
      vitA += ing.vitAMcgPer100g * f;
      vitC += ing.vitCMgPer100g * f;
      vitD += ing.vitDMcgPer100g * f;
      vitB12 += ing.vitB12McgPer100g * f;
    }

    return _BatchTotals(
      kcal: kcal,
      protein: protein,
      carbs: carbs,
      fat: fat,
      fiber: fiber,
      sugar: sugar,
      satFat: satFat,
      sodium: sodium,
      potassium: potassium,
      magnesium: magnesium,
      calcium: calcium,
      iron: iron,
      zinc: zinc,
      vitA: vitA,
      vitC: vitC,
      vitD: vitD,
      vitB12: vitB12,
    );
  }

  Future<void> _openAddIngredientSheet() async {
    HapticService.light();
    final FoodItem? picked = await showMonoBottomSheet<FoodItem>(
      context: context,
      title: 'Add Ingredient',
      subtitle: 'Search local database & staples',
      maxHeightFactor: 0.88,
      builder: (BuildContext ctx) => const _IngredientPickerBody(),
    );

    if (picked == null || !mounted) return;
    HapticService.selection();
    setState(() {
      _ingredients.add(RecipeIngredientDraft.fromFoodItem(picked));
      _syncYieldFromRawIfAuto();
    });
  }

  Future<void> _saveRecipe({required bool andLogServing}) async {
    final String name = _nameController.text.trim();
    if (name.isEmpty) {
      _showToast('Enter a recipe name first.');
      return;
    }
    if (_ingredients.isEmpty) {
      _showToast('Add at least one ingredient.');
      return;
    }

    final double yieldG = _effectiveYieldG;
    if (yieldG <= 0.0) {
      _showToast('Cooked yield weight must be greater than 0g.');
      return;
    }

    setState(() => _isSaving = true);
    try {
      final _BatchTotals totals = _computeBatchTotals();
      final double per100Factor = 100.0 / yieldG;
      final double servingG = yieldG / _servings;

      double round2(double v) => double.parse(v.toStringAsFixed(2));

      final Map<String, dynamic> recipePayload = <String, dynamic>{
        'yieldWeightG': round2(yieldG),
        'servings': _servings,
        'ingredients':
            _ingredients.map((RecipeIngredientDraft i) => i.toJson()).toList(),
      };

      final FoodItemsCompanion companion = FoodItemsCompanion(
        id: widget.existingRecipe != null
            ? Value<int>(widget.existingRecipe!.id)
            : const Value<int>.absent(),
        name: Value<String>(name),
        category: const Value<String>('Recipes'),
        defaultServingG: Value<double>(round2(servingG)),
        servingLabel: Value<String>(
          '1 serving (${servingG.round()}g)',
        ),
        kcalPer100g: Value<double>(round2(totals.kcal * per100Factor)),
        proteinPer100g: Value<double>(round2(totals.protein * per100Factor)),
        carbsPer100g: Value<double>(round2(totals.carbs * per100Factor)),
        fatPer100g: Value<double>(round2(totals.fat * per100Factor)),
        fiberPer100g: Value<double>(round2(totals.fiber * per100Factor)),
        sugarPer100g: Value<double>(round2(totals.sugar * per100Factor)),
        satFatPer100g: Value<double>(round2(totals.satFat * per100Factor)),
        sodiumMgPer100g: Value<double>(round2(totals.sodium * per100Factor)),
        potassiumMgPer100g:
            Value<double>(round2(totals.potassium * per100Factor)),
        magnesiumMgPer100g:
            Value<double>(round2(totals.magnesium * per100Factor)),
        calciumMgPer100g: Value<double>(round2(totals.calcium * per100Factor)),
        ironMgPer100g: Value<double>(round2(totals.iron * per100Factor)),
        zincMgPer100g: Value<double>(round2(totals.zinc * per100Factor)),
        vitAMcgPer100g: Value<double>(round2(totals.vitA * per100Factor)),
        vitCMgPer100g: Value<double>(round2(totals.vitC * per100Factor)),
        vitDMcgPer100g: Value<double>(round2(totals.vitD * per100Factor)),
        vitB12McgPer100g: Value<double>(round2(totals.vitB12 * per100Factor)),
        isCustom: const Value<bool>(true),
        isRecipe: const Value<bool>(true),
        recipeIngredientsJson: Value<String>(jsonEncode(recipePayload)),
      );

      final NutritionDao dao = ref.read(nutritionDaoProvider);
      final int savedId = await dao.upsertFoodItem(companion);
      final FoodItem? savedItem = await dao.getFoodItemById(savedId);

      if (andLogServing && savedItem != null) {
        final String targetDate =
            widget.dateKey ?? ref.read(selectedDateKeyProvider);
        final int targetHour =
            (widget.hourSlot ?? DateTime.now().hour).clamp(0, 23);
        await dao.logFoodItem(
          item: savedItem,
          dateKey: targetDate,
          hourSlot: targetHour,
          mealLabel: _defaultMealLabel(targetHour),
          quantityG: savedItem.defaultServingG,
        );
        await ref.read(nutroActionsProvider).refreshExpenditure();
        await ref.read(nutroActionsProvider).syncHomeWidget();
      }

      HapticService.medium();
      if (mounted) {
        Navigator.of(context).pop<FoodItem?>(savedItem);
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _shareCurrentRecipe() async {
    if (_ingredients.isEmpty) {
      _showToast('Add at least one ingredient before sharing.');
      return;
    }
    HapticService.light();
    final String name = _nameController.text.trim().isEmpty
        ? 'Custom Recipe'
        : _nameController.text.trim();
    final SharedRecipePayload payload = SharedRecipePayload(
      name: name,
      servings: _servings,
      yieldWeightG: _effectiveYieldG,
      ingredients: _ingredients
          .map(
            (RecipeIngredientDraft i) => SharedIngredientSpec(
              foodItemId: i.foodItemId,
              name: i.name,
              grams: i.grams,
              kcalPer100g: i.kcalPer100g,
              proteinPer100g: i.proteinPer100g,
              carbsPer100g: i.carbsPer100g,
              fatPer100g: i.fatPer100g,
              fiberPer100g: i.fiberPer100g,
              sugarPer100g: i.sugarPer100g,
              satFatPer100g: i.satFatPer100g,
              sodiumMgPer100g: i.sodiumMgPer100g,
              potassiumMgPer100g: i.potassiumMgPer100g,
              magnesiumMgPer100g: i.magnesiumMgPer100g,
              calciumMgPer100g: i.calciumMgPer100g,
              ironMgPer100g: i.ironMgPer100g,
              zincMgPer100g: i.zincMgPer100g,
              vitAMcgPer100g: i.vitAMcgPer100g,
              vitCMgPer100g: i.vitCMgPer100g,
              vitDMcgPer100g: i.vitDMcgPer100g,
              vitB12McgPer100g: i.vitB12McgPer100g,
            ),
          )
          .toList(),
      kind: 'recipe',
      category: 'Recipes',
    );
    await showRecipeShareSheet(context, payload: payload);
  }

  Future<void> _importFromCodeOrQr() async {
    HapticService.light();
    final FoodItem? imported = await showRecipeImportSheet(
      context,
      ref,
      dateKey: widget.dateKey,
      hourSlot: widget.hourSlot,
    );
    if (!mounted) return;
    if (imported != null) {
      await _loadExistingRecipe(imported);
      if (mounted) {
        setState(() {});
        _showToast('Loaded "${imported.name}" into builder.');
      }
    } else {
      await ref.read(nutroActionsProvider).syncHomeWidget();
    }
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final _BatchTotals batch = _computeBatchTotals();
    final double yieldG = _effectiveYieldG;
    final double rawWeightG = _sumRawWeight();

    final double displayScale;
    final String displayUnitLabel;
    switch (_previewMode) {
      case _NutritionPreviewMode.perServing:
        displayScale = 1.0 / _servings;
        displayUnitLabel = 'Per serving (${(yieldG / _servings).round()}g)';
        break;
      case _NutritionPreviewMode.per100g:
        displayScale = yieldG > 0 ? (100.0 / yieldG) : 0.0;
        displayUnitLabel = 'Per 100g cooked';
        break;
      case _NutritionPreviewMode.batch:
        displayScale = 1.0;
        displayUnitLabel = 'Full batch (${yieldG.round()}g)';
        break;
    }

    final double shownKcal = batch.kcal * displayScale;
    final double shownP = batch.protein * displayScale;
    final double shownC = batch.carbs * displayScale;
    final double shownF = batch.fat * displayScale;
    final double shownFiber = batch.fiber * displayScale;

    return Scaffold(
      backgroundColor: mono.canvas,
      appBar: AppBar(
        backgroundColor: mono.canvas,
        leading: IconButton(
          onPressed: () {
            HapticService.light();
            Navigator.of(context).maybePop();
          },
          icon: FaIcon(
            FontAwesomeIcons.arrowLeft,
            size: 16,
            color: mono.primary,
          ),
        ),
        title: Text(
          widget.existingRecipe != null ? 'Edit Recipe' : 'Recipe Builder',
        ),
        actions: <Widget>[
          if (widget.existingRecipe == null)
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Center(
                child: StudioActionPill(
                  label: 'Import',
                  icon: FontAwesomeIcons.fileImport,
                  accentColor: mono.accentCarbs,
                  onTap: _importFromCodeOrQr,
                ),
              ),
            ),
          IconButton(
            tooltip: 'Share Recipe QR / Code',
            onPressed: _shareCurrentRecipe,
            icon: FaIcon(
              FontAwesomeIcons.qrcode,
              size: 16,
              color: mono.studioColors ? mono.accentCarbs : mono.primary,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: <Widget>[
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                // Recipe identity & yield configuration
                MonoCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        'RECIPE DETAILS',
                        style: AppTypography.microLabel(mono.secondary),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Recipe Name',
                          hintText: 'e.g., High-Protein Paneer Bowl',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: <Widget>[
                          Expanded(
                            flex: 3,
                            child: TextField(
                              controller: _yieldController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              onChanged: (_) {
                                setState(() => _manualYieldEdited = true);
                              },
                              decoration: InputDecoration(
                                labelText: 'Cooked Yield (g)',
                                hintText: rawWeightG > 0
                                    ? _formatNum(rawWeightG)
                                    : '500',
                                suffixIcon: _manualYieldEdited && rawWeightG > 0
                                    ? IconButton(
                                        tooltip: 'Sync to raw weight',
                                        onPressed: () {
                                          HapticService.selection();
                                          setState(() {
                                            _manualYieldEdited = false;
                                            _yieldController.text =
                                                _formatNum(rawWeightG);
                                          });
                                        },
                                        icon: FaIcon(
                                          FontAwesomeIcons.rotateRight,
                                          size: 13,
                                          color: mono.secondary,
                                        ),
                                      )
                                    : null,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: Container(
                              height: 54,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                              ),
                              decoration: BoxDecoration(
                                color: mono.elevated,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: mono.border,
                                  width: mono.borderWidth,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  _MiniIconBtn(
                                    icon: FontAwesomeIcons.minus,
                                    onTap: _servings > 1
                                        ? () {
                                            HapticService.selection();
                                            setState(() => _servings--);
                                          }
                                        : null,
                                  ),
                                  Flexible(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: <Widget>[
                                          Text(
                                            '$_servings',
                                            style: AppTypography.monoNumber(
                                              mono.emphasis,
                                              size: 16,
                                              weight: FontWeight.w700,
                                            ),
                                          ),
                                          Text(
                                            _servings == 1
                                                ? 'serving'
                                                : 'servings',
                                            style: AppTypography.caption(
                                              mono.secondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  _MiniIconBtn(
                                    icon: FontAwesomeIcons.plus,
                                    onTap: _servings < 50
                                        ? () {
                                            HapticService.selection();
                                            setState(() => _servings++);
                                          }
                                        : null,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Real-time macro summary card
                MonoCard(
                  elevated: true,
                  accentColor: mono.accentCarbs,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          _ModePill(
                            label: 'Serving',
                            selected:
                                _previewMode == _NutritionPreviewMode.perServing,
                            onTap: () {
                              HapticService.selection();
                              setState(
                                () => _previewMode =
                                    _NutritionPreviewMode.perServing,
                              );
                            },
                          ),
                          const SizedBox(width: 6),
                          _ModePill(
                            label: 'Per 100g',
                            selected:
                                _previewMode == _NutritionPreviewMode.per100g,
                            onTap: () {
                              HapticService.selection();
                              setState(
                                () => _previewMode =
                                    _NutritionPreviewMode.per100g,
                              );
                            },
                          ),
                          const SizedBox(width: 6),
                          _ModePill(
                            label: 'Batch',
                            selected:
                                _previewMode == _NutritionPreviewMode.batch,
                            onTap: () {
                              HapticService.selection();
                              setState(
                                () =>
                                    _previewMode = _NutritionPreviewMode.batch,
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: <Widget>[
                          RollingNumber(
                            value: shownKcal,
                            decimals: 0,
                            style: AppTypography.displayMetric(
                              mono.studioColors
                                  ? mono.accentExpenditure
                                  : mono.emphasis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'kcal',
                            style: AppTypography.subtitle(mono.secondary),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              displayUnitLabel,
                              textAlign: TextAlign.right,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.caption(mono.secondary),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _MacroReadoutTile(
                              label: 'PROTEIN',
                              value: '${shownP.toStringAsFixed(1)}g',
                              accentColor: mono.accentProtein,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _MacroReadoutTile(
                              label: 'CARBS',
                              value: '${shownC.toStringAsFixed(1)}g',
                              accentColor: mono.accentCarbs,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _MacroReadoutTile(
                              label: 'FAT',
                              value: '${shownF.toStringAsFixed(1)}g',
                              accentColor: mono.accentFat,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _MacroReadoutTile(
                              label: 'FIBER',
                              value: '${shownFiber.toStringAsFixed(1)}g',
                              accentColor: mono.accentHydration,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Ingredients header
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'INGREDIENTS (${_ingredients.length})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.microLabel(mono.secondary),
                      ),
                    ),
                    if (rawWeightG > 0) ...<Widget>[
                      const SizedBox(width: 8),
                      Text(
                        'Raw sum: ${rawWeightG.round()}g',
                        style: AppTypography.caption(mono.muted),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 10),

                if (_ingredients.isEmpty)
                  MonoCard(
                    onTap: _openAddIngredientSheet,
                    child: Column(
                      children: <Widget>[
                        FaBadge(
                          icon: FontAwesomeIcons.kitchenSet,
                          size: 44,
                          iconSize: 18,
                          accentColor: mono.accentCarbs,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'No ingredients added yet',
                          style: AppTypography.title(mono.primary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tap to search whole foods or import a shared recipe QR / NFREC1 code.',
                          textAlign: TextAlign.center,
                          style: AppTypography.bodyMuted(mono.secondary),
                        ),
                        if (widget.existingRecipe == null) ...<Widget>[
                          const SizedBox(height: 12),
                          StudioActionPill(
                            label: 'Import Code / QR',
                            icon: FontAwesomeIcons.qrcode,
                            accentColor: mono.accentCarbs,
                            onTap: _importFromCodeOrQr,
                          ),
                        ],
                      ],
                    ),
                  )
                else
                  ...List<Widget>.generate(_ingredients.length, (int index) {
                    final RecipeIngredientDraft ing = _ingredients[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _IngredientCard(
                        ingredient: ing,
                        onAdjustGrams: (double updatedG) {
                          setState(() {
                            ing.grams = updatedG.clamp(1.0, 10000.0);
                            _syncYieldFromRawIfAuto();
                          });
                        },
                        onRemove: () {
                          HapticService.light();
                          setState(() {
                            _ingredients.removeAt(index);
                            _syncYieldFromRawIfAuto();
                          });
                        },
                      ),
                    );
                  }),

                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _openAddIngredientSheet,
                  icon: FaIcon(
                    FontAwesomeIcons.plus,
                    size: 13,
                    color: mono.primary,
                  ),
                  label: const Text('Add Ingredient'),
                ),
              ],
            ),
          ),

          // Sticky save bar
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            decoration: BoxDecoration(
              color: mono.elevated,
              border: Border(
                top: BorderSide(color: mono.border, width: mono.borderWidth),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSaving
                          ? null
                          : () => _saveRecipe(andLogServing: false),
                      child: const Text('Save Recipe'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: _isSaving
                          ? null
                          : () => _saveRecipe(andLogServing: true),
                      icon: FaIcon(
                        FontAwesomeIcons.check,
                        size: 14,
                        color: mono.onEmphasis,
                      ),
                      label: const Text('Save & Log 1 Serving'),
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

  static String _formatNum(double val) {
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

class _BatchTotals {
  const _BatchTotals({
    required this.kcal,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
    required this.sugar,
    required this.satFat,
    required this.sodium,
    required this.potassium,
    required this.magnesium,
    required this.calcium,
    required this.iron,
    required this.zinc,
    required this.vitA,
    required this.vitC,
    required this.vitD,
    required this.vitB12,
  });

  final double kcal;
  final double protein;
  final double carbs;
  final double fat;
  final double fiber;
  final double sugar;
  final double satFat;
  final double sodium;
  final double potassium;
  final double magnesium;
  final double calcium;
  final double iron;
  final double zinc;
  final double vitA;
  final double vitC;
  final double vitD;
  final double vitB12;
}

class _IngredientCard extends StatefulWidget {
  const _IngredientCard({
    required this.ingredient,
    required this.onAdjustGrams,
    required this.onRemove,
  });

  final RecipeIngredientDraft ingredient;
  final ValueChanged<double> onAdjustGrams;
  final VoidCallback onRemove;

  @override
  State<_IngredientCard> createState() => _IngredientCardState();
}

class _IngredientCardState extends State<_IngredientCard> {
  late final TextEditingController _gramsCtrl;

  @override
  void initState() {
    super.initState();
    _gramsCtrl = TextEditingController(
      text: widget.ingredient.grams.round().toString(),
    );
  }

  @override
  void didUpdateWidget(covariant _IngredientCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final double? parsed = double.tryParse(_gramsCtrl.text.trim());
    if (parsed == null || (parsed - widget.ingredient.grams).abs() > 0.5) {
      _gramsCtrl.text = widget.ingredient.grams.round().toString();
    }
  }

  @override
  void dispose() {
    _gramsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final RecipeIngredientDraft ing = widget.ingredient;

    return MonoCard(
      padding: const EdgeInsets.all(12),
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
                      ing.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.title(mono.primary)
                          .copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${ing.calories.round()} kcal · P ${ing.proteinG.toStringAsFixed(1)}g · C ${ing.carbsG.toStringAsFixed(1)}g · F ${ing.fatG.toStringAsFixed(1)}g',
                      style: AppTypography.caption(mono.secondary),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: widget.onRemove,
                visualDensity: VisualDensity.compact,
                icon: FaIcon(
                  FontAwesomeIcons.trashCan,
                  size: 13,
                  color: mono.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              _SmallStepChip(
                label: '-10g',
                onTap: () {
                  HapticService.selection();
                  widget.onAdjustGrams((ing.grams - 10.0).clamp(1.0, 10000.0));
                },
              ),
              const SizedBox(width: 6),
              SizedBox(
                width: 82,
                height: 34,
                child: TextField(
                  controller: _gramsCtrl,
                  textAlign: TextAlign.center,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  style: AppTypography.monoNumber(mono.emphasis, size: 13),
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 7,
                    ),
                    suffixText: 'g',
                  ),
                  onChanged: (String val) {
                    final double? parsed = double.tryParse(val.trim());
                    if (parsed != null && parsed > 0) {
                      widget.onAdjustGrams(parsed);
                    }
                  },
                ),
              ),
              const SizedBox(width: 6),
              _SmallStepChip(
                label: '+10g',
                onTap: () {
                  HapticService.selection();
                  widget.onAdjustGrams((ing.grams + 10.0).clamp(1.0, 10000.0));
                },
              ),
              const SizedBox(width: 6),
              _SmallStepChip(
                label: '+50g',
                onTap: () {
                  HapticService.selection();
                  widget.onAdjustGrams((ing.grams + 50.0).clamp(1.0, 10000.0));
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _IngredientPickerBody extends ConsumerStatefulWidget {
  const _IngredientPickerBody();

  @override
  ConsumerState<_IngredientPickerBody> createState() =>
      _IngredientPickerBodyState();
}

class _IngredientPickerBodyState extends ConsumerState<_IngredientPickerBody> {
  final TextEditingController _searchCtrl = TextEditingController();
  List<FoodItem> _results = <FoodItem>[];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _runSearch('');
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _runSearch(String q) async {
    setState(() => _loading = true);
    final List<FoodItem> list =
        await ref.read(nutritionDaoProvider).searchFoodItems(q, limit: 40);
    if (!mounted) return;
    setState(() {
      _results = list.where((FoodItem f) => !f.isRecipe).toList();
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchCtrl,
            autofocus: true,
            onChanged: _runSearch,
            decoration: InputDecoration(
              hintText: 'Search ingredients (e.g., paneer, oats, chicken)...',
              prefixIcon: Padding(
                padding: const EdgeInsets.all(14),
                child: FaIcon(
                  FontAwesomeIcons.magnifyingGlass,
                  size: 14,
                  color: mono.secondary,
                ),
              ),
              suffixIcon: _searchCtrl.text.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _searchCtrl.clear();
                        _runSearch('');
                      },
                      icon: FaIcon(
                        FontAwesomeIcons.xmark,
                        size: 13,
                        color: mono.secondary,
                      ),
                    )
                  : null,
            ),
          ),
        ),
        Expanded(
          child: _loading
              ? Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: mono.emphasis,
                    ),
                  ),
                )
              : _results.isEmpty
                  ? Center(
                      child: Text(
                        'No matching ingredients found.',
                        style: AppTypography.bodyMuted(mono.secondary),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                      itemCount: _results.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 6),
                      itemBuilder: (BuildContext ctx, int i) {
                        final FoodItem item = _results[i];
                        return MonoCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          onTap: () => Navigator.of(ctx).pop<FoodItem>(item),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      item.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.title(mono.primary)
                                          .copyWith(fontSize: 14),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${item.kcalPer100g.round()} kcal / 100g · P ${item.proteinPer100g.toStringAsFixed(0)}g · C ${item.carbsPer100g.toStringAsFixed(0)}g · F ${item.fatPer100g.toStringAsFixed(0)}g',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          AppTypography.caption(mono.secondary),
                                    ),
                                  ],
                                ),
                              ),
                              FaIcon(
                                FontAwesomeIcons.plus,
                                size: 13,
                                color: mono.primary,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}

class _ModePill extends StatelessWidget {
  const _ModePill({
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
          padding: const EdgeInsets.symmetric(vertical: 7),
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
            style: AppTypography.caption(
              selected ? mono.onEmphasis : mono.secondary,
            ).copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}

class _MacroReadoutTile extends StatelessWidget {
  const _MacroReadoutTile({
    required this.label,
    required this.value,
    this.accentColor,
  });

  final String label;
  final String value;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    final Color? dotColor =
        (accentColor != null && mono.studioColors) ? accentColor : null;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      decoration: BoxDecoration(
        color: mono.card,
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
                dotColor ?? mono.emphasis,
                size: 14,
                weight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: AppTypography.microLabel(mono.secondary)
                  .copyWith(fontSize: 9),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniIconBtn extends StatelessWidget {
  const _MiniIconBtn({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: mono.card,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: mono.border, width: mono.borderWidth),
        ),
        alignment: Alignment.center,
        child: FaIcon(
          icon,
          size: 11,
          color: onTap != null ? mono.primary : mono.muted,
        ),
      ),
    );
  }
}

class _SmallStepChip extends StatelessWidget {
  const _SmallStepChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MonoPalette mono = context.mono;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: mono.elevated,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: mono.border, width: mono.borderWidth),
        ),
        child: Text(
          label,
          style: AppTypography.caption(mono.primary)
              .copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
