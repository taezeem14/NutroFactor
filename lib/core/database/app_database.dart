import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3_flutter_libs/sqlite3_flutter_libs.dart';

import 'daos/expenditure_dao.dart';
import 'daos/metrics_dao.dart';
import 'daos/nutrition_dao.dart';
import 'daos/profile_dao.dart';
import 'daos/wellness_dao.dart';
import 'tables.dart';

export 'daos/expenditure_dao.dart';
export 'daos/metrics_dao.dart';
export 'daos/nutrition_dao.dart';
export 'daos/profile_dao.dart';
export 'daos/wellness_dao.dart';
export 'tables.dart';

part 'app_database.g.dart';

/// Root local-first SQLite relational database for NutroFactor.
@DriftDatabase(
  tables: [
    UserProfiles,
    WeightLogs,
    ExpenditureLogs,
    WeeklyPrograms,
    FoodItems,
    FoodLogs,
    StepLogs,
    WaterLogs,
    FastingSessions,
    BodyMeasurements,
    DailyHabits,
  ],
  daos: [
    ProfileDao,
    NutritionDao,
    ExpenditureDao,
    WellnessDao,
    MetricsDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Opens the persistent on-device SQLite database (`nutrofactor.sqlite`).
  AppDatabase() : super(_openConnection());

  /// Opens an isolated database backed by a custom [QueryExecutor] (e.g., in-memory tests).
  AppDatabase.forTesting(super.executor);

  /// Asset path for the bundled offline whole-food nutrition catalog.
  static const String stapleFoodsAssetPath = 'assets/data/staple_foods_500.json';

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            await m.addColumn(userProfiles, userProfiles.studioColorMode);
            await m.addColumn(userProfiles, userProfiles.dashboardLayoutJson);
            await m.addColumn(userProfiles, userProfiles.pinnedNutrientsJson);
            await m.addColumn(userProfiles, userProfiles.chartAveragingMode);
            await m.addColumn(userProfiles, userProfiles.alwaysActiveSteps);
            await m.addColumn(userProfiles, userProfiles.stepSensitivity);
            await m.addColumn(userProfiles, userProfiles.strideLengthCm);
            await m.addColumn(bodyMeasurements, bodyMeasurements.shouldersCm);
            await m.addColumn(bodyMeasurements, bodyMeasurements.forearmCm);
            await m.addColumn(bodyMeasurements, bodyMeasurements.calfCm);
          }
          if (from < 3) {
            await m.addColumn(userProfiles, userProfiles.goalWeightKg);
            await m.addColumn(dailyHabits, dailyHabits.dayLogStatus);
            await m.addColumn(dailyHabits, dailyHabits.foodNote);
          }
        },
        beforeOpen: (OpeningDetails details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  /// Formats a [DateTime] into the canonical `'YYYY-MM-DD'` database date key.
  static String formatDateKey(DateTime dt) {
    final String y = dt.year.toString().padLeft(4, '0');
    final String m = dt.month.toString().padLeft(2, '0');
    final String d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Parses a `'YYYY-MM-DD'` date key into a local midnight [DateTime].
  static DateTime parseDateKey(String key) {
    final String datePart = key.trim().split('T').first;
    final List<String> parts = datePart.split('-');
    if (parts.length == 3) {
      final int? year = int.tryParse(parts[0]);
      final int? month = int.tryParse(parts[1]);
      final int? day = int.tryParse(parts[2]);
      if (year != null && month != null && day != null) {
        return DateTime(year, month, day);
      }
    }
    return DateTime.parse(key);
  }

  /// Seeds the bundled offline staple food catalog when `FoodItems` is empty.
  ///
  /// Pass [overrideJson] in unit tests to bypass Flutter asset bundle loading.
  /// Returns the number of rows inserted (`0` if already seeded).
  Future<int> ensureStapleFoodsSeeded({String? overrideJson}) async {
    final int existingCount = await nutritionDao.countFoodItems();
    if (existingCount > 0) {
      return 0;
    }

    final List<dynamic> decoded;
    if (overrideJson != null) {
      final Object? parsed = jsonDecode(overrideJson);
      if (parsed is! List<dynamic>) {
        throw const FormatException(
          'Expected a JSON array for staple_foods_500.json.',
        );
      }
      decoded = parsed;
    } else {
      List<dynamic>? loaded;
      try {
        final String rawJson = await rootBundle.loadString(stapleFoodsAssetPath);
        final Object? parsed = jsonDecode(rawJson);
        if (parsed is List<dynamic>) {
          loaded = parsed;
        }
      } catch (_) {
        loaded = null;
      }

      if (loaded == null) {
        final List<dynamic> merged = <dynamic>[];
        for (int part = 1; part <= 8; part++) {
          try {
            final String partJson = await rootBundle.loadString(
              'assets/data/staple_foods_part$part.json',
            );
            final Object? parsedPart = jsonDecode(partJson);
            if (parsedPart is List<dynamic>) {
              merged.addAll(parsedPart);
            }
          } catch (_) {
            break;
          }
        }
        loaded = merged;
      }
      decoded = loaded;
    }

    final List<FoodItemsCompanion> companions = <FoodItemsCompanion>[];
    for (final dynamic item in decoded) {
      if (item is! Map<String, dynamic>) continue;
      final String name = (item['name'] ?? '').toString().trim();
      if (name.isEmpty) continue;

      companions.add(
        FoodItemsCompanion.insert(
          externalId: Value(_nullableString(item['externalId'])),
          barcode: Value(_nullableString(item['barcode'])),
          name: name,
          brand: Value(_nullableString(item['brand'])),
          category: Value(_nonEmptyString(item['category'], 'General')),
          defaultServingG: Value(_asDouble(item['defaultServingG'], 100.0)),
          servingLabel: Value(_nonEmptyString(item['servingLabel'], '100g')),
          kcalPer100g: _asDouble(item['kcalPer100g'], 0.0),
          proteinPer100g: _asDouble(item['proteinPer100g'], 0.0),
          carbsPer100g: _asDouble(item['carbsPer100g'], 0.0),
          fatPer100g: _asDouble(item['fatPer100g'], 0.0),
          fiberPer100g: Value(_asDouble(item['fiberPer100g'], 0.0)),
          sugarPer100g: Value(_asDouble(item['sugarPer100g'], 0.0)),
          satFatPer100g: Value(_asDouble(item['satFatPer100g'], 0.0)),
          sodiumMgPer100g: Value(_asDouble(item['sodiumMgPer100g'], 0.0)),
          potassiumMgPer100g: Value(_asDouble(item['potassiumMgPer100g'], 0.0)),
          magnesiumMgPer100g: Value(_asDouble(item['magnesiumMgPer100g'], 0.0)),
          calciumMgPer100g: Value(_asDouble(item['calciumMgPer100g'], 0.0)),
          ironMgPer100g: Value(_asDouble(item['ironMgPer100g'], 0.0)),
          zincMgPer100g: Value(_asDouble(item['zincMgPer100g'], 0.0)),
          vitAMcgPer100g: Value(_asDouble(item['vitAMcgPer100g'], 0.0)),
          vitCMgPer100g: Value(_asDouble(item['vitCMgPer100g'], 0.0)),
          vitDMcgPer100g: Value(_asDouble(item['vitDMcgPer100g'], 0.0)),
          vitB12McgPer100g: Value(_asDouble(item['vitB12McgPer100g'], 0.0)),
        ),
      );
    }

    if (companions.isEmpty) {
      return 0;
    }

    await nutritionDao.seedStapleFoods(companions);
    return companions.length;
  }

  static double _asDouble(dynamic value, double fallback) {
    if (value == null) return fallback;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? fallback;
  }

  static String? _nullableString(dynamic value) {
    if (value == null) return null;
    final String str = value.toString().trim();
    return str.isEmpty ? null : str;
  }

  static String _nonEmptyString(dynamic value, String fallback) {
    final String? parsed = _nullableString(value);
    return parsed ?? fallback;
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    if (Platform.isAndroid) {
      await applyWorkaroundToOpenSqlite3OnOldAndroidVersions();
    }
    final Directory dbFolder = await getApplicationDocumentsDirectory();
    final File file = File(p.join(dbFolder.path, 'nutrofactor.sqlite'));
    return NativeDatabase.createInBackground(
      file,
      setup: (rawDb) {
        // WAL + busy_timeout prevent SQLITE_BUSY when Android Home Widget
        // background isolate and UI isolate touch SQLite concurrently.
        rawDb.execute('PRAGMA journal_mode = WAL;');
        rawDb.execute('PRAGMA busy_timeout = 5000;');
        rawDb.execute('PRAGMA synchronous = NORMAL;');
      },
    );
  });
}
