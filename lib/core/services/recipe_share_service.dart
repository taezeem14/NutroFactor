import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:nutrofactor/core/database/app_database.dart';

/// Exception thrown when an imported recipe/meal share code or JSON snippet is invalid.
class RecipeShareParseException implements FormatException {
  const RecipeShareParseException(this.message, [this.source]);

  @override
  final String message;

  @override
  final Object? source;

  @override
  int? get offset => null;

  @override
  String toString() => 'RecipeShareParseException: $message';
}

/// Immutable ingredient entry inside a shareable NutroFactor recipe or meal prep.
class SharedIngredientSpec {
  const SharedIngredientSpec({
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
    this.foodItemId,
  });

  final int? foodItemId;
  final String name;
  final double grams;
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

  Map<String, dynamic> toCompactJson() {
    final Map<String, dynamic> out = <String, dynamic>{
      'n': name,
      'g': _r(grams),
      'k': _r(kcalPer100g),
      'p': _r(proteinPer100g),
      'c': _r(carbsPer100g),
      'f': _r(fatPer100g),
    };
    if (fiberPer100g > 0) out['fb'] = _r(fiberPer100g);
    if (sugarPer100g > 0) out['sg'] = _r(sugarPer100g);
    if (satFatPer100g > 0) out['sf'] = _r(satFatPer100g);
    if (sodiumMgPer100g > 0) out['na'] = _r(sodiumMgPer100g);
    if (potassiumMgPer100g > 0) out['ka'] = _r(potassiumMgPer100g);
    if (magnesiumMgPer100g > 0) out['mg'] = _r(magnesiumMgPer100g);
    if (calciumMgPer100g > 0) out['ca'] = _r(calciumMgPer100g);
    if (ironMgPer100g > 0) out['fe'] = _r(ironMgPer100g);
    if (zincMgPer100g > 0) out['zn'] = _r(zincMgPer100g);
    if (vitAMcgPer100g > 0) out['va'] = _r(vitAMcgPer100g);
    if (vitCMgPer100g > 0) out['vc'] = _r(vitCMgPer100g);
    if (vitDMcgPer100g > 0) out['vd'] = _r(vitDMcgPer100g);
    if (vitB12McgPer100g > 0) out['vb'] = _r(vitB12McgPer100g);
    return out;
  }

  Map<String, dynamic> toVerboseJson() => <String, dynamic>{
        'name': name,
        'grams': _r(grams),
        'kcalPer100g': _r(kcalPer100g),
        'proteinPer100g': _r(proteinPer100g),
        'carbsPer100g': _r(carbsPer100g),
        'fatPer100g': _r(fatPer100g),
        'fiberPer100g': _r(fiberPer100g),
        'sugarPer100g': _r(sugarPer100g),
        'satFatPer100g': _r(satFatPer100g),
        'sodiumMgPer100g': _r(sodiumMgPer100g),
        'potassiumMgPer100g': _r(potassiumMgPer100g),
        'magnesiumMgPer100g': _r(magnesiumMgPer100g),
        'calciumMgPer100g': _r(calciumMgPer100g),
        'ironMgPer100g': _r(ironMgPer100g),
        'zincMgPer100g': _r(zincMgPer100g),
        'vitAMcgPer100g': _r(vitAMcgPer100g),
        'vitCMgPer100g': _r(vitCMgPer100g),
        'vitDMcgPer100g': _r(vitDMcgPer100g),
        'vitB12McgPer100g': _r(vitB12McgPer100g),
      };

  static SharedIngredientSpec fromJson(Map<String, dynamic> map) {
    final String name =
        (map['n'] ?? map['name'] ?? '').toString().trim();
    if (name.isEmpty) {
      throw const RecipeShareParseException('Ingredient entry is missing a name.');
    }
    return SharedIngredientSpec(
      foodItemId: _asInt(map['foodItemId']),
      name: name,
      grams: _nonNeg(map['g'] ?? map['grams'], fallback: 100.0),
      kcalPer100g: _nonNeg(map['k'] ?? map['kcalPer100g']),
      proteinPer100g: _nonNeg(map['p'] ?? map['proteinPer100g']),
      carbsPer100g: _nonNeg(map['c'] ?? map['carbsPer100g']),
      fatPer100g: _nonNeg(map['f'] ?? map['fatPer100g']),
      fiberPer100g: _nonNeg(map['fb'] ?? map['fiberPer100g']),
      sugarPer100g: _nonNeg(map['sg'] ?? map['sugarPer100g']),
      satFatPer100g: _nonNeg(map['sf'] ?? map['satFatPer100g']),
      sodiumMgPer100g: _nonNeg(map['na'] ?? map['sodiumMgPer100g']),
      potassiumMgPer100g: _nonNeg(map['ka'] ?? map['potassiumMgPer100g']),
      magnesiumMgPer100g: _nonNeg(map['mg'] ?? map['magnesiumMgPer100g']),
      calciumMgPer100g: _nonNeg(map['ca'] ?? map['calciumMgPer100g']),
      ironMgPer100g: _nonNeg(map['fe'] ?? map['ironMgPer100g']),
      zincMgPer100g: _nonNeg(map['zn'] ?? map['zincMgPer100g']),
      vitAMcgPer100g: _nonNeg(map['va'] ?? map['vitAMcgPer100g']),
      vitCMgPer100g: _nonNeg(map['vc'] ?? map['vitCMgPer100g']),
      vitDMcgPer100g: _nonNeg(map['vd'] ?? map['vitDMcgPer100g']),
      vitB12McgPer100g: _nonNeg(map['vb'] ?? map['vitB12McgPer100g']),
    );
  }

  static SharedIngredientSpec fromFoodLog(FoodLog log) {
    final double safeG = log.quantityG > 0.0 ? log.quantityG : 100.0;
    final double scale = 100.0 / safeG;
    final Map<String, double> m = <String, double>{};
    if (log.microsJson.isNotEmpty && log.microsJson != '{}') {
      try {
        final Object? decoded = jsonDecode(log.microsJson);
        if (decoded is Map<String, dynamic>) {
          for (final MapEntry<String, dynamic> e in decoded.entries) {
            if (e.value is num) {
              m[e.key] = (e.value as num).toDouble();
            }
          }
        }
      } catch (_) {}
    }

    return SharedIngredientSpec(
      foodItemId: log.foodItemId,
      name: log.foodNameSnapshot,
      grams: safeG,
      kcalPer100g: log.calories * scale,
      proteinPer100g: log.proteinG * scale,
      carbsPer100g: log.carbsG * scale,
      fatPer100g: log.fatG * scale,
      fiberPer100g: log.fiberG * scale,
      sugarPer100g: (m['sugarG'] ?? 0.0) * scale,
      satFatPer100g: (m['satFatG'] ?? 0.0) * scale,
      sodiumMgPer100g: (m['sodiumMg'] ?? 0.0) * scale,
      potassiumMgPer100g: (m['potassiumMg'] ?? 0.0) * scale,
      magnesiumMgPer100g: (m['magnesiumMg'] ?? 0.0) * scale,
      calciumMgPer100g: (m['calciumMg'] ?? 0.0) * scale,
      ironMgPer100g: (m['ironMg'] ?? 0.0) * scale,
      zincMgPer100g: (m['zincMg'] ?? 0.0) * scale,
      vitAMcgPer100g: (m['vitAMcg'] ?? 0.0) * scale,
      vitCMgPer100g: (m['vitCMg'] ?? 0.0) * scale,
      vitDMcgPer100g: (m['vitDMcg'] ?? 0.0) * scale,
      vitB12McgPer100g: (m['vitB12Mcg'] ?? 0.0) * scale,
    );
  }

  static double _r(double v) => double.parse(v.toStringAsFixed(2));
  static double _nonNeg(dynamic v, {double fallback = 0.0}) {
    final double parsed = (v is num)
        ? v.toDouble()
        : (double.tryParse(v?.toString() ?? '') ?? fallback);
    return parsed < 0 || parsed.isNaN || parsed.isInfinite ? fallback : parsed;
  }

  static int? _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v?.toString() ?? '');
  }
}

/// Shareable recipe or multi-item meal prep bundle encoding both compact QR-friendly
/// share codes (`NFREC1:...`) and human-readable JSON snippets.
class SharedRecipePayload {
  const SharedRecipePayload({
    required this.name,
    required this.servings,
    required this.yieldWeightG,
    required this.ingredients,
    this.kind = 'recipe',
    this.category = 'Custom Recipes',
  });

  final String name;
  final int servings;
  final double yieldWeightG;
  final List<SharedIngredientSpec> ingredients;
  final String kind;
  final String category;

  double get totalRawWeightG => ingredients.fold<double>(
        0.0,
        (double sum, SharedIngredientSpec ing) => sum + ing.grams,
      );

  double get effectiveYieldWeightG =>
      yieldWeightG > 0 ? yieldWeightG : (totalRawWeightG > 0 ? totalRawWeightG : 100.0);

  double get servingWeightG => effectiveYieldWeightG / (servings < 1 ? 1 : servings);

  double get totalCalories => ingredients.fold<double>(
        0.0,
        (double s, SharedIngredientSpec i) => s + i.calories,
      );

  double get totalProteinG => ingredients.fold<double>(
        0.0,
        (double s, SharedIngredientSpec i) => s + i.proteinG,
      );

  double get totalCarbsG => ingredients.fold<double>(
        0.0,
        (double s, SharedIngredientSpec i) => s + i.carbsG,
      );

  double get totalFatG => ingredients.fold<double>(
        0.0,
        (double s, SharedIngredientSpec i) => s + i.fatG,
      );

  double get totalFiberG => ingredients.fold<double>(
        0.0,
        (double s, SharedIngredientSpec i) => s + i.fiberG,
      );

  double get perServingCalories => totalCalories / (servings < 1 ? 1 : servings);
  double get perServingProteinG => totalProteinG / (servings < 1 ? 1 : servings);
  double get perServingCarbsG => totalCarbsG / (servings < 1 ? 1 : servings);
  double get perServingFatG => totalFatG / (servings < 1 ? 1 : servings);

  /// Encodes to a compact `NFREC1:` gzip + base64url code optimized for QR codes.
  String toCompactShareCode() => RecipeShareService.encodeCompact(this);

  /// Encodes to a clean indented JSON snippet for human inspection or file sharing.
  String toPrettyJson() => RecipeShareService.encodePrettyJson(this);
}

/// Offline serializer, validator, and Drift importer/exporter for shared recipes and meals.
abstract final class RecipeShareService {
  static const String codePrefix = 'NFREC1:';
  static const String jsonFormatId = 'nutrofactor.recipe.v1';

  /// Quick predicate for scanner / clipboard detection of NutroFactor share payloads.
  static bool looksLikeSharePayload(String raw) {
    final String trimmed = raw.trim();
    if (trimmed.startsWith(codePrefix)) return true;
    if (trimmed.startsWith('{') &&
        (trimmed.contains(jsonFormatId) || trimmed.contains('"ingredients"'))) {
      return true;
    }
    return false;
  }

  static String encodeCompact(SharedRecipePayload payload) {
    final Map<String, dynamic> map = <String, dynamic>{
      'v': 1,
      't': payload.kind,
      'n': payload.name,
      's': payload.servings < 1 ? 1 : payload.servings,
      'y': double.parse(payload.effectiveYieldWeightG.toStringAsFixed(1)),
      'c': payload.category,
      'i': payload.ingredients
          .map((SharedIngredientSpec e) => e.toCompactJson())
          .toList(),
    };
    final List<int> compressed = gzip.encode(utf8.encode(jsonEncode(map)));
    return '$codePrefix${base64Url.encode(compressed)}';
  }

  static String encodePrettyJson(SharedRecipePayload payload) {
    final Map<String, dynamic> map = <String, dynamic>{
      'format': jsonFormatId,
      'type': payload.kind,
      'name': payload.name,
      'servings': payload.servings < 1 ? 1 : payload.servings,
      'yieldWeightG':
          double.parse(payload.effectiveYieldWeightG.toStringAsFixed(1)),
      'category': payload.category,
      'perServingSummary': <String, dynamic>{
        'calories': double.parse(payload.perServingCalories.toStringAsFixed(1)),
        'proteinG': double.parse(payload.perServingProteinG.toStringAsFixed(1)),
        'carbsG': double.parse(payload.perServingCarbsG.toStringAsFixed(1)),
        'fatG': double.parse(payload.perServingFatG.toStringAsFixed(1)),
      },
      'ingredients': payload.ingredients
          .map((SharedIngredientSpec e) => e.toVerboseJson())
          .toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(map);
  }

  /// Decodes either a compact `NFREC1:...` share code or a raw JSON snippet.
  static SharedRecipePayload decode(String rawInput) {
    final String trimmed = rawInput.trim();
    if (trimmed.isEmpty) {
      throw const RecipeShareParseException('Paste a share code or JSON snippet.');
    }

    String jsonStr;
    if (trimmed.startsWith(codePrefix)) {
      final String encodedBody =
          trimmed.substring(codePrefix.length).replaceAll(RegExp(r'\s+'), '');
      if (encodedBody.isEmpty) {
        throw const RecipeShareParseException('Empty NFREC1 share code.');
      }
      try {
        final String padded = base64Url.normalize(encodedBody);
        final List<int> bytes = base64Url.decode(padded);
        final List<int> decompressed = gzip.decode(bytes);
        jsonStr = utf8.decode(decompressed);
      } catch (e) {
        throw RecipeShareParseException(
          'Malformed or truncated NFREC1 share code.',
          e,
        );
      }
    } else {
      jsonStr = trimmed;
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(jsonStr);
    } catch (e) {
      throw RecipeShareParseException(
        'Input is neither a valid NFREC1 code nor valid JSON.',
        e,
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw const RecipeShareParseException(
        'Recipe share payload must be a JSON object.',
      );
    }

    final String name =
        (decoded['n'] ?? decoded['name'] ?? '').toString().trim();
    if (name.isEmpty) {
      throw const RecipeShareParseException('Recipe payload is missing "name".');
    }

    final dynamic rawList = decoded['i'] ?? decoded['ingredients'];
    if (rawList is! List<dynamic> || rawList.isEmpty) {
      throw const RecipeShareParseException(
        'Recipe payload must contain at least one ingredient.',
      );
    }

    final List<SharedIngredientSpec> ingredients = <SharedIngredientSpec>[];
    for (final dynamic item in rawList) {
      if (item is! Map<String, dynamic>) {
        throw const RecipeShareParseException('Invalid ingredient object format.');
      }
      ingredients.add(SharedIngredientSpec.fromJson(item));
    }

    final int servings =
        ((decoded['s'] ?? decoded['servings']) as num?)?.toInt() ?? 1;
    final double rawSum = ingredients.fold<double>(
      0.0,
      (double s, SharedIngredientSpec i) => s + i.grams,
    );
    final double yieldG =
        ((decoded['y'] ?? decoded['yieldWeightG']) as num?)?.toDouble() ??
            (rawSum > 0 ? rawSum : 100.0);

    final String kind = (decoded['t'] ?? decoded['type'] ?? 'recipe')
        .toString()
        .trim()
        .toLowerCase();
    final String category =
        (decoded['c'] ?? decoded['category'] ?? 'Custom Recipes')
            .toString()
            .trim();

    return SharedRecipePayload(
      name: name,
      servings: servings < 1 ? 1 : servings,
      yieldWeightG: yieldG > 0 ? yieldG : 100.0,
      ingredients: ingredients,
      kind: kind == 'meal' ? 'meal' : 'recipe',
      category: category.isEmpty ? 'Custom Recipes' : category,
    );
  }

  /// Extracts a [SharedRecipePayload] from a saved Drift recipe [FoodItem].
  static Future<SharedRecipePayload> fromRecipeFoodItem(
    FoodItem recipe,
    NutritionDao dao,
  ) async {
    final List<SharedIngredientSpec> ingredients = <SharedIngredientSpec>[];
    int servings = 1;
    double yieldWeightG = recipe.defaultServingG;

    final String? rawJson = recipe.recipeIngredientsJson;
    if (rawJson != null && rawJson.isNotEmpty) {
      try {
        final Object? decoded = jsonDecode(rawJson);
        if (decoded is Map<String, dynamic>) {
          servings = (decoded['servings'] as num?)?.toInt() ?? 1;
          yieldWeightG =
              (decoded['yieldWeightG'] as num?)?.toDouble() ??
                  recipe.defaultServingG * servings;
          final dynamic list = decoded['ingredients'];
          if (list is List<dynamic>) {
            for (final dynamic item in list) {
              if (item is! Map<String, dynamic>) continue;
              final int? id = (item['foodItemId'] as num?)?.toInt();
              final double grams =
                  (item['grams'] as num?)?.toDouble() ?? 100.0;
              if (id != null) {
                final FoodItem? dbItem = await dao.getFoodItemById(id);
                if (dbItem != null) {
                  ingredients.add(
                    SharedIngredientSpec(
                      foodItemId: dbItem.id,
                      name: dbItem.name,
                      grams: grams,
                      kcalPer100g: dbItem.kcalPer100g,
                      proteinPer100g: dbItem.proteinPer100g,
                      carbsPer100g: dbItem.carbsPer100g,
                      fatPer100g: dbItem.fatPer100g,
                      fiberPer100g: dbItem.fiberPer100g,
                      sugarPer100g: dbItem.sugarPer100g,
                      satFatPer100g: dbItem.satFatPer100g,
                      sodiumMgPer100g: dbItem.sodiumMgPer100g,
                      potassiumMgPer100g: dbItem.potassiumMgPer100g,
                      magnesiumMgPer100g: dbItem.magnesiumMgPer100g,
                      calciumMgPer100g: dbItem.calciumMgPer100g,
                      ironMgPer100g: dbItem.ironMgPer100g,
                      zincMgPer100g: dbItem.zincMgPer100g,
                      vitAMcgPer100g: dbItem.vitAMcgPer100g,
                      vitCMgPer100g: dbItem.vitCMgPer100g,
                      vitDMcgPer100g: dbItem.vitDMcgPer100g,
                      vitB12McgPer100g: dbItem.vitB12McgPer100g,
                    ),
                  );
                  continue;
                }
              }
              ingredients.add(SharedIngredientSpec.fromJson(item));
            }
          }
        }
      } catch (_) {
        // Fallback below to single composite entry if legacy JSON failed.
      }
    }

    if (ingredients.isEmpty) {
      ingredients.add(
        SharedIngredientSpec(
          foodItemId: recipe.id,
          name: recipe.name,
          grams: recipe.defaultServingG > 0 ? recipe.defaultServingG : 100.0,
          kcalPer100g: recipe.kcalPer100g,
          proteinPer100g: recipe.proteinPer100g,
          carbsPer100g: recipe.carbsPer100g,
          fatPer100g: recipe.fatPer100g,
          fiberPer100g: recipe.fiberPer100g,
          sugarPer100g: recipe.sugarPer100g,
          satFatPer100g: recipe.satFatPer100g,
          sodiumMgPer100g: recipe.sodiumMgPer100g,
          potassiumMgPer100g: recipe.potassiumMgPer100g,
          magnesiumMgPer100g: recipe.magnesiumMgPer100g,
          calciumMgPer100g: recipe.calciumMgPer100g,
          ironMgPer100g: recipe.ironMgPer100g,
          zincMgPer100g: recipe.zincMgPer100g,
          vitAMcgPer100g: recipe.vitAMcgPer100g,
          vitCMgPer100g: recipe.vitCMgPer100g,
          vitDMcgPer100g: recipe.vitDMcgPer100g,
          vitB12McgPer100g: recipe.vitB12McgPer100g,
        ),
      );
    }

    return SharedRecipePayload(
      name: recipe.name,
      servings: servings < 1 ? 1 : servings,
      yieldWeightG: yieldWeightG > 0 ? yieldWeightG : 100.0,
      ingredients: ingredients,
      kind: 'recipe',
      category: recipe.category,
    );
  }

  /// Creates a shareable [SharedRecipePayload] from one or more logged [FoodLog] rows.
  static SharedRecipePayload fromFoodLogs({
    required String title,
    required List<FoodLog> logs,
    int servings = 1,
  }) {
    final List<SharedIngredientSpec> ingredients =
        logs.map(SharedIngredientSpec.fromFoodLog).toList();
    final double totalG = ingredients.fold<double>(
      0.0,
      (double sum, SharedIngredientSpec i) => sum + i.grams,
    );
    return SharedRecipePayload(
      name: title.trim().isEmpty ? 'Shared Meal Prep' : title.trim(),
      servings: servings < 1 ? 1 : servings,
      yieldWeightG: totalG > 0 ? totalG : 100.0,
      ingredients: ingredients,
      kind: 'meal',
      category: 'Custom Recipes',
    );
  }

  /// Saves an imported [SharedRecipePayload] into Drift `FoodItems` as a reusable Recipe.
  static Future<FoodItem> importAsRecipe(
    SharedRecipePayload payload,
    NutritionDao dao, {
    bool isFavorite = true,
  }) async {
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

    for (final SharedIngredientSpec ing in payload.ingredients) {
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

    final double yieldG = payload.effectiveYieldWeightG;
    final double scaleTo100 = 100.0 / yieldG;
    final int safeServings = payload.servings < 1 ? 1 : payload.servings;
    final double servingG = yieldG / safeServings;

    final String recipeJson = jsonEncode(<String, dynamic>{
      'servings': safeServings,
      'yieldWeightG': yieldG,
      'rawSumG': payload.totalRawWeightG,
      'ingredients': payload.ingredients
          .map((SharedIngredientSpec i) => i.toVerboseJson())
          .toList(),
    });

    final int id = await dao.upsertFoodItem(
      FoodItemsCompanion.insert(
        name: payload.name,
        brand: const Value<String?>('Shared Recipe'),
        category: Value<String>(payload.category),
        defaultServingG: Value<double>(servingG),
        servingLabel: Value<String>(
          '1 serving (${servingG.round()}g · $safeServings serv)',
        ),
        kcalPer100g: kcal * scaleTo100,
        proteinPer100g: protein * scaleTo100,
        carbsPer100g: carbs * scaleTo100,
        fatPer100g: fat * scaleTo100,
        fiberPer100g: Value<double>(fiber * scaleTo100),
        sugarPer100g: Value<double>(sugar * scaleTo100),
        satFatPer100g: Value<double>(satFat * scaleTo100),
        sodiumMgPer100g: Value<double>(sodium * scaleTo100),
        potassiumMgPer100g: Value<double>(potassium * scaleTo100),
        magnesiumMgPer100g: Value<double>(magnesium * scaleTo100),
        calciumMgPer100g: Value<double>(calcium * scaleTo100),
        ironMgPer100g: Value<double>(iron * scaleTo100),
        zincMgPer100g: Value<double>(zinc * scaleTo100),
        vitAMcgPer100g: Value<double>(vitA * scaleTo100),
        vitCMgPer100g: Value<double>(vitC * scaleTo100),
        vitDMcgPer100g: Value<double>(vitD * scaleTo100),
        vitB12McgPer100g: Value<double>(vitB12 * scaleTo100),
        isCustom: const Value<bool>(true),
        isRecipe: const Value<bool>(true),
        recipeIngredientsJson: Value<String?>(recipeJson),
        isFavorite: Value<bool>(isFavorite),
      ),
    );

    final FoodItem? inserted = await dao.getFoodItemById(id);
    if (inserted != null) {
      return inserted;
    }
    throw StateError('Imported recipe row $id could not be read back.');
  }

  /// Logs all constituent ingredients of [payload] individually onto the timeline.
  static Future<int> logIngredientsDirectly(
    SharedRecipePayload payload,
    NutritionDao dao, {
    required String dateKey,
    required int hourSlot,
    required String mealLabel,
    double scale = 1.0,
  }) async {
    final double factor = scale <= 0 ? 1.0 : scale;
    final DateTime now = DateTime.now();
    int count = 0;

    for (final SharedIngredientSpec ing in payload.ingredients) {
      final double grams = ing.grams * factor;
      final double gFactor = grams / 100.0;
      final Map<String, double> micros = <String, double>{
        if (ing.sugarPer100g > 0) 'sugarG': ing.sugarPer100g * gFactor,
        if (ing.satFatPer100g > 0) 'satFatG': ing.satFatPer100g * gFactor,
        if (ing.sodiumMgPer100g > 0) 'sodiumMg': ing.sodiumMgPer100g * gFactor,
        if (ing.potassiumMgPer100g > 0)
          'potassiumMg': ing.potassiumMgPer100g * gFactor,
        if (ing.magnesiumMgPer100g > 0)
          'magnesiumMg': ing.magnesiumMgPer100g * gFactor,
        if (ing.calciumMgPer100g > 0)
          'calciumMg': ing.calciumMgPer100g * gFactor,
        if (ing.ironMgPer100g > 0) 'ironMg': ing.ironMgPer100g * gFactor,
        if (ing.zincMgPer100g > 0) 'zincMg': ing.zincMgPer100g * gFactor,
        if (ing.vitAMcgPer100g > 0) 'vitAMcg': ing.vitAMcgPer100g * gFactor,
        if (ing.vitCMgPer100g > 0) 'vitCMg': ing.vitCMgPer100g * gFactor,
        if (ing.vitDMcgPer100g > 0) 'vitDMcg': ing.vitDMcgPer100g * gFactor,
        if (ing.vitB12McgPer100g > 0)
          'vitB12Mcg': ing.vitB12McgPer100g * gFactor,
      };
      await dao.insertFoodLog(
        FoodLogsCompanion.insert(
          dateKey: dateKey,
          hourSlot: hourSlot.clamp(0, 23),
          mealLabel: Value<String>(mealLabel),
          foodItemId: const Value<int?>(null),
          foodNameSnapshot: ing.name,
          quantityG: grams,
          calories: ing.kcalPer100g * gFactor,
          proteinG: ing.proteinPer100g * gFactor,
          carbsG: ing.carbsPer100g * gFactor,
          fatG: ing.fatPer100g * gFactor,
          fiberG: Value<double>(ing.fiberPer100g * gFactor),
          microsJson: Value<String>(jsonEncode(micros)),
          loggedAt: Value<DateTime>(now),
        ),
      );
      count++;
    }
    return count;
  }
}
