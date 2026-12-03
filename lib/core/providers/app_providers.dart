import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutrofactor/core/database/app_database.dart';
import 'package:nutrofactor/core/database/database_providers.dart';
import 'package:nutrofactor/core/services/notification_service.dart';
import 'package:nutrofactor/core/services/pedometer_service.dart';
import 'package:nutrofactor/features/expenditure/macro_allocator.dart';
import 'package:nutrofactor/features/expenditure/tdee_engine.dart';

export 'package:nutrofactor/core/database/database_providers.dart';

/// Singleton notification scheduler provider.
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

/// Hardware pedometer stream service provider.
final pedometerServiceProvider = Provider<PedometerService>((ref) {
  final service = PedometerService();
  ref.onDispose(() {
    service.dispose();
  });
  return service;
});

/// Currently selected calendar day across Dashboard & Food Log.
final selectedDateProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
});

/// Formatted `'YYYY-MM-DD'` date key for the currently selected day.
final selectedDateKeyProvider = Provider<String>((ref) {
  return AppDatabase.formatDateKey(ref.watch(selectedDateProvider));
});

/// Bottom navigation bar tab index (0=Dashboard, 1=Food Log, 2=Analytics, 3=Strategy, 4=Wellness).
final navTabIndexProvider = StateProvider<int>((ref) => 0);

/// Reactive food logs for the currently selected date.
final selectedDayFoodLogsProvider = StreamProvider<List<FoodLog>>((ref) {
  final dateKey = ref.watch(selectedDateKeyProvider);
  return ref.watch(nutritionDaoProvider).watchFoodLogsForDate(dateKey);
});

/// Reactive step log for the currently selected date.
final selectedDayStepLogProvider = StreamProvider<StepLog?>((ref) {
  final dateKey = ref.watch(selectedDateKeyProvider);
  return ref.watch(wellnessDaoProvider).watchStepLogForDate(dateKey);
});

/// Reactive water logs for the currently selected date.
final selectedDayWaterLogsProvider = StreamProvider<List<WaterLog>>((ref) {
  final dateKey = ref.watch(selectedDateKeyProvider);
  return ref.watch(wellnessDaoProvider).watchWaterLogsForDate(dateKey);
});

/// Reactive daily biofeedback & supplement habits for the currently selected date.
final selectedDayHabitProvider = StreamProvider<DailyHabit?>((ref) {
  final dateKey = ref.watch(selectedDateKeyProvider);
  return ref.watch(wellnessDaoProvider).watchDailyHabitForDate(dateKey);
});

/// Reactive body circumference & photo vault entries (newest first).
final bodyMeasurementsStreamProvider =
    StreamProvider<List<BodyMeasurement>>((ref) {
  return ref.watch(metricsDaoProvider).watchBodyMeasurements(limit: 90);
});

/// Reactive fasting history entries.
final fastingHistoryStreamProvider =
    StreamProvider<List<FastingSession>>((ref) {
  return ref.watch(wellnessDaoProvider).watchFastingHistory(limit: 30);
});

/// Aggregated macros & micronutrients for a single day.
class DailyMacroTotals {
  const DailyMacroTotals({
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.fiberG,
    required this.micros,
    required this.itemCount,
  });

  static const DailyMacroTotals empty = DailyMacroTotals(
    calories: 0,
    proteinG: 0,
    carbsG: 0,
    fatG: 0,
    fiberG: 0,
    micros: <String, double>{},
    itemCount: 0,
  );

  final double calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double fiberG;
  final Map<String, double> micros;
  final int itemCount;
}

/// Computes live aggregated macros & 12+ micronutrients for the selected date.
final selectedDayMacroTotalsProvider = Provider<DailyMacroTotals>((ref) {
  final logs = ref.watch(selectedDayFoodLogsProvider).valueOrNull;
  if (logs == null || logs.isEmpty) {
    return DailyMacroTotals.empty;
  }

  double calories = 0;
  double protein = 0;
  double carbs = 0;
  double fat = 0;
  double fiber = 0;
  final micros = <String, double>{};

  for (final log in logs) {
    calories += log.calories;
    protein += log.proteinG;
    carbs += log.carbsG;
    fat += log.fatG;
    fiber += log.fiberG;
    if (log.microsJson.isNotEmpty && log.microsJson != '{}') {
      try {
        final decoded = jsonDecode(log.microsJson);
        if (decoded is Map<String, dynamic>) {
          for (final entry in decoded.entries) {
            final numVal = entry.value;
            if (numVal is num) {
              micros[entry.key] = (micros[entry.key] ?? 0.0) + numVal.toDouble();
            }
          }
        }
      } catch (_) {
        // Ignore malformed custom micro JSON safely.
      }
    }
  }

  return DailyMacroTotals(
    calories: calories,
    proteinG: protein,
    carbsG: carbs,
    fatG: fat,
    fiberG: fiber,
    micros: micros,
    itemCount: logs.length,
  );
});

/// Latest EWMA trend weight (or sensible 75 kg baseline before first weigh-in).
final latestTrendWeightKgProvider = Provider<double>((ref) {
  final weights = ref.watch(weightLogsStreamProvider).valueOrNull;
  if (weights == null || weights.isEmpty) return 75.0;
  return weights.first.trendWeightKg;
});

/// Latest raw scale weight (nullable if never logged).
final latestWeightLogProvider = Provider<WeightLog?>((ref) {
  final weights = ref.watch(weightLogsStreamProvider).valueOrNull;
  if (weights == null || weights.isEmpty) return null;
  return weights.first;
});

/// Latest expenditure log (nullable before onboarding/seed).
final latestExpenditureLogProvider = Provider<ExpenditureLog?>((ref) {
  final logs = ref.watch(expenditureLogsStreamProvider).valueOrNull;
  if (logs == null || logs.isEmpty) return null;
  return logs.first;
});

/// Parses a `WeeklyProgram.dayMultipliersJson` map cleanly into `{1..7}`.
Map<int, double> parseDayMultipliersJson(String? rawJson) {
  final result = MacroAllocator.defaultDayMultipliers();
  if (rawJson == null || rawJson.isEmpty) return result;
  try {
    final decoded = jsonDecode(rawJson);
    if (decoded is Map<String, dynamic>) {
      for (final entry in decoded.entries) {
        final key = int.tryParse(entry.key);
        final val = entry.value;
        if (key != null && key >= 1 && key <= 7 && val is num) {
          result[key] = val.toDouble();
        }
      }
    }
  } catch (_) {
    // Fallback to uniform 1.0 multipliers.
  }
  return result;
}

/// Encodes `{1..7}` day multipliers cleanly to JSON.
String encodeDayMultipliersJson(Map<int, double> multipliers) {
  final stringMap = <String, double>{
    for (int d = 1; d <= 7; d++)
      '$d': double.parse((multipliers[d] ?? 1.0).toStringAsFixed(4)),
  };
  return jsonEncode(stringMap);
}

/// Effective calorie & macro targets for the currently selected weekday,
/// honoring Collaborative Mode day-shifting multipliers.
final effectiveDayTargetsProvider = Provider<MacroTargets>((ref) {
  final selectedDate = ref.watch(selectedDateProvider);
  final program = ref.watch(latestProgramStreamProvider).valueOrNull;
  final profile = ref.watch(userProfileStreamProvider).valueOrNull;
  final latestExp = ref.watch(latestExpenditureLogProvider);
  final trendWeightKg = ref.watch(latestTrendWeightKgProvider);

  if (program != null) {
    final base = MacroTargets(
      calories: program.baseCalories,
      proteinG: program.proteinG,
      carbsG: program.carbsG,
      fatG: program.fatG,
      dailyCaloricDelta: 0,
      floorApplied: false,
    );
    final multipliers = parseDayMultipliersJson(program.dayMultipliersJson);
    return MacroAllocator.targetsForWeekday(
      baseTargets: base,
      multipliers: multipliers,
      weekday: selectedDate.weekday,
    );
  }

  final tdee = latestExp?.expenditureKcal ??
      (profile != null
          ? TdeeEngine.calculateColdStartTdee(
              weightKg: trendWeightKg,
              heightCm: profile.heightCm,
              age: profile.age,
              sex: profile.sex,
              activityMultiplier: profile.activityMultiplier,
            )
          : 2250.0);

  return MacroAllocator.allocate(
    tdeeKcal: tdee,
    trendWeightKg: trendWeightKg,
    sex: profile?.sex ?? 'male',
    goalType: profile?.goalType ?? 'maintain',
    targetWeeklyRatePct: profile?.targetWeeklyRatePct ?? 0.0,
    macroPreset: profile?.macroPreset ?? 'balanced',
    proteinPerKg: profile?.proteinPerKg ?? 2.0,
  );
});

/// Total effective hydration (ml) for the currently selected date.
final selectedDayEffectiveWaterMlProvider = Provider<int>((ref) {
  final logs = ref.watch(selectedDayWaterLogsProvider).valueOrNull;
  if (logs == null || logs.isEmpty) return 0;
  return logs.fold<int>(0, (sum, item) => sum + item.effectiveHydrationMl);
});

/// Total steps (sensor + manual) for the currently selected date.
final selectedDayTotalStepsProvider = Provider<int>((ref) {
  final log = ref.watch(selectedDayStepLogProvider).valueOrNull;
  if (log == null) return 0;
  return log.sensorSteps + log.manualSteps;
});

/// Dynamic or manual daily hydration goal (ml) for the currently selected date.
final effectiveWaterGoalMlProvider = Provider<int>((ref) {
  final profile = ref.watch(userProfileStreamProvider).valueOrNull;
  if (profile == null) return 3000;
  if (!profile.autoWaterGoal) return profile.dailyWaterGoalMl;
  final weightKg = ref.watch(latestTrendWeightKgProvider);
  final steps = ref.watch(selectedDayTotalStepsProvider);
  return MacroAllocator.calculateDynamicWaterGoalMl(
    weightKg: weightKg,
    steps: steps,
  );
});

/// Cross-feature action coordinator for logging, recalculation, reminders & sensors.
class NutroActions {
  const NutroActions(this._ref);

  final Ref _ref;

  Future<void> syncHydrationReminders() async {
    final profile = await _ref.read(profileDaoProvider).getProfile();
    if (profile == null) return;

    final todayKey = AppDatabase.formatDateKey(DateTime.now());
    final waterLogs =
        await _ref.read(wellnessDaoProvider).watchWaterLogsForDate(todayKey).first;
    final currentWaterMl =
        waterLogs.fold<int>(0, (s, e) => s + e.effectiveHydrationMl);

    int goalMl = profile.dailyWaterGoalMl;
    if (profile.autoWaterGoal) {
      final latestWeight =
          await _ref.read(expenditureDaoProvider).getLatestWeightLog();
      final stepLog =
          await _ref.read(wellnessDaoProvider).getStepLogForDate(todayKey);
      final steps = (stepLog?.sensorSteps ?? 0) + (stepLog?.manualSteps ?? 0);
      goalMl = MacroAllocator.calculateDynamicWaterGoalMl(
        weightKg: latestWeight?.trendWeightKg ?? 75.0,
        steps: steps,
      );
    }

    await _ref.read(notificationServiceProvider).scheduleHydrationReminders(
          enabled: profile.waterRemindersEnabled,
          currentWaterMl: currentWaterMl,
          goalWaterMl: goalMl,
          intervalMins: profile.waterReminderIntervalMins,
          wakeStartMinutes: profile.wakeStartMinutes,
          wakeEndMinutes: profile.wakeEndMinutes,
        );
  }

  Future<int> logWater({
    required int volumeMl,
    required String beverageType,
    String? dateKey,
  }) async {
    final String key = dateKey ?? _ref.read(selectedDateKeyProvider);
    final id = await _ref.read(wellnessDaoProvider).insertWaterLog(
          dateKey: key,
          volumeMl: volumeMl,
          beverageType: beverageType,
        );
    await syncHydrationReminders();
    return id;
  }

  Future<void> deleteWaterLog(int id) async {
    await _ref.read(wellnessDaoProvider).deleteWaterLog(id);
    await syncHydrationReminders();
  }

  Future<void> logWeight({
    required double rawWeightKg,
    String? dateKey,
    double? bodyFatPct,
    String? note,
  }) async {
    final String key = dateKey ?? _ref.read(selectedDateKeyProvider);
    await _ref.read(expenditureDaoProvider).upsertWeightLog(
          dateKey: key,
          rawWeightKg: rawWeightKg,
          bodyFatPct: bodyFatPct,
          note: note,
        );
    await refreshExpenditure();
  }

  Future<void> addManualSteps(int deltaSteps, {String? dateKey}) async {
    final String key = dateKey ?? _ref.read(selectedDateKeyProvider);
    final profile = await _ref.read(profileDaoProvider).getProfile();
    final latestWeight =
        await _ref.read(expenditureDaoProvider).getLatestWeightLog();
    await _ref.read(wellnessDaoProvider).addManualSteps(
          dateKey: key,
          deltaSteps: deltaSteps,
          weightKg: latestWeight?.trendWeightKg ?? 75.0,
          heightCm: profile?.heightCm ?? 175.0,
        );
    await syncHydrationReminders();
  }

  Future<TdeeUpdateResult?> refreshExpenditure({
    DateTime? asOfDate,
    bool isCheckIn = false,
  }) async {
    final profile = await _ref.read(profileDaoProvider).getProfile();
    if (profile == null) return null;
    return _ref.read(expenditureDaoProvider).recalculateAndStoreTdee(
          profile: profile,
          asOfDate: asOfDate ?? DateTime.now(),
          isCheckIn: isCheckIn,
        );
  }

  Future<bool> startPedometerBridge() async {
    final pedometer = _ref.read(pedometerServiceProvider);
    return pedometer.startListening(
      onStepUpdate: (update) async {
        final profile = await _ref.read(profileDaoProvider).getProfile();
        final latestWeight =
            await _ref.read(expenditureDaoProvider).getLatestWeightLog();
        await _ref.read(wellnessDaoProvider).updateSensorSteps(
              dateKey: update.dateKey,
              sensorSteps: update.todaySensorSteps,
              lastHardwareBootReading: update.rawBootReading,
              weightKg: latestWeight?.trendWeightKg ?? 75.0,
              heightCm: profile?.heightCm ?? 175.0,
            );
      },
    );
  }
}

final nutroActionsProvider = Provider<NutroActions>((ref) => NutroActions(ref));
