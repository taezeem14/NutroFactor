import 'package:drift/drift.dart';

import '../../../features/expenditure/tdee_engine.dart';
import '../app_database.dart';

part 'expenditure_dao.g.dart';

/// Data Access Object for body weight logs, EWMA trend recomputation,
/// adaptive TDEE expenditure history, and weekly macro programs.
@DriftAccessor(tables: [WeightLogs, ExpenditureLogs, WeeklyPrograms])
class ExpenditureDao extends DatabaseAccessor<AppDatabase>
    with _$ExpenditureDaoMixin {
  ExpenditureDao(super.attachedDatabase);

  // ---------------------------------------------------------------------------
  // Weight Logs & EWMA Trend Engine
  // ---------------------------------------------------------------------------

  /// Reactively watches up to [limit] weight logs ordered newest first (`dateKey DESC`).
  Stream<List<WeightLog>> watchWeightLogs({int limit = 180}) {
    return (select(weightLogs)
          ..orderBy([(WeightLogs t) => OrderingTerm.desc(t.dateKey)])
          ..limit(limit))
        .watch();
  }

  /// Fetches the complete weight history ordered chronologically (`dateKey ASC`).
  Future<List<WeightLog>> getWeightLogsAsc() {
    return (select(weightLogs)
          ..orderBy([(WeightLogs t) => OrderingTerm.asc(t.dateKey)]))
        .get();
  }

  /// Fetches the most recent weight log entry, or `null` when none exist.
  Future<WeightLog?> getLatestWeightLog() {
    return (select(weightLogs)
          ..orderBy([(WeightLogs t) => OrderingTerm.desc(t.dateKey)])
          ..limit(1))
        .getSingleOrNull();
  }

  /// Saves or updates a scale weigh-in for [dateKey] and immediately recomputes
  /// the entire gap-interpolated EWMA trend weight series across all logged dates.
  Future<int> upsertWeightLog({
    required String dateKey,
    required double rawWeightKg,
    double? bodyFatPct,
    String? note,
  }) {
    return transaction(() async {
      final WeightLog? existing = await (select(weightLogs)
            ..where((WeightLogs t) => t.dateKey.equals(dateKey))
            ..limit(1))
          .getSingleOrNull();

      final int rowId;
      if (existing != null) {
        await (update(weightLogs)
              ..where((WeightLogs t) => t.id.equals(existing.id)))
            .write(
          WeightLogsCompanion(
            rawWeightKg: Value(rawWeightKg),
            bodyFatPct: bodyFatPct != null
                ? Value(bodyFatPct)
                : const Value.absent(),
            note: note != null ? Value(note) : const Value.absent(),
          ),
        );
        rowId = existing.id;
      } else {
        rowId = await into(weightLogs).insert(
          WeightLogsCompanion.insert(
            dateKey: dateKey,
            rawWeightKg: rawWeightKg,
            trendWeightKg: rawWeightKg,
            bodyFatPct: Value(bodyFatPct),
            note: Value(note),
          ),
        );
      }

      await recomputeAllTrendWeights();
      return rowId;
    });
  }

  /// Deletes a weight log by primary key [id] and recomputes remaining EWMA trends.
  Future<int> deleteWeightLog(int id) {
    return transaction(() async {
      final int deleted = await (delete(weightLogs)
            ..where((WeightLogs t) => t.id.equals(id)))
          .go();
      if (deleted > 0) {
        await recomputeAllTrendWeights();
      }
      return deleted;
    });
  }

  /// Recomputes `trendWeightKg` across every row in `WeightLogs` using
  /// [TdeeEngine.recomputeTrendSeries] and persists changed rows in a batch.
  Future<void> recomputeAllTrendWeights() async {
    final List<WeightLog> rows = await getWeightLogsAsc();
    if (rows.isEmpty) {
      return;
    }

    final List<WeightPoint> rawPoints = rows
        .map(
          (WeightLog row) => WeightPoint(
            date: AppDatabase.parseDateKey(row.dateKey),
            rawWeightKg: row.rawWeightKg,
          ),
        )
        .toList();

    final List<WeightPoint> smoothed =
        TdeeEngine.recomputeTrendSeries(rawPoints);

    final Map<String, double> trendByDateKey = <String, double>{
      for (final WeightPoint point in smoothed)
        AppDatabase.formatDateKey(point.date): point.effectiveWeightKg,
    };

    await batch((Batch b) {
      for (final WeightLog row in rows) {
        final double? computedTrend = trendByDateKey[row.dateKey];
        if (computedTrend != null &&
            (row.trendWeightKg - computedTrend).abs() > 1e-6) {
          b.update(
            weightLogs,
            WeightLogsCompanion(trendWeightKg: Value(computedTrend)),
            where: ($WeightLogsTable t) => t.id.equals(row.id),
          );
        }
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Adaptive Expenditure (TDEE) Logs
  // ---------------------------------------------------------------------------

  /// Reactively watches up to [limit] expenditure snapshots ordered newest first.
  Stream<List<ExpenditureLog>> watchExpenditureLogs({int limit = 180}) {
    return (select(expenditureLogs)
          ..orderBy([(ExpenditureLogs t) => OrderingTerm.desc(t.dateKey)])
          ..limit(limit))
        .watch();
  }

  /// Fetches all expenditure snapshots ordered chronologically (`dateKey ASC`).
  Future<List<ExpenditureLog>> getExpenditureLogsAsc() {
    return (select(expenditureLogs)
          ..orderBy([(ExpenditureLogs t) => OrderingTerm.asc(t.dateKey)]))
        .get();
  }

  /// Fetches the latest adaptive expenditure record, or `null` if uninitialized.
  Future<ExpenditureLog?> getLatestExpenditure() {
    return (select(expenditureLogs)
          ..orderBy([(ExpenditureLogs t) => OrderingTerm.desc(t.dateKey)])
          ..limit(1))
        .getSingleOrNull();
  }

  /// Inserts or partially updates an expenditure snapshot keyed by `dateKey` or `id`.
  Future<int> upsertExpenditureLog(ExpenditureLogsCompanion entry) {
    return transaction(() async {
      if (entry.dateKey.present) {
        final ExpenditureLog? existing = await (select(expenditureLogs)
              ..where((ExpenditureLogs t) => t.dateKey.equals(entry.dateKey.value))
              ..limit(1))
            .getSingleOrNull();
        if (existing != null) {
          await (update(expenditureLogs)
                ..where((ExpenditureLogs t) => t.id.equals(existing.id)))
              .write(entry.copyWith(id: const Value.absent()));
          return existing.id;
        }
      } else if (entry.id.present) {
        final ExpenditureLog? existing = await (select(expenditureLogs)
              ..where((ExpenditureLogs t) => t.id.equals(entry.id.value))
              ..limit(1))
            .getSingleOrNull();
        if (existing != null) {
          await (update(expenditureLogs)
                ..where((ExpenditureLogs t) => t.id.equals(existing.id)))
              .write(entry.copyWith(id: const Value.absent()));
          return existing.id;
        }
      }
      return into(expenditureLogs).insert(entry);
    });
  }

  // ---------------------------------------------------------------------------
  // Weekly Macro Programs
  // ---------------------------------------------------------------------------

  /// Reactively watches the latest active weekly macro program.
  Stream<WeeklyProgram?> watchLatestProgram() {
    return (select(weeklyPrograms)
          ..orderBy([
            (WeeklyPrograms t) => OrderingTerm.desc(t.weekStartDateKey),
            (WeeklyPrograms t) => OrderingTerm.desc(t.id),
          ])
          ..limit(1))
        .watchSingleOrNull();
  }

  /// Fetches the latest active weekly macro program once.
  Future<WeeklyProgram?> getLatestProgram() {
    return (select(weeklyPrograms)
          ..orderBy([
            (WeeklyPrograms t) => OrderingTerm.desc(t.weekStartDateKey),
            (WeeklyPrograms t) => OrderingTerm.desc(t.id),
          ])
          ..limit(1))
        .getSingleOrNull();
  }

  /// Saves a weekly macro program, updating the existing row when `id` or
  /// `weekStartDateKey` already exists so same-week edits stay deduplicated.
  Future<int> saveWeeklyProgram(WeeklyProgramsCompanion entry) {
    return transaction(() async {
      if (entry.id.present) {
        final WeeklyProgram? existing = await (select(weeklyPrograms)
              ..where((WeeklyPrograms t) => t.id.equals(entry.id.value))
              ..limit(1))
            .getSingleOrNull();
        if (existing != null) {
          await (update(weeklyPrograms)
                ..where((WeeklyPrograms t) => t.id.equals(existing.id)))
              .write(entry.copyWith(id: const Value.absent()));
          return existing.id;
        }
      }

      if (entry.weekStartDateKey.present) {
        final WeeklyProgram? existing = await (select(weeklyPrograms)
              ..where(
                (WeeklyPrograms t) =>
                    t.weekStartDateKey.equals(entry.weekStartDateKey.value),
              )
              ..orderBy([(WeeklyPrograms t) => OrderingTerm.desc(t.id)])
              ..limit(1))
            .getSingleOrNull();
        if (existing != null) {
          await (update(weeklyPrograms)
                ..where((WeeklyPrograms t) => t.id.equals(existing.id)))
              .write(entry.copyWith(id: const Value.absent()));
          return existing.id;
        }
      }

      return into(weeklyPrograms).insert(entry);
    });
  }

  // ---------------------------------------------------------------------------
  // End-to-End Adaptive TDEE Solver Integration
  // ---------------------------------------------------------------------------

  /// Runs [TdeeEngine.solveAdaptiveTdee] against recent logged calorie totals
  /// and EWMA trend weights as of [asOfDate] (defaulting to today), stores the
  /// resulting snapshot into `ExpenditureLogs`, and returns [TdeeUpdateResult].
  Future<TdeeUpdateResult> recalculateAndStoreTdee({
    required UserProfile profile,
    DateTime? asOfDate,
    bool isCheckIn = false,
  }) async {
    final DateTime rawDate = asOfDate ?? DateTime.now();
    final DateTime normalizedDate =
        DateTime(rawDate.year, rawDate.month, rawDate.day);
    final String dateKey = AppDatabase.formatDateKey(normalizedDate);

    final List<WeightLog> allWeights = await getWeightLogsAsc();
    final List<WeightLog> eligibleWeights = allWeights
        .where((WeightLog w) => w.dateKey.compareTo(dateKey) <= 0)
        .toList();

    final WeightLog? latestWeight = eligibleWeights.isNotEmpty
        ? eligibleWeights.last
        : (allWeights.isNotEmpty ? allWeights.last : null);
    final double referenceWeightKg = latestWeight?.trendWeightKg ?? 75.0;

    double? latestBodyFatPct;
    for (int i = eligibleWeights.length - 1; i >= 0; i--) {
      final double? bf = eligibleWeights[i].bodyFatPct;
      if (bf != null && bf > 0) {
        latestBodyFatPct = bf;
        break;
      }
    }

    final double bmrKcal = TdeeEngine.calculateBmr(
      weightKg: referenceWeightKg,
      heightCm: profile.heightCm,
      age: profile.age,
      sex: profile.sex,
      bodyFatPct: latestBodyFatPct,
    );

    final double coldStartTdee = TdeeEngine.calculateColdStartTdee(
      weightKg: referenceWeightKg,
      heightCm: profile.heightCm,
      age: profile.age,
      sex: profile.sex,
      activityMultiplier: profile.activityMultiplier,
      bodyFatPct: latestBodyFatPct,
    );

    // Anchor prior TDEE to the most recent day strictly preceding [dateKey]
    // so repeated recalculations on the same day remain idempotent.
    final ExpenditureLog? priorExpenditure = await (select(expenditureLogs)
          ..where((ExpenditureLogs t) => t.dateKey.isSmallerThanValue(dateKey))
          ..orderBy([(ExpenditureLogs t) => OrderingTerm.desc(t.dateKey)])
          ..limit(1))
        .getSingleOrNull();

    final double previousTdeeKcal =
        priorExpenditure?.expenditureKcal ?? coldStartTdee;

    final WeeklyProgram? latestProgram = await getLatestProgram();
    final double targetCaloriesKcal =
        (latestProgram?.baseCalories ?? previousTdeeKcal.round()).toDouble();

    // Fetch a 28-day calorie window to support both 14d base and 21d stabilization.
    final String lookbackStartKey = AppDatabase.formatDateKey(
      normalizedDate.subtract(const Duration(days: 28)),
    );
    final Map<String, double> dailyCalories = await attachedDatabase
        .nutritionDao
        .getDailyCalorieTotals(lookbackStartKey, dateKey);
    final List<DailyHabit> habitFlags = await attachedDatabase.wellnessDao
        .getDailyHabitsRange(lookbackStartKey, dateKey);

    final Set<DateTime> fastedDates = <DateTime>{};
    final Set<DateTime> excludedDates = <DateTime>{};
    for (final DailyHabit h in habitFlags) {
      if (h.dayLogStatus == 'fasted') {
        fastedDates.add(AppDatabase.parseDateKey(h.dateKey));
      } else if (h.dayLogStatus == 'excluded') {
        excludedDates.add(AppDatabase.parseDateKey(h.dateKey));
      }
    }

    final List<DailyIntakePoint> recentIntakes = dailyCalories.entries
        .map(
          (MapEntry<String, double> entry) => DailyIntakePoint(
            date: AppDatabase.parseDateKey(entry.key),
            calories: entry.value,
          ),
        )
        .toList();

    final List<WeightPoint> trendWeights = eligibleWeights
        .map(
          (WeightLog row) => WeightPoint(
            date: AppDatabase.parseDateKey(row.dateKey),
            rawWeightKg: row.rawWeightKg,
            trendWeightKg: row.trendWeightKg,
          ),
        )
        .toList();

    final TdeeUpdateResult result = TdeeEngine.solveAdaptiveTdee(
      previousTdeeKcal: previousTdeeKcal,
      bmrKcal: bmrKcal,
      targetCaloriesKcal: targetCaloriesKcal,
      recentIntakes: recentIntakes,
      trendWeights: trendWeights,
      asOfDate: normalizedDate,
      fastedDates: fastedDates,
      excludedDates: excludedDates,
    );

    final ExpenditureLog? existingToday = await (select(expenditureLogs)
          ..where((ExpenditureLogs t) => t.dateKey.equals(dateKey))
          ..limit(1))
        .getSingleOrNull();
    final bool preservedCheckIn =
        isCheckIn || (existingToday?.isCheckIn ?? false);

    await upsertExpenditureLog(
      ExpenditureLogsCompanion(
        dateKey: Value(dateKey),
        expenditureKcal: Value(result.expenditureKcal),
        confidenceScore: Value(result.confidenceScore),
        rolling14dIntakeKcal: Value(result.rolling14dIntakeKcal),
        rolling14dWeightDeltaKg: Value(result.rolling14dWeightDeltaKg),
        isCheckIn: Value(preservedCheckIn),
      ),
    );

    return result;
  }
}
