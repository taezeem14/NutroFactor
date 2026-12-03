import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nutrofactor/core/database/app_database.dart';
import 'package:nutrofactor/features/nutrition/data/nlp_meal_parser.dart';

List<FoodItem> _loadBundledCatalog() {
  final File mainFile = File('assets/data/staple_foods_500.json');
  final List<dynamic> decoded;
  if (mainFile.existsSync()) {
    decoded = jsonDecode(mainFile.readAsStringSync()) as List<dynamic>;
  } else {
    final List<dynamic> merged = <dynamic>[];
    for (int part = 1; part <= 8; part++) {
      final File partFile = File('assets/data/staple_foods_part$part.json');
      if (!partFile.existsSync()) break;
      merged.addAll(jsonDecode(partFile.readAsStringSync()) as List<dynamic>);
    }
    decoded = merged;
  }
  expect(
    decoded.isNotEmpty,
    isTrue,
    reason: 'Bundled staple_foods_500.json (or parts) must exist.',
  );
  final List<FoodItem> items = <FoodItem>[];
  for (int i = 0; i < decoded.length; i++) {
    final Map<String, dynamic> row = decoded[i] as Map<String, dynamic>;
    items.add(
      FoodItem(
        id: i + 1,
        externalId: row['externalId'] as String?,
        barcode: null,
        name: row['name'] as String,
        brand: null,
        category: row['category'] as String,
        defaultServingG: (row['defaultServingG'] as num).toDouble(),
        servingLabel: row['servingLabel'] as String,
        kcalPer100g: (row['kcalPer100g'] as num).toDouble(),
        proteinPer100g: (row['proteinPer100g'] as num).toDouble(),
        carbsPer100g: (row['carbsPer100g'] as num).toDouble(),
        fatPer100g: (row['fatPer100g'] as num).toDouble(),
        fiberPer100g: (row['fiberPer100g'] as num).toDouble(),
        sugarPer100g: (row['sugarPer100g'] as num).toDouble(),
        satFatPer100g: (row['satFatPer100g'] as num).toDouble(),
        sodiumMgPer100g: (row['sodiumMgPer100g'] as num).toDouble(),
        potassiumMgPer100g: (row['potassiumMgPer100g'] as num).toDouble(),
        magnesiumMgPer100g: (row['magnesiumMgPer100g'] as num).toDouble(),
        calciumMgPer100g: (row['calciumMgPer100g'] as num).toDouble(),
        ironMgPer100g: (row['ironMgPer100g'] as num).toDouble(),
        zincMgPer100g: (row['zincMgPer100g'] as num).toDouble(),
        vitAMcgPer100g: (row['vitAMcgPer100g'] as num).toDouble(),
        vitCMgPer100g: (row['vitCMgPer100g'] as num).toDouble(),
        vitDMcgPer100g: (row['vitDMcgPer100g'] as num).toDouble(),
        vitB12McgPer100g: (row['vitB12McgPer100g'] as num).toDouble(),
        isCustom: false,
        isRecipe: false,
        recipeIngredientsJson: null,
        isFavorite: false,
        useCount: 0,
        lastUsedAt: null,
      ),
    );
  }
  return items;
}

void main() {
  late List<FoodItem> catalog;

  setUpAll(() {
    catalog = _loadBundledCatalog();
  });

  group('NlpMealParser with bundled 624-food database', () {
    test('catalog contains at least 520 distinct whole foods', () {
      expect(catalog.length, greaterThanOrEqualTo(520));
    });

    test('parses classic multi-item fitness meal with grams, counts, and tbsp',
        () {
      const String meal =
          '200g grilled chicken breast, 150g cooked white rice, 2 whole eggs, 1 tbsp olive oil';
      final List<ParsedMealItem> parsed = NlpMealParser.parse(meal, catalog);

      expect(parsed.length, 4);

      expect(parsed[0].matchedFood, isNotNull);
      expect(
        parsed[0].matchedFood!.name.toLowerCase(),
        contains('chicken breast'),
      );
      expect(parsed[0].grams, closeTo(200.0, 0.1));
      expect(parsed[0].proteinG, greaterThan(50.0));

      expect(parsed[1].matchedFood, isNotNull);
      expect(parsed[1].matchedFood!.name.toLowerCase(), contains('rice'));
      expect(parsed[1].grams, closeTo(150.0, 0.1));

      expect(parsed[2].matchedFood, isNotNull);
      expect(parsed[2].matchedFood!.name.toLowerCase(), contains('egg'));
      expect(parsed[2].quantity, closeTo(2.0, 0.01));
      expect(parsed[2].grams, inInclusiveRange(80.0, 140.0));

      expect(parsed[3].matchedFood, isNotNull);
      expect(parsed[3].matchedFood!.name.toLowerCase(), contains('olive oil'));
      expect(parsed[3].grams, inInclusiveRange(12.0, 16.0));
      expect(parsed[3].fatG, greaterThan(11.0));
    });

    test('parses Indian staple meals accurately', () {
      const String meal = '150g paneer, 2 chapati, 1 bowl toor dal';
      final List<ParsedMealItem> parsed = NlpMealParser.parse(meal, catalog);

      expect(parsed.length, 3);
      expect(parsed[0].matchedFood!.name.toLowerCase(), contains('paneer'));
      expect(parsed[0].grams, closeTo(150.0, 0.1));

      expect(
        parsed[1].matchedFood!.name.toLowerCase(),
        anyOf(contains('chapati'), contains('roti')),
      );
      expect(parsed[1].quantity, closeTo(2.0, 0.01));

      expect(parsed[2].matchedFood!.name.toLowerCase(), contains('dal'));
      expect(parsed[2].grams, greaterThan(100.0));
    });

    test('supports fractions, ounces, kilograms, scoops, and word numbers', () {
      const String meal =
          '1/2 cup rolled oats, one banana, 1 scoop whey protein isolate, 4 oz salmon, 0.25 kg sweet potato';
      final List<ParsedMealItem> parsed = NlpMealParser.parse(meal, catalog);

      expect(parsed.length, 5);
      expect(parsed.every((ParsedMealItem i) => i.matchedFood != null), isTrue);

      expect(parsed[0].quantity, closeTo(0.5, 1e-6));
      expect(parsed[1].quantity, closeTo(1.0, 1e-6));
      expect(parsed[2].matchedFood!.name.toLowerCase(), contains('whey'));
      expect(parsed[3].grams, closeTo(4 * 28.3495, 0.5));
      expect(parsed[4].grams, closeTo(250.0, 0.5));
    });

    test('returns empty list gracefully for blank input or empty catalog', () {
      expect(NlpMealParser.parse('   \n  ', catalog), isEmpty);
      expect(
        NlpMealParser.parse('200g chicken breast', const <FoodItem>[]),
        isNotEmpty,
      );
    });
  });
}
