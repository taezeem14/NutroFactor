import 'dart:math' as math;

import 'package:nutrofactor/core/database/app_database.dart';

/// Single parsed food segment produced by [NlpMealParser].
class ParsedMealItem {
  const ParsedMealItem({
    required this.rawSegment,
    required this.quantity,
    required this.unit,
    required this.grams,
    required this.matchedFood,
    required this.candidates,
    required this.confidence,
  });

  final String rawSegment;
  final double quantity;
  final String unit;
  final double grams;
  final FoodItem? matchedFood;
  final List<FoodItem> candidates;
  final double confidence;

  double get calories =>
      matchedFood == null ? 0.0 : (matchedFood!.kcalPer100g * grams / 100.0);

  double get proteinG =>
      matchedFood == null ? 0.0 : (matchedFood!.proteinPer100g * grams / 100.0);

  double get carbsG =>
      matchedFood == null ? 0.0 : (matchedFood!.carbsPer100g * grams / 100.0);

  double get fatG =>
      matchedFood == null ? 0.0 : (matchedFood!.fatPer100g * grams / 100.0);

  double get fiberG =>
      matchedFood == null ? 0.0 : (matchedFood!.fiberPer100g * grams / 100.0);

  ParsedMealItem copyWith({
    String? rawSegment,
    double? quantity,
    String? unit,
    double? grams,
    FoodItem? matchedFood,
    bool clearMatchedFood = false,
    List<FoodItem>? candidates,
    double? confidence,
  }) {
    return ParsedMealItem(
      rawSegment: rawSegment ?? this.rawSegment,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      grams: grams ?? this.grams,
      matchedFood: clearMatchedFood ? null : (matchedFood ?? this.matchedFood),
      candidates: candidates ?? this.candidates,
      confidence: confidence ?? this.confidence,
    );
  }
}

/// Deterministic offline multi-item natural-language meal parser.
///
/// Splits multi-item descriptions, extracts numeric/fractional quantities and
/// culinary units, fuzzy-matches items against the local [FoodItem] catalog
/// using token overlap + bigram similarity + synonym normalization, and
/// converts culinary units context-aware into grams.
class NlpMealParser {
  const NlpMealParser._();

  static const Map<String, double> _wordNumbers = <String, double>{
    'a': 1.0,
    'an': 1.0,
    'one': 1.0,
    'two': 2.0,
    'three': 3.0,
    'four': 4.0,
    'five': 5.0,
    'six': 6.0,
    'seven': 7.0,
    'eight': 8.0,
    'nine': 9.0,
    'ten': 10.0,
    'half': 0.5,
    'quarter': 0.25,
    'dozen': 12.0,
  };

  /// Measurement units that are stripped from the food name query.
  static const Map<String, String> _measurementUnits = <String, String>{
    'g': 'g',
    'gm': 'g',
    'gms': 'g',
    'gram': 'g',
    'grams': 'g',
    'kg': 'kg',
    'kgs': 'kg',
    'kilogram': 'kg',
    'kilograms': 'kg',
    'mg': 'mg',
    'oz': 'oz',
    'ounce': 'oz',
    'ounces': 'oz',
    'lb': 'lb',
    'lbs': 'lb',
    'pound': 'lb',
    'pounds': 'lb',
    'ml': 'ml',
    'milliliter': 'ml',
    'milliliters': 'ml',
    'millilitre': 'ml',
    'millilitres': 'ml',
    'l': 'l',
    'liter': 'l',
    'liters': 'l',
    'litre': 'l',
    'litres': 'l',
    'cup': 'cup',
    'cups': 'cup',
    'tbsp': 'tbsp',
    'tbs': 'tbsp',
    'tablespoon': 'tbsp',
    'tablespoons': 'tbsp',
    'tsp': 'tsp',
    'teaspoon': 'tsp',
    'teaspoons': 'tsp',
    'scoop': 'scoop',
    'scoops': 'scoop',
    'slice': 'slice',
    'slices': 'slice',
    'piece': 'piece',
    'pieces': 'piece',
    'pc': 'piece',
    'pcs': 'piece',
    'bowl': 'bowl',
    'bowls': 'bowl',
    'katori': 'bowl',
    'plate': 'plate',
    'plates': 'plate',
    'serving': 'serving',
    'servings': 'serving',
    'handful': 'handful',
    'handfuls': 'handful',
    'glass': 'glass',
    'glasses': 'glass',
    'bar': 'bar',
    'bars': 'bar',
    'can': 'can',
    'cans': 'can',
    'packet': 'serving',
    'pack': 'serving',
  };

  /// Food nouns that double as count units (e.g. `"2 eggs"`, `"2 chapati"`).
  static const Set<String> _countableFoodUnits = <String>{
    'egg',
    'eggs',
    'roti',
    'rotis',
    'chapati',
    'chapatis',
    'phulka',
    'phulkas',
    'paratha',
    'parathas',
    'dosa',
    'dosas',
    'idli',
    'idlis',
    'banana',
    'bananas',
    'apple',
    'apples',
    'orange',
    'oranges',
    'bread',
    'toast',
  };

  /// Canonical culinary synonym expansions (query token/phrase -> boosted aliases).
  static const Map<String, List<String>> _synonymExpansions =
      <String, List<String>>{
    'roti': <String>['chapati', 'whole wheat roti', 'phulka'],
    'chapati': <String>['roti', 'whole wheat roti'],
    'phulka': <String>['roti', 'chapati'],
    'curd': <String>['dahi', 'yogurt'],
    'dahi': <String>['curd', 'yogurt'],
    'yogurt': <String>['curd', 'dahi', 'greek yogurt'],
    'yoghurt': <String>['yogurt', 'curd', 'dahi'],
    'dal': <String>['lentil', 'toor dal', 'moong dal'],
    'daal': <String>['dal', 'lentil'],
    'dhal': <String>['dal', 'lentil'],
    'lentil': <String>['dal'],
    'chicken': <String>['chicken breast'],
    'rice': <String>['white rice', 'basmati rice'],
    'egg': <String>['whole egg'],
    'eggs': <String>['whole egg'],
    'oat': <String>['oats', 'rolled oats'],
    'oats': <String>['rolled oats', 'oatmeal'],
    'oatmeal': <String>['rolled oats', 'cooked'],
    'pb': <String>['peanut butter'],
    'whey': <String>['whey protein isolate', 'protein powder'],
    'paneer': <String>['indian cottage cheese'],
    'chana': <String>['chickpea', 'chickpeas'],
    'rajma': <String>['kidney bean', 'kidney beans'],
    'palak': <String>['spinach'],
    'aloo': <String>['potato'],
    'gobhi': <String>['cauliflower'],
    'bhindi': <String>['okra'],
    'baingan': <String>['eggplant', 'brinjal'],
    'brinjal': <String>['eggplant'],
    'besan': <String>['chickpea flour', 'gram flour'],
    'poha': <String>['flattened rice'],
    'chaas': <String>['buttermilk'],
    'lassi': <String>['yogurt drink'],
    'arhar': <String>['toor dal', 'pigeon pea'],
    'tur': <String>['toor dal'],
  };

  static const Set<String> _stopWords = <String>{
    'of',
    'in',
    'the',
    'some',
    'my',
    'fresh',
    'plain',
    'homemade',
    'home',
    'made',
    'medium',
    'large',
    'small',
    'big',
  };

  /// Parses natural-language meal text [input] into structured [ParsedMealItem]s
  /// matched against [catalog].
  static List<ParsedMealItem> parse(String input, List<FoodItem> catalog) {
    final String cleaned = _normalizeUnicodeFractions(input).trim();
    if (cleaned.isEmpty) return const <ParsedMealItem>[];

    final List<String> segments = _splitSegments(cleaned);
    final List<ParsedMealItem> parsed = <ParsedMealItem>[];

    for (final String rawSegment in segments) {
      final String trimmed = rawSegment.trim();
      if (trimmed.isEmpty) continue;

      final _ExtractedQuantity extracted = _extractQuantityAndUnit(trimmed);
      final String foodQuery = extracted.foodQuery.trim();
      if (foodQuery.isEmpty) continue;

      final List<_ScoredCandidate> scored = _matchCatalog(foodQuery, catalog);
      final List<FoodItem> candidates =
          scored.take(6).map((_ScoredCandidate s) => s.item).toList();
      final bool hasStrongMatch =
          scored.isNotEmpty && scored.first.score >= 0.24;
      final FoodItem? matchedFood = hasStrongMatch ? scored.first.item : null;
      final double confidence =
          hasStrongMatch ? scored.first.score.clamp(0.0, 1.0) : 0.0;

      final double grams = _convertToGrams(
        quantity: extracted.quantity,
        unit: extracted.unit,
        sizeMultiplier: extracted.sizeMultiplier,
        food: matchedFood,
        query: foodQuery,
      );

      parsed.add(
        ParsedMealItem(
          rawSegment: trimmed,
          quantity: extracted.quantity,
          unit: extracted.unit,
          grams: double.parse(grams.toStringAsFixed(1)),
          matchedFood: matchedFood,
          candidates: candidates,
          confidence: double.parse(confidence.toStringAsFixed(2)),
        ),
      );
    }

    return parsed;
  }

  /// Recalculates gram weight when a user swaps [newFood] on an existing [item].
  static double gramsForFood(
    ParsedMealItem item,
    FoodItem newFood,
  ) {
    final double g = _convertToGrams(
      quantity: item.quantity,
      unit: item.unit,
      sizeMultiplier: 1.0,
      food: newFood,
      query: item.rawSegment,
    );
    return double.parse(g.toStringAsFixed(1));
  }

  static String _normalizeUnicodeFractions(String text) {
    return text
        .replaceAll('½', ' 1/2 ')
        .replaceAll('¼', ' 1/4 ')
        .replaceAll('¾', ' 3/4 ')
        .replaceAll('⅓', ' 1/3 ')
        .replaceAll('⅔', ' 2/3 ')
        .replaceAll('⅛', ' 1/8 ')
        .replaceAll('⅜', ' 3/8 ')
        .replaceAll('⅝', ' 5/8 ')
        .replaceAll('⅞', ' 7/8 ');
  }

  static List<String> _splitSegments(String text) {
    final RegExp splitter = RegExp(
      r'[,;\n\r\+&]+|\s+(?:and|with|plus)\s+',
      caseSensitive: false,
    );
    return text
        .split(splitter)
        .map((String s) => s.trim())
        .where((String s) => s.isNotEmpty)
        .toList();
  }

  static _ExtractedQuantity _extractQuantityAndUnit(String segment) {
    String working = segment.trim();
    double? quantity;
    String unit = 'serving';
    double sizeMultiplier = 1.0;

    // 1. Try leading mixed fraction (e.g., "1 1/2 cups oats")
    final RegExp mixedFractionLeading = RegExp(
      r'^(\d+)\s+(\d+)\s*/\s*(\d+)(?:\s*([a-zA-Z]+))?(?:\s+(.*))?$',
    );
    final RegExpMatch? mixedMatch = mixedFractionLeading.firstMatch(working);
    if (mixedMatch != null) {
      final double whole = double.tryParse(mixedMatch.group(1)!) ?? 0.0;
      final double num = double.tryParse(mixedMatch.group(2)!) ?? 0.0;
      final double den = double.tryParse(mixedMatch.group(3)!) ?? 1.0;
      quantity = whole + (den > 0 ? num / den : 0.0);
      final String? tokenAfter = mixedMatch.group(4)?.toLowerCase();
      final String rest = (mixedMatch.group(5) ?? '').trim();
      final _UnitParseResult unitRes = _resolveTokenUnit(tokenAfter, rest);
      unit = unitRes.unit;
      working = unitRes.remainingQuery;
    }

    // 2. Try leading simple fraction (e.g., "1/2 cup oats", "3/4 avocado")
    if (quantity == null) {
      final RegExp fractionLeading = RegExp(
        r'^(\d+)\s*/\s*(\d+)(?:\s*([a-zA-Z]+))?(?:\s+(.*))?$',
      );
      final RegExpMatch? fracMatch = fractionLeading.firstMatch(working);
      if (fracMatch != null) {
        final double num = double.tryParse(fracMatch.group(1)!) ?? 0.0;
        final double den = double.tryParse(fracMatch.group(2)!) ?? 1.0;
        quantity = den > 0 ? num / den : 1.0;
        final String? tokenAfter = fracMatch.group(3)?.toLowerCase();
        final String rest = (fracMatch.group(4) ?? '').trim();
        final _UnitParseResult unitRes = _resolveTokenUnit(tokenAfter, rest);
        unit = unitRes.unit;
        working = unitRes.remainingQuery;
      }
    }

    // 3. Try leading decimal/integer (attached or spaced unit: "200g chicken", "1.5 tbsp olive oil", "2 whole eggs")
    if (quantity == null) {
      final RegExp numericLeading = RegExp(
        r'^(\d+(?:\.\d+)?)\s*([a-zA-Z]+)?(?:\s+(.*))?$',
      );
      final RegExpMatch? numMatch = numericLeading.firstMatch(working);
      if (numMatch != null) {
        quantity = double.tryParse(numMatch.group(1)!) ?? 1.0;
        final String? tokenAfter = numMatch.group(2)?.toLowerCase();
        final String rest = (numMatch.group(3) ?? '').trim();
        final _UnitParseResult unitRes = _resolveTokenUnit(tokenAfter, rest);
        unit = unitRes.unit;
        working = unitRes.remainingQuery;
      }
    }

    // 4. Try leading word number ("two eggs", "half avocado", "a banana")
    if (quantity == null) {
      final List<String> parts = working.split(RegExp(r'\s+'));
      if (parts.length >= 2) {
        final String firstLower = parts.first.toLowerCase();
        if (_wordNumbers.containsKey(firstLower)) {
          quantity = _wordNumbers[firstLower]!;
          final String secondLower = parts[1].toLowerCase();
          final String rest = parts.length > 2 ? parts.sublist(2).join(' ') : '';
          final _UnitParseResult unitRes = _resolveTokenUnit(secondLower, rest);
          unit = unitRes.unit;
          working = unitRes.remainingQuery;
        }
      }
    }

    // 5. Try trailing quantity+unit ("chicken breast 200g", "olive oil 1 tbsp")
    if (quantity == null) {
      final RegExp trailingRegex = RegExp(
        r'^(.*?)\s+(\d+(?:\.\d+)?)\s*([a-zA-Z]+)$',
      );
      final RegExpMatch? trailMatch = trailingRegex.firstMatch(working);
      if (trailMatch != null) {
        final String maybeUnit = trailMatch.group(3)!.toLowerCase();
        if (_measurementUnits.containsKey(maybeUnit)) {
          working = trailMatch.group(1)!.trim();
          quantity = double.tryParse(trailMatch.group(2)!) ?? 1.0;
          unit = _measurementUnits[maybeUnit]!;
        }
      }
    }

    // Strip leading connector words like "of "
    working = working.replaceFirst(RegExp(r'^of\s+', caseSensitive: false), '').trim();

    // Detect size modifiers ("small banana", "large egg") only when using serving/count units
    if (unit == 'serving' || _countableFoodUnits.contains(unit)) {
      final List<String> words = working.toLowerCase().split(RegExp(r'\s+'));
      if (words.contains('small')) {
        sizeMultiplier = 0.8;
      } else if (words.contains('large') && !words.contains('egg')) {
        sizeMultiplier = 1.2;
      }
    }

    return _ExtractedQuantity(
      quantity: (quantity != null && quantity > 0.0) ? quantity : 1.0,
      unit: unit,
      foodQuery: working,
      sizeMultiplier: sizeMultiplier,
    );
  }

  static _UnitParseResult _resolveTokenUnit(String? token, String rest) {
    if (token == null || token.isEmpty) {
      return _UnitParseResult(unit: 'serving', remainingQuery: rest);
    }

    final String cleanToken = token.replaceAll(RegExp(r'[^a-z]'), '');
    if (_measurementUnits.containsKey(cleanToken)) {
      return _UnitParseResult(
        unit: _measurementUnits[cleanToken]!,
        remainingQuery: rest,
      );
    }

    if (_countableFoodUnits.contains(cleanToken)) {
      final String combined = rest.isEmpty ? cleanToken : '$cleanToken $rest';
      return _UnitParseResult(
        unit: _singularize(cleanToken),
        remainingQuery: combined,
      );
    }

    // Token is part of the food description (e.g. "2 whole eggs" -> token="whole", rest="eggs")
    final String combined = rest.isEmpty ? token : '$token $rest';
    return _UnitParseResult(unit: 'serving', remainingQuery: combined);
  }

  static List<_ScoredCandidate> _matchCatalog(
    String rawQuery,
    List<FoodItem> catalog,
  ) {
    if (catalog.isEmpty) return const <_ScoredCandidate>[];

    final String normalizedQuery = _normalizeText(rawQuery);
    final List<String> rawTokens = _tokenize(normalizedQuery);
    final List<String> queryTokens = rawTokens
        .where((String t) => !_stopWords.contains(t))
        .map(_singularize)
        .toList();
    final List<String> effectiveTokens =
        queryTokens.isNotEmpty ? queryTokens : rawTokens;

    final bool wantsRaw = effectiveTokens.contains('raw') ||
        effectiveTokens.contains('dry') ||
        effectiveTokens.contains('uncooked');
    final bool wantsCooked = effectiveTokens.contains('cooked') ||
        effectiveTokens.contains('boiled') ||
        effectiveTokens.contains('grilled') ||
        effectiveTokens.contains('roasted') ||
        effectiveTokens.contains('baked') ||
        effectiveTokens.contains('fried') ||
        effectiveTokens.contains('scrambled') ||
        effectiveTokens.contains('steamed');

    // Expand query tokens with synonyms
    final Set<String> expandedQueryTerms = <String>{...effectiveTokens};
    final List<String> expandedPhrases = <String>[normalizedQuery];
    for (final String token in effectiveTokens) {
      final List<String>? syns = _synonymExpansions[token];
      if (syns != null) {
        for (final String syn in syns) {
          expandedPhrases.add(syn);
          expandedQueryTerms.addAll(_tokenize(syn).map(_singularize));
        }
      }
    }

    final List<_ScoredCandidate> scored = <_ScoredCandidate>[];

    for (final FoodItem item in catalog) {
      final double score = _scoreFood(
        item: item,
        normalizedQuery: normalizedQuery,
        queryTokens: effectiveTokens,
        expandedQueryTerms: expandedQueryTerms,
        expandedPhrases: expandedPhrases,
        wantsRaw: wantsRaw,
        wantsCooked: wantsCooked,
      );

      if (score > 0.12) {
        scored.add(_ScoredCandidate(item: item, score: score));
      }
    }

    scored.sort((_ScoredCandidate a, _ScoredCandidate b) {
      final int cmp = b.score.compareTo(a.score);
      if (cmp != 0) return cmp;
      if (a.item.useCount != b.item.useCount) {
        return b.item.useCount.compareTo(a.item.useCount);
      }
      return a.item.name.length.compareTo(b.item.name.length);
    });

    return scored;
  }

  static double _scoreFood({
    required FoodItem item,
    required String normalizedQuery,
    required List<String> queryTokens,
    required Set<String> expandedQueryTerms,
    required List<String> expandedPhrases,
    required bool wantsRaw,
    required bool wantsCooked,
  }) {
    final String lowerName = item.name.toLowerCase();
    final String normalizedName = _normalizeText(item.name);

    // Primary subject of catalog item is the part before the first comma or parenthesis.
    // E.g. "Tuna, Canned in Olive Oil" -> primary is "tuna" (NOT olive oil!).
    final String primaryClause = _normalizeText(
      item.name.split(RegExp(r'[,(]')).first,
    );

    final List<String> nameTokens =
        _tokenize(normalizedName).map(_singularize).toList();
    final List<String> primaryTokens =
        _tokenize(primaryClause).map(_singularize).toList();
    final Set<String> nameTokenSet = nameTokens.toSet();
    final Set<String> primaryTokenSet = primaryTokens.toSet();

    // 1. Exact & primary-clause substring scoring
    double exactScore = 0.0;
    if (normalizedName == normalizedQuery || primaryClause == normalizedQuery) {
      exactScore = 1.0;
    } else if (primaryClause.startsWith(normalizedQuery) ||
        normalizedName.startsWith(normalizedQuery)) {
      exactScore = 0.90;
    } else if (primaryClause.contains(normalizedQuery)) {
      exactScore = 0.82;
    } else if (normalizedName.contains(normalizedQuery)) {
      exactScore = 0.56;
    }

    // Synonym phrase boost
    for (int i = 1; i < expandedPhrases.length; i++) {
      final String phrase = expandedPhrases[i];
      if (primaryClause == phrase || primaryClause.contains(phrase)) {
        exactScore = math.max(exactScore, 0.78);
      } else if (normalizedName.contains(phrase)) {
        exactScore = math.max(exactScore, 0.62);
      }
    }

    // 2. Token recall & overlap (weighted strongly toward primary clause)
    int directHits = 0;
    int primaryHits = 0;
    int synonymHits = 0;

    for (final String qTok in queryTokens) {
      if (primaryTokenSet.contains(qTok) ||
          primaryTokens.any((String t) => t.startsWith(qTok) && qTok.length >= 3)) {
        directHits++;
        primaryHits++;
      } else if (nameTokenSet.contains(qTok) ||
          nameTokens.any((String t) => t.startsWith(qTok) && qTok.length >= 3)) {
        directHits++;
      } else {
        final List<String>? syns = _synonymExpansions[qTok];
        if (syns != null) {
          final bool synFound = syns.any(
            (String s) => _tokenize(s)
                .map(_singularize)
                .any((String st) => nameTokenSet.contains(st)),
          );
          if (synFound) {
            synonymHits++;
          }
        }
      }
    }

    final int qCount = math.max(1, queryTokens.length);
    final double queryRecall = (directHits + synonymHits * 0.85) / qCount;
    final double primaryRecall = primaryHits / qCount;

    final int unionSize =
        <String>{...expandedQueryTerms, ...nameTokenSet}.length;
    final int intersectSize =
        expandedQueryTerms.intersection(nameTokenSet).length;
    final double jaccard = unionSize > 0 ? intersectSize / unionSize : 0.0;

    // 3. Bigram Dice similarity against primary clause & full name
    final double primaryDice = _bigramDice(normalizedQuery, primaryClause);
    final double fullDice = _bigramDice(normalizedQuery, normalizedName);
    final double dice = math.max(primaryDice, fullDice * 0.85);

    double score = (exactScore * 0.36) +
        (queryRecall * 0.30) +
        (primaryRecall * 0.16) +
        (dice * 0.12) +
        (jaccard * 0.06);

    // Penalize items where none of the query tokens hit the primary subject
    // (prevents "olive oil" matching "Tuna, Canned in Olive Oil").
    if (primaryHits == 0 && synonymHits == 0 && exactScore < 0.70) {
      score *= 0.45;
    }

    // Mild preference adjustments for culinary state when unspecified
    if (!wantsRaw && !wantsCooked) {
      final bool isOatsQuery =
          queryTokens.contains('oat') || queryTokens.contains('oats');
      if (isOatsQuery) {
        if (lowerName.contains('dry') || lowerName.contains('old-fashioned')) {
          score += 0.06;
        }
      } else if (queryTokens.contains('egg')) {
        if (lowerName.contains('hard-boiled') ||
            (lowerName.contains('whole egg') && item.defaultServingG == 50.0)) {
          score += 0.06;
        }
      } else if (queryTokens.contains('olive') && queryTokens.contains('oil')) {
        if (lowerName.contains('extra virgin')) {
          score += 0.06;
        }
      } else if (queryTokens.contains('chicken') &&
          queryTokens.contains('breast')) {
        if (lowerName.contains('grilled') && lowerName.contains('skinless')) {
          score += 0.06;
        }
      } else if (queryTokens.contains('rice')) {
        if (lowerName.contains('cooked')) {
          score += 0.05;
        }
      } else if (queryTokens.contains('paneer')) {
        if (lowerName.contains('whole milk') && !lowerName.contains('paratha')) {
          score += 0.07;
        }
      } else {
        if (lowerName.contains('cooked') ||
            lowerName.contains('grilled') ||
            lowerName.contains('plain') ||
            lowerName.contains('ripe')) {
          score += 0.03;
        }
        if (lowerName.contains(', raw') &&
            !lowerName.contains('banana') &&
            !lowerName.contains('apple') &&
            !lowerName.contains('avocado') &&
            !lowerName.contains('fruit') &&
            item.category != 'Fruits' &&
            item.category != 'Nuts, Seeds & Healthy Fats') {
          score -= 0.03;
        }
      }
    } else if (wantsCooked) {
      if (lowerName.contains('cooked') ||
          lowerName.contains('boiled') ||
          lowerName.contains('grilled') ||
          lowerName.contains('baked') ||
          lowerName.contains('roasted')) {
        score += 0.05;
      }
      if (lowerName.contains(', raw') || lowerName.contains(', dry')) {
        score -= 0.08;
      }
    } else if (wantsRaw) {
      if (lowerName.contains('raw') || lowerName.contains('dry')) {
        score += 0.06;
      }
    }

    // Slight tie-breaker for frequently used/favorite user foods
    if (item.isFavorite) score += 0.015;
    if (item.useCount > 0) {
      score += math.min(0.02, item.useCount * 0.002);
    }

    return score.clamp(0.0, 1.0);
  }

  static double _convertToGrams({
    required double quantity,
    required String unit,
    required double sizeMultiplier,
    required FoodItem? food,
    required String query,
  }) {
    final String lowerFood =
        '${food?.name ?? ''} ${food?.category ?? ''} $query'.toLowerCase();
    final String lowerServing = (food?.servingLabel ?? '').toLowerCase();
    final double defaultG = (food != null && food.defaultServingG > 0)
        ? food.defaultServingG
        : 100.0;

    final bool isOilOrFat = lowerFood.contains('oil') ||
        lowerFood.contains('ghee') ||
        lowerFood.contains('butter');
    final bool isNutButter =
        lowerFood.contains('peanut butter') || lowerFood.contains('almond butter');
    final bool isSyrupOrHoney =
        lowerFood.contains('honey') || lowerFood.contains('syrup');
    final bool isLiquid = lowerFood.contains('milk') ||
        lowerFood.contains('water') ||
        lowerFood.contains('juice') ||
        lowerFood.contains('broth') ||
        lowerFood.contains('tea') ||
        lowerFood.contains('coffee') ||
        lowerFood.contains('chaas') ||
        lowerFood.contains('buttermilk') ||
        lowerFood.contains('yogurt') ||
        lowerFood.contains('curd') ||
        lowerFood.contains('dahi') ||
        lowerFood.contains('kefir');
    final bool isDryGrainOrNut = lowerFood.contains('dry') ||
        lowerFood.contains('flour') ||
        lowerFood.contains('almond') ||
        lowerFood.contains('walnut') ||
        lowerFood.contains('cashew') ||
        lowerFood.contains('peanut') ||
        lowerFood.contains('seed');
    final bool isCookedGrainOrLentil = lowerFood.contains('rice') ||
        lowerFood.contains('quinoa') ||
        lowerFood.contains('pasta') ||
        lowerFood.contains('dal') ||
        lowerFood.contains('lentil') ||
        lowerFood.contains('bean') ||
        lowerFood.contains('chickpea');
    final bool isLeafy = lowerFood.contains('spinach') ||
        lowerFood.contains('lettuce') ||
        lowerFood.contains('kale') ||
        lowerFood.contains('arugula');

    switch (unit) {
      case 'g':
        return quantity;
      case 'kg':
        return quantity * 1000.0;
      case 'mg':
        return quantity / 1000.0;
      case 'oz':
        return quantity * 28.3495;
      case 'lb':
        return quantity * 453.592;
      case 'ml':
        return quantity * (isOilOrFat ? 0.92 : 1.0);
      case 'l':
        return quantity * 1000.0;
      case 'tbsp':
        if (isNutButter) return quantity * 16.0;
        if (isSyrupOrHoney) return quantity * 21.0;
        if (isOilOrFat) return quantity * 14.0;
        return quantity * 15.0;
      case 'tsp':
        if (isSyrupOrHoney) return quantity * 7.0;
        if (isOilOrFat) return quantity * 4.5;
        return quantity * 5.0;
      case 'cup':
        final double? cupFromLabel = _extractCupGramsFromLabel(lowerServing, defaultG);
        if (cupFromLabel != null) {
          return quantity * cupFromLabel;
        }
        if (isLiquid) return quantity * 240.0;
        if (isLeafy && !lowerFood.contains('cooked')) return quantity * 35.0;
        if (isDryGrainOrNut) return quantity * 90.0;
        if (isCookedGrainOrLentil) return quantity * 160.0;
        return quantity * 150.0;
      case 'bowl':
        if (lowerServing.contains('bowl') || lowerServing.contains('katori')) {
          return quantity * defaultG;
        }
        return quantity * 200.0;
      case 'plate':
        return quantity * 300.0;
      case 'glass':
        return quantity * 250.0;
      case 'scoop':
        if (lowerServing.contains('scoop')) {
          return quantity * defaultG;
        }
        return quantity * 30.0;
      case 'handful':
        return quantity * 30.0;
      case 'slice':
      case 'piece':
      case 'bar':
      case 'can':
      case 'serving':
      default:
        return quantity * defaultG * sizeMultiplier;
    }
  }

  /// If a catalog item's serving label explicitly defines a cup weight
  /// (e.g. `"1 cup cooked (150g)"` or `"1/2 cup dry (40g)"`), derive 1 cup grams.
  static double? _extractCupGramsFromLabel(String label, double defaultG) {
    if (!label.contains('cup')) return null;
    if (label.contains('1/2 cup') || label.contains('0.5 cup')) {
      return defaultG * 2.0;
    }
    if (label.contains('1/4 cup') || label.contains('0.25 cup')) {
      return defaultG * 4.0;
    }
    if (label.contains('1/3 cup')) {
      return defaultG * 3.0;
    }
    if (label.contains('3/4 cup')) {
      return defaultG * (4.0 / 3.0);
    }
    if (RegExp(r'\b1\s+cup\b').hasMatch(label)) {
      return defaultG;
    }
    return null;
  }

  static String _normalizeText(String input) {
    return input
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static List<String> _tokenize(String normalized) {
    if (normalized.isEmpty) return const <String>[];
    return normalized
        .split(' ')
        .where((String t) => t.isNotEmpty)
        .toList();
  }

  static String _singularize(String token) {
    if (token.length <= 3) return token;
    if (token == 'oats' || token == 'lentils' || token == 'greens') {
      if (token == 'lentils') return 'lentil';
      return token;
    }
    if (token.endsWith('ies') && token.length > 4) {
      return '${token.substring(0, token.length - 3)}y';
    }
    if (token.endsWith('oes') && token.length > 4) {
      return token.substring(0, token.length - 2);
    }
    if (token.endsWith('s') && !token.endsWith('ss') && !token.endsWith('us')) {
      return token.substring(0, token.length - 1);
    }
    return token;
  }

  static double _bigramDice(String a, String b) {
    if (a.isEmpty || b.isEmpty) return 0.0;
    if (a == b) return 1.0;
    if (a.length < 2 || b.length < 2) {
      return a == b ? 1.0 : 0.0;
    }

    final Map<String, int> aBigrams = <String, int>{};
    for (int i = 0; i < a.length - 1; i++) {
      final String bg = a.substring(i, i + 2);
      aBigrams[bg] = (aBigrams[bg] ?? 0) + 1;
    }

    int intersection = 0;
    for (int i = 0; i < b.length - 1; i++) {
      final String bg = b.substring(i, i + 2);
      final int count = aBigrams[bg] ?? 0;
      if (count > 0) {
        intersection++;
        aBigrams[bg] = count - 1;
      }
    }

    return (2.0 * intersection) / ((a.length - 1) + (b.length - 1));
  }
}

class _ExtractedQuantity {
  const _ExtractedQuantity({
    required this.quantity,
    required this.unit,
    required this.foodQuery,
    required this.sizeMultiplier,
  });

  final double quantity;
  final String unit;
  final String foodQuery;
  final double sizeMultiplier;
}

class _UnitParseResult {
  const _UnitParseResult({
    required this.unit,
    required this.remainingQuery,
  });

  final String unit;
  final String remainingQuery;
}

class _ScoredCandidate {
  const _ScoredCandidate({
    required this.item,
    required this.score,
  });

  final FoodItem item;
  final double score;
}
