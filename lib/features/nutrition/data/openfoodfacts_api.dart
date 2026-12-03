import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutrofactor/core/database/app_database.dart';

/// Client for OpenFoodFacts API v2 barcode lookups and product searches,
/// with connectivity checks and transparent local Drift caching.
class OpenFoodFactsApi {
  OpenFoodFactsApi({
    Dio? dio,
    Connectivity? connectivity,
  })  : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 12),
                sendTimeout: const Duration(seconds: 10),
                headers: const <String, Object>{
                  'User-Agent': userAgent,
                  'Accept': 'application/json',
                },
              ),
            ),
        _connectivity = connectivity ?? Connectivity();

  static const String userAgent =
      'NutroFactor/1.0 (https://github.com/taezeem14/NutroFactor)';

  static const String _productEndpoint =
      'https://world.openfoodfacts.org/api/v2/product';
  static const String _searchEndpoint =
      'https://world.openfoodfacts.org/cgi/search.pl';

  final Dio _dio;
  final Connectivity _connectivity;

  /// Returns `true` when the device reports an active network transport.
  Future<bool> hasConnectivity() async {
    try {
      final List<ConnectivityResult> results =
          await _connectivity.checkConnectivity();
      return results.any(
        (ConnectivityResult r) => r != ConnectivityResult.none,
      );
    } catch (_) {
      return false;
    }
  }

  /// Fetches a single product from OpenFoodFacts API v2 by [barcode].
  ///
  /// Returns `null` when offline, invalid barcode, product not found,
  /// or on network/parsing failure.
  Future<FoodItemsCompanion?> fetchByBarcode(String barcode) async {
    final String cleanCode = barcode.trim();
    if (cleanCode.isEmpty) return null;

    if (!await hasConnectivity()) return null;

    try {
      final Response<dynamic> response = await _dio.get<dynamic>(
        '$_productEndpoint/$cleanCode.json',
        options: Options(
          headers: const <String, Object>{
            'User-Agent': userAgent,
            'Accept': 'application/json',
          },
        ),
      );

      final dynamic data = response.data;
      if (data is! Map<String, dynamic>) return null;

      final dynamic status = data['status'];
      if (status != 1 && status != '1') return null;

      final dynamic product = data['product'];
      if (product is! Map<String, dynamic>) return null;

      return parseProduct(product, fallbackBarcode: cleanCode);
    } on DioException {
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Searches OpenFoodFacts catalog for packaged products matching [query].
  Future<List<FoodItemsCompanion>> searchProducts(
    String query, {
    int pageSize = 25,
  }) async {
    final String trimmed = query.trim();
    if (trimmed.isEmpty) return const <FoodItemsCompanion>[];

    if (!await hasConnectivity()) return const <FoodItemsCompanion>[];

    try {
      final Response<dynamic> response = await _dio.get<dynamic>(
        _searchEndpoint,
        queryParameters: <String, dynamic>{
          'search_terms': trimmed,
          'search_simple': 1,
          'action': 'process',
          'json': 1,
          'page_size': pageSize.clamp(1, 50),
        },
        options: Options(
          headers: const <String, Object>{
            'User-Agent': userAgent,
            'Accept': 'application/json',
          },
        ),
      );

      final dynamic data = response.data;
      if (data is! Map<String, dynamic>) return const <FoodItemsCompanion>[];

      final dynamic rawProducts = data['products'];
      if (rawProducts is! List<dynamic>) return const <FoodItemsCompanion>[];

      final List<FoodItemsCompanion> results = <FoodItemsCompanion>[];
      for (final dynamic entry in rawProducts) {
        if (entry is! Map<String, dynamic>) continue;
        final FoodItemsCompanion? parsed = parseProduct(entry);
        if (parsed != null) {
          results.add(parsed);
        }
      }
      return results;
    } on DioException {
      return const <FoodItemsCompanion>[];
    } catch (_) {
      return const <FoodItemsCompanion>[];
    }
  }

  /// Checks local Drift cache first for [barcode]; if absent, fetches from
  /// OpenFoodFacts, persists into `FoodItems`, and returns the cached [FoodItem].
  Future<FoodItem?> lookupAndCacheBarcode(
    String barcode,
    NutritionDao dao,
  ) async {
    final String cleanCode = barcode.trim();
    if (cleanCode.isEmpty) return null;

    final FoodItem? local = await dao.findByBarcode(cleanCode);
    if (local != null) {
      return local;
    }

    final FoodItemsCompanion? remote = await fetchByBarcode(cleanCode);
    if (remote == null) {
      return null;
    }

    final int savedId = await dao.upsertFoodItem(remote);
    return dao.getFoodItemById(savedId);
  }

  /// Maps an OpenFoodFacts product JSON payload into a [FoodItemsCompanion].
  static FoodItemsCompanion? parseProduct(
    Map<String, dynamic> product, {
    String? fallbackBarcode,
  }) {
    final String? barcode = _nonEmptyString(product['code']) ??
        _nonEmptyString(product['_id']) ??
        _nonEmptyString(fallbackBarcode);

    final String? name = _nonEmptyString(product['product_name']) ??
        _nonEmptyString(product['product_name_en']) ??
        _nonEmptyString(product['generic_name']) ??
        _nonEmptyString(product['generic_name_en']);

    if (name == null) return null;

    final String? brand = _nonEmptyString(product['brands']);
    final String category = _extractCategory(product);

    final Map<String, dynamic> nutriments =
        product['nutriments'] is Map<String, dynamic>
            ? product['nutriments'] as Map<String, dynamic>
            : const <String, dynamic>{};

    final double protein = _readDouble(nutriments, 'proteins_100g');
    final double carbs = _readDouble(nutriments, 'carbohydrates_100g');
    final double fat = _readDouble(nutriments, 'fat_100g');
    final double fiber = _readDouble(nutriments, 'fiber_100g');
    final double sugar = _readDouble(nutriments, 'sugars_100g');
    final double satFat = _readDouble(nutriments, 'saturated-fat_100g');

    double kcal = _readDouble(nutriments, 'energy-kcal_100g');
    if (kcal <= 0.0) {
      final double energyKj = _readDouble(nutriments, 'energy-kj_100g');
      if (energyKj > 0.0) {
        kcal = energyKj / 4.184;
      } else {
        final double energyRaw = _readDouble(nutriments, 'energy_100g');
        if (energyRaw > 0.0) {
          kcal = energyRaw / 4.184;
        } else {
          kcal = (protein * 4.0) + (carbs * 4.0) + (fat * 9.0);
        }
      }
    }

    // OpenFoodFacts stores mineral `*_100g` fields in grams -> convert to mg (* 1000).
    final double sodiumMg = _readMineralMg(
      nutriments,
      'sodium_100g',
      saltFallbackKey: 'salt_100g',
    );
    final double potassiumMg = _readMineralMg(nutriments, 'potassium_100g');
    final double magnesiumMg = _readMineralMg(nutriments, 'magnesium_100g');
    final double calciumMg = _readMineralMg(nutriments, 'calcium_100g');
    final double ironMg = _readMineralMg(nutriments, 'iron_100g');
    final double zincMg = _readMineralMg(nutriments, 'zinc_100g');

    // Vitamins: OFF `*_100g` values are in grams; convert to mcg (A, D, B12) or mg (C).
    final double vitAMcg = _readVitaminMcg(nutriments, 'vitamin-a_100g');
    final double vitCMg = _readVitaminMg(nutriments, 'vitamin-c_100g');
    final double vitDMcg = _readVitaminMcg(nutriments, 'vitamin-d_100g');
    final double vitB12Mcg = _readVitaminMcg(nutriments, 'vitamin-b12_100g');

    final double parsedServingQty = _parseServingQuantity(
      product['serving_quantity'],
      product['serving_size'],
    );
    final double defaultServingG =
        parsedServingQty > 0.0 ? parsedServingQty : 100.0;

    final String servingLabel = _nonEmptyString(product['serving_size']) ??
        '${_formatCleanNumber(defaultServingG)}g';

    final String? externalId =
        barcode != null ? 'off_$barcode' : null;

    return FoodItemsCompanion.insert(
      externalId: Value(externalId),
      barcode: Value(barcode),
      name: name,
      brand: Value(brand),
      category: Value(category),
      defaultServingG: Value(_round2(defaultServingG)),
      servingLabel: Value(servingLabel),
      kcalPer100g: _round2(kcal),
      proteinPer100g: _round2(protein),
      carbsPer100g: _round2(carbs),
      fatPer100g: _round2(fat),
      fiberPer100g: Value(_round2(fiber)),
      sugarPer100g: Value(_round2(sugar)),
      satFatPer100g: Value(_round2(satFat)),
      sodiumMgPer100g: Value(_round2(sodiumMg)),
      potassiumMgPer100g: Value(_round2(potassiumMg)),
      magnesiumMgPer100g: Value(_round2(magnesiumMg)),
      calciumMgPer100g: Value(_round2(calciumMg)),
      ironMgPer100g: Value(_round2(ironMg)),
      zincMgPer100g: Value(_round2(zincMg)),
      vitAMcgPer100g: Value(_round2(vitAMcg)),
      vitCMgPer100g: Value(_round2(vitCMg)),
      vitDMcgPer100g: Value(_round2(vitDMcg)),
      vitB12McgPer100g: Value(_round2(vitB12Mcg)),
    );
  }

  static String _extractCategory(Map<String, dynamic> product) {
    final String? raw = _nonEmptyString(product['categories']);
    if (raw != null) {
      final String first = raw.split(',').first.trim();
      if (first.isNotEmpty) {
        return first.length > 40 ? first.substring(0, 40).trim() : first;
      }
    }
    return 'Packaged Food';
  }

  static double _parseServingQuantity(
    dynamic servingQuantity,
    dynamic servingSize,
  ) {
    final double direct = _asDouble(servingQuantity);
    if (direct > 0.0 && direct <= 5000.0) {
      return direct;
    }

    if (servingSize is String && servingSize.trim().isNotEmpty) {
      final RegExpMatch? match = RegExp(
        r'(\d+(?:\.\d+)?)\s*(?:g|ml)\b',
        caseSensitive: false,
      ).firstMatch(servingSize);
      if (match != null) {
        final double? extracted = double.tryParse(match.group(1) ?? '');
        if (extracted != null && extracted > 0.0 && extracted <= 5000.0) {
          return extracted;
        }
      }
    }
    return 100.0;
  }

  static double _readMineralMg(
    Map<String, dynamic> nutriments,
    String key, {
    String? saltFallbackKey,
  }) {
    final double rawG = _readDouble(nutriments, key);
    if (rawG > 0.0) {
      return rawG * 1000.0;
    }
    if (saltFallbackKey != null) {
      final double saltG = _readDouble(nutriments, saltFallbackKey);
      if (saltG > 0.0) {
        // Table salt is ~40% elemental sodium by mass.
        return saltG * 400.0;
      }
    }
    return 0.0;
  }

  static double _readVitaminMg(
    Map<String, dynamic> nutriments,
    String key,
  ) {
    final double raw = _readDouble(nutriments, key);
    if (raw <= 0.0) return 0.0;
    // OpenFoodFacts `*_100g` is reported in grams (e.g. 0.045 g = 45 mg).
    // Values >= 1.0 are already in mg; smaller values are grams converted to mg.
    return raw < 1.0 ? raw * 1000.0 : raw;
  }

  static double _readVitaminMcg(
    Map<String, dynamic> nutriments,
    String key,
  ) {
    final double raw = _readDouble(nutriments, key);
    if (raw <= 0.0) return 0.0;
    // OpenFoodFacts `*_100g` is reported in grams (e.g. 0.0005 g = 500 mcg).
    if (raw < 0.05) {
      return raw * 1000000.0;
    }
    return raw;
  }

  static double _readDouble(Map<String, dynamic> map, String key) {
    return _asDouble(map[key]);
  }

  static double _asDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) {
      final double v = value.toDouble();
      return v.isFinite && v > 0.0 ? v : 0.0;
    }
    final double? parsed = double.tryParse(value.toString().trim());
    if (parsed == null || !parsed.isFinite || parsed < 0.0) return 0.0;
    return parsed;
  }

  static String? _nonEmptyString(dynamic value) {
    if (value == null) return null;
    final String str = value.toString().trim();
    return str.isEmpty ? null : str;
  }

  static double _round2(double value) {
    if (!value.isFinite || value < 0.0) return 0.0;
    return double.parse(value.toStringAsFixed(2));
  }

  static String _formatCleanNumber(double value) {
    if ((value - value.roundToDouble()).abs() < 0.01) {
      return value.round().toString();
    }
    return value.toStringAsFixed(1);
  }
}

/// Riverpod provider exposing the shared [OpenFoodFactsApi] client.
final Provider<OpenFoodFactsApi> openFoodFactsApiProvider =
    Provider<OpenFoodFactsApi>((Ref ref) => OpenFoodFactsApi());
