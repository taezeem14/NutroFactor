import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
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

  @override
  Future<void> setStudioColorMode(bool enabled) async {}

  @override
  Future<void> setDarkTheme(bool enabled) async {}

  @override
  Future<void> setHighContrast(bool enabled) async {}

  @override
  Future<void> updateDashboardLayoutJson(String json) async {}

  @override
  Future<void> updatePinnedNutrientsJson(String json) async {}

  @override
  Future<void> updateChartAveragingMode(String mode) async {}

  @override
  Future<void> updateStepSettings({
    bool? alwaysActiveSteps,
    String? stepSensitivity,
    double? strideLengthCm,
    bool clearCustomStride = false,
  }) async {}

  @override
  Future<void> setGoalWeightKg(double? goalWeightKg) async {}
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

  @override
  Future<int> insertFoodLog(FoodLogsCompanion entry) async => 99;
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

  @override
  Stream<List<DailyHabit>> watchDailyHabitsRange(
    String startDateKey,
    String endDateKey,
  ) =>
      Stream<List<DailyHabit>>.value(<DailyHabit>[_habit]);

  @override
  Future<List<DailyHabit>> getDailyHabitsRange(
    String startDateKey,
    String endDateKey,
  ) async =>
      <DailyHabit>[_habit];

  @override
  Future<void> setDayLogStatus(String dateKey, String status) async {}

  @override
  Future<void> setDailyFoodNote(String dateKey, String note) async {}
}

class _FakeMetricsDao extends Fake implements MetricsDao {
  _FakeMetricsDao(this._measurements);

  final List<BodyMeasurement> _measurements;

  @override
  Stream<List<BodyMeasurement>> watchBodyMeasurements({int limit = 60}) =>
      Stream<List<BodyMeasurement>>.value(_measurements);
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
    studioColorMode: true,
    dashboardLayoutJson:
        '{"order":["primary_focus","insights","pinned_nutrients","macro_rings","expenditure","steps","hydration","habits"],"hidden":[]}',
    pinnedNutrientsJson:
        '["proteinG","fiberG","sodiumMg","potassiumMg","magnesiumMg","vitDMcg"]',
    chartAveragingMode: 'D',
    alwaysActiveSteps: true,
    stepSensitivity: 'balanced',
    strideLengthCm: null,
    goalWeightKg: 75.0,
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
    dayLogStatus: 'normal',
    foodNote: '',
  );
  final DateTime prevDate = DateTime.now().subtract(const Duration(days: 7));
  final String prevKey = AppDatabase.formatDateKey(prevDate);
  final List<BodyMeasurement> measurements = <BodyMeasurement>[
    BodyMeasurement(
      id: 2,
      dateKey: todayKey,
      neckCm: 38.0,
      shouldersCm: 118.5,
      chestCm: 103.0,
      waistCm: 81.0,
      hipsCm: 96.0,
      leftArmCm: 37.2,
      rightArmCm: 37.5,
      forearmCm: 30.2,
      leftThighCm: 58.0,
      rightThighCm: 58.2,
      calfCm: 39.0,
      navyBodyFatPct: 13.4,
      frontPhotoPath: null,
      sidePhotoPath: null,
      backPhotoPath: null,
    ),
    BodyMeasurement(
      id: 1,
      dateKey: prevKey,
      neckCm: 38.2,
      shouldersCm: 118.0,
      chestCm: 102.5,
      waistCm: 82.0,
      hipsCm: 96.5,
      leftArmCm: 37.0,
      rightArmCm: 37.2,
      forearmCm: 30.0,
      leftThighCm: 58.0,
      rightThighCm: 58.0,
      calfCm: 38.8,
      navyBodyFatPct: 14.1,
      frontPhotoPath: null,
      sidePhotoPath: null,
      backPhotoPath: null,
    ),
  ];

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
    metricsDaoProvider.overrideWithValue(_FakeMetricsDao(measurements)),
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
      (Ref ref) => Stream<List<BodyMeasurement>>.value(measurements),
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

    // Studio Dashboard sections & Remaining <-> Consumed ring toggle
    expect(find.text('Primary Focus'), findsOneWidget);
    expect(find.text('Insights & Analytics'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('REMAINING'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    Scrollable.ensureVisible(
      tester.element(find.text('REMAINING')),
      alignment: 0.5,
    );
    await tester.pump(const Duration(milliseconds: 200));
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

  testWidgets(
      'Studio Configure sheet, Analytics Chart Averaging, Settings Author & Tape Comparison work cleanly',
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

    // 1. Open Configure Dashboard sheet from header sliders icon
    await tester.tap(find.byIcon(FontAwesomeIcons.sliders).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Configure Dashboard'), findsOneWidget);
    expect(find.text('MacroFactor Studio Colors'), findsOneWidget);
    expect(find.text('Reset Default Order'), findsOneWidget);
    Navigator.of(tester.element(find.text('Configure Dashboard'))).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    // 2. Analytics tab: timeframes + Chart Averaging (D/W/M) + Weekly Recap
    await tester.tap(find.text('Analytics'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('1W'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);

    await tester.tap(find.text('Recap'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Weekly Recap'), findsOneWidget);
    Navigator.of(tester.element(find.text('Weekly Recap'))).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    await tester.tap(find.text('D').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Chart Averaging'), findsOneWidget);
    expect(find.text('D - Daily'), findsOneWidget);
    expect(find.text('W - Weekly'), findsOneWidget);
    expect(find.text('M - Monthly'), findsOneWidget);
    Navigator.of(tester.element(find.text('Chart Averaging'))).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    // 2b. Food tab: Day Log Status & Daily Note controls
    await tester.tap(find.text('Food'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Tracked'), findsOneWidget);
    expect(find.text('Fasted Day'), findsOneWidget);
    expect(find.text('Exclude from TDEE'), findsOneWidget);
    expect(find.text('Daily Note'), findsOneWidget);

    // 2c. Strategy tab: Weekly Scorecard & Goal Weight Arrival Forecaster
    await tester.tap(find.text('Strategy'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.scrollUntilVisible(
      find.text('Goal Weight & Arrival'),
      240,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('7-Day Adherence & Output'), findsOneWidget);
    expect(find.text('Goal Weight & Arrival'), findsOneWidget);

    // 3. Wellness tab -> Settings -> Author attribution & Always-Active step engine
    await tester.tap(find.text('Wellness'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Biofeedback & Privacy'), findsOneWidget);

    await tester.tap(find.byIcon(FontAwesomeIcons.gear).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('APPEARANCE & STUDIO UI'), findsOneWidget);
    expect(find.text('MacroFactor Studio Colors'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Always-Active Background Sensor'),
      240,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Always-Active Background Sensor'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('HOME-SCREEN WIDGET & QUICK TILE'),
      240,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('HOME-SCREEN WIDGET & QUICK TILE'), findsOneWidget);
    expect(find.text('Live Tracker & Quick Tile'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('github.com/taezeem14'),
      260,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('AUTHOR & OPEN SOURCE'), findsAtLeastNWidgets(1));
    expect(find.text('Muhammad Taezeem Tariq'), findsOneWidget);
    expect(find.text('github.com/taezeem14'), findsOneWidget);

    Navigator.of(tester.element(find.text('Muhammad Taezeem Tariq'))).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    // 4. Wellness -> Body Metrics -> Grouped Tape Measurement Comparison
    Scrollable.ensureVisible(
      tester.element(find.text('Body Metrics')),
      alignment: 0.35,
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Body Metrics'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Body Measurements'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('UPPER BODY'),
      240,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('UPPER BODY'), findsOneWidget);
    expect(find.text('Shoulders'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Calf'),
      240,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('ARMS'), findsOneWidget);
    expect(find.text('LEGS'), findsOneWidget);
    expect(find.text('Forearm'), findsOneWidget);
    expect(find.text('Calf'), findsOneWidget);
  });

  testWidgets(
      'Narrow 360dp phone viewport renders all 5 tabs cleanly with zero overflows',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(720, 1520);
    tester.view.devicePixelRatio = 2.0;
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

    for (final String tabLabel in <String>[
      'Home',
      'Food',
      'Analytics',
      'Strategy',
      'Wellness',
    ]) {
      await tester.tap(find.text(tabLabel));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Onboarding accepts youth age 9 via Age tap-to-edit sheet',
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

    await tester.scrollUntilVisible(
      find.text('AGE'),
      160,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('AGE'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('Enter Exact Age'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, '9');
    await tester.tap(find.text('Apply Age'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('9 yrs'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
