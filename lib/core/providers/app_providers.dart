import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutrofactor/core/database/app_database.dart';
import 'package:nutrofactor/core/database/database_providers.dart';
import 'package:nutrofactor/core/services/home_widget_service.dart';
import 'package:nutrofactor/core/services/notification_service.dart';
import 'package:nutrofactor/core/services/pedometer_service.dart';
import 'package:nutrofactor/features/expenditure/macro_allocator.dart';
import 'package:nutrofactor/features/expenditure/tdee_engine.dart';

export 'package:nutrofactor/core/database/database_providers.dart';

/// Singleton notification scheduler provider.
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

/// Android home-screen widget & quick tile synchronization service provider.
final homeWidgetServiceProvider = Provider<HomeWidgetSyncService>((ref) {
  return const HomeWidgetSyncService();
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
    age: profile?.age,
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

/// Live hardware/native step update stream provider.
final latestStepUpdateProvider = StreamProvider<StepUpdate>((ref) {
  return ref.watch(pedometerServiceProvider).stepUpdates;
});

/// Canonical modular dashboard module identifiers supporting reordering & visibility.
class DashboardLayoutConfig {
  const DashboardLayoutConfig({
    required this.order,
    required this.hidden,
  });

  static const List<String> allModuleIds = <String>[
    'primary_focus',
    'insights',
    'pinned_nutrients',
    'macro_rings',
    'expenditure',
    'steps',
    'hydration',
    'habits',
  ];

  static const DashboardLayoutConfig defaults = DashboardLayoutConfig(
    order: allModuleIds,
    hidden: <String>{},
  );

  final List<String> order;
  final Set<String> hidden;

  List<String> get visibleOrder =>
      order.where((String id) => !hidden.contains(id)).toList(growable: false);

  bool isVisible(String moduleId) => !hidden.contains(moduleId);

  factory DashboardLayoutConfig.fromJson(String? rawJson) {
    if (rawJson == null || rawJson.trim().isEmpty) return defaults;
    try {
      final Object? decoded = jsonDecode(rawJson);
      if (decoded is! Map<String, dynamic>) return defaults;
      final List<String> parsedOrder = <String>[];
      final Object? rawOrder = decoded['order'];
      if (rawOrder is List<dynamic>) {
        for (final dynamic item in rawOrder) {
          final String id = item.toString();
          if (allModuleIds.contains(id) && !parsedOrder.contains(id)) {
            parsedOrder.add(id);
          }
        }
      }
      for (final String missing in allModuleIds) {
        if (!parsedOrder.contains(missing)) {
          parsedOrder.add(missing);
        }
      }

      final Set<String> parsedHidden = <String>{};
      final Object? rawHidden = decoded['hidden'];
      if (rawHidden is List<dynamic>) {
        for (final dynamic item in rawHidden) {
          final String id = item.toString();
          if (allModuleIds.contains(id)) {
            parsedHidden.add(id);
          }
        }
      }

      return DashboardLayoutConfig(order: parsedOrder, hidden: parsedHidden);
    } catch (_) {
      return defaults;
    }
  }

  String toJsonString() {
    return jsonEncode(<String, dynamic>{
      'order': order,
      'hidden': hidden.toList(growable: false),
    });
  }

  DashboardLayoutConfig copyWith({
    List<String>? order,
    Set<String>? hidden,
  }) {
    return DashboardLayoutConfig(
      order: order ?? this.order,
      hidden: hidden ?? this.hidden,
    );
  }
}

/// Active modular dashboard configuration parsed from [UserProfile].
final dashboardLayoutProvider = Provider<DashboardLayoutConfig>((ref) {
  final profile = ref.watch(userProfileStreamProvider).valueOrNull;
  return DashboardLayoutConfig.fromJson(profile?.dashboardLayoutJson);
});

/// Default pinned nutrients displayed on the Dashboard Pinned Nutrients card.
const List<String> defaultPinnedNutrients = <String>[
  'proteinG',
  'fiberG',
  'sodiumMg',
  'potassiumMg',
  'magnesiumMg',
  'vitDMcg',
];

/// Parses the user's pinned nutrient keys cleanly.
List<String> parsePinnedNutrientsJson(String? rawJson) {
  if (rawJson == null || rawJson.trim().isEmpty) {
    return defaultPinnedNutrients;
  }
  try {
    final Object? decoded = jsonDecode(rawJson);
    if (decoded is! List<dynamic>) return defaultPinnedNutrients;
    final List<String> keys = <String>[];
    for (final dynamic item in decoded) {
      final String k = item.toString().trim();
      if (k.isNotEmpty && !keys.contains(k)) {
        keys.add(k);
      }
    }
    return keys.isEmpty ? defaultPinnedNutrients : keys;
  } catch (_) {
    return defaultPinnedNutrients;
  }
}

/// Pinned nutrients reactive provider.
final pinnedNutrientsProvider = Provider<List<String>>((ref) {
  final profile = ref.watch(userProfileStreamProvider).valueOrNull;
  return parsePinnedNutrientsJson(profile?.pinnedNutrientsJson);
});

/// Active Chart Averaging mode (`'D'`, `'W'`, or `'M'`).
final chartAveragingModeProvider = Provider<String>((ref) {
  final String mode =
      (ref.watch(userProfileStreamProvider).valueOrNull?.chartAveragingMode ??
              'D')
          .toUpperCase();
  if (mode == 'W' || mode == 'M') return mode;
  return 'D';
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
    await syncHomeWidget();
    return id;
  }

  Future<void> deleteWaterLog(int id) async {
    await _ref.read(wellnessDaoProvider).deleteWaterLog(id);
    await syncHydrationReminders();
    await syncHomeWidget();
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
    await syncHomeWidget();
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
          customStrideCm: profile?.strideLengthCm,
        );
    await syncHydrationReminders();
    await syncHomeWidget();
  }

  Future<TdeeUpdateResult?> refreshExpenditure({
    DateTime? asOfDate,
    bool isCheckIn = false,
  }) async {
    final profile = await _ref.read(profileDaoProvider).getProfile();
    if (profile == null) return null;
    final result = await _ref.read(expenditureDaoProvider).recalculateAndStoreTdee(
          profile: profile,
          asOfDate: asOfDate ?? DateTime.now(),
          isCheckIn: isCheckIn,
        );
    await syncHomeWidget();
    return result;
  }

  Future<void> _persistSensorStepUpdate(StepUpdate update) async {
    final profile = await _ref.read(profileDaoProvider).getProfile();
    final latestWeight =
        await _ref.read(expenditureDaoProvider).getLatestWeightLog();
    await _ref.read(wellnessDaoProvider).updateSensorSteps(
          dateKey: update.dateKey,
          sensorSteps: update.todaySensorSteps,
          lastHardwareBootReading: update.rawBootReading,
          weightKg: latestWeight?.trendWeightKg ?? 75.0,
          heightCm: profile?.heightCm ?? 175.0,
          customStrideCm: profile?.strideLengthCm,
        );
    await syncHomeWidget();
  }

  Future<bool> startPedometerBridge() async {
    final pedometer = _ref.read(pedometerServiceProvider);
    final profile = await _ref.read(profileDaoProvider).getProfile();
    final bool alwaysActive = profile?.alwaysActiveSteps ?? true;
    final String sensitivity = profile?.stepSensitivity ?? 'balanced';

    await pedometer.setSensitivity(sensitivity);
    if (alwaysActive) {
      await pedometer.setAlwaysActiveEnabled(true, sensitivity: sensitivity);
    }

    final bool listening = await pedometer.startListening(
      onStepUpdate: _persistSensorStepUpdate,
    );

    final StepUpdate? synced = await pedometer.syncNativeTodaySteps();
    if (synced != null) {
      await _persistSensorStepUpdate(synced);
    }
    return listening;
  }

  Future<void> syncBackgroundSteps() async {
    final pedometer = _ref.read(pedometerServiceProvider);
    final StepUpdate? update = await pedometer.syncNativeTodaySteps();
    if (update != null) {
      await _persistSensorStepUpdate(update);
    }
  }

  Future<bool> setAlwaysActiveSteps(bool enabled) async {
    final profile = await _ref.read(profileDaoProvider).getProfile();
    final String sensitivity = profile?.stepSensitivity ?? 'balanced';
    await _ref
        .read(profileDaoProvider)
        .updateStepSettings(alwaysActiveSteps: enabled);
    final bool ok = await _ref
        .read(pedometerServiceProvider)
        .setAlwaysActiveEnabled(enabled, sensitivity: sensitivity);
    if (enabled && ok) {
      await syncBackgroundSteps();
    }
    return ok;
  }

  Future<void> setStepSensitivity(String sensitivity) async {
    await _ref
        .read(profileDaoProvider)
        .updateStepSettings(stepSensitivity: sensitivity);
    await _ref.read(pedometerServiceProvider).setSensitivity(sensitivity);
  }

  Future<void> saveDashboardLayout(DashboardLayoutConfig config) async {
    await _ref
        .read(profileDaoProvider)
        .updateDashboardLayoutJson(config.toJsonString());
  }

  Future<void> toggleDashboardModule(String moduleId, bool visible) async {
    final current = _ref.read(dashboardLayoutProvider);
    final nextHidden = Set<String>.of(current.hidden);
    if (visible) {
      nextHidden.remove(moduleId);
    } else {
      nextHidden.add(moduleId);
    }
    await saveDashboardLayout(current.copyWith(hidden: nextHidden));
  }

  Future<void> moveDashboardModule(String moduleId, int delta) async {
    final current = _ref.read(dashboardLayoutProvider);
    final nextOrder = List<String>.of(current.order);
    final int idx = nextOrder.indexOf(moduleId);
    if (idx < 0) return;
    final int targetIdx = (idx + delta).clamp(0, nextOrder.length - 1);
    if (targetIdx == idx) return;
    final String moved = nextOrder.removeAt(idx);
    nextOrder.insert(targetIdx, moved);
    await saveDashboardLayout(current.copyWith(order: nextOrder));
  }

  Future<void> setPinnedNutrients(List<String> keys) async {
    final List<String> sanitized =
        keys.where((String e) => e.trim().isNotEmpty).toList(growable: false);
    await _ref
        .read(profileDaoProvider)
        .updatePinnedNutrientsJson(jsonEncode(sanitized));
  }

  Future<void> setChartAveragingMode(String mode) async {
    await _ref.read(profileDaoProvider).updateChartAveragingMode(mode);
  }

  Future<void> setDayLogStatus(String dateKey, String status) async {
    await _ref.read(wellnessDaoProvider).setDayLogStatus(dateKey, status);
    await refreshExpenditure(asOfDate: AppDatabase.parseDateKey(dateKey));
  }

  Future<void> setDailyFoodNote(String dateKey, String note) async {
    await _ref.read(wellnessDaoProvider).setDailyFoodNote(dateKey, note);
  }

  Future<void> setGoalWeightKg(double? kg) async {
    await _ref.read(profileDaoProvider).setGoalWeightKg(kg);
    await syncHomeWidget();
  }

  Future<void> syncHomeWidget() async {
    await HomeWidgetSyncService.syncFromDatabase(_ref.read(appDatabaseProvider));
  }

  Future<void> drainQuickTileWater() async {
    final db = _ref.read(appDatabaseProvider);
    final int added = await HomeWidgetSyncService.drainPendingNativeWaterLogs(db);
    if (added > 0) {
      await syncHydrationReminders();
    }
    await HomeWidgetSyncService.syncFromDatabase(db);
  }
}

final nutroActionsProvider = Provider<NutroActions>((ref) => NutroActions(ref));
