import 'dart:convert';

import 'package:drift/drift.dart';

import '../app_database.dart';

part 'nutrition_dao.g.dart';

/// Data Access Object for the 24-hour food timeline, offline whole-food catalog,
/// favorites, recipes, and scaled micronutrient logging.
@DriftAccessor(tables: [FoodItems, FoodLogs])
class NutritionDao extends DatabaseAccessor<AppDatabase>
    with _$NutritionDaoMixin {
  NutritionDao(super.attachedDatabase);

  /// Computes scaled non-macro and micronutrient values for [item] at [quantityG].
  static Map<String, double> scaleMicrosForFoodItem(
    FoodItem item,
    double quantityG,
  ) {
    final double factor = (quantityG < 0 ? 0.0 : quantityG) / 100.0;
    double scale(double per100g) =>
        double.parse((per100g * factor).toStringAsFixed(2));

    return <String, double>{
      'sugarG': scale(item.sugarPer100g),
      'satFatG': scale(item.satFatPer100g),
      'sodiumMg': scale(item.sodiumMgPer100g),
      'potassiumMg': scale(item.potassiumMgPer100g),
      'magnesiumMg': scale(item.magnesiumMgPer100g),
      'calciumMg': scale(item.calciumMgPer100g),
      'ironMg': scale(item.ironMgPer100g),
      'zincMg': scale(item.zincMgPer100g),
      'vitAMcg': scale(item.vitAMcgPer100g),
      'vitCMg': scale(item.vitCMgPer100g),
      'vitDMcg': scale(item.vitDMcgPer100g),
      'vitB12Mcg': scale(item.vitB12McgPer100g),
    };
  }

  // ---------------------------------------------------------------------------
  // Food Logs (24-Hour Timeline)
  // ---------------------------------------------------------------------------

  /// Reactively watches all food log entries for [dateKey] ordered chronologically.
  Stream<List<FoodLog>> watchFoodLogsForDate(String dateKey) {
    return (select(foodLogs)
          ..where((FoodLogs t) => t.dateKey.equals(dateKey))
          ..orderBy([
            (FoodLogs t) => OrderingTerm.asc(t.hourSlot),
            (FoodLogs t) => OrderingTerm.asc(t.loggedAt),
            (FoodLogs t) => OrderingTerm.asc(t.id),
          ]))
        .watch();
  }

  /// Fetches all food log entries for [dateKey] ordered chronologically.
  Future<List<FoodLog>> getFoodLogsForDate(String dateKey) {
    return (select(foodLogs)
          ..where((FoodLogs t) => t.dateKey.equals(dateKey))
          ..orderBy([
            (FoodLogs t) => OrderingTerm.asc(t.hourSlot),
            (FoodLogs t) => OrderingTerm.asc(t.loggedAt),
            (FoodLogs t) => OrderingTerm.asc(t.id),
          ]))
        .get();
  }

  /// Reactively watches food log entries across an inclusive date range ordered ascending.
  Stream<List<FoodLog>> watchFoodLogsRange(
    String startDateKey,
    String endDateKey,
  ) {
    return (select(foodLogs)
          ..where(
            (FoodLogs t) =>
                t.dateKey.isBiggerOrEqualValue(startDateKey) &
                t.dateKey.isSmallerOrEqualValue(endDateKey),
          )
          ..orderBy([
            (FoodLogs t) => OrderingTerm.asc(t.dateKey),
            (FoodLogs t) => OrderingTerm.asc(t.hourSlot),
            (FoodLogs t) => OrderingTerm.asc(t.loggedAt),
          ]))
        .watch();
  }

  /// Aggregates total logged calories per `dateKey` across `[startDateKey, endDateKey]`.
  Future<Map<String, double>> getDailyCalorieTotals(
    String startDateKey,
    String endDateKey,
  ) async {
    final Expression<double> totalCalories = foodLogs.calories.sum();
    final JoinedSelectStatement<$FoodLogsTable, FoodLog> query =
        selectOnly(foodLogs)
          ..addColumns([foodLogs.dateKey, totalCalories])
          ..where(
            foodLogs.dateKey.isBiggerOrEqualValue(startDateKey) &
                foodLogs.dateKey.isSmallerOrEqualValue(endDateKey),
          )
          ..groupBy([foodLogs.dateKey])
          ..orderBy([OrderingTerm.asc(foodLogs.dateKey)]);

    final List<TypedResult> rows = await query.get();
    final Map<String, double> totals = <String, double>{};
    for (final TypedResult row in rows) {
      final String? key = row.read(foodLogs.dateKey);
      final double sumKcal = row.read(totalCalories) ?? 0.0;
      if (key != null) {
        totals[key] = sumKcal;
      }
    }
    return totals;
  }

  /// Inserts a raw food log entry (including quick-add macro logs with `foodItemId == null`).
  Future<int> insertFoodLog(FoodLogsCompanion entry) {
    return into(foodLogs).insert(entry);
  }

  /// Updates an existing food log entry identified by `entry.id`.
  Future<bool> updateFoodLog(FoodLogsCompanion entry) async {
    if (!entry.id.present) {
      return false;
    }
    final int updated = await (update(foodLogs)
          ..where((FoodLogs t) => t.id.equals(entry.id.value)))
        .write(entry.copyWith(id: const Value.absent()));
    return updated > 0;
  }

  /// Deletes all food logs whose primary keys appear in [ids].
  Future<int> deleteFoodLogs(List<int> ids) {
    if (ids.isEmpty) {
      return Future<int>.value(0);
    }
    return (delete(foodLogs)..where((FoodLogs t) => t.id.isIn(ids))).go();
  }

  /// Moves selected food logs to [hourSlot] (`0–23`).
  Future<int> moveFoodLogsToHour(List<int> ids, int hourSlot) {
    if (ids.isEmpty) {
      return Future<int>.value(0);
    }
    final int clampedHour = hourSlot.clamp(0, 23);
    return (update(foodLogs)..where((FoodLogs t) => t.id.isIn(ids)))
        .write(FoodLogsCompanion(hourSlot: Value(clampedHour)));
  }

  /// Clones selected food logs to [targetDateKey] (optionally overriding [targetHour]).
  Future<List<int>> copyFoodLogsToDate(
    List<int> ids,
    String targetDateKey, {
    int? targetHour,
  }) {
    if (ids.isEmpty) {
      return Future<List<int>>.value(const <int>[]);
    }
    return transaction(() async {
      final List<FoodLog> sourceLogs = await (select(foodLogs)
            ..where((FoodLogs t) => t.id.isIn(ids))
            ..orderBy([
              (FoodLogs t) => OrderingTerm.asc(t.hourSlot),
              (FoodLogs t) => OrderingTerm.asc(t.loggedAt),
              (FoodLogs t) => OrderingTerm.asc(t.id),
            ]))
          .get();

      final List<int> insertedIds = <int>[];
      final DateTime now = DateTime.now();
      for (final FoodLog row in sourceLogs) {
        final int slot =
            targetHour != null ? targetHour.clamp(0, 23) : row.hourSlot;
        final int newId = await into(foodLogs).insert(
          FoodLogsCompanion.insert(
            dateKey: targetDateKey,
            hourSlot: slot,
            mealLabel: Value(row.mealLabel),
            foodItemId: Value(row.foodItemId),
            foodNameSnapshot: row.foodNameSnapshot,
            quantityG: row.quantityG,
            calories: row.calories,
            proteinG: row.proteinG,
            carbsG: row.carbsG,
            fatG: row.fatG,
            fiberG: Value(row.fiberG),
            microsJson: Value(row.microsJson),
            loggedAt: Value(now),
          ),
        );
        insertedIds.add(newId);
      }
      return insertedIds;
    });
  }

  /// Copies an entire day's food timeline from [fromDateKey] to [toDateKey].
  Future<List<int>> copyDateToDate(String fromDateKey, String toDateKey) async {
    final List<FoodLog> logs = await getFoodLogsForDate(fromDateKey);
    if (logs.isEmpty) {
      return const <int>[];
    }
    return copyFoodLogsToDate(
      logs.map((FoodLog l) => l.id).toList(),
      toDateKey,
    );
  }

  /// Logs a [FoodItem] at [quantityG] grams, scaling macros and all 10+ micronutrients
  /// into `microsJson`, inserting into `FoodLogs`, and incrementing item `useCount`.
  Future<int> logFoodItem({
    required FoodItem item,
    required String dateKey,
    required int hourSlot,
    required String mealLabel,
    required double quantityG,
  }) {
    return transaction(() async {
      final double safeQty = quantityG < 0 ? 0.0 : quantityG;
      final double factor = safeQty / 100.0;
      double scale(double per100g) =>
          double.parse((per100g * factor).toStringAsFixed(2));

      final Map<String, double> micros = scaleMicrosForFoodItem(item, safeQty);

      final int insertedId = await into(foodLogs).insert(
        FoodLogsCompanion.insert(
          dateKey: dateKey,
          hourSlot: hourSlot.clamp(0, 23),
          mealLabel: Value(mealLabel.trim().isEmpty ? 'Meal' : mealLabel.trim()),
          foodItemId: Value(item.id),
          foodNameSnapshot: item.name,
          quantityG: safeQty,
          calories: scale(item.kcalPer100g),
          proteinG: scale(item.proteinPer100g),
          carbsG: scale(item.carbsPer100g),
          fatG: scale(item.fatPer100g),
          fiberG: Value(scale(item.fiberPer100g)),
          microsJson: Value(jsonEncode(micros)),
        ),
      );

      await incrementFoodUse(item.id);
      return insertedId;
    });
  }

  // ---------------------------------------------------------------------------
  // Food Items Catalog (Offline Staples, OpenFoodFacts Cache, Custom, Recipes)
  // ---------------------------------------------------------------------------

  /// Tokenized, case-insensitive offline search across name, brand, and category
  /// with relevance ranking (exact/prefix matches, favorites, usage frequency).
  Future<List<FoodItem>> searchFoodItems(
    String query, {
    int limit = 40,
  }) async {
    final String normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return (select(foodItems)
            ..orderBy([
              (FoodItems t) => OrderingTerm.desc(t.isFavorite),
              (FoodItems t) => OrderingTerm.desc(t.useCount),
              (FoodItems t) => OrderingTerm.asc(t.name),
            ])
            ..limit(limit))
          .get();
    }

    final List<String> tokens = normalized
        .split(RegExp(r'\s+'))
        .where((String t) => t.isNotEmpty)
        .toList();

    final SimpleSelectStatement<$FoodItemsTable, FoodItem> statement =
        select(foodItems)
          ..where((FoodItems t) {
            Expression<bool>? combined;
            for (final String token in tokens) {
              final Expression<bool> tokenMatch = t.name.lower().contains(token) |
                  (t.brand.isNotNull() & t.brand.lower().contains(token)) |
                  t.category.lower().contains(token);
              combined = combined == null ? tokenMatch : (combined & tokenMatch);
            }
            return combined ?? const Constant<bool>(true);
          });

    final List<FoodItem> candidates = await statement.get();
    candidates.sort((FoodItem a, FoodItem b) {
      final int rankA = _searchRank(a, normalized);
      final int rankB = _searchRank(b, normalized);
      if (rankA != rankB) return rankA.compareTo(rankB);
      if (a.isFavorite != b.isFavorite) return a.isFavorite ? -1 : 1;
      if (a.useCount != b.useCount) return b.useCount.compareTo(a.useCount);
      final int lenCmp = a.name.length.compareTo(b.name.length);
      if (lenCmp != 0) return lenCmp;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

    if (candidates.length <= limit) {
      return candidates;
    }
    return candidates.sublist(0, limit);
  }

  /// Returns the user's most frequently logged foods ordered by usage count and recency.
  Future<List<FoodItem>> getFrequentFoods({int limit = 25}) {
    return (select(foodItems)
          ..where((FoodItems t) => t.useCount.isBiggerThanValue(0))
          ..orderBy([
            (FoodItems t) => OrderingTerm.desc(t.useCount),
            (FoodItems t) => OrderingTerm.desc(t.lastUsedAt),
            (FoodItems t) => OrderingTerm.asc(t.name),
          ])
          ..limit(limit))
        .get();
  }

  /// Returns all favorited food items ordered by usage count and name.
  Future<List<FoodItem>> getFavoriteFoods() {
    return (select(foodItems)
          ..where((FoodItems t) => t.isFavorite.equals(true))
          ..orderBy([
            (FoodItems t) => OrderingTerm.desc(t.useCount),
            (FoodItems t) => OrderingTerm.asc(t.name),
          ]))
        .get();
  }

  /// Returns all user-created multi-ingredient recipes.
  Future<List<FoodItem>> getRecipes() {
    return (select(foodItems)
          ..where((FoodItems t) => t.isRecipe.equals(true))
          ..orderBy([
            (FoodItems t) => OrderingTerm.desc(t.useCount),
            (FoodItems t) => OrderingTerm.asc(t.name),
          ]))
        .get();
  }

  /// Looks up a cached or custom food item by exact [barcode].
  Future<FoodItem?> findByBarcode(String barcode) {
    final String trimmed = barcode.trim();
    if (trimmed.isEmpty) {
      return Future<FoodItem?>.value(null);
    }
    return (select(foodItems)
          ..where((FoodItems t) => t.barcode.equals(trimmed))
          ..limit(1))
        .getSingleOrNull();
  }

  /// Fetches a single food item by primary key [id].
  Future<FoodItem?> getFoodItemById(int id) {
    return (select(foodItems)
          ..where((FoodItems t) => t.id.equals(id))
          ..limit(1))
        .getSingleOrNull();
  }

  /// Inserts or updates a food item, deduplicating by `id`, `barcode`, or `externalId`.
  Future<int> upsertFoodItem(FoodItemsCompanion entry) {
    return transaction(() async {
      if (entry.id.present) {
        final FoodItem? existing = await getFoodItemById(entry.id.value);
        if (existing != null) {
          await (update(foodItems)
                ..where((FoodItems t) => t.id.equals(existing.id)))
              .write(entry.copyWith(id: const Value.absent()));
          return existing.id;
        }
      }

      if (entry.barcode.present &&
          entry.barcode.value != null &&
          entry.barcode.value!.trim().isNotEmpty) {
        final FoodItem? existing = await findByBarcode(entry.barcode.value!);
        if (existing != null) {
          await (update(foodItems)
                ..where((FoodItems t) => t.id.equals(existing.id)))
              .write(entry.copyWith(id: const Value.absent()));
          return existing.id;
        }
      }

      if (entry.externalId.present &&
          entry.externalId.value != null &&
          entry.externalId.value!.trim().isNotEmpty) {
        final String extId = entry.externalId.value!.trim();
        final FoodItem? existing = await (select(foodItems)
              ..where((FoodItems t) => t.externalId.equals(extId))
              ..limit(1))
            .getSingleOrNull();
        if (existing != null) {
          await (update(foodItems)
                ..where((FoodItems t) => t.id.equals(existing.id)))
              .write(entry.copyWith(id: const Value.absent()));
          return existing.id;
        }
      }

      return into(foodItems).insert(entry);
    });
  }

  /// Updates the favorite status of food item [id].
  Future<void> toggleFavorite(int id, bool isFavorite) async {
    await (update(foodItems)..where((FoodItems t) => t.id.equals(id)))
        .write(FoodItemsCompanion(isFavorite: Value(isFavorite)));
  }

  /// Increments `useCount` and updates `lastUsedAt` for food item [id].
  Future<void> incrementFoodUse(int id) async {
    await transaction(() async {
      final FoodItem? existing = await getFoodItemById(id);
      if (existing == null) return;
      await (update(foodItems)..where((FoodItems t) => t.id.equals(id))).write(
        FoodItemsCompanion(
          useCount: Value(existing.useCount + 1),
          lastUsedAt: Value(DateTime.now()),
        ),
      );
    });
  }

  /// Returns all food items ordered alphabetically by name.
  Future<List<FoodItem>> getAllFoodItems() {
    return (select(foodItems)
          ..orderBy([(FoodItems t) => OrderingTerm.asc(t.name)]))
        .get();
  }

  /// Returns total count of rows in `FoodItems`.
  Future<int> countFoodItems() async {
    final Expression<int> countExp = foodItems.id.count();
    final JoinedSelectStatement<$FoodItemsTable, FoodItem> query =
        selectOnly(foodItems)..addColumns([countExp]);
    final TypedResult row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  /// Batch-inserts bundled staple whole foods efficiently in a single transaction.
  Future<void> seedStapleFoods(List<FoodItemsCompanion> items) async {
    if (items.isEmpty) return;
    await batch((Batch b) {
      b.insertAll(foodItems, items, mode: InsertMode.insertOrIgnore);
    });
  }

  static int _searchRank(FoodItem item, String normalizedQuery) {
    final String lowerName = item.name.toLowerCase();
    if (lowerName == normalizedQuery) return 0;
    if (lowerName.startsWith(normalizedQuery)) return 1;
    if (lowerName.contains(' $normalizedQuery') ||
        lowerName.contains(', $normalizedQuery')) {
      return 2;
    }
    if (lowerName.contains(normalizedQuery)) return 3;
    return 4;
  }
}
