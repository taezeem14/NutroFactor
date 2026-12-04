import 'package:drift/drift.dart';

import '../../../features/expenditure/macro_allocator.dart';
import '../app_database.dart';

part 'wellness_dao.g.dart';

/// Data Access Object for steps, smart hydration, intermittent fasting, and daily habits.
@DriftAccessor(tables: [StepLogs, WaterLogs, FastingSessions, DailyHabits])
class WellnessDao extends DatabaseAccessor<AppDatabase>
    with _$WellnessDaoMixin {
  WellnessDao(super.attachedDatabase);

  /// Returns the effective hydration retention multiplier for a beverage type.
  static double beverageHydrationFactor(String beverageType) {
    return switch (beverageType.toLowerCase().trim()) {
      'electrolytes' => 1.15,
      'tea' => 0.95,
      'coffee' => 0.80,
      'water' => 1.00,
      _ => 1.00,
    };
  }

  /// Calculates effective hydration volume in milliliters for [volumeMl] and [beverageType].
  static int computeEffectiveHydrationMl(int volumeMl, String beverageType) {
    if (volumeMl <= 0) return 0;
    return (volumeMl * beverageHydrationFactor(beverageType)).round();
  }

  // ---------------------------------------------------------------------------
  // Step Logs
  // ---------------------------------------------------------------------------

  /// Reactively watches the step summary for a single `'YYYY-MM-DD'` [dateKey].
  Stream<StepLog?> watchStepLogForDate(String dateKey) {
    return (select(stepLogs)
          ..where((StepLogs t) => t.dateKey.equals(dateKey))
          ..limit(1))
        .watchSingleOrNull();
  }

  /// Fetches the step summary for a single `'YYYY-MM-DD'` [dateKey].
  Future<StepLog?> getStepLogForDate(String dateKey) {
    return (select(stepLogs)
          ..where((StepLogs t) => t.dateKey.equals(dateKey))
          ..limit(1))
        .getSingleOrNull();
  }

  /// Reactively watches step logs across an inclusive date range ordered ascending.
  Stream<List<StepLog>> watchStepLogsRange(
    String startDateKey,
    String endDateKey,
  ) {
    return (select(stepLogs)
          ..where(
            (StepLogs t) =>
                t.dateKey.isBiggerOrEqualValue(startDateKey) &
                t.dateKey.isSmallerOrEqualValue(endDateKey),
          )
          ..orderBy([(StepLogs t) => OrderingTerm.asc(t.dateKey)]))
        .watch();
  }

  /// Inserts or partially updates a step summary keyed by `dateKey` or `id`.
  Future<int> upsertStepLog(StepLogsCompanion entry) {
    return transaction(() async {
      if (entry.dateKey.present) {
        final StepLog? existing = await getStepLogForDate(entry.dateKey.value);
        if (existing != null) {
          await (update(stepLogs)
                ..where((StepLogs t) => t.id.equals(existing.id)))
              .write(entry.copyWith(id: const Value.absent()));
          return existing.id;
        }
      } else if (entry.id.present) {
        final StepLog? existing = await (select(stepLogs)
              ..where((StepLogs t) => t.id.equals(entry.id.value))
              ..limit(1))
            .getSingleOrNull();
        if (existing != null) {
          await (update(stepLogs)
                ..where((StepLogs t) => t.id.equals(existing.id)))
              .write(entry.copyWith(id: const Value.absent()));
          return existing.id;
        }
      }
      return into(stepLogs).insert(entry);
    });
  }

  /// Adds [deltaSteps] to manual steps for [dateKey] and recalculates distance,
  /// active minutes, and estimated step calorie burn.
  Future<StepLog> addManualSteps({
    required String dateKey,
    required int deltaSteps,
    required double weightKg,
    required double heightCm,
    double? customStrideCm,
  }) {
    return transaction(() async {
      final StepLog? existing = await getStepLogForDate(dateKey);
      final int currentSensor = existing?.sensorSteps ?? 0;
      final int updatedManual =
          ((existing?.manualSteps ?? 0) + deltaSteps).clamp(0, 1000000);
      final int totalSteps = currentSensor + updatedManual;

      final double distanceKm = MacroAllocator.estimateStepDistanceKm(
        steps: totalSteps,
        heightCm: heightCm,
        customStrideCm: customStrideCm,
      );
      final int activeMinutes = MacroAllocator.estimateActiveMinutes(totalSteps);
      final double burnKcal = MacroAllocator.estimateStepCalories(
        steps: totalSteps,
        weightKg: weightKg,
      );

      await upsertStepLog(
        StepLogsCompanion(
          dateKey: Value(dateKey),
          sensorSteps: Value(currentSensor),
          manualSteps: Value(updatedManual),
          lastHardwareBootReading:
              Value(existing?.lastHardwareBootReading ?? 0),
          distanceKm: Value(distanceKm),
          activeMinutes: Value(activeMinutes),
          estimatedBurnKcal: Value(burnKcal),
        ),
      );
      return (await getStepLogForDate(dateKey))!;
    });
  }

  /// Persists hardware accelerometer step counts alongside [lastHardwareBootReading]
  /// and recomputes derived distance, active minutes, and calorie burn.
  Future<StepLog> updateSensorSteps({
    required String dateKey,
    required int sensorSteps,
    required int lastHardwareBootReading,
    required double weightKg,
    required double heightCm,
    double? customStrideCm,
  }) {
    return transaction(() async {
      final StepLog? existing = await getStepLogForDate(dateKey);
      final int safeSensor = sensorSteps < 0 ? 0 : sensorSteps;
      final int currentManual = existing?.manualSteps ?? 0;
      final int totalSteps = safeSensor + currentManual;

      final double distanceKm = MacroAllocator.estimateStepDistanceKm(
        steps: totalSteps,
        heightCm: heightCm,
        customStrideCm: customStrideCm,
      );
      final int activeMinutes = MacroAllocator.estimateActiveMinutes(totalSteps);
      final double burnKcal = MacroAllocator.estimateStepCalories(
        steps: totalSteps,
        weightKg: weightKg,
      );

      await upsertStepLog(
        StepLogsCompanion(
          dateKey: Value(dateKey),
          sensorSteps: Value(safeSensor),
          manualSteps: Value(currentManual),
          lastHardwareBootReading: Value(lastHardwareBootReading),
          distanceKm: Value(distanceKm),
          activeMinutes: Value(activeMinutes),
          estimatedBurnKcal: Value(burnKcal),
        ),
      );
      return (await getStepLogForDate(dateKey))!;
    });
  }

  // ---------------------------------------------------------------------------
  // Water Logs
  // ---------------------------------------------------------------------------

  /// Reactively watches hydration entries for a single date ordered newest first.
  Stream<List<WaterLog>> watchWaterLogsForDate(String dateKey) {
    return (select(waterLogs)
          ..where((WaterLogs t) => t.dateKey.equals(dateKey))
          ..orderBy([
            (WaterLogs t) => OrderingTerm.desc(t.loggedAt),
            (WaterLogs t) => OrderingTerm.desc(t.id),
          ]))
        .watch();
  }

  /// Reactively watches hydration entries across an inclusive date range ordered ascending.
  Stream<List<WaterLog>> watchWaterLogsRange(
    String startDateKey,
    String endDateKey,
  ) {
    return (select(waterLogs)
          ..where(
            (WaterLogs t) =>
                t.dateKey.isBiggerOrEqualValue(startDateKey) &
                t.dateKey.isSmallerOrEqualValue(endDateKey),
          )
          ..orderBy([
            (WaterLogs t) => OrderingTerm.asc(t.dateKey),
            (WaterLogs t) => OrderingTerm.asc(t.loggedAt),
          ]))
        .watch();
  }

  /// Logs a beverage entry and computes its effective hydration milliliters
  /// (`water` 1.00x, `electrolytes` 1.15x, `tea` 0.95x, `coffee` 0.80x).
  Future<int> insertWaterLog({
    required String dateKey,
    required int volumeMl,
    required String beverageType,
  }) {
    final int safeVolume = volumeMl < 0 ? 0 : volumeMl;
    final String normalizedType = beverageType.toLowerCase().trim().isEmpty
        ? 'water'
        : beverageType.toLowerCase().trim();
    final int effectiveMl =
        computeEffectiveHydrationMl(safeVolume, normalizedType);

    return into(waterLogs).insert(
      WaterLogsCompanion.insert(
        dateKey: dateKey,
        volumeMl: safeVolume,
        beverageType: Value(normalizedType),
        effectiveHydrationMl: effectiveMl,
      ),
    );
  }

  /// Deletes a hydration log entry by primary key [id].
  Future<int> deleteWaterLog(int id) {
    return (delete(waterLogs)..where((WaterLogs t) => t.id.equals(id))).go();
  }

  // ---------------------------------------------------------------------------
  // Intermittent Fasting Sessions
  // ---------------------------------------------------------------------------

  /// Reactively watches the currently active intermittent fasting session, if any.
  Stream<FastingSession?> watchActiveFastingSession() {
    return (select(fastingSessions)
          ..where((FastingSessions t) => t.isActive.equals(true))
          ..orderBy([
            (FastingSessions t) => OrderingTerm.desc(t.startedAt),
            (FastingSessions t) => OrderingTerm.desc(t.id),
          ])
          ..limit(1))
        .watchSingleOrNull();
  }

  /// Reactively watches recent fasting sessions ordered newest first.
  Stream<List<FastingSession>> watchFastingHistory({int limit = 20}) {
    return (select(fastingSessions)
          ..orderBy([
            (FastingSessions t) => OrderingTerm.desc(t.startedAt),
            (FastingSessions t) => OrderingTerm.desc(t.id),
          ])
          ..limit(limit))
        .watch();
  }

  /// Ends any previously active fast and starts a new intermittent fasting session.
  Future<int> startFast({
    required String protocol,
    required int targetHours,
    DateTime? startedAt,
  }) {
    return transaction(() async {
      final DateTime now = DateTime.now();
      await (update(fastingSessions)
            ..where((FastingSessions t) => t.isActive.equals(true)))
          .write(
        FastingSessionsCompanion(
          isActive: const Value(false),
          endedAt: Value(now),
        ),
      );
      return into(fastingSessions).insert(
        FastingSessionsCompanion.insert(
          protocol: protocol,
          targetHours: targetHours < 1 ? 1 : targetHours,
          startedAt: startedAt ?? now,
          isActive: const Value(true),
        ),
      );
    });
  }

  /// Completes all currently active fasting sessions with the current timestamp.
  Future<int> endActiveFast() {
    return (update(fastingSessions)
          ..where((FastingSessions t) => t.isActive.equals(true)))
        .write(
      FastingSessionsCompanion(
        isActive: const Value(false),
        endedAt: Value(DateTime.now()),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Daily Habits & Biofeedback
  // ---------------------------------------------------------------------------

  /// Reactively watches the supplement and biofeedback record for [dateKey].
  Stream<DailyHabit?> watchDailyHabitForDate(String dateKey) {
    return (select(dailyHabits)
          ..where((DailyHabits t) => t.dateKey.equals(dateKey))
          ..limit(1))
        .watchSingleOrNull();
  }

  /// Fetches the supplement and biofeedback record for [dateKey].
  Future<DailyHabit?> getDailyHabitForDate(String dateKey) {
    return (select(dailyHabits)
          ..where((DailyHabits t) => t.dateKey.equals(dateKey))
          ..limit(1))
        .getSingleOrNull();
  }

  /// Reactively watches daily habit rows across `[startDateKey, endDateKey]`.
  Stream<List<DailyHabit>> watchDailyHabitsRange(
    String startDateKey,
    String endDateKey,
  ) {
    return (select(dailyHabits)
          ..where(
            (DailyHabits t) =>
                t.dateKey.isBiggerOrEqualValue(startDateKey) &
                t.dateKey.isSmallerOrEqualValue(endDateKey),
          )
          ..orderBy([(DailyHabits t) => OrderingTerm.asc(t.dateKey)]))
        .watch();
  }

  /// Fetches daily habit rows once across `[startDateKey, endDateKey]`.
  Future<List<DailyHabit>> getDailyHabitsRange(
    String startDateKey,
    String endDateKey,
  ) {
    return (select(dailyHabits)
          ..where(
            (DailyHabits t) =>
                t.dateKey.isBiggerOrEqualValue(startDateKey) &
                t.dateKey.isSmallerOrEqualValue(endDateKey),
          )
          ..orderBy([(DailyHabits t) => OrderingTerm.asc(t.dateKey)]))
        .get();
  }

  /// Sets the MacroFactor-style day logging mode (`'normal'` | `'fasted'` | `'excluded'`).
  Future<void> setDayLogStatus(String dateKey, String status) async {
    final String safeStatus = switch (status.trim().toLowerCase()) {
      'fasted' || 'excluded' => status.trim().toLowerCase(),
      _ => 'normal',
    };
    await upsertDailyHabit(
      DailyHabitsCompanion(
        dateKey: Value<String>(dateKey),
        dayLogStatus: Value<String>(safeStatus),
      ),
    );
  }

  /// Saves the daily nutrition note for [dateKey].
  Future<void> setDailyFoodNote(String dateKey, String note) async {
    await upsertDailyHabit(
      DailyHabitsCompanion(
        dateKey: Value<String>(dateKey),
        foodNote: Value<String>(note.trim()),
      ),
    );
  }

  /// Inserts or partially updates a daily habit row keyed by `dateKey` or `id`.
  Future<int> upsertDailyHabit(DailyHabitsCompanion entry) {
    return transaction(() async {
      if (entry.dateKey.present) {
        final DailyHabit? existing =
            await getDailyHabitForDate(entry.dateKey.value);
        if (existing != null) {
          await (update(dailyHabits)
                ..where((DailyHabits t) => t.id.equals(existing.id)))
              .write(entry.copyWith(id: const Value.absent()));
          return existing.id;
        }
      } else if (entry.id.present) {
        final DailyHabit? existing = await (select(dailyHabits)
              ..where((DailyHabits t) => t.id.equals(entry.id.value))
              ..limit(1))
            .getSingleOrNull();
        if (existing != null) {
          await (update(dailyHabits)
                ..where((DailyHabits t) => t.id.equals(existing.id)))
              .write(entry.copyWith(id: const Value.absent()));
          return existing.id;
        }
      }
      return into(dailyHabits).insert(entry);
    });
  }
}
