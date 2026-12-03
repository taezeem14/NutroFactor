import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrofactor/app.dart';
import 'package:nutrofactor/core/database/app_database.dart';
import 'package:nutrofactor/core/providers/app_providers.dart';
import 'package:nutrofactor/core/services/backup_service.dart';
import 'package:nutrofactor/core/theme/app_colors.dart';

class _FakeAppDatabase extends Fake implements AppDatabase {
  @override
  Future<int> ensureStapleFoodsSeeded({String? overrideJson}) async => 0;

  @override
  Future<void> close() async {}
}

class _FakeProfileDao extends Fake implements ProfileDao {
  _FakeProfileDao(this._profile);

  final UserProfile? _profile;

  @override
  Stream<UserProfile?> watchProfile() => Stream<UserProfile?>.value(_profile);

  @override
  Future<UserProfile?> getProfile() async => _profile;

  @override
  Future<int> upsertProfile(UserProfilesCompanion entry) async => 1;
}

class _FakeNutritionDao extends Fake implements NutritionDao {
  _FakeNutritionDao(this._logs);

  final List<FoodLog> _logs;

  @override
  Stream<List<FoodLog>> watchFoodLogsForDate(String dateKey) =>
      Stream<List<FoodLog>>.value(_logs);

  @override
  Stream<List<FoodLog>> watchFoodLogsRange(
    String startDateKey,
    String endDateKey,
  ) =>
      Stream<List<FoodLog>>.value(_logs);

  @override
  Future<List<FoodItem>> getAllFoodItems() async => const <FoodItem>[];
}

class _FakeExpenditureDao extends Fake implements ExpenditureDao {
  _FakeExpenditureDao({
    required this.weights,
    required this.expenditures,
    required this.program,
  });

  final List<WeightLog> weights;
  final List<ExpenditureLog> expenditures;
  final WeeklyProgram program;

  @override
  Stream<List<WeightLog>> watchWeightLogs({int limit = 180}) =>
      Stream<List<WeightLog>>.value(weights);

  @override
  Stream<List<ExpenditureLog>> watchExpenditureLogs({int limit = 180}) =>
      Stream<List<ExpenditureLog>>.value(expenditures);

  @override
  Stream<WeeklyProgram?> watchLatestProgram() =>
      Stream<WeeklyProgram?>.value(program);

  @override
  Future<WeightLog?> getLatestWeightLog() async =>
      weights.isEmpty ? null : weights.first;

  @override
  Future<ExpenditureLog?> getLatestExpenditure() async =>
      expenditures.isEmpty ? null : expenditures.first;

  @override
  Future<WeeklyProgram?> getLatestProgram() async => program;
}

class _FakeWellnessDao extends Fake implements WellnessDao {
  _FakeWellnessDao({
    required StepLog stepLog,
    required List<WaterLog> waterLogs,
    required DailyHabit habit,
  })  : _stepLog = stepLog,
        _waterLogs = waterLogs,
        _habit = habit;

  final StepLog _stepLog;
  final List<WaterLog> _waterLogs;
  final DailyHabit _habit;

  @override
  Stream<StepLog?> watchStepLogForDate(String dateKey) =>
      Stream<StepLog?>.value(_stepLog);

  @override
  Future<StepLog?> getStepLogForDate(String dateKey) async => _stepLog;

  @override
  Stream<List<StepLog>> watchStepLogsRange(
    String startDateKey,
    String endDateKey,
  ) =>
      Stream<List<StepLog>>.value(<StepLog>[_stepLog]);

  @override
  Stream<List<WaterLog>> watchWaterLogsForDate(String dateKey) =>
      Stream<List<WaterLog>>.value(_waterLogs);

  @override
  Stream<List<WaterLog>> watchWaterLogsRange(
    String startDateKey,
    String endDateKey,
  ) =>
      Stream<List<WaterLog>>.value(_waterLogs);

  @override
  Stream<FastingSession?> watchActiveFastingSession() =>
      Stream<FastingSession?>.value(null);

  @override
  Stream<List<FastingSession>> watchFastingHistory({int limit = 20}) =>
      Stream<List<FastingSession>>.value(const <FastingSession>[]);

  @override
  Stream<DailyHabit?> watchDailyHabitForDate(String dateKey) =>
      Stream<DailyHabit?>.value(_habit);
}

class _FakeMetricsDao extends Fake implements MetricsDao {
  @override
  Stream<List<BodyMeasurement>> watchBodyMeasurements({int limit = 60}) =>
      Stream<List<BodyMeasurement>>.value(const <BodyMeasurement>[]);
}

class _FakeBackupService extends Fake implements BackupService {
  @override
  Future<bool> hasPin() async => false;
}

UserProfile _sampleProfile({required bool onboardingCompleted}) {
  return UserProfile(
    id: 1,
    name: 'Alex',
    sex: 'male',
    age: 29,
    heightCm: 178.0,
    activityMultiplier: 1.55,
    unitSystem: 'metric',
    goalType: 'lose',
    targetWeeklyRatePct: -0.5,
    coachingMode: 'collaborative',
    macroPreset: 'balanced',
    proteinPerKg: 2.0,
    dailyStepGoal: 10000,
    dailyWaterGoalMl: 3000,
    autoWaterGoal: true,
    waterReminderIntervalMins: 90,
    waterRemindersEnabled: true,
    wakeStartMinutes: 450,
    wakeEndMinutes: 1380,
    highContrastMode: false,
    pinHash: null,
    onboardingCompleted: onboardingCompleted,
    darkThemeMode: true,
  );
}

List<Override> _buildOverrides({
  required UserProfile? profile,
  required String todayKey,
}) {
  final DateTime now = DateTime.now();
  final List<WeightLog> weights = <WeightLog>[
    WeightLog(
      id: 1,
      dateKey: todayKey,
      rawWeightKg: 80.2,
      trendWeightKg: 80.0,
      bodyFatPct: 15.2,
      note: null,
      createdAt: now,
    ),
  ];
  final List<ExpenditureLog> expenditures = <ExpenditureLog>[
    ExpenditureLog(
      id: 1,
      dateKey: todayKey,
      expenditureKcal: 2650.0,
      confidenceScore: 0.86,
      rolling14dIntakeKcal: 2150.0,
      rolling14dWeightDeltaKg: -0.48,
      isCheckIn: true,
    ),
  ];
  final WeeklyProgram program = WeeklyProgram(
    id: 1,
    weekStartDateKey: todayKey,
    baseCalories: 2100,
    proteinG: 160,
    carbsG: 222,
    fatG: 64,
    dayMultipliersJson:
        '{"1":1.0,"2":1.0,"3":1.0,"4":1.0,"5":1.0,"6":1.0,"7":1.0}',
  );
  final List<FoodLog> foods = <FoodLog>[
    FoodLog(
      id: 1,
      dateKey: todayKey,
      hourSlot: 12,
      mealLabel: 'Lunch',
      foodItemId: 1,
      foodNameSnapshot: 'Chicken Breast, Skinless, Grilled',
      quantityG: 200.0,
      calories: 330.0,
      proteinG: 62.0,
      carbsG: 0.0,
      fatG: 7.2,
      fiberG: 0.0,
      microsJson: '{"sodiumMg":148.0,"potassiumMg":512.0}',
      loggedAt: now,
    ),
  ];
  final StepLog steps = StepLog(
    id: 1,
    dateKey: todayKey,
    sensorSteps: 6400,
    manualSteps: 1000,
    lastHardwareBootReading: 12000,
    distanceKm: 5.36,
    activeMinutes: 74,
    estimatedBurnKcal: 337.4,
  );
  final List<WaterLog> waters = <WaterLog>[
    WaterLog(
      id: 1,
      dateKey: todayKey,
      volumeMl: 750,
      beverageType: 'water',
      effectiveHydrationMl: 750,
      loggedAt: now,
    ),
  ];
  final DailyHabit habit = DailyHabit(
    id: 1,
    dateKey: todayKey,
    creatine: true,
    electrolytes: false,
    multivitamin: true,
    omega3: false,
    sleepHours: 7.5,
    hungerScore: 3,
    energyScore: 4,
    stressScore: 2,
  );

  return <Override>[
    appDatabaseProvider.overrideWithValue(_FakeAppDatabase()),
    profileDaoProvider.overrideWithValue(_FakeProfileDao(profile)),
    nutritionDaoProvider.overrideWithValue(_FakeNutritionDao(foods)),
    expenditureDaoProvider.overrideWithValue(
      _FakeExpenditureDao(
        weights: weights,
        expenditures: expenditures,
        program: program,
      ),
    ),
    wellnessDaoProvider.overrideWithValue(
      _FakeWellnessDao(stepLog: steps, waterLogs: waters, habit: habit),
    ),
    metricsDaoProvider.overrideWithValue(_FakeMetricsDao()),
    backupServiceProvider.overrideWithValue(_FakeBackupService()),
    userProfileStreamProvider.overrideWith(
      (Ref ref) => Stream<UserProfile?>.value(profile),
    ),
    latestProgramStreamProvider.overrideWith(
      (Ref ref) => Stream<WeeklyProgram?>.value(program),
    ),
    expenditureLogsStreamProvider.overrideWith(
      (Ref ref) => Stream<List<ExpenditureLog>>.value(expenditures),
    ),
    weightLogsStreamProvider.overrideWith(
      (Ref ref) => Stream<List<WeightLog>>.value(weights),
    ),
    activeFastingSessionStreamProvider.overrideWith(
      (Ref ref) => Stream<FastingSession?>.value(null),
    ),
    selectedDayFoodLogsProvider.overrideWith(
      (Ref ref) => Stream<List<FoodLog>>.value(foods),
    ),
    selectedDayStepLogProvider.overrideWith(
      (Ref ref) => Stream<StepLog?>.value(steps),
    ),
    selectedDayWaterLogsProvider.overrideWith(
      (Ref ref) => Stream<List<WaterLog>>.value(waters),
    ),
    selectedDayHabitProvider.overrideWith(
      (Ref ref) => Stream<DailyHabit?>.value(habit),
    ),
    bodyMeasurementsStreamProvider.overrideWith(
      (Ref ref) => Stream<List<BodyMeasurement>>.value(
        const <BodyMeasurement>[],
      ),
    ),
    fastingHistoryStreamProvider.overrideWith(
      (Ref ref) => Stream<List<FastingSession>>.value(
        const <FastingSession>[],
      ),
    ),
  ];
}

void main() {
  testWidgets('OnboardingScreen renders obsidian UI and advances through steps',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2280);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.resetPhysicalSize);

    final String todayKey = AppDatabase.formatDateKey(DateTime.now());

    await tester.pumpWidget(
      ProviderScope(
        overrides: _buildOverrides(profile: null, todayKey: todayKey),
        child: const NutroFactorApp(enableHardwareBootstrap: false),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('STEP 1 OF 6'), findsOneWidget);
    expect(find.text('Biometrics'), findsOneWidget);

    final Scaffold scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
    expect(scaffold.backgroundColor, AppColors.voidBlack);

    await tester.tap(find.text('Continue'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('STEP 2 OF 6'), findsOneWidget);
    expect(find.text('Goal'), findsOneWidget);
  });

  testWidgets(
      'NutroShellScreen renders Dashboard, toggles Remaining/Consumed, switches 5 tabs & opens Quick Action Center',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2280);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.resetPhysicalSize);

    final String todayKey = AppDatabase.formatDateKey(DateTime.now());
    final UserProfile profile = _sampleProfile(onboardingCompleted: true);

    await tester.pumpWidget(
      ProviderScope(
        overrides: _buildOverrides(profile: profile, todayKey: todayKey),
        child: const NutroFactorApp(enableHardwareBootstrap: false),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));

    // Dashboard verification & Remaining <-> Consumed ring toggle
    expect(find.text('ENERGY & MACROS'), findsOneWidget);
    expect(find.text('REMAINING'), findsOneWidget);

    await tester.tap(find.text('REMAINING'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('CONSUMED'), findsOneWidget);

    // Navigate across all 5 bottom navigation tabs
    for (final String tabLabel in <String>[
      'Food',
      'Analytics',
      'Strategy',
      'Wellness',
      'Home',
    ]) {
      await tester.tap(find.text(tabLabel));
      await tester.pump(const Duration(milliseconds: 300));
    }

    // Open Quick Action Center via FontAwesomeIcons.plus FAB
    final Finder quickFab = find.byKey(const ValueKey<String>('quick_action_fab'));
    expect(quickFab, findsOneWidget);

    await tester.tap(quickFab);
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('Quick Action Center'), findsOneWidget);
    expect(find.text('Search Foods'), findsOneWidget);
    expect(find.text('Scan Barcode'), findsOneWidget);
    expect(find.text('AI Meal Parser'), findsOneWidget);
    expect(find.text('Weekly Check-In'), findsOneWidget);
  });
}
