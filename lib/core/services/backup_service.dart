import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:csv/csv.dart';
import 'package:drift/drift.dart';
import 'package:flutter/services.dart' show MissingPluginException;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../database/app_database.dart';

/// Local-first JSON/CSV backup & restore service paired with SHA-256 vault PIN security.
class BackupService {
  BackupService(
    this.db, {
    FlutterSecureStorage? secureStorage,
  }) : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  final AppDatabase db;
  final FlutterSecureStorage _secureStorage;

  static const int backupSchemaVersion = 3;
  static const String _pinStorageKey = 'nutrofactor_vault_pin_hash_v1';
  static const String _pinHashDomain = 'nutrofactor::vault_pin::v1::';
  static const String _defaultDashboardLayoutJson =
      '{"order":["primary_focus","insights","pinned_nutrients","macro_rings","expenditure","steps","hydration","habits"],"hidden":[]}';
  static const String _defaultPinnedNutrientsJson =
      '["proteinG","fiberG","sodiumMg","potassiumMg","magnesiumMg","vitDMcg"]';

  static const ValueSerializer _jsonSerializer =
      ValueSerializer.defaults(serializeDateTimeValuesAsString: true);

  // ---------------------------------------------------------------------------
  // Full 11-Table JSON Export & Import
  // ---------------------------------------------------------------------------

  /// Serializes all 11 Drift tables into a formatted, lossless JSON backup document.
  Future<String> exportAllToJson() async {
    final List<UserProfile> profiles = await db.select(db.userProfiles).get();
    final List<WeightLog> weights = await (db.select(db.weightLogs)
          ..orderBy([(WeightLogs t) => OrderingTerm.asc(t.dateKey)]))
        .get();
    final List<ExpenditureLog> expenditures =
        await (db.select(db.expenditureLogs)
              ..orderBy([(ExpenditureLogs t) => OrderingTerm.asc(t.dateKey)]))
            .get();
    final List<WeeklyProgram> programs = await (db.select(db.weeklyPrograms)
          ..orderBy([
            (WeeklyPrograms t) => OrderingTerm.asc(t.weekStartDateKey),
            (WeeklyPrograms t) => OrderingTerm.asc(t.id),
          ]))
        .get();
    final List<FoodItem> items = await (db.select(db.foodItems)
          ..orderBy([(FoodItems t) => OrderingTerm.asc(t.id)]))
        .get();
    final List<FoodLog> logs = await (db.select(db.foodLogs)
          ..orderBy([
            (FoodLogs t) => OrderingTerm.asc(t.dateKey),
            (FoodLogs t) => OrderingTerm.asc(t.hourSlot),
            (FoodLogs t) => OrderingTerm.asc(t.id),
          ]))
        .get();
    final List<StepLog> steps = await (db.select(db.stepLogs)
          ..orderBy([(StepLogs t) => OrderingTerm.asc(t.dateKey)]))
        .get();
    final List<WaterLog> waters = await (db.select(db.waterLogs)
          ..orderBy([
            (WaterLogs t) => OrderingTerm.asc(t.dateKey),
            (WaterLogs t) => OrderingTerm.asc(t.loggedAt),
          ]))
        .get();
    final List<FastingSession> fasts = await (db.select(db.fastingSessions)
          ..orderBy([(FastingSessions t) => OrderingTerm.asc(t.startedAt)]))
        .get();
    final List<BodyMeasurement> measurements =
        await (db.select(db.bodyMeasurements)
              ..orderBy([(BodyMeasurements t) => OrderingTerm.asc(t.dateKey)]))
            .get();
    final List<DailyHabit> habits = await (db.select(db.dailyHabits)
          ..orderBy([(DailyHabits t) => OrderingTerm.asc(t.dateKey)]))
        .get();

    final Map<String, dynamic> payload = <String, dynamic>{
      'app': 'NutroFactor',
      'schemaVersion': backupSchemaVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'tables': <String, dynamic>{
        'userProfiles': profiles.map(_userProfileToMap).toList(),
        'weightLogs': weights
            .map((WeightLog e) => e.toJson(serializer: _jsonSerializer))
            .toList(),
        'expenditureLogs': expenditures
            .map((ExpenditureLog e) => e.toJson(serializer: _jsonSerializer))
            .toList(),
        'weeklyPrograms': programs
            .map((WeeklyProgram e) => e.toJson(serializer: _jsonSerializer))
            .toList(),
        'foodItems': items
            .map((FoodItem e) => e.toJson(serializer: _jsonSerializer))
            .toList(),
        'foodLogs': logs
            .map((FoodLog e) => e.toJson(serializer: _jsonSerializer))
            .toList(),
        'stepLogs': steps
            .map((StepLog e) => e.toJson(serializer: _jsonSerializer))
            .toList(),
        'waterLogs': waters
            .map((WaterLog e) => e.toJson(serializer: _jsonSerializer))
            .toList(),
        'fastingSessions': fasts
            .map((FastingSession e) => e.toJson(serializer: _jsonSerializer))
            .toList(),
        'bodyMeasurements': measurements.map(_bodyMeasurementToMap).toList(),
        'dailyHabits': habits
            .map((DailyHabit e) => e.toJson(serializer: _jsonSerializer))
            .toList(),
      },
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Writes a full JSON backup to [targetDirectory] (defaults to temporary directory).
  Future<File> writeJsonBackupFile({Directory? targetDirectory}) async {
    final String jsonString = await exportAllToJson();
    final Directory dir = targetDirectory ?? await getTemporaryDirectory();
    final String stamp = _fileTimestamp(DateTime.now());
    final File file = File(p.join(dir.path, 'nutrofactor_backup_$stamp.json'));
    await file.writeAsString(jsonString, flush: true);
    return file;
  }

  /// Exports all 11 tables to a temporary JSON file and triggers the OS share sheet.
  Future<ShareResult> exportAndShareJson() async {
    final File file = await writeJsonBackupFile();
    return Share.shareXFiles(
      <XFile>[XFile(file.path, mimeType: 'application/json')],
      subject: 'NutroFactor Full Backup',
      text: 'NutroFactor local-first database backup (JSON)',
    );
  }

  /// Atomically restores all 11 tables from a JSON backup string inside a Drift
  /// transaction. Returns a map of table names to restored row counts.
  Future<Map<String, int>> importFromJson(String jsonString) async {
    final Object? decoded;
    try {
      decoded = jsonDecode(jsonString);
    } on FormatException catch (e) {
      throw FormatException('Invalid NutroFactor backup JSON: ${e.message}');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(
        'Backup root must be a JSON object containing a "tables" section.',
      );
    }

    final Map<String, dynamic> tablesMap;
    if (decoded['tables'] is Map<String, dynamic>) {
      tablesMap = decoded['tables'] as Map<String, dynamic>;
    } else if (_hasAnyKnownTableKey(decoded)) {
      tablesMap = decoded;
    } else {
      throw const FormatException(
        'Backup JSON is missing the expected "tables" payload.',
      );
    }

    final List<UserProfile> profiles = _parseTableRows(
      tablesMap['userProfiles'],
      _userProfileFromMap,
    );
    final List<WeightLog> weights = _parseTableRows(
      tablesMap['weightLogs'],
      (Map<String, dynamic> m) =>
          WeightLog.fromJson(m, serializer: _jsonSerializer),
    );
    final List<ExpenditureLog> expenditures = _parseTableRows(
      tablesMap['expenditureLogs'],
      (Map<String, dynamic> m) =>
          ExpenditureLog.fromJson(m, serializer: _jsonSerializer),
    );
    final List<WeeklyProgram> programs = _parseTableRows(
      tablesMap['weeklyPrograms'],
      (Map<String, dynamic> m) =>
          WeeklyProgram.fromJson(m, serializer: _jsonSerializer),
    );
    final List<FoodItem> items = _parseTableRows(
      tablesMap['foodItems'],
      (Map<String, dynamic> m) =>
          FoodItem.fromJson(m, serializer: _jsonSerializer),
    );
    final List<FoodLog> rawFoodLogs = _parseTableRows(
      tablesMap['foodLogs'],
      (Map<String, dynamic> m) =>
          FoodLog.fromJson(m, serializer: _jsonSerializer),
    );
    final List<StepLog> steps = _parseTableRows(
      tablesMap['stepLogs'],
      (Map<String, dynamic> m) =>
          StepLog.fromJson(m, serializer: _jsonSerializer),
    );
    final List<WaterLog> waters = _parseTableRows(
      tablesMap['waterLogs'],
      (Map<String, dynamic> m) =>
          WaterLog.fromJson(m, serializer: _jsonSerializer),
    );
    final List<FastingSession> fasts = _parseTableRows(
      tablesMap['fastingSessions'],
      (Map<String, dynamic> m) =>
          FastingSession.fromJson(m, serializer: _jsonSerializer),
    );
    final List<BodyMeasurement> measurements = _parseTableRows(
      tablesMap['bodyMeasurements'],
      _bodyMeasurementFromMap,
    );
    final List<DailyHabit> habits = _parseTableRows(
      tablesMap['dailyHabits'],
      _dailyHabitFromMap,
    );

    // Protect foreign-key integrity if a historical log references a deleted food item.
    final Set<int> validFoodItemIds =
        items.map((FoodItem item) => item.id).toSet();
    final List<FoodLog> sanitizedFoodLogs = rawFoodLogs.map((FoodLog log) {
      if (log.foodItemId != null && !validFoodItemIds.contains(log.foodItemId)) {
        return log.copyWith(foodItemId: const Value<int?>(null));
      }
      return log;
    }).toList();

    await db.transaction(() async {
      // Delete child tables before referenced parent tables.
      await db.delete(db.foodLogs).go();
      await db.delete(db.waterLogs).go();
      await db.delete(db.stepLogs).go();
      await db.delete(db.fastingSessions).go();
      await db.delete(db.bodyMeasurements).go();
      await db.delete(db.dailyHabits).go();
      await db.delete(db.weeklyPrograms).go();
      await db.delete(db.expenditureLogs).go();
      await db.delete(db.weightLogs).go();
      await db.delete(db.foodItems).go();
      await db.delete(db.userProfiles).go();

      // Re-insert parent tables before child tables.
      await db.batch((Batch b) {
        if (profiles.isNotEmpty) {
          b.insertAll(
            db.userProfiles,
            profiles,
            mode: InsertMode.insertOrReplace,
          );
        }
        if (items.isNotEmpty) {
          b.insertAll(
            db.foodItems,
            items,
            mode: InsertMode.insertOrReplace,
          );
        }
        if (sanitizedFoodLogs.isNotEmpty) {
          b.insertAll(
            db.foodLogs,
            sanitizedFoodLogs,
            mode: InsertMode.insertOrReplace,
          );
        }
        if (weights.isNotEmpty) {
          b.insertAll(
            db.weightLogs,
            weights,
            mode: InsertMode.insertOrReplace,
          );
        }
        if (expenditures.isNotEmpty) {
          b.insertAll(
            db.expenditureLogs,
            expenditures,
            mode: InsertMode.insertOrReplace,
          );
        }
        if (programs.isNotEmpty) {
          b.insertAll(
            db.weeklyPrograms,
            programs,
            mode: InsertMode.insertOrReplace,
          );
        }
        if (steps.isNotEmpty) {
          b.insertAll(
            db.stepLogs,
            steps,
            mode: InsertMode.insertOrReplace,
          );
        }
        if (waters.isNotEmpty) {
          b.insertAll(
            db.waterLogs,
            waters,
            mode: InsertMode.insertOrReplace,
          );
        }
        if (fasts.isNotEmpty) {
          b.insertAll(
            db.fastingSessions,
            fasts,
            mode: InsertMode.insertOrReplace,
          );
        }
        if (measurements.isNotEmpty) {
          b.insertAll(
            db.bodyMeasurements,
            measurements,
            mode: InsertMode.insertOrReplace,
          );
        }
        if (habits.isNotEmpty) {
          b.insertAll(
            db.dailyHabits,
            habits,
            mode: InsertMode.insertOrReplace,
          );
        }
      });
    });

    // Synchronize restored PIN hash into secure storage when present.
    final String? restoredPinHash =
        profiles.isNotEmpty ? profiles.first.pinHash : null;
    if (restoredPinHash != null && restoredPinHash.isNotEmpty) {
      await _safeSecureWrite(_pinStorageKey, restoredPinHash);
    } else {
      await _safeSecureDelete(_pinStorageKey);
    }

    return <String, int>{
      'userProfiles': profiles.length,
      'weightLogs': weights.length,
      'expenditureLogs': expenditures.length,
      'weeklyPrograms': programs.length,
      'foodItems': items.length,
      'foodLogs': sanitizedFoodLogs.length,
      'stepLogs': steps.length,
      'waterLogs': waters.length,
      'fastingSessions': fasts.length,
      'bodyMeasurements': measurements.length,
      'dailyHabits': habits.length,
    };
  }

  // ---------------------------------------------------------------------------
  // CSV Export (Food Logs, Weight Logs, Step Logs, Water Logs)
  // ---------------------------------------------------------------------------

  /// Exports food logs, weight logs, step logs, and water logs as 4 separate
  /// RFC-4180 CSV strings keyed by filename.
  Future<Map<String, String>> exportLogsToCsvMap() async {
    const ListToCsvConverter converter = ListToCsvConverter();

    final List<FoodLog> foodRows = await (db.select(db.foodLogs)
          ..orderBy([
            (FoodLogs t) => OrderingTerm.asc(t.dateKey),
            (FoodLogs t) => OrderingTerm.asc(t.hourSlot),
            (FoodLogs t) => OrderingTerm.asc(t.loggedAt),
          ]))
        .get();

    final List<WeightLog> weightRows = await (db.select(db.weightLogs)
          ..orderBy([(WeightLogs t) => OrderingTerm.asc(t.dateKey)]))
        .get();

    final List<StepLog> stepRows = await (db.select(db.stepLogs)
          ..orderBy([(StepLogs t) => OrderingTerm.asc(t.dateKey)]))
        .get();

    final List<WaterLog> waterRows = await (db.select(db.waterLogs)
          ..orderBy([
            (WaterLogs t) => OrderingTerm.asc(t.dateKey),
            (WaterLogs t) => OrderingTerm.asc(t.loggedAt),
          ]))
        .get();

    final String foodCsv = converter.convert(<List<dynamic>>[
      <String>[
        'id',
        'date_key',
        'hour_slot',
        'meal_label',
        'food_item_id',
        'food_name',
        'quantity_g',
        'calories',
        'protein_g',
        'carbs_g',
        'fat_g',
        'fiber_g',
        'micros_json',
        'logged_at',
      ],
      for (final FoodLog r in foodRows)
        <dynamic>[
          r.id,
          r.dateKey,
          r.hourSlot,
          r.mealLabel,
          r.foodItemId ?? '',
          r.foodNameSnapshot,
          r.quantityG,
          r.calories,
          r.proteinG,
          r.carbsG,
          r.fatG,
          r.fiberG,
          r.microsJson,
          r.loggedAt.toUtc().toIso8601String(),
        ],
    ]);

    final String weightCsv = converter.convert(<List<dynamic>>[
      <String>[
        'id',
        'date_key',
        'raw_weight_kg',
        'trend_weight_kg',
        'body_fat_pct',
        'note',
        'created_at',
      ],
      for (final WeightLog r in weightRows)
        <dynamic>[
          r.id,
          r.dateKey,
          r.rawWeightKg,
          r.trendWeightKg,
          r.bodyFatPct ?? '',
          r.note ?? '',
          r.createdAt.toUtc().toIso8601String(),
        ],
    ]);

    final String stepCsv = converter.convert(<List<dynamic>>[
      <String>[
        'id',
        'date_key',
        'sensor_steps',
        'manual_steps',
        'total_steps',
        'distance_km',
        'active_minutes',
        'estimated_burn_kcal',
      ],
      for (final StepLog r in stepRows)
        <dynamic>[
          r.id,
          r.dateKey,
          r.sensorSteps,
          r.manualSteps,
          r.sensorSteps + r.manualSteps,
          r.distanceKm,
          r.activeMinutes,
          r.estimatedBurnKcal,
        ],
    ]);

    final String waterCsv = converter.convert(<List<dynamic>>[
      <String>[
        'id',
        'date_key',
        'volume_ml',
        'beverage_type',
        'effective_hydration_ml',
        'logged_at',
      ],
      for (final WaterLog r in waterRows)
        <dynamic>[
          r.id,
          r.dateKey,
          r.volumeMl,
          r.beverageType,
          r.effectiveHydrationMl,
          r.loggedAt.toUtc().toIso8601String(),
        ],
    ]);

    return <String, String>{
      'food_logs.csv': foodCsv,
      'weight_logs.csv': weightCsv,
      'step_logs.csv': stepCsv,
      'water_logs.csv': waterCsv,
    };
  }

  /// Combines food logs, weight logs, step logs, and water logs into a single
  /// spreadsheet-ready unified CSV string sorted chronologically by `date_key`.
  Future<String> exportLogsToCsv() async {
    const ListToCsvConverter converter = ListToCsvConverter();

    final List<FoodLog> foodRows = await (db.select(db.foodLogs)
          ..orderBy([
            (FoodLogs t) => OrderingTerm.asc(t.dateKey),
            (FoodLogs t) => OrderingTerm.asc(t.hourSlot),
          ]))
        .get();
    final List<WeightLog> weightRows = await (db.select(db.weightLogs)
          ..orderBy([(WeightLogs t) => OrderingTerm.asc(t.dateKey)]))
        .get();
    final List<StepLog> stepRows = await (db.select(db.stepLogs)
          ..orderBy([(StepLogs t) => OrderingTerm.asc(t.dateKey)]))
        .get();
    final List<WaterLog> waterRows = await (db.select(db.waterLogs)
          ..orderBy([
            (WaterLogs t) => OrderingTerm.asc(t.dateKey),
            (WaterLogs t) => OrderingTerm.asc(t.loggedAt),
          ]))
        .get();

    final List<List<dynamic>> combinedRows = <List<dynamic>>[];

    for (final FoodLog r in foodRows) {
      combinedRows.add(<dynamic>[
        'food_log',
        r.dateKey,
        r.loggedAt.toUtc().toIso8601String(),
        '${r.mealLabel} (${r.hourSlot.toString().padLeft(2, '0')}:00): ${r.foodNameSnapshot}',
        r.quantityG,
        'g',
        r.calories,
        r.proteinG,
        r.carbsG,
        r.fatG,
        r.fiberG,
        '',
        r.microsJson,
      ]);
    }

    for (final WeightLog r in weightRows) {
      combinedRows.add(<dynamic>[
        'weight_log',
        r.dateKey,
        r.createdAt.toUtc().toIso8601String(),
        'Scale Weight',
        r.rawWeightKg,
        'kg',
        '',
        '',
        '',
        '',
        '',
        r.trendWeightKg,
        r.note ?? (r.bodyFatPct != null ? 'BF% ${r.bodyFatPct}' : ''),
      ]);
    }

    for (final StepLog r in stepRows) {
      combinedRows.add(<dynamic>[
        'step_log',
        r.dateKey,
        '${r.dateKey}T23:59:59Z',
        'Daily Steps',
        r.sensorSteps + r.manualSteps,
        'steps',
        r.estimatedBurnKcal,
        '',
        '',
        '',
        '',
        r.distanceKm,
        'sensor=${r.sensorSteps};manual=${r.manualSteps};active_min=${r.activeMinutes}',
      ]);
    }

    for (final WaterLog r in waterRows) {
      combinedRows.add(<dynamic>[
        'water_log',
        r.dateKey,
        r.loggedAt.toUtc().toIso8601String(),
        'Hydration (${r.beverageType})',
        r.volumeMl,
        'ml',
        '',
        '',
        '',
        '',
        '',
        r.effectiveHydrationMl,
        'effective_ml=${r.effectiveHydrationMl}',
      ]);
    }

    combinedRows.sort((List<dynamic> a, List<dynamic> b) {
      final int dateCmp = a[1].toString().compareTo(b[1].toString());
      if (dateCmp != 0) return dateCmp;
      return a[2].toString().compareTo(b[2].toString());
    });

    return converter.convert(<List<dynamic>>[
      <String>[
        'record_type',
        'date_key',
        'timestamp_utc',
        'label',
        'primary_value',
        'unit',
        'calories_kcal',
        'protein_g',
        'carbs_g',
        'fat_g',
        'fiber_g',
        'secondary_value',
        'details',
      ],
      ...combinedRows,
    ]);
  }

  /// Writes per-table CSV files (`food_logs.csv`, `weight_logs.csv`, `step_logs.csv`,
  /// `water_logs.csv`) plus a combined `nutrofactor_all_logs.csv` file.
  Future<List<File>> writeCsvExportFiles({Directory? targetDirectory}) async {
    final Map<String, String> csvMap = await exportLogsToCsvMap();
    final String unifiedCsv = await exportLogsToCsv();

    final Directory baseDir = targetDirectory ?? await getTemporaryDirectory();
    final String stamp = _fileTimestamp(DateTime.now());
    final Directory exportDir = Directory(
      p.join(baseDir.path, 'nutrofactor_csv_$stamp'),
    );
    await exportDir.create(recursive: true);

    final List<File> files = <File>[];
    for (final MapEntry<String, String> entry in csvMap.entries) {
      final File file = File(p.join(exportDir.path, entry.key));
      await file.writeAsString(entry.value, flush: true);
      files.add(file);
    }

    final File unifiedFile =
        File(p.join(exportDir.path, 'nutrofactor_all_logs.csv'));
    await unifiedFile.writeAsString(unifiedCsv, flush: true);
    files.add(unifiedFile);

    return files;
  }

  /// Writes all CSV log files to temporary storage and opens the OS share sheet.
  Future<ShareResult> exportAndShareCsv() async {
    final List<File> files = await writeCsvExportFiles();
    return Share.shareXFiles(
      files
          .map((File f) => XFile(f.path, mimeType: 'text/csv'))
          .toList(),
      subject: 'NutroFactor CSV Logs Export',
      text: 'NutroFactor food, weight, step & hydration CSV logs',
    );
  }

  // ---------------------------------------------------------------------------
  // SHA-256 PIN Lock Helpers (FlutterSecureStorage + UserProfiles.pinHash)
  // ---------------------------------------------------------------------------

  /// Computes a deterministic domain-separated SHA-256 hex digest for [pin].
  String hashPin(String pin) {
    final List<int> bytes = utf8.encode('$_pinHashDomain$pin');
    return sha256.convert(bytes).toString();
  }

  /// Hashes [pin] with SHA-256 and persists it to both secure storage and `UserProfiles`.
  Future<void> savePin(String pin) async {
    final String trimmed = pin.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(pin, 'pin', 'PIN must not be empty.');
    }
    final String digest = hashPin(trimmed);
    await db.profileDao.updatePinHash(digest);
    await _safeSecureWrite(_pinStorageKey, digest);
  }

  /// Verifies [pin] against the stored SHA-256 hash using constant-time comparison.
  Future<bool> verifyPin(String pin) async {
    final String? storedHash = await _readStoredPinHash();
    if (storedHash == null || storedHash.isEmpty) {
      return false;
    }
    final String candidateHash = hashPin(pin.trim());
    return _constantTimeEquals(storedHash, candidateHash);
  }

  /// Returns `true` if a vault PIN hash is currently configured.
  Future<bool> hasPin() async {
    final String? storedHash = await _readStoredPinHash();
    return storedHash != null && storedHash.isNotEmpty;
  }

  /// Removes the vault PIN hash from both secure storage and `UserProfiles`.
  Future<void> clearPin() async {
    await _safeSecureDelete(_pinStorageKey);
    await db.profileDao.updatePinHash(null);
  }

  // ---------------------------------------------------------------------------
  // Private Helpers
  // ---------------------------------------------------------------------------

  Future<String?> _readStoredPinHash() async {
    final String? secureHash = await _safeSecureRead(_pinStorageKey);
    if (secureHash != null && secureHash.isNotEmpty) {
      return secureHash;
    }
    final UserProfile? profile = await db.profileDao.getProfile();
    final String? dbHash = profile?.pinHash;
    if (dbHash != null && dbHash.isNotEmpty) {
      return dbHash;
    }
    return null;
  }

  Future<String?> _safeSecureRead(String key) async {
    try {
      return await _secureStorage.read(key: key);
    } on MissingPluginException {
      return null;
    }
  }

  Future<void> _safeSecureWrite(String key, String value) async {
    try {
      await _secureStorage.write(key: key, value: value);
    } on MissingPluginException {
      // Fallback safely to UserProfiles.pinHash in headless test environments.
    }
  }

  Future<void> _safeSecureDelete(String key) async {
    try {
      await _secureStorage.delete(key: key);
    } on MissingPluginException {
      // Fallback safely in headless test environments.
    }
  }

  static bool _constantTimeEquals(String a, String b) {
    final List<int> bytesA = utf8.encode(a);
    final List<int> bytesB = utf8.encode(b);
    if (bytesA.length != bytesB.length) {
      return false;
    }
    int diff = 0;
    for (int i = 0; i < bytesA.length; i++) {
      diff |= bytesA[i] ^ bytesB[i];
    }
    return diff == 0;
  }

  static bool _hasAnyKnownTableKey(Map<String, dynamic> map) {
    const Set<String> knownKeys = <String>{
      'userProfiles',
      'weightLogs',
      'expenditureLogs',
      'weeklyPrograms',
      'foodItems',
      'foodLogs',
      'stepLogs',
      'waterLogs',
      'fastingSessions',
      'bodyMeasurements',
      'dailyHabits',
    };
    return map.keys.any(knownKeys.contains);
  }

  static List<T> _parseTableRows<T>(
    dynamic rawList,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (rawList == null) {
      return <T>[];
    }
    if (rawList is! List<dynamic>) {
      throw const FormatException('Table entry in backup JSON must be a list.');
    }
    final List<T> result = <T>[];
    for (final dynamic item in rawList) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException(
          'Each row in backup JSON table list must be a JSON object.',
        );
      }
      result.add(fromJson(item));
    }
    return result;
  }

  static Map<String, dynamic> _userProfileToMap(UserProfile profile) {
    return <String, dynamic>{
      'id': profile.id,
      'name': profile.name,
      'sex': profile.sex,
      'age': profile.age,
      'heightCm': profile.heightCm,
      'activityMultiplier': profile.activityMultiplier,
      'unitSystem': profile.unitSystem,
      'goalType': profile.goalType,
      'targetWeeklyRatePct': profile.targetWeeklyRatePct,
      'coachingMode': profile.coachingMode,
      'macroPreset': profile.macroPreset,
      'proteinPerKg': profile.proteinPerKg,
      'dailyStepGoal': profile.dailyStepGoal,
      'dailyWaterGoalMl': profile.dailyWaterGoalMl,
      'autoWaterGoal': profile.autoWaterGoal,
      'waterReminderIntervalMins': profile.waterReminderIntervalMins,
      'waterRemindersEnabled': profile.waterRemindersEnabled,
      'wakeStartMinutes': profile.wakeStartMinutes,
      'wakeEndMinutes': profile.wakeEndMinutes,
      'highContrastMode': profile.highContrastMode,
      'pinHash': profile.pinHash,
      'onboardingCompleted': profile.onboardingCompleted,
      'darkThemeMode': profile.darkThemeMode,
      'studioColorMode': profile.studioColorMode,
      'dashboardLayoutJson': profile.dashboardLayoutJson,
      'pinnedNutrientsJson': profile.pinnedNutrientsJson,
      'chartAveragingMode': profile.chartAveragingMode,
      'alwaysActiveSteps': profile.alwaysActiveSteps,
      'stepSensitivity': profile.stepSensitivity,
      'strideLengthCm': profile.strideLengthCm,
      'goalWeightKg': profile.goalWeightKg,
    };
  }

  static UserProfile _userProfileFromMap(Map<String, dynamic> map) {
    final double? rawStride = _asNullableDouble(map['strideLengthCm']);
    final double? rawGoalWeight = _asNullableDouble(map['goalWeightKg']);
    return UserProfile(
      id: _asInt(map['id'], 1),
      name: _asString(map['name'], ''),
      sex: _asString(map['sex'], 'male'),
      age: _asInt(map['age'], 28),
      heightCm: _asDouble(map['heightCm'], 175.0),
      activityMultiplier: _asDouble(map['activityMultiplier'], 1.55),
      unitSystem: _asString(map['unitSystem'], 'metric'),
      goalType: _asString(map['goalType'], 'maintain'),
      targetWeeklyRatePct: _asDouble(map['targetWeeklyRatePct'], 0.0),
      coachingMode: _asString(map['coachingMode'], 'coached'),
      macroPreset: _asString(map['macroPreset'], 'balanced'),
      proteinPerKg: _asDouble(map['proteinPerKg'], 2.0),
      dailyStepGoal: _asInt(map['dailyStepGoal'], 10000),
      dailyWaterGoalMl: _asInt(map['dailyWaterGoalMl'], 3000),
      autoWaterGoal: _asBool(map['autoWaterGoal'], true),
      waterReminderIntervalMins:
          _asInt(map['waterReminderIntervalMins'], 90),
      waterRemindersEnabled: _asBool(map['waterRemindersEnabled'], true),
      wakeStartMinutes: _asInt(map['wakeStartMinutes'], 450),
      wakeEndMinutes: _asInt(map['wakeEndMinutes'], 1380),
      highContrastMode: _asBool(map['highContrastMode'], false),
      pinHash: _asNullableString(map['pinHash']),
      onboardingCompleted: _asBool(map['onboardingCompleted'], false),
      darkThemeMode: _asBool(map['darkThemeMode'], true),
      studioColorMode: _asBool(map['studioColorMode'], true),
      dashboardLayoutJson: _asJsonText(
        map['dashboardLayoutJson'],
        _defaultDashboardLayoutJson,
      ),
      pinnedNutrientsJson: _asJsonText(
        map['pinnedNutrientsJson'],
        _defaultPinnedNutrientsJson,
      ),
      chartAveragingMode:
          _normalizeChartAveragingMode(map['chartAveragingMode']),
      alwaysActiveSteps: _asBool(map['alwaysActiveSteps'], true),
      stepSensitivity: _normalizeStepSensitivity(map['stepSensitivity']),
      strideLengthCm:
          rawStride != null && rawStride > 0 ? rawStride : null,
      goalWeightKg:
          rawGoalWeight != null && rawGoalWeight > 0 ? rawGoalWeight : null,
    );
  }

  static DailyHabit _dailyHabitFromMap(Map<String, dynamic> map) {
    final int? id = _asNullableInt(map['id']);
    final String? dateKey = _asNullableString(map['dateKey']);
    if (id == null || dateKey == null) {
      throw const FormatException(
        'DailyHabit row in backup JSON is missing a valid "id" or "dateKey".',
      );
    }
    return DailyHabit(
      id: id,
      dateKey: dateKey,
      creatine: _asBool(map['creatine'], false),
      electrolytes: _asBool(map['electrolytes'], false),
      multivitamin: _asBool(map['multivitamin'], false),
      omega3: _asBool(map['omega3'], false),
      sleepHours: _asDouble(map['sleepHours'], 7.5),
      hungerScore: _asInt(map['hungerScore'], 3),
      energyScore: _asInt(map['energyScore'], 3),
      stressScore: _asInt(map['stressScore'], 3),
      dayLogStatus: _asString(map['dayLogStatus'], 'normal'),
      foodNote: _asString(map['foodNote'], ''),
    );
  }

  static Map<String, dynamic> _bodyMeasurementToMap(
    BodyMeasurement measurement,
  ) {
    return <String, dynamic>{
      'id': measurement.id,
      'dateKey': measurement.dateKey,
      'neckCm': measurement.neckCm,
      'chestCm': measurement.chestCm,
      'waistCm': measurement.waistCm,
      'hipsCm': measurement.hipsCm,
      'leftArmCm': measurement.leftArmCm,
      'rightArmCm': measurement.rightArmCm,
      'leftThighCm': measurement.leftThighCm,
      'rightThighCm': measurement.rightThighCm,
      'shouldersCm': measurement.shouldersCm,
      'forearmCm': measurement.forearmCm,
      'calfCm': measurement.calfCm,
      'navyBodyFatPct': measurement.navyBodyFatPct,
      'frontPhotoPath': measurement.frontPhotoPath,
      'sidePhotoPath': measurement.sidePhotoPath,
      'backPhotoPath': measurement.backPhotoPath,
    };
  }

  static BodyMeasurement _bodyMeasurementFromMap(Map<String, dynamic> map) {
    final int? id = _asNullableInt(map['id']);
    if (id == null) {
      throw const FormatException(
        'BodyMeasurement row in backup JSON is missing a valid "id".',
      );
    }
    final String? dateKey = _asNullableString(map['dateKey']);
    if (dateKey == null) {
      throw const FormatException(
        'BodyMeasurement row in backup JSON is missing a valid "dateKey".',
      );
    }
    return BodyMeasurement(
      id: id,
      dateKey: dateKey,
      neckCm: _asNullableDouble(map['neckCm']),
      chestCm: _asNullableDouble(map['chestCm']),
      waistCm: _asNullableDouble(map['waistCm']),
      hipsCm: _asNullableDouble(map['hipsCm']),
      leftArmCm: _asNullableDouble(map['leftArmCm']),
      rightArmCm: _asNullableDouble(map['rightArmCm']),
      leftThighCm: _asNullableDouble(map['leftThighCm']),
      rightThighCm: _asNullableDouble(map['rightThighCm']),
      shouldersCm: _asNullableDouble(map['shouldersCm']),
      forearmCm: _asNullableDouble(map['forearmCm']),
      calfCm: _asNullableDouble(map['calfCm']),
      navyBodyFatPct: _asNullableDouble(map['navyBodyFatPct']),
      frontPhotoPath: _asNullableString(map['frontPhotoPath']),
      sidePhotoPath: _asNullableString(map['sidePhotoPath']),
      backPhotoPath: _asNullableString(map['backPhotoPath']),
    );
  }

  static int? _asNullableInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString().trim());
  }

  static int _asInt(dynamic value, int fallback) {
    return _asNullableInt(value) ?? fallback;
  }

  static double? _asNullableDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString().trim());
  }

  static double _asDouble(dynamic value, double fallback) {
    return _asNullableDouble(value) ?? fallback;
  }

  static bool _asBool(dynamic value, bool fallback) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final String normalized = value.trim().toLowerCase();
      if (normalized == 'true' || normalized == '1') return true;
      if (normalized == 'false' || normalized == '0') return false;
    }
    return fallback;
  }

  static String? _asNullableString(dynamic value) {
    if (value == null) return null;
    final String str = value.toString().trim();
    return str.isEmpty ? null : str;
  }

  static String _asString(dynamic value, String fallback) {
    if (value == null) return fallback;
    return value.toString();
  }

  static String _asJsonText(dynamic value, String fallback) {
    if (value == null) return fallback;
    if (value is Map || value is List) {
      return jsonEncode(value);
    }
    final String str = value.toString().trim();
    return str.isEmpty ? fallback : str;
  }

  static String _normalizeChartAveragingMode(dynamic value) {
    final String normalized = (value ?? '').toString().trim().toUpperCase();
    return switch (normalized) {
      'D' || 'W' || 'M' => normalized,
      _ => 'D',
    };
  }

  static String _normalizeStepSensitivity(dynamic value) {
    final String normalized = (value ?? '').toString().trim().toLowerCase();
    return switch (normalized) {
      'strict' || 'balanced' || 'high' => normalized,
      _ => 'balanced',
    };
  }

  static String _fileTimestamp(DateTime dt) {
    final String y = dt.year.toString().padLeft(4, '0');
    final String m = dt.month.toString().padLeft(2, '0');
    final String d = dt.day.toString().padLeft(2, '0');
    final String hh = dt.hour.toString().padLeft(2, '0');
    final String mm = dt.minute.toString().padLeft(2, '0');
    final String ss = dt.second.toString().padLeft(2, '0');
    return '$y$m${d}_$hh$mm$ss';
  }
}
