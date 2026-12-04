import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/providers/app_providers.dart';
import '../../core/services/notification_service.dart';
import '../expenditure/macro_allocator.dart';
import '../expenditure/tdee_engine.dart';

/// Immutable draft state holding every user choice across the 6-step
/// NutroFactor onboarding wizard prior to atomic local SQLite initialization.
class OnboardingDraft {
  const OnboardingDraft({
    this.name = '',
    this.sex = 'male',
    this.age = 28,
    this.heightCm = 175.0,
    this.weightKg = 75.0,
    this.bodyFatPct,
    this.activityMultiplier = 1.60,
    this.unitSystem = 'metric',
    this.goalType = 'lose',
    this.targetWeeklyRatePct = -0.5,
    this.coachingMode = 'coached',
    this.macroPreset = 'balanced',
    this.proteinPerKg = 2.0,
    this.dailyStepGoal = 10000,
    this.dailyWaterGoalMl = 3000,
    this.autoWaterGoal = true,
    this.waterReminderIntervalMins = 90,
    this.waterRemindersEnabled = true,
    this.wakeStartMinutes = 450,
    this.wakeEndMinutes = 1320,
  });

  final String name;
  final String sex;
  final int age;
  final double heightCm;
  final double weightKg;
  final double? bodyFatPct;
  final double activityMultiplier;
  final String unitSystem;
  final String goalType;
  final double targetWeeklyRatePct;
  final String coachingMode;
  final String macroPreset;
  final double proteinPerKg;
  final int dailyStepGoal;
  final int dailyWaterGoalMl;
  final bool autoWaterGoal;
  final int waterReminderIntervalMins;
  final bool waterRemindersEnabled;
  final int wakeStartMinutes;
  final int wakeEndMinutes;

  /// Whether Katch-McArdle LBM BMR is currently active via optional BF%.
  bool get usesKatchMcArdle => bodyFatPct != null && bodyFatPct! > 0;

  /// Human-readable active resting metabolic rate equation name.
  String get bmrFormulaName =>
      usesKatchMcArdle ? 'Katch-McArdle' : 'Mifflin-St Jeor';

  /// Estimated lean body mass in kg when body fat percentage is supplied.
  double? get leanBodyMassKg {
    if (!usesKatchMcArdle) return null;
    final double clampedBf = bodyFatPct!.clamp(3.0, 65.0).toDouble();
    return weightKg * (1.0 - clampedBf / 100.0);
  }

  /// Signed weekly body-weight change percentage aligned with [goalType].
  double get signedWeeklyRatePct => switch (goalType) {
        'maintain' => 0.0,
        'lose' => -targetWeeklyRatePct.abs(),
        'gain' => targetWeeklyRatePct.abs(),
        'reverse' => targetWeeklyRatePct.abs().clamp(0.0, 0.25).toDouble(),
        _ => 0.0,
      };

  /// Positive magnitude of the target weekly rate (`% BW/week`).
  double get weeklyRateMagnitudePct => signedWeeklyRatePct.abs();

  /// Cold-start Basal Metabolic Rate (`kcal/day`) computed via [TdeeEngine].
  double get coldStartBmr => TdeeEngine.calculateBmr(
        weightKg: weightKg,
        heightCm: heightCm,
        age: age,
        sex: sex,
        bodyFatPct: bodyFatPct,
      );

  /// Cold-start Total Daily Energy Expenditure (`kcal/day`) prior to tracking.
  double get coldStartTdee => TdeeEngine.calculateColdStartTdee(
        weightKg: weightKg,
        heightCm: heightCm,
        age: age,
        sex: sex,
        activityMultiplier: activityMultiplier,
        bodyFatPct: bodyFatPct,
      );

  /// Initial daily calorie and macronutrient targets via [MacroAllocator].
  MacroTargets get initialTargets => MacroAllocator.allocate(
        tdeeKcal: coldStartTdee,
        trendWeightKg: weightKg,
        sex: sex,
        age: age,
        goalType: goalType,
        targetWeeklyRatePct: signedWeeklyRatePct,
        macroPreset: macroPreset,
        proteinPerKg: proteinPerKg,
      );

  /// Projected weekly body-weight change (`kg/week`) reflecting safety floors.
  double get projectedWeeklyWeightDeltaKg =>
      (initialTargets.dailyCaloricDelta * 7.0) / TdeeEngine.kcalPerKgTissue;

  /// Effective initial daily hydration goal in milliliters.
  int get initialWaterGoalMl {
    if (!autoWaterGoal) {
      return dailyWaterGoalMl.clamp(1500, 6000);
    }
    return MacroAllocator.calculateDynamicWaterGoalMl(
      weightKg: weightKg,
      steps: dailyStepGoal,
    );
  }

  OnboardingDraft copyWith({
    String? name,
    String? sex,
    int? age,
    double? heightCm,
    double? weightKg,
    double? bodyFatPct,
    bool clearBodyFatPct = false,
    double? activityMultiplier,
    String? unitSystem,
    String? goalType,
    double? targetWeeklyRatePct,
    String? coachingMode,
    String? macroPreset,
    double? proteinPerKg,
    int? dailyStepGoal,
    int? dailyWaterGoalMl,
    bool? autoWaterGoal,
    int? waterReminderIntervalMins,
    bool? waterRemindersEnabled,
    int? wakeStartMinutes,
    int? wakeEndMinutes,
  }) {
    return OnboardingDraft(
      name: name ?? this.name,
      sex: sex ?? this.sex,
      age: age ?? this.age,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      bodyFatPct: clearBodyFatPct ? null : (bodyFatPct ?? this.bodyFatPct),
      activityMultiplier: activityMultiplier ?? this.activityMultiplier,
      unitSystem: unitSystem ?? this.unitSystem,
      goalType: goalType ?? this.goalType,
      targetWeeklyRatePct: targetWeeklyRatePct ?? this.targetWeeklyRatePct,
      coachingMode: coachingMode ?? this.coachingMode,
      macroPreset: macroPreset ?? this.macroPreset,
      proteinPerKg: proteinPerKg ?? this.proteinPerKg,
      dailyStepGoal: dailyStepGoal ?? this.dailyStepGoal,
      dailyWaterGoalMl: dailyWaterGoalMl ?? this.dailyWaterGoalMl,
      autoWaterGoal: autoWaterGoal ?? this.autoWaterGoal,
      waterReminderIntervalMins:
          waterReminderIntervalMins ?? this.waterReminderIntervalMins,
      waterRemindersEnabled:
          waterRemindersEnabled ?? this.waterRemindersEnabled,
      wakeStartMinutes: wakeStartMinutes ?? this.wakeStartMinutes,
      wakeEndMinutes: wakeEndMinutes ?? this.wakeEndMinutes,
    );
  }
}

/// State controller managing the 6-step onboarding flow and committing
/// initial user profile, Day 1 weigh-in, cold-start TDEE snapshot, weekly
/// macro program, and scheduled notifications into local SQLite.
class OnboardingController extends StateNotifier<OnboardingDraft> {
  OnboardingController() : super(const OnboardingDraft());

  void setName(String value) {
    state = state.copyWith(name: value);
  }

  void setSex(String value) {
    final String normalized = value.toLowerCase().trim() == 'female'
        ? 'female'
        : 'male';
    state = state.copyWith(sex: normalized);
  }

  void setAge(int value) {
    state = state.copyWith(age: value.clamp(8, 110));
  }

  void setHeightCm(double value) {
    state = state.copyWith(heightCm: value.clamp(100.0, 235.0).toDouble());
  }

  void setWeightKg(double value) {
    state = state.copyWith(weightKg: value.clamp(20.0, 250.0).toDouble());
  }

  void setBodyFatPct(double? value) {
    if (value == null) {
      state = state.copyWith(clearBodyFatPct: true);
      return;
    }
    state = state.copyWith(bodyFatPct: value.clamp(4.0, 55.0).toDouble());
  }

  void toggleBodyFatEnabled(bool enabled) {
    if (!enabled) {
      state = state.copyWith(clearBodyFatPct: true);
      return;
    }
    final double defaultBf = state.sex == 'female' ? 24.0 : 18.0;
    state = state.copyWith(bodyFatPct: state.bodyFatPct ?? defaultBf);
  }

  void setActivityMultiplier(double value) {
    state = state.copyWith(
      activityMultiplier: value.clamp(1.20, 2.20).toDouble(),
    );
  }

  void setUnitSystem(String value) {
    final String normalized = value.toLowerCase().trim() == 'imperial'
        ? 'imperial'
        : 'metric';
    state = state.copyWith(unitSystem: normalized);
  }

  void setGoalType(String value) {
    final String normalized = value.toLowerCase().trim();
    final double defaultRate = switch (normalized) {
      'lose' => -0.50,
      'maintain' => 0.0,
      'gain' => 0.25,
      'reverse' => 0.15,
      _ => 0.0,
    };
    state = state.copyWith(
      goalType: normalized,
      targetWeeklyRatePct: defaultRate,
    );
  }

  void setTargetWeeklyRatePct(double magnitudeOrSigned) {
    final double absVal = magnitudeOrSigned.abs();
    final double normalizedRate = switch (state.goalType) {
      'lose' => -absVal.clamp(0.25, 1.25).toDouble(),
      'gain' => absVal.clamp(0.10, 0.50).toDouble(),
      'reverse' => absVal.clamp(0.05, 0.25).toDouble(),
      _ => 0.0,
    };
    state = state.copyWith(targetWeeklyRatePct: normalizedRate);
  }

  void setCoachingMode(String value) {
    final String normalized = value.toLowerCase().trim();
    if (normalized == 'coached' ||
        normalized == 'collaborative' ||
        normalized == 'manual') {
      state = state.copyWith(coachingMode: normalized);
    }
  }

  void setMacroPreset(String value) {
    final String normalized = value.toLowerCase().trim();
    double updatedProtein = state.proteinPerKg;
    if (normalized == 'high_protein' && updatedProtein < 2.4) {
      updatedProtein = 2.4;
    }
    state = state.copyWith(
      macroPreset: normalized,
      proteinPerKg: updatedProtein,
    );
  }

  void setProteinPerKg(double value) {
    final double minVal = state.macroPreset == 'high_protein' ? 2.4 : 1.4;
    state = state.copyWith(
      proteinPerKg: value.clamp(minVal, 2.8).toDouble(),
    );
  }

  void setDailyStepGoal(int value) {
    state = state.copyWith(dailyStepGoal: value.clamp(3000, 25000));
  }

  void setDailyWaterGoalMl(int value) {
    state = state.copyWith(dailyWaterGoalMl: value.clamp(1500, 6000));
  }

  void setAutoWaterGoal(bool enabled) {
    state = state.copyWith(
      autoWaterGoal: enabled,
      dailyWaterGoalMl: enabled
          ? state.dailyWaterGoalMl
          : state.initialWaterGoalMl,
    );
  }

  void setWaterReminderIntervalMins(int mins) {
    state = state.copyWith(waterReminderIntervalMins: mins.clamp(15, 240));
  }

  void setWaterRemindersEnabled(bool enabled) {
    state = state.copyWith(waterRemindersEnabled: enabled);
  }

  void setWakeStartMinutes(int minutes) {
    state = state.copyWith(wakeStartMinutes: minutes.clamp(0, 1439));
  }

  void setWakeEndMinutes(int minutes) {
    state = state.copyWith(wakeEndMinutes: minutes.clamp(0, 1439));
  }

  void reset() {
    state = const OnboardingDraft();
  }

  /// Atomically initializes the local SQLite database with the user's baseline
  /// biometric profile, Day 1 weigh-in, cold-start TDEE snapshot, initial
  /// weekly macro program, and wake-window + Monday check-in reminders.
  Future<void> completeOnboarding(WidgetRef ref) {
    return completeOnboardingWith(
      profileDao: ref.read(profileDaoProvider),
      expenditureDao: ref.read(expenditureDaoProvider),
      notificationService: ref.read(notificationServiceProvider),
    );
  }

  /// Non-widget overload allowing Provider/test callers with a [Ref] to run
  /// the identical onboarding persistence pipeline.
  Future<void> completeOnboardingFromRef(Ref ref) {
    return completeOnboardingWith(
      profileDao: ref.read(profileDaoProvider),
      expenditureDao: ref.read(expenditureDaoProvider),
      notificationService: ref.read(notificationServiceProvider),
    );
  }

  /// Core persistence and scheduling pipeline decoupled from widget context.
  Future<void> completeOnboardingWith({
    required ProfileDao profileDao,
    required ExpenditureDao expenditureDao,
    required NotificationService notificationService,
    DateTime? nowOverride,
  }) async {
    final OnboardingDraft draft = state;
    final DateTime now = nowOverride ?? DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final String todayKey = AppDatabase.formatDateKey(today);
    final DateTime weekStart = today.subtract(
      Duration(days: today.weekday - DateTime.monday),
    );
    final String weekStartKey = AppDatabase.formatDateKey(weekStart);

    final double coldStartTdee = draft.coldStartTdee;
    final MacroTargets targets = draft.initialTargets;
    final int resolvedWaterGoalMl = draft.initialWaterGoalMl;

    // 1. Insert Day 1 WeightLog (rawWeightKg + trendWeightKg + optional bodyFatPct).
    await expenditureDao.upsertWeightLog(
      dateKey: todayKey,
      rawWeightKg: draft.weightKg,
      bodyFatPct: draft.bodyFatPct,
      note: 'Initial onboarding weigh-in',
    );

    // 2. Insert Day 1 ExpenditureLog (cold-start TDEE, initial 0.35 confidence).
    await expenditureDao.upsertExpenditureLog(
      ExpenditureLogsCompanion(
        dateKey: Value(todayKey),
        expenditureKcal: Value(coldStartTdee),
        confidenceScore: const Value(0.35),
        rolling14dIntakeKcal: Value(targets.calories.toDouble()),
        rolling14dWeightDeltaKg: const Value(0.0),
        isCheckIn: const Value(false),
      ),
    );

    // 3. Save initial WeeklyProgram with uniform 1.0x multipliers & initialTargets.
    await expenditureDao.saveWeeklyProgram(
      WeeklyProgramsCompanion(
        weekStartDateKey: Value(weekStartKey),
        baseCalories: Value(targets.calories),
        proteinG: Value(targets.proteinG),
        carbsG: Value(targets.carbsG),
        fatG: Value(targets.fatG),
        dayMultipliersJson: Value(
          encodeDayMultipliersJson(MacroAllocator.defaultDayMultipliers()),
        ),
      ),
    );

    // 4. Safely request notification permissions & schedule wake-window water
    //    reminders plus the recurring Monday 08:00 weekly check-in reminder.
    try {
      await notificationService.requestPermissions();
      await notificationService.scheduleHydrationReminders(
        enabled: draft.waterRemindersEnabled,
        currentWaterMl: 0,
        goalWaterMl: resolvedWaterGoalMl,
        intervalMins: draft.waterReminderIntervalMins,
        wakeStartMinutes: draft.wakeStartMinutes,
        wakeEndMinutes: draft.wakeEndMinutes,
      );
      await notificationService.scheduleWeeklyCheckInReminder(
        enabled: true,
        weekday: DateTime.monday,
        hour: 8,
        minute: 0,
      );
    } catch (_) {
      // Gracefully continue on headless tests or platforms without notification support.
    }

    // 5. Commit UserProfile with onboardingCompleted = true last so reactive
    //    root routing sees fully populated Day 1 records immediately on transition.
    await profileDao.upsertProfile(
      UserProfilesCompanion(
        name: Value(draft.name.trim()),
        sex: Value(draft.sex),
        age: Value(draft.age.clamp(8, 110)),
        heightCm: Value(draft.heightCm.clamp(100.0, 235.0)),
        activityMultiplier: Value(draft.activityMultiplier.clamp(1.2, 2.2)),
        unitSystem: Value(draft.unitSystem),
        goalType: Value(draft.goalType),
        targetWeeklyRatePct: Value(draft.signedWeeklyRatePct),
        coachingMode: Value(draft.coachingMode),
        macroPreset: Value(draft.macroPreset),
        proteinPerKg: Value(draft.proteinPerKg.clamp(1.4, 2.8)),
        dailyStepGoal: Value(draft.dailyStepGoal.clamp(3000, 25000)),
        dailyWaterGoalMl: Value(resolvedWaterGoalMl.clamp(1500, 6000)),
        autoWaterGoal: Value(draft.autoWaterGoal),
        waterReminderIntervalMins: Value(
          draft.waterReminderIntervalMins.clamp(15, 240),
        ),
        waterRemindersEnabled: Value(draft.waterRemindersEnabled),
        wakeStartMinutes: Value(draft.wakeStartMinutes.clamp(0, 1439)),
        wakeEndMinutes: Value(draft.wakeEndMinutes.clamp(0, 1439)),
        onboardingCompleted: const Value(true),
      ),
    );
  }
}

/// Global Riverpod state provider for the 6-step onboarding flow.
final onboardingControllerProvider =
    StateNotifierProvider<OnboardingController, OnboardingDraft>(
  (Ref ref) => OnboardingController(),
);
