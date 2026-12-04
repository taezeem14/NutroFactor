import 'package:drift/drift.dart';

/// Singleton user profile, goal configuration, hydration schedule, and app settings.
class UserProfiles extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text().withDefault(const Constant(''))();

  /// Biological sex used for BMR and US Navy BF% equations (`'male'` | `'female'`).
  TextColumn get sex => text().withDefault(const Constant('male'))();

  IntColumn get age => integer().withDefault(const Constant(28))();

  RealColumn get heightCm => real().withDefault(const Constant(175.0))();

  RealColumn get activityMultiplier =>
      real().withDefault(const Constant(1.55))();

  /// Display unit preference (`'metric'` | `'imperial'`).
  TextColumn get unitSystem => text().withDefault(const Constant('metric'))();

  /// Nutritional phase (`'lose'` | `'maintain'` | `'gain'` | `'reverse'`).
  TextColumn get goalType => text().withDefault(const Constant('maintain'))();

  /// Target weekly body-weight change percentage (e.g., `-0.5` for 0.5% loss/week).
  RealColumn get targetWeeklyRatePct =>
      real().withDefault(const Constant(0.0))();

  /// Coaching workflow (`'coached'` | `'collaborative'` | `'manual'`).
  TextColumn get coachingMode =>
      text().withDefault(const Constant('coached'))();

  /// Macro distribution preset (`'balanced'` | `'high_protein'` | `'low_carb'` | `'low_fat'` | `'keto'` | `'custom'`).
  TextColumn get macroPreset =>
      text().withDefault(const Constant('balanced'))();

  RealColumn get proteinPerKg => real().withDefault(const Constant(2.0))();

  IntColumn get dailyStepGoal => integer().withDefault(const Constant(10000))();

  IntColumn get dailyWaterGoalMl =>
      integer().withDefault(const Constant(3000))();

  BoolColumn get autoWaterGoal =>
      boolean().withDefault(const Constant(true))();

  IntColumn get waterReminderIntervalMins =>
      integer().withDefault(const Constant(90))();

  BoolColumn get waterRemindersEnabled =>
      boolean().withDefault(const Constant(true))();

  /// Wake window start in minutes from midnight (default `450` = 07:30).
  IntColumn get wakeStartMinutes =>
      integer().withDefault(const Constant(450))();

  /// Wake window end in minutes from midnight (default `1380` = 23:00).
  IntColumn get wakeEndMinutes =>
      integer().withDefault(const Constant(1380))();

  BoolColumn get highContrastMode =>
      boolean().withDefault(const Constant(false))();

  /// Optional SHA-256 hash for the local progress photo vault PIN lock.
  TextColumn get pinHash => text().nullable()();

  BoolColumn get onboardingCompleted =>
      boolean().withDefault(const Constant(false))();

  /// Theme polarity (`true` = Obsidian Dark primary, `false` = Light Monochrome).
  BoolColumn get darkThemeMode =>
      boolean().withDefault(const Constant(true))();

  /// MacroFactor Studio accent color mode (`true`) vs pure monochrome (`false`).
  BoolColumn get studioColorMode =>
      boolean().withDefault(const Constant(true))();

  /// JSON configuration defining dashboard card order and hidden sections.
  TextColumn get dashboardLayoutJson => text().withDefault(
        const Constant(
          '{"order":["primary_focus","insights","pinned_nutrients","macro_rings","expenditure","steps","hydration","habits"],"hidden":[]}',
        ),
      )();

  /// JSON array of nutrient keys pinned to the dashboard pinned-nutrients card.
  TextColumn get pinnedNutrientsJson => text().withDefault(
        const Constant(
          '["proteinG","fiberG","sodiumMg","potassiumMg","magnesiumMg","vitDMcg"]',
        ),
      )();

  /// Chart averaging window (`'D'` | `'W'` | `'M'`).
  TextColumn get chartAveragingMode =>
      text().withDefault(const Constant('D'))();

  /// Whether background pedometer tracking remains always active.
  BoolColumn get alwaysActiveSteps =>
      boolean().withDefault(const Constant(true))();

  /// Step detection sensitivity (`'strict'` | `'balanced'` | `'high'`).
  TextColumn get stepSensitivity =>
      text().withDefault(const Constant('balanced'))();

  /// Optional user-calibrated step stride length in centimeters.
  RealColumn get strideLengthCm => real().nullable()();

  /// Optional target goal weight in kilograms for Goal Trajectory forecasting.
  RealColumn get goalWeightKg => real().nullable()();
}

/// Daily scale weight records paired with gap-interpolated EWMA trend weights.
class WeightLogs extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Calendar date identifier (`'YYYY-MM-DD'`), unique per day.
  TextColumn get dateKey => text().unique()();

  RealColumn get rawWeightKg => real()();

  RealColumn get trendWeightKg => real()();

  RealColumn get bodyFatPct => real().nullable()();

  TextColumn get note => text().nullable()();

  DateTimeColumn get createdAt =>
      dateTime().withDefault(currentDateAndTime)();
}

/// Daily adaptive TDEE expenditure solver snapshots and weekly check-in markers.
class ExpenditureLogs extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Calendar date identifier (`'YYYY-MM-DD'`), unique per day.
  TextColumn get dateKey => text().unique()();

  RealColumn get expenditureKcal => real()();

  /// Logging completeness confidence (`0.0–1.0`).
  RealColumn get confidenceScore => real()();

  RealColumn get rolling14dIntakeKcal => real()();

  RealColumn get rolling14dWeightDeltaKg => real()();

  BoolColumn get isCheckIn => boolean().withDefault(const Constant(false))();
}

/// Active and historical weekly macro programs with 7-day collaborative multipliers.
class WeeklyPrograms extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// ISO week start date (`'YYYY-MM-DD'`).
  TextColumn get weekStartDateKey => text()();

  IntColumn get baseCalories => integer()();

  IntColumn get proteinG => integer()();

  IntColumn get carbsG => integer()();

  IntColumn get fatG => integer()();

  /// JSON object mapping ISO weekday `'1'..'7'` to calorie multipliers summing to `7.0`.
  TextColumn get dayMultipliersJson => text().withDefault(
        const Constant(
          '{"1":1.0,"2":1.0,"3":1.0,"4":1.0,"5":1.0,"6":1.0,"7":1.0}',
        ),
      )();
}

/// Offline whole-food database, cached OpenFoodFacts items, custom foods, and recipes.
@TableIndex(name: 'idx_food_items_barcode', columns: {#barcode})
@TableIndex(name: 'idx_food_items_name', columns: {#name})
class FoodItems extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get externalId => text().nullable()();

  TextColumn get barcode => text().nullable()();

  TextColumn get name => text()();

  TextColumn get brand => text().nullable()();

  TextColumn get category => text().withDefault(const Constant('General'))();

  RealColumn get defaultServingG =>
      real().withDefault(const Constant(100.0))();

  TextColumn get servingLabel => text().withDefault(const Constant('100g'))();

  RealColumn get kcalPer100g => real()();

  RealColumn get proteinPer100g => real()();

  RealColumn get carbsPer100g => real()();

  RealColumn get fatPer100g => real()();

  RealColumn get fiberPer100g => real().withDefault(const Constant(0.0))();

  RealColumn get sugarPer100g => real().withDefault(const Constant(0.0))();

  RealColumn get satFatPer100g => real().withDefault(const Constant(0.0))();

  RealColumn get sodiumMgPer100g => real().withDefault(const Constant(0.0))();

  RealColumn get potassiumMgPer100g =>
      real().withDefault(const Constant(0.0))();

  RealColumn get magnesiumMgPer100g =>
      real().withDefault(const Constant(0.0))();

  RealColumn get calciumMgPer100g => real().withDefault(const Constant(0.0))();

  RealColumn get ironMgPer100g => real().withDefault(const Constant(0.0))();

  RealColumn get zincMgPer100g => real().withDefault(const Constant(0.0))();

  RealColumn get vitAMcgPer100g => real().withDefault(const Constant(0.0))();

  RealColumn get vitCMgPer100g => real().withDefault(const Constant(0.0))();

  RealColumn get vitDMcgPer100g => real().withDefault(const Constant(0.0))();

  RealColumn get vitB12McgPer100g => real().withDefault(const Constant(0.0))();

  BoolColumn get isCustom => boolean().withDefault(const Constant(false))();

  BoolColumn get isRecipe => boolean().withDefault(const Constant(false))();

  /// Optional JSON array describing recipe ingredients and yield weight.
  TextColumn get recipeIngredientsJson => text().nullable()();

  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();

  IntColumn get useCount => integer().withDefault(const Constant(0))();

  DateTimeColumn get lastUsedAt => dateTime().nullable()();
}

/// 24-hour timeline nutrition log entries with snapshotted macros and micronutrients.
@TableIndex(name: 'idx_food_logs_date_key', columns: {#dateKey})
class FoodLogs extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Calendar date identifier (`'YYYY-MM-DD'`).
  TextColumn get dateKey => text()();

  /// Hour of day (`0–23`) on the 24-hour food timeline.
  IntColumn get hourSlot => integer()();

  TextColumn get mealLabel => text().withDefault(const Constant('Meal'))();

  /// Nullable reference to [FoodItems] so quick-add calorie/macro entries work standalone.
  IntColumn get foodItemId => integer()
      .nullable()
      .references(FoodItems, #id, onDelete: KeyAction.setNull)();

  TextColumn get foodNameSnapshot => text()();

  RealColumn get quantityG => real()();

  RealColumn get calories => real()();

  RealColumn get proteinG => real()();

  RealColumn get carbsG => real()();

  RealColumn get fatG => real()();

  RealColumn get fiberG => real().withDefault(const Constant(0.0))();

  /// JSON object storing scaled micronutrient values for the logged serving.
  TextColumn get microsJson => text().withDefault(const Constant('{}'))();

  DateTimeColumn get loggedAt =>
      dateTime().withDefault(currentDateAndTime)();
}

/// Daily hardware accelerometer and manual step tracking summaries.
class StepLogs extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Calendar date identifier (`'YYYY-MM-DD'`), unique per day.
  TextColumn get dateKey => text().unique()();

  IntColumn get sensorSteps => integer().withDefault(const Constant(0))();

  IntColumn get manualSteps => integer().withDefault(const Constant(0))();

  IntColumn get lastHardwareBootReading =>
      integer().withDefault(const Constant(0))();

  RealColumn get distanceKm => real().withDefault(const Constant(0.0))();

  IntColumn get activeMinutes => integer().withDefault(const Constant(0))();

  RealColumn get estimatedBurnKcal =>
      real().withDefault(const Constant(0.0))();
}

/// Timestamped beverage and effective hydration entries.
@TableIndex(name: 'idx_water_logs_date_key', columns: {#dateKey})
class WaterLogs extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Calendar date identifier (`'YYYY-MM-DD'`).
  TextColumn get dateKey => text()();

  IntColumn get volumeMl => integer()();

  /// Beverage classification (`'water'` | `'electrolytes'` | `'tea'` | `'coffee'`).
  TextColumn get beverageType => text().withDefault(const Constant('water'))();

  /// Hydration volume adjusted by beverage retention factor.
  IntColumn get effectiveHydrationMl => integer()();

  DateTimeColumn get loggedAt =>
      dateTime().withDefault(currentDateAndTime)();
}

/// Intermittent fasting timer windows and completed session history.
class FastingSessions extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Protocol preset (`'14:10'` | `'16:8'` | `'18:6'` | `'20:4'` | `'OMAD'` | `'Custom'`).
  TextColumn get protocol => text()();

  IntColumn get targetHours => integer()();

  DateTimeColumn get startedAt => dateTime()();

  DateTimeColumn get endedAt => dateTime().nullable()();

  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
}

/// 8-site anthropometric circumferences, US Navy body fat %, and private vault photo paths.
class BodyMeasurements extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Calendar date identifier (`'YYYY-MM-DD'`), unique per day.
  TextColumn get dateKey => text().unique()();

  RealColumn get neckCm => real().nullable()();

  RealColumn get chestCm => real().nullable()();

  RealColumn get waistCm => real().nullable()();

  RealColumn get hipsCm => real().nullable()();

  RealColumn get leftArmCm => real().nullable()();

  RealColumn get rightArmCm => real().nullable()();

  RealColumn get leftThighCm => real().nullable()();

  RealColumn get rightThighCm => real().nullable()();

  RealColumn get shouldersCm => real().nullable()();

  RealColumn get forearmCm => real().nullable()();

  RealColumn get calfCm => real().nullable()();

  RealColumn get navyBodyFatPct => real().nullable()();

  TextColumn get frontPhotoPath => text().nullable()();

  TextColumn get sidePhotoPath => text().nullable()();

  TextColumn get backPhotoPath => text().nullable()();
}

/// Daily supplement adherence, sleep duration, and subjective biofeedback ratings.
class DailyHabits extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Calendar date identifier (`'YYYY-MM-DD'`), unique per day.
  TextColumn get dateKey => text().unique()();

  BoolColumn get creatine => boolean().withDefault(const Constant(false))();

  BoolColumn get electrolytes => boolean().withDefault(const Constant(false))();

  BoolColumn get multivitamin => boolean().withDefault(const Constant(false))();

  BoolColumn get omega3 => boolean().withDefault(const Constant(false))();

  RealColumn get sleepHours => real().withDefault(const Constant(7.5))();

  /// Subjective hunger rating (`1–5`).
  IntColumn get hungerScore => integer().withDefault(const Constant(3))();

  /// Subjective energy rating (`1–5`).
  IntColumn get energyScore => integer().withDefault(const Constant(3))();

  /// Subjective stress rating (`1–5`).
  IntColumn get stressScore => integer().withDefault(const Constant(3))();

  /// MacroFactor day logging status (`'normal'` | `'fasted'` | `'excluded'`).
  TextColumn get dayLogStatus => text().withDefault(const Constant('normal'))();

  /// Optional daily nutrition & coaching journal note.
  TextColumn get foodNote => text().withDefault(const Constant(''))();
}
