import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show MissingPluginException;
import 'package:flutter/widgets.dart';
import 'package:home_widget/home_widget.dart';
import 'package:nutrofactor/core/database/app_database.dart';
import 'package:nutrofactor/core/services/notification_service.dart';
import 'package:nutrofactor/features/expenditure/macro_allocator.dart';
import 'package:nutrofactor/features/expenditure/tdee_engine.dart';

/// Top-level background callback executed when the user taps interactive
/// controls on the Android Home-Screen Widget (e.g. `+250 ml` water).
@pragma('vm:entry-point')
Future<void> nutroHomeWidgetBackgroundCallback(Uri? uri) async {
  if (uri == null) return;
  WidgetsFlutterBinding.ensureInitialized();

  final String host = uri.host.toLowerCase();
  final String path = uri.path.toLowerCase();

  if (host == 'water' && path.contains('add')) {
    final int ml =
        (int.tryParse(uri.queryParameters['ml'] ?? '250') ?? 250).clamp(50, 2000);
    final AppDatabase db = AppDatabase();
    try {
      final String todayKey = AppDatabase.formatDateKey(DateTime.now());
      await HomeWidgetSyncService.drainPendingNativeWaterLogs(db);
      await db.wellnessDao.insertWaterLog(
        dateKey: todayKey,
        volumeMl: ml,
        beverageType: 'water',
      );
      await HomeWidgetSyncService.syncFromDatabase(db);
      await _rescheduleHydrationSafely(db);
    } finally {
      await db.close();
    }
  }
}

Future<void> _rescheduleHydrationSafely(AppDatabase db) async {
  try {
    final UserProfile? profile = await db.profileDao.getProfile();
    if (profile == null) return;
    final String todayKey = AppDatabase.formatDateKey(DateTime.now());
    final List<WaterLog> waters =
        await db.wellnessDao.watchWaterLogsForDate(todayKey).first;
    final int currentWaterMl =
        waters.fold<int>(0, (int s, WaterLog e) => s + e.effectiveHydrationMl);

    int goalMl = profile.dailyWaterGoalMl;
    if (profile.autoWaterGoal) {
      final WeightLog? weight = await db.expenditureDao.getLatestWeightLog();
      final StepLog? stepLog = await db.wellnessDao.getStepLogForDate(todayKey);
      final int steps = (stepLog?.sensorSteps ?? 0) + (stepLog?.manualSteps ?? 0);
      goalMl = MacroAllocator.calculateDynamicWaterGoalMl(
        weightKg: weight?.trendWeightKg ?? 75.0,
        steps: steps,
      );
    }

    final NotificationService notif = NotificationService();
    await notif.initialize();
    await notif.scheduleHydrationReminders(
      enabled: profile.waterRemindersEnabled,
      currentWaterMl: currentWaterMl,
      goalWaterMl: goalMl,
      intervalMins: profile.waterReminderIntervalMins,
      wakeStartMinutes: profile.wakeStartMinutes,
      wakeEndMinutes: profile.wakeEndMinutes,
    );
  } catch (_) {
    // Notifications degrade silently in headless background isolate.
  }
}

/// Synchronizes live macro targets, steps, and hydration state into the native
/// Android Home-Screen Widget (`NutroHomeWidgetProvider`) and Quick Tile.
class HomeWidgetSyncService {
  const HomeWidgetSyncService();

  static const String androidProviderName = 'NutroHomeWidgetProvider';
  static const String qualifiedAndroidName =
      'org.nutrofactor.app.NutroHomeWidgetProvider';

  Future<void> initialize() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      await HomeWidget.registerInteractivityCallback(
        nutroHomeWidgetBackgroundCallback,
      );
    } on MissingPluginException {
      // Safe fallback in headless tests.
    } catch (_) {}
  }

  /// Flushes any `+250 ml` water taps queued offline by Android's Quick Settings Tile
  /// into persistent Drift `WaterLogs`.
  static Future<int> drainPendingNativeWaterLogs(AppDatabase db) async {
    if (kIsWeb || !Platform.isAndroid) return 0;
    try {
      final int pendingMl =
          await HomeWidget.getWidgetData<int>('nf_pending_water_adds_ml') ?? 0;
      if (pendingMl <= 0) return 0;

      final String rawDate =
          await HomeWidget.getWidgetData<String>('nf_pending_water_date') ?? '';
      final String targetDate = rawDate.trim().isNotEmpty
          ? rawDate.trim()
          : AppDatabase.formatDateKey(DateTime.now());

      await db.wellnessDao.insertWaterLog(
        dateKey: targetDate,
        volumeMl: pendingMl,
        beverageType: 'water',
      );
      await HomeWidget.saveWidgetData<int>('nf_pending_water_adds_ml', 0);
      await HomeWidget.saveWidgetData<String>('nf_pending_water_date', '');
      return pendingMl;
    } on MissingPluginException {
      return 0;
    } catch (_) {
      return 0;
    }
  }

  /// Pushes today's latest Remaining Macros, Steps, and Hydration totals to
  /// the Android Home-Screen Widget SharedPreferences and triggers redraw.
  static Future<void> syncFromDatabase(AppDatabase db) async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      final DateTime now = DateTime.now();
      final DateTime today = DateTime(now.year, now.month, now.day);
      final String todayKey = AppDatabase.formatDateKey(today);

      final UserProfile? profile = await db.profileDao.getProfile();
      final WeightLog? latestWeight =
          await db.expenditureDao.getLatestWeightLog();
      final ExpenditureLog? latestExp =
          await db.expenditureDao.getLatestExpenditure();
      final WeeklyProgram? program = await db.expenditureDao.getLatestProgram();
      final List<FoodLog> foodLogs =
          await db.nutritionDao.getFoodLogsForDate(todayKey);
      final StepLog? stepLog = await db.wellnessDao.getStepLogForDate(todayKey);
      final List<WaterLog> waterLogs =
          await db.wellnessDao.watchWaterLogsForDate(todayKey).first;

      final double trendWeightKg = latestWeight?.trendWeightKg ?? 75.0;
      final MacroTargets dayTargets = _resolveTargetsForWeekday(
        profile: profile,
        latestExp: latestExp,
        program: program,
        trendWeightKg: trendWeightKg,
        weekday: today.weekday,
      );

      double consumedKcal = 0;
      double consumedP = 0;
      double consumedC = 0;
      double consumedF = 0;
      for (final FoodLog log in foodLogs) {
        consumedKcal += log.calories;
        consumedP += log.proteinG;
        consumedC += log.carbsG;
        consumedF += log.fatG;
      }

      final int kcalRem = (dayTargets.calories - consumedKcal).round();
      final int proteinRem = (dayTargets.proteinG - consumedP).round();
      final int carbsRem = (dayTargets.carbsG - consumedC).round();
      final int fatRem = (dayTargets.fatG - consumedF).round();

      final int steps = (stepLog?.sensorSteps ?? 0) + (stepLog?.manualSteps ?? 0);
      final int waterMl = waterLogs.fold<int>(
        0,
        (int sum, WaterLog item) => sum + item.effectiveHydrationMl,
      );

      final int waterGoalMl;
      if (profile == null) {
        waterGoalMl = 3000;
      } else if (!profile.autoWaterGoal) {
        waterGoalMl = profile.dailyWaterGoalMl;
      } else {
        waterGoalMl = MacroAllocator.calculateDynamicWaterGoalMl(
          weightKg: trendWeightKg,
          steps: steps,
        );
      }

      await Future.wait(<Future<bool?>>[
        HomeWidget.saveWidgetData<int>('nf_kcal_remaining', kcalRem),
        HomeWidget.saveWidgetData<int>('nf_protein_remaining', proteinRem),
        HomeWidget.saveWidgetData<int>('nf_carbs_remaining', carbsRem),
        HomeWidget.saveWidgetData<int>('nf_fat_remaining', fatRem),
        HomeWidget.saveWidgetData<int>('nf_steps_today', steps),
        HomeWidget.saveWidgetData<int>('nf_water_ml', waterMl),
        HomeWidget.saveWidgetData<int>('nf_water_goal_ml', waterGoalMl),
        HomeWidget.saveWidgetData<String>('nf_updated_date_key', todayKey),
      ]);

      await HomeWidget.updateWidget(
        name: androidProviderName,
        androidName: androidProviderName,
        qualifiedAndroidName: qualifiedAndroidName,
      );
    } on MissingPluginException {
      // Safe no-op in headless widget/unit tests.
    } catch (_) {
      // Never propagate widget serialization errors to callers.
    }
  }

  static MacroTargets _resolveTargetsForWeekday({
    required UserProfile? profile,
    required ExpenditureLog? latestExp,
    required WeeklyProgram? program,
    required double trendWeightKg,
    required int weekday,
  }) {
    if (program != null) {
      final MacroTargets base = MacroTargets(
        calories: program.baseCalories,
        proteinG: program.proteinG,
        carbsG: program.carbsG,
        fatG: program.fatG,
        dailyCaloricDelta: 0,
        floorApplied: false,
      );
      final Map<int, double> multipliers = MacroAllocator.defaultDayMultipliers();
      if (program.dayMultipliersJson.isNotEmpty) {
        try {
          final Object? decoded = jsonDecode(program.dayMultipliersJson);
          if (decoded is Map<String, dynamic>) {
            for (final MapEntry<String, dynamic> e in decoded.entries) {
              final int? k = int.tryParse(e.key);
              if (k != null && k >= 1 && k <= 7 && e.value is num) {
                multipliers[k] = (e.value as num).toDouble();
              }
            }
          }
        } catch (_) {}
      }
      return MacroAllocator.targetsForWeekday(
        baseTargets: base,
        multipliers: multipliers,
        weekday: weekday,
      );
    }

    final double tdee = latestExp?.expenditureKcal ??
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
  }
}
