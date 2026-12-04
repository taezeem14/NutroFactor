// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UserProfilesTable extends UserProfiles
    with TableInfo<$UserProfilesTable, UserProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _sexMeta = const VerificationMeta('sex');
  @override
  late final GeneratedColumn<String> sex = GeneratedColumn<String>(
      'sex', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('male'));
  static const VerificationMeta _ageMeta = const VerificationMeta('age');
  @override
  late final GeneratedColumn<int> age = GeneratedColumn<int>(
      'age', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(28));
  static const VerificationMeta _heightCmMeta =
      const VerificationMeta('heightCm');
  @override
  late final GeneratedColumn<double> heightCm = GeneratedColumn<double>(
      'height_cm', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(175.0));
  static const VerificationMeta _activityMultiplierMeta =
      const VerificationMeta('activityMultiplier');
  @override
  late final GeneratedColumn<double> activityMultiplier =
      GeneratedColumn<double>('activity_multiplier', aliasedName, false,
          type: DriftSqlType.double,
          requiredDuringInsert: false,
          defaultValue: const Constant(1.55));
  static const VerificationMeta _unitSystemMeta =
      const VerificationMeta('unitSystem');
  @override
  late final GeneratedColumn<String> unitSystem = GeneratedColumn<String>(
      'unit_system', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('metric'));
  static const VerificationMeta _goalTypeMeta =
      const VerificationMeta('goalType');
  @override
  late final GeneratedColumn<String> goalType = GeneratedColumn<String>(
      'goal_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('maintain'));
  static const VerificationMeta _targetWeeklyRatePctMeta =
      const VerificationMeta('targetWeeklyRatePct');
  @override
  late final GeneratedColumn<double> targetWeeklyRatePct =
      GeneratedColumn<double>('target_weekly_rate_pct', aliasedName, false,
          type: DriftSqlType.double,
          requiredDuringInsert: false,
          defaultValue: const Constant(0.0));
  static const VerificationMeta _coachingModeMeta =
      const VerificationMeta('coachingMode');
  @override
  late final GeneratedColumn<String> coachingMode = GeneratedColumn<String>(
      'coaching_mode', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('coached'));
  static const VerificationMeta _macroPresetMeta =
      const VerificationMeta('macroPreset');
  @override
  late final GeneratedColumn<String> macroPreset = GeneratedColumn<String>(
      'macro_preset', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('balanced'));
  static const VerificationMeta _proteinPerKgMeta =
      const VerificationMeta('proteinPerKg');
  @override
  late final GeneratedColumn<double> proteinPerKg = GeneratedColumn<double>(
      'protein_per_kg', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(2.0));
  static const VerificationMeta _dailyStepGoalMeta =
      const VerificationMeta('dailyStepGoal');
  @override
  late final GeneratedColumn<int> dailyStepGoal = GeneratedColumn<int>(
      'daily_step_goal', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(10000));
  static const VerificationMeta _dailyWaterGoalMlMeta =
      const VerificationMeta('dailyWaterGoalMl');
  @override
  late final GeneratedColumn<int> dailyWaterGoalMl = GeneratedColumn<int>(
      'daily_water_goal_ml', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(3000));
  static const VerificationMeta _autoWaterGoalMeta =
      const VerificationMeta('autoWaterGoal');
  @override
  late final GeneratedColumn<bool> autoWaterGoal = GeneratedColumn<bool>(
      'auto_water_goal', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("auto_water_goal" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _waterReminderIntervalMinsMeta =
      const VerificationMeta('waterReminderIntervalMins');
  @override
  late final GeneratedColumn<int> waterReminderIntervalMins =
      GeneratedColumn<int>('water_reminder_interval_mins', aliasedName, false,
          type: DriftSqlType.int,
          requiredDuringInsert: false,
          defaultValue: const Constant(90));
  static const VerificationMeta _waterRemindersEnabledMeta =
      const VerificationMeta('waterRemindersEnabled');
  @override
  late final GeneratedColumn<bool> waterRemindersEnabled =
      GeneratedColumn<bool>('water_reminders_enabled', aliasedName, false,
          type: DriftSqlType.bool,
          requiredDuringInsert: false,
          defaultConstraints: GeneratedColumn.constraintIsAlways(
              'CHECK ("water_reminders_enabled" IN (0, 1))'),
          defaultValue: const Constant(true));
  static const VerificationMeta _wakeStartMinutesMeta =
      const VerificationMeta('wakeStartMinutes');
  @override
  late final GeneratedColumn<int> wakeStartMinutes = GeneratedColumn<int>(
      'wake_start_minutes', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(450));
  static const VerificationMeta _wakeEndMinutesMeta =
      const VerificationMeta('wakeEndMinutes');
  @override
  late final GeneratedColumn<int> wakeEndMinutes = GeneratedColumn<int>(
      'wake_end_minutes', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1380));
  static const VerificationMeta _highContrastModeMeta =
      const VerificationMeta('highContrastMode');
  @override
  late final GeneratedColumn<bool> highContrastMode = GeneratedColumn<bool>(
      'high_contrast_mode', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("high_contrast_mode" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _pinHashMeta =
      const VerificationMeta('pinHash');
  @override
  late final GeneratedColumn<String> pinHash = GeneratedColumn<String>(
      'pin_hash', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _onboardingCompletedMeta =
      const VerificationMeta('onboardingCompleted');
  @override
  late final GeneratedColumn<bool> onboardingCompleted = GeneratedColumn<bool>(
      'onboarding_completed', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("onboarding_completed" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _darkThemeModeMeta =
      const VerificationMeta('darkThemeMode');
  @override
  late final GeneratedColumn<bool> darkThemeMode = GeneratedColumn<bool>(
      'dark_theme_mode', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("dark_theme_mode" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _studioColorModeMeta =
      const VerificationMeta('studioColorMode');
  @override
  late final GeneratedColumn<bool> studioColorMode = GeneratedColumn<bool>(
      'studio_color_mode', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("studio_color_mode" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _dashboardLayoutJsonMeta =
      const VerificationMeta('dashboardLayoutJson');
  @override
  late final GeneratedColumn<String> dashboardLayoutJson = GeneratedColumn<
          String>('dashboard_layout_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(
          '{"order":["primary_focus","insights","pinned_nutrients","macro_rings","expenditure","steps","hydration","habits"],"hidden":[]}'));
  static const VerificationMeta _pinnedNutrientsJsonMeta =
      const VerificationMeta('pinnedNutrientsJson');
  @override
  late final GeneratedColumn<String> pinnedNutrientsJson = GeneratedColumn<
          String>('pinned_nutrients_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(
          '["proteinG","fiberG","sodiumMg","potassiumMg","magnesiumMg","vitDMcg"]'));
  static const VerificationMeta _chartAveragingModeMeta =
      const VerificationMeta('chartAveragingMode');
  @override
  late final GeneratedColumn<String> chartAveragingMode =
      GeneratedColumn<String>('chart_averaging_mode', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant('D'));
  static const VerificationMeta _alwaysActiveStepsMeta =
      const VerificationMeta('alwaysActiveSteps');
  @override
  late final GeneratedColumn<bool> alwaysActiveSteps = GeneratedColumn<bool>(
      'always_active_steps', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("always_active_steps" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _stepSensitivityMeta =
      const VerificationMeta('stepSensitivity');
  @override
  late final GeneratedColumn<String> stepSensitivity = GeneratedColumn<String>(
      'step_sensitivity', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('balanced'));
  static const VerificationMeta _strideLengthCmMeta =
      const VerificationMeta('strideLengthCm');
  @override
  late final GeneratedColumn<double> strideLengthCm = GeneratedColumn<double>(
      'stride_length_cm', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _goalWeightKgMeta =
      const VerificationMeta('goalWeightKg');
  @override
  late final GeneratedColumn<double> goalWeightKg = GeneratedColumn<double>(
      'goal_weight_kg', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        sex,
        age,
        heightCm,
        activityMultiplier,
        unitSystem,
        goalType,
        targetWeeklyRatePct,
        coachingMode,
        macroPreset,
        proteinPerKg,
        dailyStepGoal,
        dailyWaterGoalMl,
        autoWaterGoal,
        waterReminderIntervalMins,
        waterRemindersEnabled,
        wakeStartMinutes,
        wakeEndMinutes,
        highContrastMode,
        pinHash,
        onboardingCompleted,
        darkThemeMode,
        studioColorMode,
        dashboardLayoutJson,
        pinnedNutrientsJson,
        chartAveragingMode,
        alwaysActiveSteps,
        stepSensitivity,
        strideLengthCm,
        goalWeightKg
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_profiles';
  @override
  VerificationContext validateIntegrity(Insertable<UserProfile> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    }
    if (data.containsKey('sex')) {
      context.handle(
          _sexMeta, sex.isAcceptableOrUnknown(data['sex']!, _sexMeta));
    }
    if (data.containsKey('age')) {
      context.handle(
          _ageMeta, age.isAcceptableOrUnknown(data['age']!, _ageMeta));
    }
    if (data.containsKey('height_cm')) {
      context.handle(_heightCmMeta,
          heightCm.isAcceptableOrUnknown(data['height_cm']!, _heightCmMeta));
    }
    if (data.containsKey('activity_multiplier')) {
      context.handle(
          _activityMultiplierMeta,
          activityMultiplier.isAcceptableOrUnknown(
              data['activity_multiplier']!, _activityMultiplierMeta));
    }
    if (data.containsKey('unit_system')) {
      context.handle(
          _unitSystemMeta,
          unitSystem.isAcceptableOrUnknown(
              data['unit_system']!, _unitSystemMeta));
    }
    if (data.containsKey('goal_type')) {
      context.handle(_goalTypeMeta,
          goalType.isAcceptableOrUnknown(data['goal_type']!, _goalTypeMeta));
    }
    if (data.containsKey('target_weekly_rate_pct')) {
      context.handle(
          _targetWeeklyRatePctMeta,
          targetWeeklyRatePct.isAcceptableOrUnknown(
              data['target_weekly_rate_pct']!, _targetWeeklyRatePctMeta));
    }
    if (data.containsKey('coaching_mode')) {
      context.handle(
          _coachingModeMeta,
          coachingMode.isAcceptableOrUnknown(
              data['coaching_mode']!, _coachingModeMeta));
    }
    if (data.containsKey('macro_preset')) {
      context.handle(
          _macroPresetMeta,
          macroPreset.isAcceptableOrUnknown(
              data['macro_preset']!, _macroPresetMeta));
    }
    if (data.containsKey('protein_per_kg')) {
      context.handle(
          _proteinPerKgMeta,
          proteinPerKg.isAcceptableOrUnknown(
              data['protein_per_kg']!, _proteinPerKgMeta));
    }
    if (data.containsKey('daily_step_goal')) {
      context.handle(
          _dailyStepGoalMeta,
          dailyStepGoal.isAcceptableOrUnknown(
              data['daily_step_goal']!, _dailyStepGoalMeta));
    }
    if (data.containsKey('daily_water_goal_ml')) {
      context.handle(
          _dailyWaterGoalMlMeta,
          dailyWaterGoalMl.isAcceptableOrUnknown(
              data['daily_water_goal_ml']!, _dailyWaterGoalMlMeta));
    }
    if (data.containsKey('auto_water_goal')) {
      context.handle(
          _autoWaterGoalMeta,
          autoWaterGoal.isAcceptableOrUnknown(
              data['auto_water_goal']!, _autoWaterGoalMeta));
    }
    if (data.containsKey('water_reminder_interval_mins')) {
      context.handle(
          _waterReminderIntervalMinsMeta,
          waterReminderIntervalMins.isAcceptableOrUnknown(
              data['water_reminder_interval_mins']!,
              _waterReminderIntervalMinsMeta));
    }
    if (data.containsKey('water_reminders_enabled')) {
      context.handle(
          _waterRemindersEnabledMeta,
          waterRemindersEnabled.isAcceptableOrUnknown(
              data['water_reminders_enabled']!, _waterRemindersEnabledMeta));
    }
    if (data.containsKey('wake_start_minutes')) {
      context.handle(
          _wakeStartMinutesMeta,
          wakeStartMinutes.isAcceptableOrUnknown(
              data['wake_start_minutes']!, _wakeStartMinutesMeta));
    }
    if (data.containsKey('wake_end_minutes')) {
      context.handle(
          _wakeEndMinutesMeta,
          wakeEndMinutes.isAcceptableOrUnknown(
              data['wake_end_minutes']!, _wakeEndMinutesMeta));
    }
    if (data.containsKey('high_contrast_mode')) {
      context.handle(
          _highContrastModeMeta,
          highContrastMode.isAcceptableOrUnknown(
              data['high_contrast_mode']!, _highContrastModeMeta));
    }
    if (data.containsKey('pin_hash')) {
      context.handle(_pinHashMeta,
          pinHash.isAcceptableOrUnknown(data['pin_hash']!, _pinHashMeta));
    }
    if (data.containsKey('onboarding_completed')) {
      context.handle(
          _onboardingCompletedMeta,
          onboardingCompleted.isAcceptableOrUnknown(
              data['onboarding_completed']!, _onboardingCompletedMeta));
    }
    if (data.containsKey('dark_theme_mode')) {
      context.handle(
          _darkThemeModeMeta,
          darkThemeMode.isAcceptableOrUnknown(
              data['dark_theme_mode']!, _darkThemeModeMeta));
    }
    if (data.containsKey('studio_color_mode')) {
      context.handle(
          _studioColorModeMeta,
          studioColorMode.isAcceptableOrUnknown(
              data['studio_color_mode']!, _studioColorModeMeta));
    }
    if (data.containsKey('dashboard_layout_json')) {
      context.handle(
          _dashboardLayoutJsonMeta,
          dashboardLayoutJson.isAcceptableOrUnknown(
              data['dashboard_layout_json']!, _dashboardLayoutJsonMeta));
    }
    if (data.containsKey('pinned_nutrients_json')) {
      context.handle(
          _pinnedNutrientsJsonMeta,
          pinnedNutrientsJson.isAcceptableOrUnknown(
              data['pinned_nutrients_json']!, _pinnedNutrientsJsonMeta));
    }
    if (data.containsKey('chart_averaging_mode')) {
      context.handle(
          _chartAveragingModeMeta,
          chartAveragingMode.isAcceptableOrUnknown(
              data['chart_averaging_mode']!, _chartAveragingModeMeta));
    }
    if (data.containsKey('always_active_steps')) {
      context.handle(
          _alwaysActiveStepsMeta,
          alwaysActiveSteps.isAcceptableOrUnknown(
              data['always_active_steps']!, _alwaysActiveStepsMeta));
    }
    if (data.containsKey('step_sensitivity')) {
      context.handle(
          _stepSensitivityMeta,
          stepSensitivity.isAcceptableOrUnknown(
              data['step_sensitivity']!, _stepSensitivityMeta));
    }
    if (data.containsKey('stride_length_cm')) {
      context.handle(
          _strideLengthCmMeta,
          strideLengthCm.isAcceptableOrUnknown(
              data['stride_length_cm']!, _strideLengthCmMeta));
    }
    if (data.containsKey('goal_weight_kg')) {
      context.handle(
          _goalWeightKgMeta,
          goalWeightKg.isAcceptableOrUnknown(
              data['goal_weight_kg']!, _goalWeightKgMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserProfile(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      sex: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sex'])!,
      age: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}age'])!,
      heightCm: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}height_cm'])!,
      activityMultiplier: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}activity_multiplier'])!,
      unitSystem: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}unit_system'])!,
      goalType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}goal_type'])!,
      targetWeeklyRatePct: attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}target_weekly_rate_pct'])!,
      coachingMode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}coaching_mode'])!,
      macroPreset: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}macro_preset'])!,
      proteinPerKg: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}protein_per_kg'])!,
      dailyStepGoal: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}daily_step_goal'])!,
      dailyWaterGoalMl: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}daily_water_goal_ml'])!,
      autoWaterGoal: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}auto_water_goal'])!,
      waterReminderIntervalMins: attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}water_reminder_interval_mins'])!,
      waterRemindersEnabled: attachedDatabase.typeMapping.read(
          DriftSqlType.bool,
          data['${effectivePrefix}water_reminders_enabled'])!,
      wakeStartMinutes: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}wake_start_minutes'])!,
      wakeEndMinutes: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}wake_end_minutes'])!,
      highContrastMode: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}high_contrast_mode'])!,
      pinHash: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}pin_hash']),
      onboardingCompleted: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}onboarding_completed'])!,
      darkThemeMode: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}dark_theme_mode'])!,
      studioColorMode: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}studio_color_mode'])!,
      dashboardLayoutJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}dashboard_layout_json'])!,
      pinnedNutrientsJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}pinned_nutrients_json'])!,
      chartAveragingMode: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}chart_averaging_mode'])!,
      alwaysActiveSteps: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}always_active_steps'])!,
      stepSensitivity: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}step_sensitivity'])!,
      strideLengthCm: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}stride_length_cm']),
      goalWeightKg: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}goal_weight_kg']),
    );
  }

  @override
  $UserProfilesTable createAlias(String alias) {
    return $UserProfilesTable(attachedDatabase, alias);
  }
}

class UserProfile extends DataClass implements Insertable<UserProfile> {
  final int id;
  final String name;

  /// Biological sex used for BMR and US Navy BF% equations (`'male'` | `'female'`).
  final String sex;
  final int age;
  final double heightCm;
  final double activityMultiplier;

  /// Display unit preference (`'metric'` | `'imperial'`).
  final String unitSystem;

  /// Nutritional phase (`'lose'` | `'maintain'` | `'gain'` | `'reverse'`).
  final String goalType;

  /// Target weekly body-weight change percentage (e.g., `-0.5` for 0.5% loss/week).
  final double targetWeeklyRatePct;

  /// Coaching workflow (`'coached'` | `'collaborative'` | `'manual'`).
  final String coachingMode;

  /// Macro distribution preset (`'balanced'` | `'high_protein'` | `'low_carb'` | `'low_fat'` | `'keto'` | `'custom'`).
  final String macroPreset;
  final double proteinPerKg;
  final int dailyStepGoal;
  final int dailyWaterGoalMl;
  final bool autoWaterGoal;
  final int waterReminderIntervalMins;
  final bool waterRemindersEnabled;

  /// Wake window start in minutes from midnight (default `450` = 07:30).
  final int wakeStartMinutes;

  /// Wake window end in minutes from midnight (default `1380` = 23:00).
  final int wakeEndMinutes;
  final bool highContrastMode;

  /// Optional SHA-256 hash for the local progress photo vault PIN lock.
  final String? pinHash;
  final bool onboardingCompleted;

  /// Theme polarity (`true` = Obsidian Dark primary, `false` = Light Monochrome).
  final bool darkThemeMode;

  /// MacroFactor Studio accent color mode (`true`) vs pure monochrome (`false`).
  final bool studioColorMode;

  /// JSON configuration defining dashboard card order and hidden sections.
  final String dashboardLayoutJson;

  /// JSON array of nutrient keys pinned to the dashboard pinned-nutrients card.
  final String pinnedNutrientsJson;

  /// Chart averaging window (`'D'` | `'W'` | `'M'`).
  final String chartAveragingMode;

  /// Whether background pedometer tracking remains always active.
  final bool alwaysActiveSteps;

  /// Step detection sensitivity (`'strict'` | `'balanced'` | `'high'`).
  final String stepSensitivity;

  /// Optional user-calibrated step stride length in centimeters.
  final double? strideLengthCm;

  /// Optional target goal weight in kilograms for Goal Trajectory forecasting.
  final double? goalWeightKg;
  const UserProfile(
      {required this.id,
      required this.name,
      required this.sex,
      required this.age,
      required this.heightCm,
      required this.activityMultiplier,
      required this.unitSystem,
      required this.goalType,
      required this.targetWeeklyRatePct,
      required this.coachingMode,
      required this.macroPreset,
      required this.proteinPerKg,
      required this.dailyStepGoal,
      required this.dailyWaterGoalMl,
      required this.autoWaterGoal,
      required this.waterReminderIntervalMins,
      required this.waterRemindersEnabled,
      required this.wakeStartMinutes,
      required this.wakeEndMinutes,
      required this.highContrastMode,
      this.pinHash,
      required this.onboardingCompleted,
      required this.darkThemeMode,
      required this.studioColorMode,
      required this.dashboardLayoutJson,
      required this.pinnedNutrientsJson,
      required this.chartAveragingMode,
      required this.alwaysActiveSteps,
      required this.stepSensitivity,
      this.strideLengthCm,
      this.goalWeightKg});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['sex'] = Variable<String>(sex);
    map['age'] = Variable<int>(age);
    map['height_cm'] = Variable<double>(heightCm);
    map['activity_multiplier'] = Variable<double>(activityMultiplier);
    map['unit_system'] = Variable<String>(unitSystem);
    map['goal_type'] = Variable<String>(goalType);
    map['target_weekly_rate_pct'] = Variable<double>(targetWeeklyRatePct);
    map['coaching_mode'] = Variable<String>(coachingMode);
    map['macro_preset'] = Variable<String>(macroPreset);
    map['protein_per_kg'] = Variable<double>(proteinPerKg);
    map['daily_step_goal'] = Variable<int>(dailyStepGoal);
    map['daily_water_goal_ml'] = Variable<int>(dailyWaterGoalMl);
    map['auto_water_goal'] = Variable<bool>(autoWaterGoal);
    map['water_reminder_interval_mins'] =
        Variable<int>(waterReminderIntervalMins);
    map['water_reminders_enabled'] = Variable<bool>(waterRemindersEnabled);
    map['wake_start_minutes'] = Variable<int>(wakeStartMinutes);
    map['wake_end_minutes'] = Variable<int>(wakeEndMinutes);
    map['high_contrast_mode'] = Variable<bool>(highContrastMode);
    if (!nullToAbsent || pinHash != null) {
      map['pin_hash'] = Variable<String>(pinHash);
    }
    map['onboarding_completed'] = Variable<bool>(onboardingCompleted);
    map['dark_theme_mode'] = Variable<bool>(darkThemeMode);
    map['studio_color_mode'] = Variable<bool>(studioColorMode);
    map['dashboard_layout_json'] = Variable<String>(dashboardLayoutJson);
    map['pinned_nutrients_json'] = Variable<String>(pinnedNutrientsJson);
    map['chart_averaging_mode'] = Variable<String>(chartAveragingMode);
    map['always_active_steps'] = Variable<bool>(alwaysActiveSteps);
    map['step_sensitivity'] = Variable<String>(stepSensitivity);
    if (!nullToAbsent || strideLengthCm != null) {
      map['stride_length_cm'] = Variable<double>(strideLengthCm);
    }
    if (!nullToAbsent || goalWeightKg != null) {
      map['goal_weight_kg'] = Variable<double>(goalWeightKg);
    }
    return map;
  }

  UserProfilesCompanion toCompanion(bool nullToAbsent) {
    return UserProfilesCompanion(
      id: Value(id),
      name: Value(name),
      sex: Value(sex),
      age: Value(age),
      heightCm: Value(heightCm),
      activityMultiplier: Value(activityMultiplier),
      unitSystem: Value(unitSystem),
      goalType: Value(goalType),
      targetWeeklyRatePct: Value(targetWeeklyRatePct),
      coachingMode: Value(coachingMode),
      macroPreset: Value(macroPreset),
      proteinPerKg: Value(proteinPerKg),
      dailyStepGoal: Value(dailyStepGoal),
      dailyWaterGoalMl: Value(dailyWaterGoalMl),
      autoWaterGoal: Value(autoWaterGoal),
      waterReminderIntervalMins: Value(waterReminderIntervalMins),
      waterRemindersEnabled: Value(waterRemindersEnabled),
      wakeStartMinutes: Value(wakeStartMinutes),
      wakeEndMinutes: Value(wakeEndMinutes),
      highContrastMode: Value(highContrastMode),
      pinHash: pinHash == null && nullToAbsent
          ? const Value.absent()
          : Value(pinHash),
      onboardingCompleted: Value(onboardingCompleted),
      darkThemeMode: Value(darkThemeMode),
      studioColorMode: Value(studioColorMode),
      dashboardLayoutJson: Value(dashboardLayoutJson),
      pinnedNutrientsJson: Value(pinnedNutrientsJson),
      chartAveragingMode: Value(chartAveragingMode),
      alwaysActiveSteps: Value(alwaysActiveSteps),
      stepSensitivity: Value(stepSensitivity),
      strideLengthCm: strideLengthCm == null && nullToAbsent
          ? const Value.absent()
          : Value(strideLengthCm),
      goalWeightKg: goalWeightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(goalWeightKg),
    );
  }

  factory UserProfile.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserProfile(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      sex: serializer.fromJson<String>(json['sex']),
      age: serializer.fromJson<int>(json['age']),
      heightCm: serializer.fromJson<double>(json['heightCm']),
      activityMultiplier:
          serializer.fromJson<double>(json['activityMultiplier']),
      unitSystem: serializer.fromJson<String>(json['unitSystem']),
      goalType: serializer.fromJson<String>(json['goalType']),
      targetWeeklyRatePct:
          serializer.fromJson<double>(json['targetWeeklyRatePct']),
      coachingMode: serializer.fromJson<String>(json['coachingMode']),
      macroPreset: serializer.fromJson<String>(json['macroPreset']),
      proteinPerKg: serializer.fromJson<double>(json['proteinPerKg']),
      dailyStepGoal: serializer.fromJson<int>(json['dailyStepGoal']),
      dailyWaterGoalMl: serializer.fromJson<int>(json['dailyWaterGoalMl']),
      autoWaterGoal: serializer.fromJson<bool>(json['autoWaterGoal']),
      waterReminderIntervalMins:
          serializer.fromJson<int>(json['waterReminderIntervalMins']),
      waterRemindersEnabled:
          serializer.fromJson<bool>(json['waterRemindersEnabled']),
      wakeStartMinutes: serializer.fromJson<int>(json['wakeStartMinutes']),
      wakeEndMinutes: serializer.fromJson<int>(json['wakeEndMinutes']),
      highContrastMode: serializer.fromJson<bool>(json['highContrastMode']),
      pinHash: serializer.fromJson<String?>(json['pinHash']),
      onboardingCompleted:
          serializer.fromJson<bool>(json['onboardingCompleted']),
      darkThemeMode: serializer.fromJson<bool>(json['darkThemeMode']),
      studioColorMode: serializer.fromJson<bool>(json['studioColorMode']),
      dashboardLayoutJson:
          serializer.fromJson<String>(json['dashboardLayoutJson']),
      pinnedNutrientsJson:
          serializer.fromJson<String>(json['pinnedNutrientsJson']),
      chartAveragingMode:
          serializer.fromJson<String>(json['chartAveragingMode']),
      alwaysActiveSteps: serializer.fromJson<bool>(json['alwaysActiveSteps']),
      stepSensitivity: serializer.fromJson<String>(json['stepSensitivity']),
      strideLengthCm: serializer.fromJson<double?>(json['strideLengthCm']),
      goalWeightKg: serializer.fromJson<double?>(json['goalWeightKg']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'sex': serializer.toJson<String>(sex),
      'age': serializer.toJson<int>(age),
      'heightCm': serializer.toJson<double>(heightCm),
      'activityMultiplier': serializer.toJson<double>(activityMultiplier),
      'unitSystem': serializer.toJson<String>(unitSystem),
      'goalType': serializer.toJson<String>(goalType),
      'targetWeeklyRatePct': serializer.toJson<double>(targetWeeklyRatePct),
      'coachingMode': serializer.toJson<String>(coachingMode),
      'macroPreset': serializer.toJson<String>(macroPreset),
      'proteinPerKg': serializer.toJson<double>(proteinPerKg),
      'dailyStepGoal': serializer.toJson<int>(dailyStepGoal),
      'dailyWaterGoalMl': serializer.toJson<int>(dailyWaterGoalMl),
      'autoWaterGoal': serializer.toJson<bool>(autoWaterGoal),
      'waterReminderIntervalMins':
          serializer.toJson<int>(waterReminderIntervalMins),
      'waterRemindersEnabled': serializer.toJson<bool>(waterRemindersEnabled),
      'wakeStartMinutes': serializer.toJson<int>(wakeStartMinutes),
      'wakeEndMinutes': serializer.toJson<int>(wakeEndMinutes),
      'highContrastMode': serializer.toJson<bool>(highContrastMode),
      'pinHash': serializer.toJson<String?>(pinHash),
      'onboardingCompleted': serializer.toJson<bool>(onboardingCompleted),
      'darkThemeMode': serializer.toJson<bool>(darkThemeMode),
      'studioColorMode': serializer.toJson<bool>(studioColorMode),
      'dashboardLayoutJson': serializer.toJson<String>(dashboardLayoutJson),
      'pinnedNutrientsJson': serializer.toJson<String>(pinnedNutrientsJson),
      'chartAveragingMode': serializer.toJson<String>(chartAveragingMode),
      'alwaysActiveSteps': serializer.toJson<bool>(alwaysActiveSteps),
      'stepSensitivity': serializer.toJson<String>(stepSensitivity),
      'strideLengthCm': serializer.toJson<double?>(strideLengthCm),
      'goalWeightKg': serializer.toJson<double?>(goalWeightKg),
    };
  }

  UserProfile copyWith(
          {int? id,
          String? name,
          String? sex,
          int? age,
          double? heightCm,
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
          bool? highContrastMode,
          Value<String?> pinHash = const Value.absent(),
          bool? onboardingCompleted,
          bool? darkThemeMode,
          bool? studioColorMode,
          String? dashboardLayoutJson,
          String? pinnedNutrientsJson,
          String? chartAveragingMode,
          bool? alwaysActiveSteps,
          String? stepSensitivity,
          Value<double?> strideLengthCm = const Value.absent(),
          Value<double?> goalWeightKg = const Value.absent()}) =>
      UserProfile(
        id: id ?? this.id,
        name: name ?? this.name,
        sex: sex ?? this.sex,
        age: age ?? this.age,
        heightCm: heightCm ?? this.heightCm,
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
        highContrastMode: highContrastMode ?? this.highContrastMode,
        pinHash: pinHash.present ? pinHash.value : this.pinHash,
        onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
        darkThemeMode: darkThemeMode ?? this.darkThemeMode,
        studioColorMode: studioColorMode ?? this.studioColorMode,
        dashboardLayoutJson: dashboardLayoutJson ?? this.dashboardLayoutJson,
        pinnedNutrientsJson: pinnedNutrientsJson ?? this.pinnedNutrientsJson,
        chartAveragingMode: chartAveragingMode ?? this.chartAveragingMode,
        alwaysActiveSteps: alwaysActiveSteps ?? this.alwaysActiveSteps,
        stepSensitivity: stepSensitivity ?? this.stepSensitivity,
        strideLengthCm:
            strideLengthCm.present ? strideLengthCm.value : this.strideLengthCm,
        goalWeightKg:
            goalWeightKg.present ? goalWeightKg.value : this.goalWeightKg,
      );
  UserProfile copyWithCompanion(UserProfilesCompanion data) {
    return UserProfile(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      sex: data.sex.present ? data.sex.value : this.sex,
      age: data.age.present ? data.age.value : this.age,
      heightCm: data.heightCm.present ? data.heightCm.value : this.heightCm,
      activityMultiplier: data.activityMultiplier.present
          ? data.activityMultiplier.value
          : this.activityMultiplier,
      unitSystem:
          data.unitSystem.present ? data.unitSystem.value : this.unitSystem,
      goalType: data.goalType.present ? data.goalType.value : this.goalType,
      targetWeeklyRatePct: data.targetWeeklyRatePct.present
          ? data.targetWeeklyRatePct.value
          : this.targetWeeklyRatePct,
      coachingMode: data.coachingMode.present
          ? data.coachingMode.value
          : this.coachingMode,
      macroPreset:
          data.macroPreset.present ? data.macroPreset.value : this.macroPreset,
      proteinPerKg: data.proteinPerKg.present
          ? data.proteinPerKg.value
          : this.proteinPerKg,
      dailyStepGoal: data.dailyStepGoal.present
          ? data.dailyStepGoal.value
          : this.dailyStepGoal,
      dailyWaterGoalMl: data.dailyWaterGoalMl.present
          ? data.dailyWaterGoalMl.value
          : this.dailyWaterGoalMl,
      autoWaterGoal: data.autoWaterGoal.present
          ? data.autoWaterGoal.value
          : this.autoWaterGoal,
      waterReminderIntervalMins: data.waterReminderIntervalMins.present
          ? data.waterReminderIntervalMins.value
          : this.waterReminderIntervalMins,
      waterRemindersEnabled: data.waterRemindersEnabled.present
          ? data.waterRemindersEnabled.value
          : this.waterRemindersEnabled,
      wakeStartMinutes: data.wakeStartMinutes.present
          ? data.wakeStartMinutes.value
          : this.wakeStartMinutes,
      wakeEndMinutes: data.wakeEndMinutes.present
          ? data.wakeEndMinutes.value
          : this.wakeEndMinutes,
      highContrastMode: data.highContrastMode.present
          ? data.highContrastMode.value
          : this.highContrastMode,
      pinHash: data.pinHash.present ? data.pinHash.value : this.pinHash,
      onboardingCompleted: data.onboardingCompleted.present
          ? data.onboardingCompleted.value
          : this.onboardingCompleted,
      darkThemeMode: data.darkThemeMode.present
          ? data.darkThemeMode.value
          : this.darkThemeMode,
      studioColorMode: data.studioColorMode.present
          ? data.studioColorMode.value
          : this.studioColorMode,
      dashboardLayoutJson: data.dashboardLayoutJson.present
          ? data.dashboardLayoutJson.value
          : this.dashboardLayoutJson,
      pinnedNutrientsJson: data.pinnedNutrientsJson.present
          ? data.pinnedNutrientsJson.value
          : this.pinnedNutrientsJson,
      chartAveragingMode: data.chartAveragingMode.present
          ? data.chartAveragingMode.value
          : this.chartAveragingMode,
      alwaysActiveSteps: data.alwaysActiveSteps.present
          ? data.alwaysActiveSteps.value
          : this.alwaysActiveSteps,
      stepSensitivity: data.stepSensitivity.present
          ? data.stepSensitivity.value
          : this.stepSensitivity,
      strideLengthCm: data.strideLengthCm.present
          ? data.strideLengthCm.value
          : this.strideLengthCm,
      goalWeightKg: data.goalWeightKg.present
          ? data.goalWeightKg.value
          : this.goalWeightKg,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserProfile(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sex: $sex, ')
          ..write('age: $age, ')
          ..write('heightCm: $heightCm, ')
          ..write('activityMultiplier: $activityMultiplier, ')
          ..write('unitSystem: $unitSystem, ')
          ..write('goalType: $goalType, ')
          ..write('targetWeeklyRatePct: $targetWeeklyRatePct, ')
          ..write('coachingMode: $coachingMode, ')
          ..write('macroPreset: $macroPreset, ')
          ..write('proteinPerKg: $proteinPerKg, ')
          ..write('dailyStepGoal: $dailyStepGoal, ')
          ..write('dailyWaterGoalMl: $dailyWaterGoalMl, ')
          ..write('autoWaterGoal: $autoWaterGoal, ')
          ..write('waterReminderIntervalMins: $waterReminderIntervalMins, ')
          ..write('waterRemindersEnabled: $waterRemindersEnabled, ')
          ..write('wakeStartMinutes: $wakeStartMinutes, ')
          ..write('wakeEndMinutes: $wakeEndMinutes, ')
          ..write('highContrastMode: $highContrastMode, ')
          ..write('pinHash: $pinHash, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('darkThemeMode: $darkThemeMode, ')
          ..write('studioColorMode: $studioColorMode, ')
          ..write('dashboardLayoutJson: $dashboardLayoutJson, ')
          ..write('pinnedNutrientsJson: $pinnedNutrientsJson, ')
          ..write('chartAveragingMode: $chartAveragingMode, ')
          ..write('alwaysActiveSteps: $alwaysActiveSteps, ')
          ..write('stepSensitivity: $stepSensitivity, ')
          ..write('strideLengthCm: $strideLengthCm, ')
          ..write('goalWeightKg: $goalWeightKg')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        name,
        sex,
        age,
        heightCm,
        activityMultiplier,
        unitSystem,
        goalType,
        targetWeeklyRatePct,
        coachingMode,
        macroPreset,
        proteinPerKg,
        dailyStepGoal,
        dailyWaterGoalMl,
        autoWaterGoal,
        waterReminderIntervalMins,
        waterRemindersEnabled,
        wakeStartMinutes,
        wakeEndMinutes,
        highContrastMode,
        pinHash,
        onboardingCompleted,
        darkThemeMode,
        studioColorMode,
        dashboardLayoutJson,
        pinnedNutrientsJson,
        chartAveragingMode,
        alwaysActiveSteps,
        stepSensitivity,
        strideLengthCm,
        goalWeightKg
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserProfile &&
          other.id == this.id &&
          other.name == this.name &&
          other.sex == this.sex &&
          other.age == this.age &&
          other.heightCm == this.heightCm &&
          other.activityMultiplier == this.activityMultiplier &&
          other.unitSystem == this.unitSystem &&
          other.goalType == this.goalType &&
          other.targetWeeklyRatePct == this.targetWeeklyRatePct &&
          other.coachingMode == this.coachingMode &&
          other.macroPreset == this.macroPreset &&
          other.proteinPerKg == this.proteinPerKg &&
          other.dailyStepGoal == this.dailyStepGoal &&
          other.dailyWaterGoalMl == this.dailyWaterGoalMl &&
          other.autoWaterGoal == this.autoWaterGoal &&
          other.waterReminderIntervalMins == this.waterReminderIntervalMins &&
          other.waterRemindersEnabled == this.waterRemindersEnabled &&
          other.wakeStartMinutes == this.wakeStartMinutes &&
          other.wakeEndMinutes == this.wakeEndMinutes &&
          other.highContrastMode == this.highContrastMode &&
          other.pinHash == this.pinHash &&
          other.onboardingCompleted == this.onboardingCompleted &&
          other.darkThemeMode == this.darkThemeMode &&
          other.studioColorMode == this.studioColorMode &&
          other.dashboardLayoutJson == this.dashboardLayoutJson &&
          other.pinnedNutrientsJson == this.pinnedNutrientsJson &&
          other.chartAveragingMode == this.chartAveragingMode &&
          other.alwaysActiveSteps == this.alwaysActiveSteps &&
          other.stepSensitivity == this.stepSensitivity &&
          other.strideLengthCm == this.strideLengthCm &&
          other.goalWeightKg == this.goalWeightKg);
}

class UserProfilesCompanion extends UpdateCompanion<UserProfile> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> sex;
  final Value<int> age;
  final Value<double> heightCm;
  final Value<double> activityMultiplier;
  final Value<String> unitSystem;
  final Value<String> goalType;
  final Value<double> targetWeeklyRatePct;
  final Value<String> coachingMode;
  final Value<String> macroPreset;
  final Value<double> proteinPerKg;
  final Value<int> dailyStepGoal;
  final Value<int> dailyWaterGoalMl;
  final Value<bool> autoWaterGoal;
  final Value<int> waterReminderIntervalMins;
  final Value<bool> waterRemindersEnabled;
  final Value<int> wakeStartMinutes;
  final Value<int> wakeEndMinutes;
  final Value<bool> highContrastMode;
  final Value<String?> pinHash;
  final Value<bool> onboardingCompleted;
  final Value<bool> darkThemeMode;
  final Value<bool> studioColorMode;
  final Value<String> dashboardLayoutJson;
  final Value<String> pinnedNutrientsJson;
  final Value<String> chartAveragingMode;
  final Value<bool> alwaysActiveSteps;
  final Value<String> stepSensitivity;
  final Value<double?> strideLengthCm;
  final Value<double?> goalWeightKg;
  const UserProfilesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.sex = const Value.absent(),
    this.age = const Value.absent(),
    this.heightCm = const Value.absent(),
    this.activityMultiplier = const Value.absent(),
    this.unitSystem = const Value.absent(),
    this.goalType = const Value.absent(),
    this.targetWeeklyRatePct = const Value.absent(),
    this.coachingMode = const Value.absent(),
    this.macroPreset = const Value.absent(),
    this.proteinPerKg = const Value.absent(),
    this.dailyStepGoal = const Value.absent(),
    this.dailyWaterGoalMl = const Value.absent(),
    this.autoWaterGoal = const Value.absent(),
    this.waterReminderIntervalMins = const Value.absent(),
    this.waterRemindersEnabled = const Value.absent(),
    this.wakeStartMinutes = const Value.absent(),
    this.wakeEndMinutes = const Value.absent(),
    this.highContrastMode = const Value.absent(),
    this.pinHash = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    this.darkThemeMode = const Value.absent(),
    this.studioColorMode = const Value.absent(),
    this.dashboardLayoutJson = const Value.absent(),
    this.pinnedNutrientsJson = const Value.absent(),
    this.chartAveragingMode = const Value.absent(),
    this.alwaysActiveSteps = const Value.absent(),
    this.stepSensitivity = const Value.absent(),
    this.strideLengthCm = const Value.absent(),
    this.goalWeightKg = const Value.absent(),
  });
  UserProfilesCompanion.insert({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.sex = const Value.absent(),
    this.age = const Value.absent(),
    this.heightCm = const Value.absent(),
    this.activityMultiplier = const Value.absent(),
    this.unitSystem = const Value.absent(),
    this.goalType = const Value.absent(),
    this.targetWeeklyRatePct = const Value.absent(),
    this.coachingMode = const Value.absent(),
    this.macroPreset = const Value.absent(),
    this.proteinPerKg = const Value.absent(),
    this.dailyStepGoal = const Value.absent(),
    this.dailyWaterGoalMl = const Value.absent(),
    this.autoWaterGoal = const Value.absent(),
    this.waterReminderIntervalMins = const Value.absent(),
    this.waterRemindersEnabled = const Value.absent(),
    this.wakeStartMinutes = const Value.absent(),
    this.wakeEndMinutes = const Value.absent(),
    this.highContrastMode = const Value.absent(),
    this.pinHash = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    this.darkThemeMode = const Value.absent(),
    this.studioColorMode = const Value.absent(),
    this.dashboardLayoutJson = const Value.absent(),
    this.pinnedNutrientsJson = const Value.absent(),
    this.chartAveragingMode = const Value.absent(),
    this.alwaysActiveSteps = const Value.absent(),
    this.stepSensitivity = const Value.absent(),
    this.strideLengthCm = const Value.absent(),
    this.goalWeightKg = const Value.absent(),
  });
  static Insertable<UserProfile> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? sex,
    Expression<int>? age,
    Expression<double>? heightCm,
    Expression<double>? activityMultiplier,
    Expression<String>? unitSystem,
    Expression<String>? goalType,
    Expression<double>? targetWeeklyRatePct,
    Expression<String>? coachingMode,
    Expression<String>? macroPreset,
    Expression<double>? proteinPerKg,
    Expression<int>? dailyStepGoal,
    Expression<int>? dailyWaterGoalMl,
    Expression<bool>? autoWaterGoal,
    Expression<int>? waterReminderIntervalMins,
    Expression<bool>? waterRemindersEnabled,
    Expression<int>? wakeStartMinutes,
    Expression<int>? wakeEndMinutes,
    Expression<bool>? highContrastMode,
    Expression<String>? pinHash,
    Expression<bool>? onboardingCompleted,
    Expression<bool>? darkThemeMode,
    Expression<bool>? studioColorMode,
    Expression<String>? dashboardLayoutJson,
    Expression<String>? pinnedNutrientsJson,
    Expression<String>? chartAveragingMode,
    Expression<bool>? alwaysActiveSteps,
    Expression<String>? stepSensitivity,
    Expression<double>? strideLengthCm,
    Expression<double>? goalWeightKg,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (sex != null) 'sex': sex,
      if (age != null) 'age': age,
      if (heightCm != null) 'height_cm': heightCm,
      if (activityMultiplier != null) 'activity_multiplier': activityMultiplier,
      if (unitSystem != null) 'unit_system': unitSystem,
      if (goalType != null) 'goal_type': goalType,
      if (targetWeeklyRatePct != null)
        'target_weekly_rate_pct': targetWeeklyRatePct,
      if (coachingMode != null) 'coaching_mode': coachingMode,
      if (macroPreset != null) 'macro_preset': macroPreset,
      if (proteinPerKg != null) 'protein_per_kg': proteinPerKg,
      if (dailyStepGoal != null) 'daily_step_goal': dailyStepGoal,
      if (dailyWaterGoalMl != null) 'daily_water_goal_ml': dailyWaterGoalMl,
      if (autoWaterGoal != null) 'auto_water_goal': autoWaterGoal,
      if (waterReminderIntervalMins != null)
        'water_reminder_interval_mins': waterReminderIntervalMins,
      if (waterRemindersEnabled != null)
        'water_reminders_enabled': waterRemindersEnabled,
      if (wakeStartMinutes != null) 'wake_start_minutes': wakeStartMinutes,
      if (wakeEndMinutes != null) 'wake_end_minutes': wakeEndMinutes,
      if (highContrastMode != null) 'high_contrast_mode': highContrastMode,
      if (pinHash != null) 'pin_hash': pinHash,
      if (onboardingCompleted != null)
        'onboarding_completed': onboardingCompleted,
      if (darkThemeMode != null) 'dark_theme_mode': darkThemeMode,
      if (studioColorMode != null) 'studio_color_mode': studioColorMode,
      if (dashboardLayoutJson != null)
        'dashboard_layout_json': dashboardLayoutJson,
      if (pinnedNutrientsJson != null)
        'pinned_nutrients_json': pinnedNutrientsJson,
      if (chartAveragingMode != null)
        'chart_averaging_mode': chartAveragingMode,
      if (alwaysActiveSteps != null) 'always_active_steps': alwaysActiveSteps,
      if (stepSensitivity != null) 'step_sensitivity': stepSensitivity,
      if (strideLengthCm != null) 'stride_length_cm': strideLengthCm,
      if (goalWeightKg != null) 'goal_weight_kg': goalWeightKg,
    });
  }

  UserProfilesCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<String>? sex,
      Value<int>? age,
      Value<double>? heightCm,
      Value<double>? activityMultiplier,
      Value<String>? unitSystem,
      Value<String>? goalType,
      Value<double>? targetWeeklyRatePct,
      Value<String>? coachingMode,
      Value<String>? macroPreset,
      Value<double>? proteinPerKg,
      Value<int>? dailyStepGoal,
      Value<int>? dailyWaterGoalMl,
      Value<bool>? autoWaterGoal,
      Value<int>? waterReminderIntervalMins,
      Value<bool>? waterRemindersEnabled,
      Value<int>? wakeStartMinutes,
      Value<int>? wakeEndMinutes,
      Value<bool>? highContrastMode,
      Value<String?>? pinHash,
      Value<bool>? onboardingCompleted,
      Value<bool>? darkThemeMode,
      Value<bool>? studioColorMode,
      Value<String>? dashboardLayoutJson,
      Value<String>? pinnedNutrientsJson,
      Value<String>? chartAveragingMode,
      Value<bool>? alwaysActiveSteps,
      Value<String>? stepSensitivity,
      Value<double?>? strideLengthCm,
      Value<double?>? goalWeightKg}) {
    return UserProfilesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      sex: sex ?? this.sex,
      age: age ?? this.age,
      heightCm: heightCm ?? this.heightCm,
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
      highContrastMode: highContrastMode ?? this.highContrastMode,
      pinHash: pinHash ?? this.pinHash,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      darkThemeMode: darkThemeMode ?? this.darkThemeMode,
      studioColorMode: studioColorMode ?? this.studioColorMode,
      dashboardLayoutJson: dashboardLayoutJson ?? this.dashboardLayoutJson,
      pinnedNutrientsJson: pinnedNutrientsJson ?? this.pinnedNutrientsJson,
      chartAveragingMode: chartAveragingMode ?? this.chartAveragingMode,
      alwaysActiveSteps: alwaysActiveSteps ?? this.alwaysActiveSteps,
      stepSensitivity: stepSensitivity ?? this.stepSensitivity,
      strideLengthCm: strideLengthCm ?? this.strideLengthCm,
      goalWeightKg: goalWeightKg ?? this.goalWeightKg,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sex.present) {
      map['sex'] = Variable<String>(sex.value);
    }
    if (age.present) {
      map['age'] = Variable<int>(age.value);
    }
    if (heightCm.present) {
      map['height_cm'] = Variable<double>(heightCm.value);
    }
    if (activityMultiplier.present) {
      map['activity_multiplier'] = Variable<double>(activityMultiplier.value);
    }
    if (unitSystem.present) {
      map['unit_system'] = Variable<String>(unitSystem.value);
    }
    if (goalType.present) {
      map['goal_type'] = Variable<String>(goalType.value);
    }
    if (targetWeeklyRatePct.present) {
      map['target_weekly_rate_pct'] =
          Variable<double>(targetWeeklyRatePct.value);
    }
    if (coachingMode.present) {
      map['coaching_mode'] = Variable<String>(coachingMode.value);
    }
    if (macroPreset.present) {
      map['macro_preset'] = Variable<String>(macroPreset.value);
    }
    if (proteinPerKg.present) {
      map['protein_per_kg'] = Variable<double>(proteinPerKg.value);
    }
    if (dailyStepGoal.present) {
      map['daily_step_goal'] = Variable<int>(dailyStepGoal.value);
    }
    if (dailyWaterGoalMl.present) {
      map['daily_water_goal_ml'] = Variable<int>(dailyWaterGoalMl.value);
    }
    if (autoWaterGoal.present) {
      map['auto_water_goal'] = Variable<bool>(autoWaterGoal.value);
    }
    if (waterReminderIntervalMins.present) {
      map['water_reminder_interval_mins'] =
          Variable<int>(waterReminderIntervalMins.value);
    }
    if (waterRemindersEnabled.present) {
      map['water_reminders_enabled'] =
          Variable<bool>(waterRemindersEnabled.value);
    }
    if (wakeStartMinutes.present) {
      map['wake_start_minutes'] = Variable<int>(wakeStartMinutes.value);
    }
    if (wakeEndMinutes.present) {
      map['wake_end_minutes'] = Variable<int>(wakeEndMinutes.value);
    }
    if (highContrastMode.present) {
      map['high_contrast_mode'] = Variable<bool>(highContrastMode.value);
    }
    if (pinHash.present) {
      map['pin_hash'] = Variable<String>(pinHash.value);
    }
    if (onboardingCompleted.present) {
      map['onboarding_completed'] = Variable<bool>(onboardingCompleted.value);
    }
    if (darkThemeMode.present) {
      map['dark_theme_mode'] = Variable<bool>(darkThemeMode.value);
    }
    if (studioColorMode.present) {
      map['studio_color_mode'] = Variable<bool>(studioColorMode.value);
    }
    if (dashboardLayoutJson.present) {
      map['dashboard_layout_json'] =
          Variable<String>(dashboardLayoutJson.value);
    }
    if (pinnedNutrientsJson.present) {
      map['pinned_nutrients_json'] =
          Variable<String>(pinnedNutrientsJson.value);
    }
    if (chartAveragingMode.present) {
      map['chart_averaging_mode'] = Variable<String>(chartAveragingMode.value);
    }
    if (alwaysActiveSteps.present) {
      map['always_active_steps'] = Variable<bool>(alwaysActiveSteps.value);
    }
    if (stepSensitivity.present) {
      map['step_sensitivity'] = Variable<String>(stepSensitivity.value);
    }
    if (strideLengthCm.present) {
      map['stride_length_cm'] = Variable<double>(strideLengthCm.value);
    }
    if (goalWeightKg.present) {
      map['goal_weight_kg'] = Variable<double>(goalWeightKg.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserProfilesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('sex: $sex, ')
          ..write('age: $age, ')
          ..write('heightCm: $heightCm, ')
          ..write('activityMultiplier: $activityMultiplier, ')
          ..write('unitSystem: $unitSystem, ')
          ..write('goalType: $goalType, ')
          ..write('targetWeeklyRatePct: $targetWeeklyRatePct, ')
          ..write('coachingMode: $coachingMode, ')
          ..write('macroPreset: $macroPreset, ')
          ..write('proteinPerKg: $proteinPerKg, ')
          ..write('dailyStepGoal: $dailyStepGoal, ')
          ..write('dailyWaterGoalMl: $dailyWaterGoalMl, ')
          ..write('autoWaterGoal: $autoWaterGoal, ')
          ..write('waterReminderIntervalMins: $waterReminderIntervalMins, ')
          ..write('waterRemindersEnabled: $waterRemindersEnabled, ')
          ..write('wakeStartMinutes: $wakeStartMinutes, ')
          ..write('wakeEndMinutes: $wakeEndMinutes, ')
          ..write('highContrastMode: $highContrastMode, ')
          ..write('pinHash: $pinHash, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('darkThemeMode: $darkThemeMode, ')
          ..write('studioColorMode: $studioColorMode, ')
          ..write('dashboardLayoutJson: $dashboardLayoutJson, ')
          ..write('pinnedNutrientsJson: $pinnedNutrientsJson, ')
          ..write('chartAveragingMode: $chartAveragingMode, ')
          ..write('alwaysActiveSteps: $alwaysActiveSteps, ')
          ..write('stepSensitivity: $stepSensitivity, ')
          ..write('strideLengthCm: $strideLengthCm, ')
          ..write('goalWeightKg: $goalWeightKg')
          ..write(')'))
        .toString();
  }
}

class $WeightLogsTable extends WeightLogs
    with TableInfo<$WeightLogsTable, WeightLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeightLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _dateKeyMeta =
      const VerificationMeta('dateKey');
  @override
  late final GeneratedColumn<String> dateKey = GeneratedColumn<String>(
      'date_key', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _rawWeightKgMeta =
      const VerificationMeta('rawWeightKg');
  @override
  late final GeneratedColumn<double> rawWeightKg = GeneratedColumn<double>(
      'raw_weight_kg', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _trendWeightKgMeta =
      const VerificationMeta('trendWeightKg');
  @override
  late final GeneratedColumn<double> trendWeightKg = GeneratedColumn<double>(
      'trend_weight_kg', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _bodyFatPctMeta =
      const VerificationMeta('bodyFatPct');
  @override
  late final GeneratedColumn<double> bodyFatPct = GeneratedColumn<double>(
      'body_fat_pct', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, dateKey, rawWeightKg, trendWeightKg, bodyFatPct, note, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weight_logs';
  @override
  VerificationContext validateIntegrity(Insertable<WeightLog> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date_key')) {
      context.handle(_dateKeyMeta,
          dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta));
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    if (data.containsKey('raw_weight_kg')) {
      context.handle(
          _rawWeightKgMeta,
          rawWeightKg.isAcceptableOrUnknown(
              data['raw_weight_kg']!, _rawWeightKgMeta));
    } else if (isInserting) {
      context.missing(_rawWeightKgMeta);
    }
    if (data.containsKey('trend_weight_kg')) {
      context.handle(
          _trendWeightKgMeta,
          trendWeightKg.isAcceptableOrUnknown(
              data['trend_weight_kg']!, _trendWeightKgMeta));
    } else if (isInserting) {
      context.missing(_trendWeightKgMeta);
    }
    if (data.containsKey('body_fat_pct')) {
      context.handle(
          _bodyFatPctMeta,
          bodyFatPct.isAcceptableOrUnknown(
              data['body_fat_pct']!, _bodyFatPctMeta));
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WeightLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeightLog(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      dateKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date_key'])!,
      rawWeightKg: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}raw_weight_kg'])!,
      trendWeightKg: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}trend_weight_kg'])!,
      bodyFatPct: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}body_fat_pct']),
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $WeightLogsTable createAlias(String alias) {
    return $WeightLogsTable(attachedDatabase, alias);
  }
}

class WeightLog extends DataClass implements Insertable<WeightLog> {
  final int id;

  /// Calendar date identifier (`'YYYY-MM-DD'`), unique per day.
  final String dateKey;
  final double rawWeightKg;
  final double trendWeightKg;
  final double? bodyFatPct;
  final String? note;
  final DateTime createdAt;
  const WeightLog(
      {required this.id,
      required this.dateKey,
      required this.rawWeightKg,
      required this.trendWeightKg,
      this.bodyFatPct,
      this.note,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date_key'] = Variable<String>(dateKey);
    map['raw_weight_kg'] = Variable<double>(rawWeightKg);
    map['trend_weight_kg'] = Variable<double>(trendWeightKg);
    if (!nullToAbsent || bodyFatPct != null) {
      map['body_fat_pct'] = Variable<double>(bodyFatPct);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  WeightLogsCompanion toCompanion(bool nullToAbsent) {
    return WeightLogsCompanion(
      id: Value(id),
      dateKey: Value(dateKey),
      rawWeightKg: Value(rawWeightKg),
      trendWeightKg: Value(trendWeightKg),
      bodyFatPct: bodyFatPct == null && nullToAbsent
          ? const Value.absent()
          : Value(bodyFatPct),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
    );
  }

  factory WeightLog.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeightLog(
      id: serializer.fromJson<int>(json['id']),
      dateKey: serializer.fromJson<String>(json['dateKey']),
      rawWeightKg: serializer.fromJson<double>(json['rawWeightKg']),
      trendWeightKg: serializer.fromJson<double>(json['trendWeightKg']),
      bodyFatPct: serializer.fromJson<double?>(json['bodyFatPct']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'dateKey': serializer.toJson<String>(dateKey),
      'rawWeightKg': serializer.toJson<double>(rawWeightKg),
      'trendWeightKg': serializer.toJson<double>(trendWeightKg),
      'bodyFatPct': serializer.toJson<double?>(bodyFatPct),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  WeightLog copyWith(
          {int? id,
          String? dateKey,
          double? rawWeightKg,
          double? trendWeightKg,
          Value<double?> bodyFatPct = const Value.absent(),
          Value<String?> note = const Value.absent(),
          DateTime? createdAt}) =>
      WeightLog(
        id: id ?? this.id,
        dateKey: dateKey ?? this.dateKey,
        rawWeightKg: rawWeightKg ?? this.rawWeightKg,
        trendWeightKg: trendWeightKg ?? this.trendWeightKg,
        bodyFatPct: bodyFatPct.present ? bodyFatPct.value : this.bodyFatPct,
        note: note.present ? note.value : this.note,
        createdAt: createdAt ?? this.createdAt,
      );
  WeightLog copyWithCompanion(WeightLogsCompanion data) {
    return WeightLog(
      id: data.id.present ? data.id.value : this.id,
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      rawWeightKg:
          data.rawWeightKg.present ? data.rawWeightKg.value : this.rawWeightKg,
      trendWeightKg: data.trendWeightKg.present
          ? data.trendWeightKg.value
          : this.trendWeightKg,
      bodyFatPct:
          data.bodyFatPct.present ? data.bodyFatPct.value : this.bodyFatPct,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeightLog(')
          ..write('id: $id, ')
          ..write('dateKey: $dateKey, ')
          ..write('rawWeightKg: $rawWeightKg, ')
          ..write('trendWeightKg: $trendWeightKg, ')
          ..write('bodyFatPct: $bodyFatPct, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, dateKey, rawWeightKg, trendWeightKg, bodyFatPct, note, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeightLog &&
          other.id == this.id &&
          other.dateKey == this.dateKey &&
          other.rawWeightKg == this.rawWeightKg &&
          other.trendWeightKg == this.trendWeightKg &&
          other.bodyFatPct == this.bodyFatPct &&
          other.note == this.note &&
          other.createdAt == this.createdAt);
}

class WeightLogsCompanion extends UpdateCompanion<WeightLog> {
  final Value<int> id;
  final Value<String> dateKey;
  final Value<double> rawWeightKg;
  final Value<double> trendWeightKg;
  final Value<double?> bodyFatPct;
  final Value<String?> note;
  final Value<DateTime> createdAt;
  const WeightLogsCompanion({
    this.id = const Value.absent(),
    this.dateKey = const Value.absent(),
    this.rawWeightKg = const Value.absent(),
    this.trendWeightKg = const Value.absent(),
    this.bodyFatPct = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  WeightLogsCompanion.insert({
    this.id = const Value.absent(),
    required String dateKey,
    required double rawWeightKg,
    required double trendWeightKg,
    this.bodyFatPct = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
  })  : dateKey = Value(dateKey),
        rawWeightKg = Value(rawWeightKg),
        trendWeightKg = Value(trendWeightKg);
  static Insertable<WeightLog> custom({
    Expression<int>? id,
    Expression<String>? dateKey,
    Expression<double>? rawWeightKg,
    Expression<double>? trendWeightKg,
    Expression<double>? bodyFatPct,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dateKey != null) 'date_key': dateKey,
      if (rawWeightKg != null) 'raw_weight_kg': rawWeightKg,
      if (trendWeightKg != null) 'trend_weight_kg': trendWeightKg,
      if (bodyFatPct != null) 'body_fat_pct': bodyFatPct,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  WeightLogsCompanion copyWith(
      {Value<int>? id,
      Value<String>? dateKey,
      Value<double>? rawWeightKg,
      Value<double>? trendWeightKg,
      Value<double?>? bodyFatPct,
      Value<String?>? note,
      Value<DateTime>? createdAt}) {
    return WeightLogsCompanion(
      id: id ?? this.id,
      dateKey: dateKey ?? this.dateKey,
      rawWeightKg: rawWeightKg ?? this.rawWeightKg,
      trendWeightKg: trendWeightKg ?? this.trendWeightKg,
      bodyFatPct: bodyFatPct ?? this.bodyFatPct,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dateKey.present) {
      map['date_key'] = Variable<String>(dateKey.value);
    }
    if (rawWeightKg.present) {
      map['raw_weight_kg'] = Variable<double>(rawWeightKg.value);
    }
    if (trendWeightKg.present) {
      map['trend_weight_kg'] = Variable<double>(trendWeightKg.value);
    }
    if (bodyFatPct.present) {
      map['body_fat_pct'] = Variable<double>(bodyFatPct.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeightLogsCompanion(')
          ..write('id: $id, ')
          ..write('dateKey: $dateKey, ')
          ..write('rawWeightKg: $rawWeightKg, ')
          ..write('trendWeightKg: $trendWeightKg, ')
          ..write('bodyFatPct: $bodyFatPct, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ExpenditureLogsTable extends ExpenditureLogs
    with TableInfo<$ExpenditureLogsTable, ExpenditureLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpenditureLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _dateKeyMeta =
      const VerificationMeta('dateKey');
  @override
  late final GeneratedColumn<String> dateKey = GeneratedColumn<String>(
      'date_key', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _expenditureKcalMeta =
      const VerificationMeta('expenditureKcal');
  @override
  late final GeneratedColumn<double> expenditureKcal = GeneratedColumn<double>(
      'expenditure_kcal', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _confidenceScoreMeta =
      const VerificationMeta('confidenceScore');
  @override
  late final GeneratedColumn<double> confidenceScore = GeneratedColumn<double>(
      'confidence_score', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _rolling14dIntakeKcalMeta =
      const VerificationMeta('rolling14dIntakeKcal');
  @override
  late final GeneratedColumn<double> rolling14dIntakeKcal =
      GeneratedColumn<double>('rolling14d_intake_kcal', aliasedName, false,
          type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _rolling14dWeightDeltaKgMeta =
      const VerificationMeta('rolling14dWeightDeltaKg');
  @override
  late final GeneratedColumn<double> rolling14dWeightDeltaKg =
      GeneratedColumn<double>('rolling14d_weight_delta_kg', aliasedName, false,
          type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _isCheckInMeta =
      const VerificationMeta('isCheckIn');
  @override
  late final GeneratedColumn<bool> isCheckIn = GeneratedColumn<bool>(
      'is_check_in', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_check_in" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        dateKey,
        expenditureKcal,
        confidenceScore,
        rolling14dIntakeKcal,
        rolling14dWeightDeltaKg,
        isCheckIn
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expenditure_logs';
  @override
  VerificationContext validateIntegrity(Insertable<ExpenditureLog> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date_key')) {
      context.handle(_dateKeyMeta,
          dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta));
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    if (data.containsKey('expenditure_kcal')) {
      context.handle(
          _expenditureKcalMeta,
          expenditureKcal.isAcceptableOrUnknown(
              data['expenditure_kcal']!, _expenditureKcalMeta));
    } else if (isInserting) {
      context.missing(_expenditureKcalMeta);
    }
    if (data.containsKey('confidence_score')) {
      context.handle(
          _confidenceScoreMeta,
          confidenceScore.isAcceptableOrUnknown(
              data['confidence_score']!, _confidenceScoreMeta));
    } else if (isInserting) {
      context.missing(_confidenceScoreMeta);
    }
    if (data.containsKey('rolling14d_intake_kcal')) {
      context.handle(
          _rolling14dIntakeKcalMeta,
          rolling14dIntakeKcal.isAcceptableOrUnknown(
              data['rolling14d_intake_kcal']!, _rolling14dIntakeKcalMeta));
    } else if (isInserting) {
      context.missing(_rolling14dIntakeKcalMeta);
    }
    if (data.containsKey('rolling14d_weight_delta_kg')) {
      context.handle(
          _rolling14dWeightDeltaKgMeta,
          rolling14dWeightDeltaKg.isAcceptableOrUnknown(
              data['rolling14d_weight_delta_kg']!,
              _rolling14dWeightDeltaKgMeta));
    } else if (isInserting) {
      context.missing(_rolling14dWeightDeltaKgMeta);
    }
    if (data.containsKey('is_check_in')) {
      context.handle(
          _isCheckInMeta,
          isCheckIn.isAcceptableOrUnknown(
              data['is_check_in']!, _isCheckInMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExpenditureLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpenditureLog(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      dateKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date_key'])!,
      expenditureKcal: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}expenditure_kcal'])!,
      confidenceScore: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}confidence_score'])!,
      rolling14dIntakeKcal: attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}rolling14d_intake_kcal'])!,
      rolling14dWeightDeltaKg: attachedDatabase.typeMapping.read(
          DriftSqlType.double,
          data['${effectivePrefix}rolling14d_weight_delta_kg'])!,
      isCheckIn: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_check_in'])!,
    );
  }

  @override
  $ExpenditureLogsTable createAlias(String alias) {
    return $ExpenditureLogsTable(attachedDatabase, alias);
  }
}

class ExpenditureLog extends DataClass implements Insertable<ExpenditureLog> {
  final int id;

  /// Calendar date identifier (`'YYYY-MM-DD'`), unique per day.
  final String dateKey;
  final double expenditureKcal;

  /// Logging completeness confidence (`0.0–1.0`).
  final double confidenceScore;
  final double rolling14dIntakeKcal;
  final double rolling14dWeightDeltaKg;
  final bool isCheckIn;
  const ExpenditureLog(
      {required this.id,
      required this.dateKey,
      required this.expenditureKcal,
      required this.confidenceScore,
      required this.rolling14dIntakeKcal,
      required this.rolling14dWeightDeltaKg,
      required this.isCheckIn});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date_key'] = Variable<String>(dateKey);
    map['expenditure_kcal'] = Variable<double>(expenditureKcal);
    map['confidence_score'] = Variable<double>(confidenceScore);
    map['rolling14d_intake_kcal'] = Variable<double>(rolling14dIntakeKcal);
    map['rolling14d_weight_delta_kg'] =
        Variable<double>(rolling14dWeightDeltaKg);
    map['is_check_in'] = Variable<bool>(isCheckIn);
    return map;
  }

  ExpenditureLogsCompanion toCompanion(bool nullToAbsent) {
    return ExpenditureLogsCompanion(
      id: Value(id),
      dateKey: Value(dateKey),
      expenditureKcal: Value(expenditureKcal),
      confidenceScore: Value(confidenceScore),
      rolling14dIntakeKcal: Value(rolling14dIntakeKcal),
      rolling14dWeightDeltaKg: Value(rolling14dWeightDeltaKg),
      isCheckIn: Value(isCheckIn),
    );
  }

  factory ExpenditureLog.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpenditureLog(
      id: serializer.fromJson<int>(json['id']),
      dateKey: serializer.fromJson<String>(json['dateKey']),
      expenditureKcal: serializer.fromJson<double>(json['expenditureKcal']),
      confidenceScore: serializer.fromJson<double>(json['confidenceScore']),
      rolling14dIntakeKcal:
          serializer.fromJson<double>(json['rolling14dIntakeKcal']),
      rolling14dWeightDeltaKg:
          serializer.fromJson<double>(json['rolling14dWeightDeltaKg']),
      isCheckIn: serializer.fromJson<bool>(json['isCheckIn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'dateKey': serializer.toJson<String>(dateKey),
      'expenditureKcal': serializer.toJson<double>(expenditureKcal),
      'confidenceScore': serializer.toJson<double>(confidenceScore),
      'rolling14dIntakeKcal': serializer.toJson<double>(rolling14dIntakeKcal),
      'rolling14dWeightDeltaKg':
          serializer.toJson<double>(rolling14dWeightDeltaKg),
      'isCheckIn': serializer.toJson<bool>(isCheckIn),
    };
  }

  ExpenditureLog copyWith(
          {int? id,
          String? dateKey,
          double? expenditureKcal,
          double? confidenceScore,
          double? rolling14dIntakeKcal,
          double? rolling14dWeightDeltaKg,
          bool? isCheckIn}) =>
      ExpenditureLog(
        id: id ?? this.id,
        dateKey: dateKey ?? this.dateKey,
        expenditureKcal: expenditureKcal ?? this.expenditureKcal,
        confidenceScore: confidenceScore ?? this.confidenceScore,
        rolling14dIntakeKcal: rolling14dIntakeKcal ?? this.rolling14dIntakeKcal,
        rolling14dWeightDeltaKg:
            rolling14dWeightDeltaKg ?? this.rolling14dWeightDeltaKg,
        isCheckIn: isCheckIn ?? this.isCheckIn,
      );
  ExpenditureLog copyWithCompanion(ExpenditureLogsCompanion data) {
    return ExpenditureLog(
      id: data.id.present ? data.id.value : this.id,
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      expenditureKcal: data.expenditureKcal.present
          ? data.expenditureKcal.value
          : this.expenditureKcal,
      confidenceScore: data.confidenceScore.present
          ? data.confidenceScore.value
          : this.confidenceScore,
      rolling14dIntakeKcal: data.rolling14dIntakeKcal.present
          ? data.rolling14dIntakeKcal.value
          : this.rolling14dIntakeKcal,
      rolling14dWeightDeltaKg: data.rolling14dWeightDeltaKg.present
          ? data.rolling14dWeightDeltaKg.value
          : this.rolling14dWeightDeltaKg,
      isCheckIn: data.isCheckIn.present ? data.isCheckIn.value : this.isCheckIn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpenditureLog(')
          ..write('id: $id, ')
          ..write('dateKey: $dateKey, ')
          ..write('expenditureKcal: $expenditureKcal, ')
          ..write('confidenceScore: $confidenceScore, ')
          ..write('rolling14dIntakeKcal: $rolling14dIntakeKcal, ')
          ..write('rolling14dWeightDeltaKg: $rolling14dWeightDeltaKg, ')
          ..write('isCheckIn: $isCheckIn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, dateKey, expenditureKcal, confidenceScore,
      rolling14dIntakeKcal, rolling14dWeightDeltaKg, isCheckIn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpenditureLog &&
          other.id == this.id &&
          other.dateKey == this.dateKey &&
          other.expenditureKcal == this.expenditureKcal &&
          other.confidenceScore == this.confidenceScore &&
          other.rolling14dIntakeKcal == this.rolling14dIntakeKcal &&
          other.rolling14dWeightDeltaKg == this.rolling14dWeightDeltaKg &&
          other.isCheckIn == this.isCheckIn);
}

class ExpenditureLogsCompanion extends UpdateCompanion<ExpenditureLog> {
  final Value<int> id;
  final Value<String> dateKey;
  final Value<double> expenditureKcal;
  final Value<double> confidenceScore;
  final Value<double> rolling14dIntakeKcal;
  final Value<double> rolling14dWeightDeltaKg;
  final Value<bool> isCheckIn;
  const ExpenditureLogsCompanion({
    this.id = const Value.absent(),
    this.dateKey = const Value.absent(),
    this.expenditureKcal = const Value.absent(),
    this.confidenceScore = const Value.absent(),
    this.rolling14dIntakeKcal = const Value.absent(),
    this.rolling14dWeightDeltaKg = const Value.absent(),
    this.isCheckIn = const Value.absent(),
  });
  ExpenditureLogsCompanion.insert({
    this.id = const Value.absent(),
    required String dateKey,
    required double expenditureKcal,
    required double confidenceScore,
    required double rolling14dIntakeKcal,
    required double rolling14dWeightDeltaKg,
    this.isCheckIn = const Value.absent(),
  })  : dateKey = Value(dateKey),
        expenditureKcal = Value(expenditureKcal),
        confidenceScore = Value(confidenceScore),
        rolling14dIntakeKcal = Value(rolling14dIntakeKcal),
        rolling14dWeightDeltaKg = Value(rolling14dWeightDeltaKg);
  static Insertable<ExpenditureLog> custom({
    Expression<int>? id,
    Expression<String>? dateKey,
    Expression<double>? expenditureKcal,
    Expression<double>? confidenceScore,
    Expression<double>? rolling14dIntakeKcal,
    Expression<double>? rolling14dWeightDeltaKg,
    Expression<bool>? isCheckIn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dateKey != null) 'date_key': dateKey,
      if (expenditureKcal != null) 'expenditure_kcal': expenditureKcal,
      if (confidenceScore != null) 'confidence_score': confidenceScore,
      if (rolling14dIntakeKcal != null)
        'rolling14d_intake_kcal': rolling14dIntakeKcal,
      if (rolling14dWeightDeltaKg != null)
        'rolling14d_weight_delta_kg': rolling14dWeightDeltaKg,
      if (isCheckIn != null) 'is_check_in': isCheckIn,
    });
  }

  ExpenditureLogsCompanion copyWith(
      {Value<int>? id,
      Value<String>? dateKey,
      Value<double>? expenditureKcal,
      Value<double>? confidenceScore,
      Value<double>? rolling14dIntakeKcal,
      Value<double>? rolling14dWeightDeltaKg,
      Value<bool>? isCheckIn}) {
    return ExpenditureLogsCompanion(
      id: id ?? this.id,
      dateKey: dateKey ?? this.dateKey,
      expenditureKcal: expenditureKcal ?? this.expenditureKcal,
      confidenceScore: confidenceScore ?? this.confidenceScore,
      rolling14dIntakeKcal: rolling14dIntakeKcal ?? this.rolling14dIntakeKcal,
      rolling14dWeightDeltaKg:
          rolling14dWeightDeltaKg ?? this.rolling14dWeightDeltaKg,
      isCheckIn: isCheckIn ?? this.isCheckIn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dateKey.present) {
      map['date_key'] = Variable<String>(dateKey.value);
    }
    if (expenditureKcal.present) {
      map['expenditure_kcal'] = Variable<double>(expenditureKcal.value);
    }
    if (confidenceScore.present) {
      map['confidence_score'] = Variable<double>(confidenceScore.value);
    }
    if (rolling14dIntakeKcal.present) {
      map['rolling14d_intake_kcal'] =
          Variable<double>(rolling14dIntakeKcal.value);
    }
    if (rolling14dWeightDeltaKg.present) {
      map['rolling14d_weight_delta_kg'] =
          Variable<double>(rolling14dWeightDeltaKg.value);
    }
    if (isCheckIn.present) {
      map['is_check_in'] = Variable<bool>(isCheckIn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpenditureLogsCompanion(')
          ..write('id: $id, ')
          ..write('dateKey: $dateKey, ')
          ..write('expenditureKcal: $expenditureKcal, ')
          ..write('confidenceScore: $confidenceScore, ')
          ..write('rolling14dIntakeKcal: $rolling14dIntakeKcal, ')
          ..write('rolling14dWeightDeltaKg: $rolling14dWeightDeltaKg, ')
          ..write('isCheckIn: $isCheckIn')
          ..write(')'))
        .toString();
  }
}

class $WeeklyProgramsTable extends WeeklyPrograms
    with TableInfo<$WeeklyProgramsTable, WeeklyProgram> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeeklyProgramsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _weekStartDateKeyMeta =
      const VerificationMeta('weekStartDateKey');
  @override
  late final GeneratedColumn<String> weekStartDateKey = GeneratedColumn<String>(
      'week_start_date_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _baseCaloriesMeta =
      const VerificationMeta('baseCalories');
  @override
  late final GeneratedColumn<int> baseCalories = GeneratedColumn<int>(
      'base_calories', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _proteinGMeta =
      const VerificationMeta('proteinG');
  @override
  late final GeneratedColumn<int> proteinG = GeneratedColumn<int>(
      'protein_g', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _carbsGMeta = const VerificationMeta('carbsG');
  @override
  late final GeneratedColumn<int> carbsG = GeneratedColumn<int>(
      'carbs_g', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _fatGMeta = const VerificationMeta('fatG');
  @override
  late final GeneratedColumn<int> fatG = GeneratedColumn<int>(
      'fat_g', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _dayMultipliersJsonMeta =
      const VerificationMeta('dayMultipliersJson');
  @override
  late final GeneratedColumn<String> dayMultipliersJson =
      GeneratedColumn<String>('day_multipliers_json', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          defaultValue: const Constant(
              '{"1":1.0,"2":1.0,"3":1.0,"4":1.0,"5":1.0,"6":1.0,"7":1.0}'));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        weekStartDateKey,
        baseCalories,
        proteinG,
        carbsG,
        fatG,
        dayMultipliersJson
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weekly_programs';
  @override
  VerificationContext validateIntegrity(Insertable<WeeklyProgram> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('week_start_date_key')) {
      context.handle(
          _weekStartDateKeyMeta,
          weekStartDateKey.isAcceptableOrUnknown(
              data['week_start_date_key']!, _weekStartDateKeyMeta));
    } else if (isInserting) {
      context.missing(_weekStartDateKeyMeta);
    }
    if (data.containsKey('base_calories')) {
      context.handle(
          _baseCaloriesMeta,
          baseCalories.isAcceptableOrUnknown(
              data['base_calories']!, _baseCaloriesMeta));
    } else if (isInserting) {
      context.missing(_baseCaloriesMeta);
    }
    if (data.containsKey('protein_g')) {
      context.handle(_proteinGMeta,
          proteinG.isAcceptableOrUnknown(data['protein_g']!, _proteinGMeta));
    } else if (isInserting) {
      context.missing(_proteinGMeta);
    }
    if (data.containsKey('carbs_g')) {
      context.handle(_carbsGMeta,
          carbsG.isAcceptableOrUnknown(data['carbs_g']!, _carbsGMeta));
    } else if (isInserting) {
      context.missing(_carbsGMeta);
    }
    if (data.containsKey('fat_g')) {
      context.handle(
          _fatGMeta, fatG.isAcceptableOrUnknown(data['fat_g']!, _fatGMeta));
    } else if (isInserting) {
      context.missing(_fatGMeta);
    }
    if (data.containsKey('day_multipliers_json')) {
      context.handle(
          _dayMultipliersJsonMeta,
          dayMultipliersJson.isAcceptableOrUnknown(
              data['day_multipliers_json']!, _dayMultipliersJsonMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WeeklyProgram map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeeklyProgram(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      weekStartDateKey: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}week_start_date_key'])!,
      baseCalories: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}base_calories'])!,
      proteinG: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}protein_g'])!,
      carbsG: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}carbs_g'])!,
      fatG: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}fat_g'])!,
      dayMultipliersJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}day_multipliers_json'])!,
    );
  }

  @override
  $WeeklyProgramsTable createAlias(String alias) {
    return $WeeklyProgramsTable(attachedDatabase, alias);
  }
}

class WeeklyProgram extends DataClass implements Insertable<WeeklyProgram> {
  final int id;

  /// ISO week start date (`'YYYY-MM-DD'`).
  final String weekStartDateKey;
  final int baseCalories;
  final int proteinG;
  final int carbsG;
  final int fatG;

  /// JSON object mapping ISO weekday `'1'..'7'` to calorie multipliers summing to `7.0`.
  final String dayMultipliersJson;
  const WeeklyProgram(
      {required this.id,
      required this.weekStartDateKey,
      required this.baseCalories,
      required this.proteinG,
      required this.carbsG,
      required this.fatG,
      required this.dayMultipliersJson});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['week_start_date_key'] = Variable<String>(weekStartDateKey);
    map['base_calories'] = Variable<int>(baseCalories);
    map['protein_g'] = Variable<int>(proteinG);
    map['carbs_g'] = Variable<int>(carbsG);
    map['fat_g'] = Variable<int>(fatG);
    map['day_multipliers_json'] = Variable<String>(dayMultipliersJson);
    return map;
  }

  WeeklyProgramsCompanion toCompanion(bool nullToAbsent) {
    return WeeklyProgramsCompanion(
      id: Value(id),
      weekStartDateKey: Value(weekStartDateKey),
      baseCalories: Value(baseCalories),
      proteinG: Value(proteinG),
      carbsG: Value(carbsG),
      fatG: Value(fatG),
      dayMultipliersJson: Value(dayMultipliersJson),
    );
  }

  factory WeeklyProgram.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeeklyProgram(
      id: serializer.fromJson<int>(json['id']),
      weekStartDateKey: serializer.fromJson<String>(json['weekStartDateKey']),
      baseCalories: serializer.fromJson<int>(json['baseCalories']),
      proteinG: serializer.fromJson<int>(json['proteinG']),
      carbsG: serializer.fromJson<int>(json['carbsG']),
      fatG: serializer.fromJson<int>(json['fatG']),
      dayMultipliersJson:
          serializer.fromJson<String>(json['dayMultipliersJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'weekStartDateKey': serializer.toJson<String>(weekStartDateKey),
      'baseCalories': serializer.toJson<int>(baseCalories),
      'proteinG': serializer.toJson<int>(proteinG),
      'carbsG': serializer.toJson<int>(carbsG),
      'fatG': serializer.toJson<int>(fatG),
      'dayMultipliersJson': serializer.toJson<String>(dayMultipliersJson),
    };
  }

  WeeklyProgram copyWith(
          {int? id,
          String? weekStartDateKey,
          int? baseCalories,
          int? proteinG,
          int? carbsG,
          int? fatG,
          String? dayMultipliersJson}) =>
      WeeklyProgram(
        id: id ?? this.id,
        weekStartDateKey: weekStartDateKey ?? this.weekStartDateKey,
        baseCalories: baseCalories ?? this.baseCalories,
        proteinG: proteinG ?? this.proteinG,
        carbsG: carbsG ?? this.carbsG,
        fatG: fatG ?? this.fatG,
        dayMultipliersJson: dayMultipliersJson ?? this.dayMultipliersJson,
      );
  WeeklyProgram copyWithCompanion(WeeklyProgramsCompanion data) {
    return WeeklyProgram(
      id: data.id.present ? data.id.value : this.id,
      weekStartDateKey: data.weekStartDateKey.present
          ? data.weekStartDateKey.value
          : this.weekStartDateKey,
      baseCalories: data.baseCalories.present
          ? data.baseCalories.value
          : this.baseCalories,
      proteinG: data.proteinG.present ? data.proteinG.value : this.proteinG,
      carbsG: data.carbsG.present ? data.carbsG.value : this.carbsG,
      fatG: data.fatG.present ? data.fatG.value : this.fatG,
      dayMultipliersJson: data.dayMultipliersJson.present
          ? data.dayMultipliersJson.value
          : this.dayMultipliersJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeeklyProgram(')
          ..write('id: $id, ')
          ..write('weekStartDateKey: $weekStartDateKey, ')
          ..write('baseCalories: $baseCalories, ')
          ..write('proteinG: $proteinG, ')
          ..write('carbsG: $carbsG, ')
          ..write('fatG: $fatG, ')
          ..write('dayMultipliersJson: $dayMultipliersJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, weekStartDateKey, baseCalories, proteinG,
      carbsG, fatG, dayMultipliersJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeeklyProgram &&
          other.id == this.id &&
          other.weekStartDateKey == this.weekStartDateKey &&
          other.baseCalories == this.baseCalories &&
          other.proteinG == this.proteinG &&
          other.carbsG == this.carbsG &&
          other.fatG == this.fatG &&
          other.dayMultipliersJson == this.dayMultipliersJson);
}

class WeeklyProgramsCompanion extends UpdateCompanion<WeeklyProgram> {
  final Value<int> id;
  final Value<String> weekStartDateKey;
  final Value<int> baseCalories;
  final Value<int> proteinG;
  final Value<int> carbsG;
  final Value<int> fatG;
  final Value<String> dayMultipliersJson;
  const WeeklyProgramsCompanion({
    this.id = const Value.absent(),
    this.weekStartDateKey = const Value.absent(),
    this.baseCalories = const Value.absent(),
    this.proteinG = const Value.absent(),
    this.carbsG = const Value.absent(),
    this.fatG = const Value.absent(),
    this.dayMultipliersJson = const Value.absent(),
  });
  WeeklyProgramsCompanion.insert({
    this.id = const Value.absent(),
    required String weekStartDateKey,
    required int baseCalories,
    required int proteinG,
    required int carbsG,
    required int fatG,
    this.dayMultipliersJson = const Value.absent(),
  })  : weekStartDateKey = Value(weekStartDateKey),
        baseCalories = Value(baseCalories),
        proteinG = Value(proteinG),
        carbsG = Value(carbsG),
        fatG = Value(fatG);
  static Insertable<WeeklyProgram> custom({
    Expression<int>? id,
    Expression<String>? weekStartDateKey,
    Expression<int>? baseCalories,
    Expression<int>? proteinG,
    Expression<int>? carbsG,
    Expression<int>? fatG,
    Expression<String>? dayMultipliersJson,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (weekStartDateKey != null) 'week_start_date_key': weekStartDateKey,
      if (baseCalories != null) 'base_calories': baseCalories,
      if (proteinG != null) 'protein_g': proteinG,
      if (carbsG != null) 'carbs_g': carbsG,
      if (fatG != null) 'fat_g': fatG,
      if (dayMultipliersJson != null)
        'day_multipliers_json': dayMultipliersJson,
    });
  }

  WeeklyProgramsCompanion copyWith(
      {Value<int>? id,
      Value<String>? weekStartDateKey,
      Value<int>? baseCalories,
      Value<int>? proteinG,
      Value<int>? carbsG,
      Value<int>? fatG,
      Value<String>? dayMultipliersJson}) {
    return WeeklyProgramsCompanion(
      id: id ?? this.id,
      weekStartDateKey: weekStartDateKey ?? this.weekStartDateKey,
      baseCalories: baseCalories ?? this.baseCalories,
      proteinG: proteinG ?? this.proteinG,
      carbsG: carbsG ?? this.carbsG,
      fatG: fatG ?? this.fatG,
      dayMultipliersJson: dayMultipliersJson ?? this.dayMultipliersJson,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (weekStartDateKey.present) {
      map['week_start_date_key'] = Variable<String>(weekStartDateKey.value);
    }
    if (baseCalories.present) {
      map['base_calories'] = Variable<int>(baseCalories.value);
    }
    if (proteinG.present) {
      map['protein_g'] = Variable<int>(proteinG.value);
    }
    if (carbsG.present) {
      map['carbs_g'] = Variable<int>(carbsG.value);
    }
    if (fatG.present) {
      map['fat_g'] = Variable<int>(fatG.value);
    }
    if (dayMultipliersJson.present) {
      map['day_multipliers_json'] = Variable<String>(dayMultipliersJson.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeeklyProgramsCompanion(')
          ..write('id: $id, ')
          ..write('weekStartDateKey: $weekStartDateKey, ')
          ..write('baseCalories: $baseCalories, ')
          ..write('proteinG: $proteinG, ')
          ..write('carbsG: $carbsG, ')
          ..write('fatG: $fatG, ')
          ..write('dayMultipliersJson: $dayMultipliersJson')
          ..write(')'))
        .toString();
  }
}

class $FoodItemsTable extends FoodItems
    with TableInfo<$FoodItemsTable, FoodItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoodItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _externalIdMeta =
      const VerificationMeta('externalId');
  @override
  late final GeneratedColumn<String> externalId = GeneratedColumn<String>(
      'external_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _barcodeMeta =
      const VerificationMeta('barcode');
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
      'barcode', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _brandMeta = const VerificationMeta('brand');
  @override
  late final GeneratedColumn<String> brand = GeneratedColumn<String>(
      'brand', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _categoryMeta =
      const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
      'category', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('General'));
  static const VerificationMeta _defaultServingGMeta =
      const VerificationMeta('defaultServingG');
  @override
  late final GeneratedColumn<double> defaultServingG = GeneratedColumn<double>(
      'default_serving_g', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(100.0));
  static const VerificationMeta _servingLabelMeta =
      const VerificationMeta('servingLabel');
  @override
  late final GeneratedColumn<String> servingLabel = GeneratedColumn<String>(
      'serving_label', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('100g'));
  static const VerificationMeta _kcalPer100gMeta =
      const VerificationMeta('kcalPer100g');
  @override
  late final GeneratedColumn<double> kcalPer100g = GeneratedColumn<double>(
      'kcal_per100g', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _proteinPer100gMeta =
      const VerificationMeta('proteinPer100g');
  @override
  late final GeneratedColumn<double> proteinPer100g = GeneratedColumn<double>(
      'protein_per100g', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _carbsPer100gMeta =
      const VerificationMeta('carbsPer100g');
  @override
  late final GeneratedColumn<double> carbsPer100g = GeneratedColumn<double>(
      'carbs_per100g', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _fatPer100gMeta =
      const VerificationMeta('fatPer100g');
  @override
  late final GeneratedColumn<double> fatPer100g = GeneratedColumn<double>(
      'fat_per100g', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _fiberPer100gMeta =
      const VerificationMeta('fiberPer100g');
  @override
  late final GeneratedColumn<double> fiberPer100g = GeneratedColumn<double>(
      'fiber_per100g', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _sugarPer100gMeta =
      const VerificationMeta('sugarPer100g');
  @override
  late final GeneratedColumn<double> sugarPer100g = GeneratedColumn<double>(
      'sugar_per100g', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _satFatPer100gMeta =
      const VerificationMeta('satFatPer100g');
  @override
  late final GeneratedColumn<double> satFatPer100g = GeneratedColumn<double>(
      'sat_fat_per100g', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _sodiumMgPer100gMeta =
      const VerificationMeta('sodiumMgPer100g');
  @override
  late final GeneratedColumn<double> sodiumMgPer100g = GeneratedColumn<double>(
      'sodium_mg_per100g', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _potassiumMgPer100gMeta =
      const VerificationMeta('potassiumMgPer100g');
  @override
  late final GeneratedColumn<double> potassiumMgPer100g =
      GeneratedColumn<double>('potassium_mg_per100g', aliasedName, false,
          type: DriftSqlType.double,
          requiredDuringInsert: false,
          defaultValue: const Constant(0.0));
  static const VerificationMeta _magnesiumMgPer100gMeta =
      const VerificationMeta('magnesiumMgPer100g');
  @override
  late final GeneratedColumn<double> magnesiumMgPer100g =
      GeneratedColumn<double>('magnesium_mg_per100g', aliasedName, false,
          type: DriftSqlType.double,
          requiredDuringInsert: false,
          defaultValue: const Constant(0.0));
  static const VerificationMeta _calciumMgPer100gMeta =
      const VerificationMeta('calciumMgPer100g');
  @override
  late final GeneratedColumn<double> calciumMgPer100g = GeneratedColumn<double>(
      'calcium_mg_per100g', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _ironMgPer100gMeta =
      const VerificationMeta('ironMgPer100g');
  @override
  late final GeneratedColumn<double> ironMgPer100g = GeneratedColumn<double>(
      'iron_mg_per100g', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _zincMgPer100gMeta =
      const VerificationMeta('zincMgPer100g');
  @override
  late final GeneratedColumn<double> zincMgPer100g = GeneratedColumn<double>(
      'zinc_mg_per100g', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _vitAMcgPer100gMeta =
      const VerificationMeta('vitAMcgPer100g');
  @override
  late final GeneratedColumn<double> vitAMcgPer100g = GeneratedColumn<double>(
      'vit_a_mcg_per100g', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _vitCMgPer100gMeta =
      const VerificationMeta('vitCMgPer100g');
  @override
  late final GeneratedColumn<double> vitCMgPer100g = GeneratedColumn<double>(
      'vit_c_mg_per100g', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _vitDMcgPer100gMeta =
      const VerificationMeta('vitDMcgPer100g');
  @override
  late final GeneratedColumn<double> vitDMcgPer100g = GeneratedColumn<double>(
      'vit_d_mcg_per100g', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _vitB12McgPer100gMeta =
      const VerificationMeta('vitB12McgPer100g');
  @override
  late final GeneratedColumn<double> vitB12McgPer100g = GeneratedColumn<double>(
      'vit_b12_mcg_per100g', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _isCustomMeta =
      const VerificationMeta('isCustom');
  @override
  late final GeneratedColumn<bool> isCustom = GeneratedColumn<bool>(
      'is_custom', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_custom" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _isRecipeMeta =
      const VerificationMeta('isRecipe');
  @override
  late final GeneratedColumn<bool> isRecipe = GeneratedColumn<bool>(
      'is_recipe', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_recipe" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _recipeIngredientsJsonMeta =
      const VerificationMeta('recipeIngredientsJson');
  @override
  late final GeneratedColumn<String> recipeIngredientsJson =
      GeneratedColumn<String>('recipe_ingredients_json', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isFavoriteMeta =
      const VerificationMeta('isFavorite');
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
      'is_favorite', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_favorite" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _useCountMeta =
      const VerificationMeta('useCount');
  @override
  late final GeneratedColumn<int> useCount = GeneratedColumn<int>(
      'use_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _lastUsedAtMeta =
      const VerificationMeta('lastUsedAt');
  @override
  late final GeneratedColumn<DateTime> lastUsedAt = GeneratedColumn<DateTime>(
      'last_used_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        externalId,
        barcode,
        name,
        brand,
        category,
        defaultServingG,
        servingLabel,
        kcalPer100g,
        proteinPer100g,
        carbsPer100g,
        fatPer100g,
        fiberPer100g,
        sugarPer100g,
        satFatPer100g,
        sodiumMgPer100g,
        potassiumMgPer100g,
        magnesiumMgPer100g,
        calciumMgPer100g,
        ironMgPer100g,
        zincMgPer100g,
        vitAMcgPer100g,
        vitCMgPer100g,
        vitDMcgPer100g,
        vitB12McgPer100g,
        isCustom,
        isRecipe,
        recipeIngredientsJson,
        isFavorite,
        useCount,
        lastUsedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'food_items';
  @override
  VerificationContext validateIntegrity(Insertable<FoodItem> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('external_id')) {
      context.handle(
          _externalIdMeta,
          externalId.isAcceptableOrUnknown(
              data['external_id']!, _externalIdMeta));
    }
    if (data.containsKey('barcode')) {
      context.handle(_barcodeMeta,
          barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('brand')) {
      context.handle(
          _brandMeta, brand.isAcceptableOrUnknown(data['brand']!, _brandMeta));
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta,
          category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    }
    if (data.containsKey('default_serving_g')) {
      context.handle(
          _defaultServingGMeta,
          defaultServingG.isAcceptableOrUnknown(
              data['default_serving_g']!, _defaultServingGMeta));
    }
    if (data.containsKey('serving_label')) {
      context.handle(
          _servingLabelMeta,
          servingLabel.isAcceptableOrUnknown(
              data['serving_label']!, _servingLabelMeta));
    }
    if (data.containsKey('kcal_per100g')) {
      context.handle(
          _kcalPer100gMeta,
          kcalPer100g.isAcceptableOrUnknown(
              data['kcal_per100g']!, _kcalPer100gMeta));
    } else if (isInserting) {
      context.missing(_kcalPer100gMeta);
    }
    if (data.containsKey('protein_per100g')) {
      context.handle(
          _proteinPer100gMeta,
          proteinPer100g.isAcceptableOrUnknown(
              data['protein_per100g']!, _proteinPer100gMeta));
    } else if (isInserting) {
      context.missing(_proteinPer100gMeta);
    }
    if (data.containsKey('carbs_per100g')) {
      context.handle(
          _carbsPer100gMeta,
          carbsPer100g.isAcceptableOrUnknown(
              data['carbs_per100g']!, _carbsPer100gMeta));
    } else if (isInserting) {
      context.missing(_carbsPer100gMeta);
    }
    if (data.containsKey('fat_per100g')) {
      context.handle(
          _fatPer100gMeta,
          fatPer100g.isAcceptableOrUnknown(
              data['fat_per100g']!, _fatPer100gMeta));
    } else if (isInserting) {
      context.missing(_fatPer100gMeta);
    }
    if (data.containsKey('fiber_per100g')) {
      context.handle(
          _fiberPer100gMeta,
          fiberPer100g.isAcceptableOrUnknown(
              data['fiber_per100g']!, _fiberPer100gMeta));
    }
    if (data.containsKey('sugar_per100g')) {
      context.handle(
          _sugarPer100gMeta,
          sugarPer100g.isAcceptableOrUnknown(
              data['sugar_per100g']!, _sugarPer100gMeta));
    }
    if (data.containsKey('sat_fat_per100g')) {
      context.handle(
          _satFatPer100gMeta,
          satFatPer100g.isAcceptableOrUnknown(
              data['sat_fat_per100g']!, _satFatPer100gMeta));
    }
    if (data.containsKey('sodium_mg_per100g')) {
      context.handle(
          _sodiumMgPer100gMeta,
          sodiumMgPer100g.isAcceptableOrUnknown(
              data['sodium_mg_per100g']!, _sodiumMgPer100gMeta));
    }
    if (data.containsKey('potassium_mg_per100g')) {
      context.handle(
          _potassiumMgPer100gMeta,
          potassiumMgPer100g.isAcceptableOrUnknown(
              data['potassium_mg_per100g']!, _potassiumMgPer100gMeta));
    }
    if (data.containsKey('magnesium_mg_per100g')) {
      context.handle(
          _magnesiumMgPer100gMeta,
          magnesiumMgPer100g.isAcceptableOrUnknown(
              data['magnesium_mg_per100g']!, _magnesiumMgPer100gMeta));
    }
    if (data.containsKey('calcium_mg_per100g')) {
      context.handle(
          _calciumMgPer100gMeta,
          calciumMgPer100g.isAcceptableOrUnknown(
              data['calcium_mg_per100g']!, _calciumMgPer100gMeta));
    }
    if (data.containsKey('iron_mg_per100g')) {
      context.handle(
          _ironMgPer100gMeta,
          ironMgPer100g.isAcceptableOrUnknown(
              data['iron_mg_per100g']!, _ironMgPer100gMeta));
    }
    if (data.containsKey('zinc_mg_per100g')) {
      context.handle(
          _zincMgPer100gMeta,
          zincMgPer100g.isAcceptableOrUnknown(
              data['zinc_mg_per100g']!, _zincMgPer100gMeta));
    }
    if (data.containsKey('vit_a_mcg_per100g')) {
      context.handle(
          _vitAMcgPer100gMeta,
          vitAMcgPer100g.isAcceptableOrUnknown(
              data['vit_a_mcg_per100g']!, _vitAMcgPer100gMeta));
    }
    if (data.containsKey('vit_c_mg_per100g')) {
      context.handle(
          _vitCMgPer100gMeta,
          vitCMgPer100g.isAcceptableOrUnknown(
              data['vit_c_mg_per100g']!, _vitCMgPer100gMeta));
    }
    if (data.containsKey('vit_d_mcg_per100g')) {
      context.handle(
          _vitDMcgPer100gMeta,
          vitDMcgPer100g.isAcceptableOrUnknown(
              data['vit_d_mcg_per100g']!, _vitDMcgPer100gMeta));
    }
    if (data.containsKey('vit_b12_mcg_per100g')) {
      context.handle(
          _vitB12McgPer100gMeta,
          vitB12McgPer100g.isAcceptableOrUnknown(
              data['vit_b12_mcg_per100g']!, _vitB12McgPer100gMeta));
    }
    if (data.containsKey('is_custom')) {
      context.handle(_isCustomMeta,
          isCustom.isAcceptableOrUnknown(data['is_custom']!, _isCustomMeta));
    }
    if (data.containsKey('is_recipe')) {
      context.handle(_isRecipeMeta,
          isRecipe.isAcceptableOrUnknown(data['is_recipe']!, _isRecipeMeta));
    }
    if (data.containsKey('recipe_ingredients_json')) {
      context.handle(
          _recipeIngredientsJsonMeta,
          recipeIngredientsJson.isAcceptableOrUnknown(
              data['recipe_ingredients_json']!, _recipeIngredientsJsonMeta));
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
          _isFavoriteMeta,
          isFavorite.isAcceptableOrUnknown(
              data['is_favorite']!, _isFavoriteMeta));
    }
    if (data.containsKey('use_count')) {
      context.handle(_useCountMeta,
          useCount.isAcceptableOrUnknown(data['use_count']!, _useCountMeta));
    }
    if (data.containsKey('last_used_at')) {
      context.handle(
          _lastUsedAtMeta,
          lastUsedAt.isAcceptableOrUnknown(
              data['last_used_at']!, _lastUsedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FoodItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FoodItem(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      externalId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}external_id']),
      barcode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}barcode']),
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      brand: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}brand']),
      category: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      defaultServingG: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}default_serving_g'])!,
      servingLabel: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}serving_label'])!,
      kcalPer100g: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}kcal_per100g'])!,
      proteinPer100g: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}protein_per100g'])!,
      carbsPer100g: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}carbs_per100g'])!,
      fatPer100g: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}fat_per100g'])!,
      fiberPer100g: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}fiber_per100g'])!,
      sugarPer100g: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}sugar_per100g'])!,
      satFatPer100g: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}sat_fat_per100g'])!,
      sodiumMgPer100g: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}sodium_mg_per100g'])!,
      potassiumMgPer100g: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}potassium_mg_per100g'])!,
      magnesiumMgPer100g: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}magnesium_mg_per100g'])!,
      calciumMgPer100g: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}calcium_mg_per100g'])!,
      ironMgPer100g: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}iron_mg_per100g'])!,
      zincMgPer100g: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}zinc_mg_per100g'])!,
      vitAMcgPer100g: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}vit_a_mcg_per100g'])!,
      vitCMgPer100g: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}vit_c_mg_per100g'])!,
      vitDMcgPer100g: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}vit_d_mcg_per100g'])!,
      vitB12McgPer100g: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}vit_b12_mcg_per100g'])!,
      isCustom: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_custom'])!,
      isRecipe: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_recipe'])!,
      recipeIngredientsJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}recipe_ingredients_json']),
      isFavorite: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_favorite'])!,
      useCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}use_count'])!,
      lastUsedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}last_used_at']),
    );
  }

  @override
  $FoodItemsTable createAlias(String alias) {
    return $FoodItemsTable(attachedDatabase, alias);
  }
}

class FoodItem extends DataClass implements Insertable<FoodItem> {
  final int id;
  final String? externalId;
  final String? barcode;
  final String name;
  final String? brand;
  final String category;
  final double defaultServingG;
  final String servingLabel;
  final double kcalPer100g;
  final double proteinPer100g;
  final double carbsPer100g;
  final double fatPer100g;
  final double fiberPer100g;
  final double sugarPer100g;
  final double satFatPer100g;
  final double sodiumMgPer100g;
  final double potassiumMgPer100g;
  final double magnesiumMgPer100g;
  final double calciumMgPer100g;
  final double ironMgPer100g;
  final double zincMgPer100g;
  final double vitAMcgPer100g;
  final double vitCMgPer100g;
  final double vitDMcgPer100g;
  final double vitB12McgPer100g;
  final bool isCustom;
  final bool isRecipe;

  /// Optional JSON array describing recipe ingredients and yield weight.
  final String? recipeIngredientsJson;
  final bool isFavorite;
  final int useCount;
  final DateTime? lastUsedAt;
  const FoodItem(
      {required this.id,
      this.externalId,
      this.barcode,
      required this.name,
      this.brand,
      required this.category,
      required this.defaultServingG,
      required this.servingLabel,
      required this.kcalPer100g,
      required this.proteinPer100g,
      required this.carbsPer100g,
      required this.fatPer100g,
      required this.fiberPer100g,
      required this.sugarPer100g,
      required this.satFatPer100g,
      required this.sodiumMgPer100g,
      required this.potassiumMgPer100g,
      required this.magnesiumMgPer100g,
      required this.calciumMgPer100g,
      required this.ironMgPer100g,
      required this.zincMgPer100g,
      required this.vitAMcgPer100g,
      required this.vitCMgPer100g,
      required this.vitDMcgPer100g,
      required this.vitB12McgPer100g,
      required this.isCustom,
      required this.isRecipe,
      this.recipeIngredientsJson,
      required this.isFavorite,
      required this.useCount,
      this.lastUsedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || externalId != null) {
      map['external_id'] = Variable<String>(externalId);
    }
    if (!nullToAbsent || barcode != null) {
      map['barcode'] = Variable<String>(barcode);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || brand != null) {
      map['brand'] = Variable<String>(brand);
    }
    map['category'] = Variable<String>(category);
    map['default_serving_g'] = Variable<double>(defaultServingG);
    map['serving_label'] = Variable<String>(servingLabel);
    map['kcal_per100g'] = Variable<double>(kcalPer100g);
    map['protein_per100g'] = Variable<double>(proteinPer100g);
    map['carbs_per100g'] = Variable<double>(carbsPer100g);
    map['fat_per100g'] = Variable<double>(fatPer100g);
    map['fiber_per100g'] = Variable<double>(fiberPer100g);
    map['sugar_per100g'] = Variable<double>(sugarPer100g);
    map['sat_fat_per100g'] = Variable<double>(satFatPer100g);
    map['sodium_mg_per100g'] = Variable<double>(sodiumMgPer100g);
    map['potassium_mg_per100g'] = Variable<double>(potassiumMgPer100g);
    map['magnesium_mg_per100g'] = Variable<double>(magnesiumMgPer100g);
    map['calcium_mg_per100g'] = Variable<double>(calciumMgPer100g);
    map['iron_mg_per100g'] = Variable<double>(ironMgPer100g);
    map['zinc_mg_per100g'] = Variable<double>(zincMgPer100g);
    map['vit_a_mcg_per100g'] = Variable<double>(vitAMcgPer100g);
    map['vit_c_mg_per100g'] = Variable<double>(vitCMgPer100g);
    map['vit_d_mcg_per100g'] = Variable<double>(vitDMcgPer100g);
    map['vit_b12_mcg_per100g'] = Variable<double>(vitB12McgPer100g);
    map['is_custom'] = Variable<bool>(isCustom);
    map['is_recipe'] = Variable<bool>(isRecipe);
    if (!nullToAbsent || recipeIngredientsJson != null) {
      map['recipe_ingredients_json'] = Variable<String>(recipeIngredientsJson);
    }
    map['is_favorite'] = Variable<bool>(isFavorite);
    map['use_count'] = Variable<int>(useCount);
    if (!nullToAbsent || lastUsedAt != null) {
      map['last_used_at'] = Variable<DateTime>(lastUsedAt);
    }
    return map;
  }

  FoodItemsCompanion toCompanion(bool nullToAbsent) {
    return FoodItemsCompanion(
      id: Value(id),
      externalId: externalId == null && nullToAbsent
          ? const Value.absent()
          : Value(externalId),
      barcode: barcode == null && nullToAbsent
          ? const Value.absent()
          : Value(barcode),
      name: Value(name),
      brand:
          brand == null && nullToAbsent ? const Value.absent() : Value(brand),
      category: Value(category),
      defaultServingG: Value(defaultServingG),
      servingLabel: Value(servingLabel),
      kcalPer100g: Value(kcalPer100g),
      proteinPer100g: Value(proteinPer100g),
      carbsPer100g: Value(carbsPer100g),
      fatPer100g: Value(fatPer100g),
      fiberPer100g: Value(fiberPer100g),
      sugarPer100g: Value(sugarPer100g),
      satFatPer100g: Value(satFatPer100g),
      sodiumMgPer100g: Value(sodiumMgPer100g),
      potassiumMgPer100g: Value(potassiumMgPer100g),
      magnesiumMgPer100g: Value(magnesiumMgPer100g),
      calciumMgPer100g: Value(calciumMgPer100g),
      ironMgPer100g: Value(ironMgPer100g),
      zincMgPer100g: Value(zincMgPer100g),
      vitAMcgPer100g: Value(vitAMcgPer100g),
      vitCMgPer100g: Value(vitCMgPer100g),
      vitDMcgPer100g: Value(vitDMcgPer100g),
      vitB12McgPer100g: Value(vitB12McgPer100g),
      isCustom: Value(isCustom),
      isRecipe: Value(isRecipe),
      recipeIngredientsJson: recipeIngredientsJson == null && nullToAbsent
          ? const Value.absent()
          : Value(recipeIngredientsJson),
      isFavorite: Value(isFavorite),
      useCount: Value(useCount),
      lastUsedAt: lastUsedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastUsedAt),
    );
  }

  factory FoodItem.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FoodItem(
      id: serializer.fromJson<int>(json['id']),
      externalId: serializer.fromJson<String?>(json['externalId']),
      barcode: serializer.fromJson<String?>(json['barcode']),
      name: serializer.fromJson<String>(json['name']),
      brand: serializer.fromJson<String?>(json['brand']),
      category: serializer.fromJson<String>(json['category']),
      defaultServingG: serializer.fromJson<double>(json['defaultServingG']),
      servingLabel: serializer.fromJson<String>(json['servingLabel']),
      kcalPer100g: serializer.fromJson<double>(json['kcalPer100g']),
      proteinPer100g: serializer.fromJson<double>(json['proteinPer100g']),
      carbsPer100g: serializer.fromJson<double>(json['carbsPer100g']),
      fatPer100g: serializer.fromJson<double>(json['fatPer100g']),
      fiberPer100g: serializer.fromJson<double>(json['fiberPer100g']),
      sugarPer100g: serializer.fromJson<double>(json['sugarPer100g']),
      satFatPer100g: serializer.fromJson<double>(json['satFatPer100g']),
      sodiumMgPer100g: serializer.fromJson<double>(json['sodiumMgPer100g']),
      potassiumMgPer100g:
          serializer.fromJson<double>(json['potassiumMgPer100g']),
      magnesiumMgPer100g:
          serializer.fromJson<double>(json['magnesiumMgPer100g']),
      calciumMgPer100g: serializer.fromJson<double>(json['calciumMgPer100g']),
      ironMgPer100g: serializer.fromJson<double>(json['ironMgPer100g']),
      zincMgPer100g: serializer.fromJson<double>(json['zincMgPer100g']),
      vitAMcgPer100g: serializer.fromJson<double>(json['vitAMcgPer100g']),
      vitCMgPer100g: serializer.fromJson<double>(json['vitCMgPer100g']),
      vitDMcgPer100g: serializer.fromJson<double>(json['vitDMcgPer100g']),
      vitB12McgPer100g: serializer.fromJson<double>(json['vitB12McgPer100g']),
      isCustom: serializer.fromJson<bool>(json['isCustom']),
      isRecipe: serializer.fromJson<bool>(json['isRecipe']),
      recipeIngredientsJson:
          serializer.fromJson<String?>(json['recipeIngredientsJson']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      useCount: serializer.fromJson<int>(json['useCount']),
      lastUsedAt: serializer.fromJson<DateTime?>(json['lastUsedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'externalId': serializer.toJson<String?>(externalId),
      'barcode': serializer.toJson<String?>(barcode),
      'name': serializer.toJson<String>(name),
      'brand': serializer.toJson<String?>(brand),
      'category': serializer.toJson<String>(category),
      'defaultServingG': serializer.toJson<double>(defaultServingG),
      'servingLabel': serializer.toJson<String>(servingLabel),
      'kcalPer100g': serializer.toJson<double>(kcalPer100g),
      'proteinPer100g': serializer.toJson<double>(proteinPer100g),
      'carbsPer100g': serializer.toJson<double>(carbsPer100g),
      'fatPer100g': serializer.toJson<double>(fatPer100g),
      'fiberPer100g': serializer.toJson<double>(fiberPer100g),
      'sugarPer100g': serializer.toJson<double>(sugarPer100g),
      'satFatPer100g': serializer.toJson<double>(satFatPer100g),
      'sodiumMgPer100g': serializer.toJson<double>(sodiumMgPer100g),
      'potassiumMgPer100g': serializer.toJson<double>(potassiumMgPer100g),
      'magnesiumMgPer100g': serializer.toJson<double>(magnesiumMgPer100g),
      'calciumMgPer100g': serializer.toJson<double>(calciumMgPer100g),
      'ironMgPer100g': serializer.toJson<double>(ironMgPer100g),
      'zincMgPer100g': serializer.toJson<double>(zincMgPer100g),
      'vitAMcgPer100g': serializer.toJson<double>(vitAMcgPer100g),
      'vitCMgPer100g': serializer.toJson<double>(vitCMgPer100g),
      'vitDMcgPer100g': serializer.toJson<double>(vitDMcgPer100g),
      'vitB12McgPer100g': serializer.toJson<double>(vitB12McgPer100g),
      'isCustom': serializer.toJson<bool>(isCustom),
      'isRecipe': serializer.toJson<bool>(isRecipe),
      'recipeIngredientsJson':
          serializer.toJson<String?>(recipeIngredientsJson),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'useCount': serializer.toJson<int>(useCount),
      'lastUsedAt': serializer.toJson<DateTime?>(lastUsedAt),
    };
  }

  FoodItem copyWith(
          {int? id,
          Value<String?> externalId = const Value.absent(),
          Value<String?> barcode = const Value.absent(),
          String? name,
          Value<String?> brand = const Value.absent(),
          String? category,
          double? defaultServingG,
          String? servingLabel,
          double? kcalPer100g,
          double? proteinPer100g,
          double? carbsPer100g,
          double? fatPer100g,
          double? fiberPer100g,
          double? sugarPer100g,
          double? satFatPer100g,
          double? sodiumMgPer100g,
          double? potassiumMgPer100g,
          double? magnesiumMgPer100g,
          double? calciumMgPer100g,
          double? ironMgPer100g,
          double? zincMgPer100g,
          double? vitAMcgPer100g,
          double? vitCMgPer100g,
          double? vitDMcgPer100g,
          double? vitB12McgPer100g,
          bool? isCustom,
          bool? isRecipe,
          Value<String?> recipeIngredientsJson = const Value.absent(),
          bool? isFavorite,
          int? useCount,
          Value<DateTime?> lastUsedAt = const Value.absent()}) =>
      FoodItem(
        id: id ?? this.id,
        externalId: externalId.present ? externalId.value : this.externalId,
        barcode: barcode.present ? barcode.value : this.barcode,
        name: name ?? this.name,
        brand: brand.present ? brand.value : this.brand,
        category: category ?? this.category,
        defaultServingG: defaultServingG ?? this.defaultServingG,
        servingLabel: servingLabel ?? this.servingLabel,
        kcalPer100g: kcalPer100g ?? this.kcalPer100g,
        proteinPer100g: proteinPer100g ?? this.proteinPer100g,
        carbsPer100g: carbsPer100g ?? this.carbsPer100g,
        fatPer100g: fatPer100g ?? this.fatPer100g,
        fiberPer100g: fiberPer100g ?? this.fiberPer100g,
        sugarPer100g: sugarPer100g ?? this.sugarPer100g,
        satFatPer100g: satFatPer100g ?? this.satFatPer100g,
        sodiumMgPer100g: sodiumMgPer100g ?? this.sodiumMgPer100g,
        potassiumMgPer100g: potassiumMgPer100g ?? this.potassiumMgPer100g,
        magnesiumMgPer100g: magnesiumMgPer100g ?? this.magnesiumMgPer100g,
        calciumMgPer100g: calciumMgPer100g ?? this.calciumMgPer100g,
        ironMgPer100g: ironMgPer100g ?? this.ironMgPer100g,
        zincMgPer100g: zincMgPer100g ?? this.zincMgPer100g,
        vitAMcgPer100g: vitAMcgPer100g ?? this.vitAMcgPer100g,
        vitCMgPer100g: vitCMgPer100g ?? this.vitCMgPer100g,
        vitDMcgPer100g: vitDMcgPer100g ?? this.vitDMcgPer100g,
        vitB12McgPer100g: vitB12McgPer100g ?? this.vitB12McgPer100g,
        isCustom: isCustom ?? this.isCustom,
        isRecipe: isRecipe ?? this.isRecipe,
        recipeIngredientsJson: recipeIngredientsJson.present
            ? recipeIngredientsJson.value
            : this.recipeIngredientsJson,
        isFavorite: isFavorite ?? this.isFavorite,
        useCount: useCount ?? this.useCount,
        lastUsedAt: lastUsedAt.present ? lastUsedAt.value : this.lastUsedAt,
      );
  FoodItem copyWithCompanion(FoodItemsCompanion data) {
    return FoodItem(
      id: data.id.present ? data.id.value : this.id,
      externalId:
          data.externalId.present ? data.externalId.value : this.externalId,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      name: data.name.present ? data.name.value : this.name,
      brand: data.brand.present ? data.brand.value : this.brand,
      category: data.category.present ? data.category.value : this.category,
      defaultServingG: data.defaultServingG.present
          ? data.defaultServingG.value
          : this.defaultServingG,
      servingLabel: data.servingLabel.present
          ? data.servingLabel.value
          : this.servingLabel,
      kcalPer100g:
          data.kcalPer100g.present ? data.kcalPer100g.value : this.kcalPer100g,
      proteinPer100g: data.proteinPer100g.present
          ? data.proteinPer100g.value
          : this.proteinPer100g,
      carbsPer100g: data.carbsPer100g.present
          ? data.carbsPer100g.value
          : this.carbsPer100g,
      fatPer100g:
          data.fatPer100g.present ? data.fatPer100g.value : this.fatPer100g,
      fiberPer100g: data.fiberPer100g.present
          ? data.fiberPer100g.value
          : this.fiberPer100g,
      sugarPer100g: data.sugarPer100g.present
          ? data.sugarPer100g.value
          : this.sugarPer100g,
      satFatPer100g: data.satFatPer100g.present
          ? data.satFatPer100g.value
          : this.satFatPer100g,
      sodiumMgPer100g: data.sodiumMgPer100g.present
          ? data.sodiumMgPer100g.value
          : this.sodiumMgPer100g,
      potassiumMgPer100g: data.potassiumMgPer100g.present
          ? data.potassiumMgPer100g.value
          : this.potassiumMgPer100g,
      magnesiumMgPer100g: data.magnesiumMgPer100g.present
          ? data.magnesiumMgPer100g.value
          : this.magnesiumMgPer100g,
      calciumMgPer100g: data.calciumMgPer100g.present
          ? data.calciumMgPer100g.value
          : this.calciumMgPer100g,
      ironMgPer100g: data.ironMgPer100g.present
          ? data.ironMgPer100g.value
          : this.ironMgPer100g,
      zincMgPer100g: data.zincMgPer100g.present
          ? data.zincMgPer100g.value
          : this.zincMgPer100g,
      vitAMcgPer100g: data.vitAMcgPer100g.present
          ? data.vitAMcgPer100g.value
          : this.vitAMcgPer100g,
      vitCMgPer100g: data.vitCMgPer100g.present
          ? data.vitCMgPer100g.value
          : this.vitCMgPer100g,
      vitDMcgPer100g: data.vitDMcgPer100g.present
          ? data.vitDMcgPer100g.value
          : this.vitDMcgPer100g,
      vitB12McgPer100g: data.vitB12McgPer100g.present
          ? data.vitB12McgPer100g.value
          : this.vitB12McgPer100g,
      isCustom: data.isCustom.present ? data.isCustom.value : this.isCustom,
      isRecipe: data.isRecipe.present ? data.isRecipe.value : this.isRecipe,
      recipeIngredientsJson: data.recipeIngredientsJson.present
          ? data.recipeIngredientsJson.value
          : this.recipeIngredientsJson,
      isFavorite:
          data.isFavorite.present ? data.isFavorite.value : this.isFavorite,
      useCount: data.useCount.present ? data.useCount.value : this.useCount,
      lastUsedAt:
          data.lastUsedAt.present ? data.lastUsedAt.value : this.lastUsedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FoodItem(')
          ..write('id: $id, ')
          ..write('externalId: $externalId, ')
          ..write('barcode: $barcode, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('category: $category, ')
          ..write('defaultServingG: $defaultServingG, ')
          ..write('servingLabel: $servingLabel, ')
          ..write('kcalPer100g: $kcalPer100g, ')
          ..write('proteinPer100g: $proteinPer100g, ')
          ..write('carbsPer100g: $carbsPer100g, ')
          ..write('fatPer100g: $fatPer100g, ')
          ..write('fiberPer100g: $fiberPer100g, ')
          ..write('sugarPer100g: $sugarPer100g, ')
          ..write('satFatPer100g: $satFatPer100g, ')
          ..write('sodiumMgPer100g: $sodiumMgPer100g, ')
          ..write('potassiumMgPer100g: $potassiumMgPer100g, ')
          ..write('magnesiumMgPer100g: $magnesiumMgPer100g, ')
          ..write('calciumMgPer100g: $calciumMgPer100g, ')
          ..write('ironMgPer100g: $ironMgPer100g, ')
          ..write('zincMgPer100g: $zincMgPer100g, ')
          ..write('vitAMcgPer100g: $vitAMcgPer100g, ')
          ..write('vitCMgPer100g: $vitCMgPer100g, ')
          ..write('vitDMcgPer100g: $vitDMcgPer100g, ')
          ..write('vitB12McgPer100g: $vitB12McgPer100g, ')
          ..write('isCustom: $isCustom, ')
          ..write('isRecipe: $isRecipe, ')
          ..write('recipeIngredientsJson: $recipeIngredientsJson, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('useCount: $useCount, ')
          ..write('lastUsedAt: $lastUsedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        externalId,
        barcode,
        name,
        brand,
        category,
        defaultServingG,
        servingLabel,
        kcalPer100g,
        proteinPer100g,
        carbsPer100g,
        fatPer100g,
        fiberPer100g,
        sugarPer100g,
        satFatPer100g,
        sodiumMgPer100g,
        potassiumMgPer100g,
        magnesiumMgPer100g,
        calciumMgPer100g,
        ironMgPer100g,
        zincMgPer100g,
        vitAMcgPer100g,
        vitCMgPer100g,
        vitDMcgPer100g,
        vitB12McgPer100g,
        isCustom,
        isRecipe,
        recipeIngredientsJson,
        isFavorite,
        useCount,
        lastUsedAt
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FoodItem &&
          other.id == this.id &&
          other.externalId == this.externalId &&
          other.barcode == this.barcode &&
          other.name == this.name &&
          other.brand == this.brand &&
          other.category == this.category &&
          other.defaultServingG == this.defaultServingG &&
          other.servingLabel == this.servingLabel &&
          other.kcalPer100g == this.kcalPer100g &&
          other.proteinPer100g == this.proteinPer100g &&
          other.carbsPer100g == this.carbsPer100g &&
          other.fatPer100g == this.fatPer100g &&
          other.fiberPer100g == this.fiberPer100g &&
          other.sugarPer100g == this.sugarPer100g &&
          other.satFatPer100g == this.satFatPer100g &&
          other.sodiumMgPer100g == this.sodiumMgPer100g &&
          other.potassiumMgPer100g == this.potassiumMgPer100g &&
          other.magnesiumMgPer100g == this.magnesiumMgPer100g &&
          other.calciumMgPer100g == this.calciumMgPer100g &&
          other.ironMgPer100g == this.ironMgPer100g &&
          other.zincMgPer100g == this.zincMgPer100g &&
          other.vitAMcgPer100g == this.vitAMcgPer100g &&
          other.vitCMgPer100g == this.vitCMgPer100g &&
          other.vitDMcgPer100g == this.vitDMcgPer100g &&
          other.vitB12McgPer100g == this.vitB12McgPer100g &&
          other.isCustom == this.isCustom &&
          other.isRecipe == this.isRecipe &&
          other.recipeIngredientsJson == this.recipeIngredientsJson &&
          other.isFavorite == this.isFavorite &&
          other.useCount == this.useCount &&
          other.lastUsedAt == this.lastUsedAt);
}

class FoodItemsCompanion extends UpdateCompanion<FoodItem> {
  final Value<int> id;
  final Value<String?> externalId;
  final Value<String?> barcode;
  final Value<String> name;
  final Value<String?> brand;
  final Value<String> category;
  final Value<double> defaultServingG;
  final Value<String> servingLabel;
  final Value<double> kcalPer100g;
  final Value<double> proteinPer100g;
  final Value<double> carbsPer100g;
  final Value<double> fatPer100g;
  final Value<double> fiberPer100g;
  final Value<double> sugarPer100g;
  final Value<double> satFatPer100g;
  final Value<double> sodiumMgPer100g;
  final Value<double> potassiumMgPer100g;
  final Value<double> magnesiumMgPer100g;
  final Value<double> calciumMgPer100g;
  final Value<double> ironMgPer100g;
  final Value<double> zincMgPer100g;
  final Value<double> vitAMcgPer100g;
  final Value<double> vitCMgPer100g;
  final Value<double> vitDMcgPer100g;
  final Value<double> vitB12McgPer100g;
  final Value<bool> isCustom;
  final Value<bool> isRecipe;
  final Value<String?> recipeIngredientsJson;
  final Value<bool> isFavorite;
  final Value<int> useCount;
  final Value<DateTime?> lastUsedAt;
  const FoodItemsCompanion({
    this.id = const Value.absent(),
    this.externalId = const Value.absent(),
    this.barcode = const Value.absent(),
    this.name = const Value.absent(),
    this.brand = const Value.absent(),
    this.category = const Value.absent(),
    this.defaultServingG = const Value.absent(),
    this.servingLabel = const Value.absent(),
    this.kcalPer100g = const Value.absent(),
    this.proteinPer100g = const Value.absent(),
    this.carbsPer100g = const Value.absent(),
    this.fatPer100g = const Value.absent(),
    this.fiberPer100g = const Value.absent(),
    this.sugarPer100g = const Value.absent(),
    this.satFatPer100g = const Value.absent(),
    this.sodiumMgPer100g = const Value.absent(),
    this.potassiumMgPer100g = const Value.absent(),
    this.magnesiumMgPer100g = const Value.absent(),
    this.calciumMgPer100g = const Value.absent(),
    this.ironMgPer100g = const Value.absent(),
    this.zincMgPer100g = const Value.absent(),
    this.vitAMcgPer100g = const Value.absent(),
    this.vitCMgPer100g = const Value.absent(),
    this.vitDMcgPer100g = const Value.absent(),
    this.vitB12McgPer100g = const Value.absent(),
    this.isCustom = const Value.absent(),
    this.isRecipe = const Value.absent(),
    this.recipeIngredientsJson = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.useCount = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
  });
  FoodItemsCompanion.insert({
    this.id = const Value.absent(),
    this.externalId = const Value.absent(),
    this.barcode = const Value.absent(),
    required String name,
    this.brand = const Value.absent(),
    this.category = const Value.absent(),
    this.defaultServingG = const Value.absent(),
    this.servingLabel = const Value.absent(),
    required double kcalPer100g,
    required double proteinPer100g,
    required double carbsPer100g,
    required double fatPer100g,
    this.fiberPer100g = const Value.absent(),
    this.sugarPer100g = const Value.absent(),
    this.satFatPer100g = const Value.absent(),
    this.sodiumMgPer100g = const Value.absent(),
    this.potassiumMgPer100g = const Value.absent(),
    this.magnesiumMgPer100g = const Value.absent(),
    this.calciumMgPer100g = const Value.absent(),
    this.ironMgPer100g = const Value.absent(),
    this.zincMgPer100g = const Value.absent(),
    this.vitAMcgPer100g = const Value.absent(),
    this.vitCMgPer100g = const Value.absent(),
    this.vitDMcgPer100g = const Value.absent(),
    this.vitB12McgPer100g = const Value.absent(),
    this.isCustom = const Value.absent(),
    this.isRecipe = const Value.absent(),
    this.recipeIngredientsJson = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.useCount = const Value.absent(),
    this.lastUsedAt = const Value.absent(),
  })  : name = Value(name),
        kcalPer100g = Value(kcalPer100g),
        proteinPer100g = Value(proteinPer100g),
        carbsPer100g = Value(carbsPer100g),
        fatPer100g = Value(fatPer100g);
  static Insertable<FoodItem> custom({
    Expression<int>? id,
    Expression<String>? externalId,
    Expression<String>? barcode,
    Expression<String>? name,
    Expression<String>? brand,
    Expression<String>? category,
    Expression<double>? defaultServingG,
    Expression<String>? servingLabel,
    Expression<double>? kcalPer100g,
    Expression<double>? proteinPer100g,
    Expression<double>? carbsPer100g,
    Expression<double>? fatPer100g,
    Expression<double>? fiberPer100g,
    Expression<double>? sugarPer100g,
    Expression<double>? satFatPer100g,
    Expression<double>? sodiumMgPer100g,
    Expression<double>? potassiumMgPer100g,
    Expression<double>? magnesiumMgPer100g,
    Expression<double>? calciumMgPer100g,
    Expression<double>? ironMgPer100g,
    Expression<double>? zincMgPer100g,
    Expression<double>? vitAMcgPer100g,
    Expression<double>? vitCMgPer100g,
    Expression<double>? vitDMcgPer100g,
    Expression<double>? vitB12McgPer100g,
    Expression<bool>? isCustom,
    Expression<bool>? isRecipe,
    Expression<String>? recipeIngredientsJson,
    Expression<bool>? isFavorite,
    Expression<int>? useCount,
    Expression<DateTime>? lastUsedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (externalId != null) 'external_id': externalId,
      if (barcode != null) 'barcode': barcode,
      if (name != null) 'name': name,
      if (brand != null) 'brand': brand,
      if (category != null) 'category': category,
      if (defaultServingG != null) 'default_serving_g': defaultServingG,
      if (servingLabel != null) 'serving_label': servingLabel,
      if (kcalPer100g != null) 'kcal_per100g': kcalPer100g,
      if (proteinPer100g != null) 'protein_per100g': proteinPer100g,
      if (carbsPer100g != null) 'carbs_per100g': carbsPer100g,
      if (fatPer100g != null) 'fat_per100g': fatPer100g,
      if (fiberPer100g != null) 'fiber_per100g': fiberPer100g,
      if (sugarPer100g != null) 'sugar_per100g': sugarPer100g,
      if (satFatPer100g != null) 'sat_fat_per100g': satFatPer100g,
      if (sodiumMgPer100g != null) 'sodium_mg_per100g': sodiumMgPer100g,
      if (potassiumMgPer100g != null)
        'potassium_mg_per100g': potassiumMgPer100g,
      if (magnesiumMgPer100g != null)
        'magnesium_mg_per100g': magnesiumMgPer100g,
      if (calciumMgPer100g != null) 'calcium_mg_per100g': calciumMgPer100g,
      if (ironMgPer100g != null) 'iron_mg_per100g': ironMgPer100g,
      if (zincMgPer100g != null) 'zinc_mg_per100g': zincMgPer100g,
      if (vitAMcgPer100g != null) 'vit_a_mcg_per100g': vitAMcgPer100g,
      if (vitCMgPer100g != null) 'vit_c_mg_per100g': vitCMgPer100g,
      if (vitDMcgPer100g != null) 'vit_d_mcg_per100g': vitDMcgPer100g,
      if (vitB12McgPer100g != null) 'vit_b12_mcg_per100g': vitB12McgPer100g,
      if (isCustom != null) 'is_custom': isCustom,
      if (isRecipe != null) 'is_recipe': isRecipe,
      if (recipeIngredientsJson != null)
        'recipe_ingredients_json': recipeIngredientsJson,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (useCount != null) 'use_count': useCount,
      if (lastUsedAt != null) 'last_used_at': lastUsedAt,
    });
  }

  FoodItemsCompanion copyWith(
      {Value<int>? id,
      Value<String?>? externalId,
      Value<String?>? barcode,
      Value<String>? name,
      Value<String?>? brand,
      Value<String>? category,
      Value<double>? defaultServingG,
      Value<String>? servingLabel,
      Value<double>? kcalPer100g,
      Value<double>? proteinPer100g,
      Value<double>? carbsPer100g,
      Value<double>? fatPer100g,
      Value<double>? fiberPer100g,
      Value<double>? sugarPer100g,
      Value<double>? satFatPer100g,
      Value<double>? sodiumMgPer100g,
      Value<double>? potassiumMgPer100g,
      Value<double>? magnesiumMgPer100g,
      Value<double>? calciumMgPer100g,
      Value<double>? ironMgPer100g,
      Value<double>? zincMgPer100g,
      Value<double>? vitAMcgPer100g,
      Value<double>? vitCMgPer100g,
      Value<double>? vitDMcgPer100g,
      Value<double>? vitB12McgPer100g,
      Value<bool>? isCustom,
      Value<bool>? isRecipe,
      Value<String?>? recipeIngredientsJson,
      Value<bool>? isFavorite,
      Value<int>? useCount,
      Value<DateTime?>? lastUsedAt}) {
    return FoodItemsCompanion(
      id: id ?? this.id,
      externalId: externalId ?? this.externalId,
      barcode: barcode ?? this.barcode,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      category: category ?? this.category,
      defaultServingG: defaultServingG ?? this.defaultServingG,
      servingLabel: servingLabel ?? this.servingLabel,
      kcalPer100g: kcalPer100g ?? this.kcalPer100g,
      proteinPer100g: proteinPer100g ?? this.proteinPer100g,
      carbsPer100g: carbsPer100g ?? this.carbsPer100g,
      fatPer100g: fatPer100g ?? this.fatPer100g,
      fiberPer100g: fiberPer100g ?? this.fiberPer100g,
      sugarPer100g: sugarPer100g ?? this.sugarPer100g,
      satFatPer100g: satFatPer100g ?? this.satFatPer100g,
      sodiumMgPer100g: sodiumMgPer100g ?? this.sodiumMgPer100g,
      potassiumMgPer100g: potassiumMgPer100g ?? this.potassiumMgPer100g,
      magnesiumMgPer100g: magnesiumMgPer100g ?? this.magnesiumMgPer100g,
      calciumMgPer100g: calciumMgPer100g ?? this.calciumMgPer100g,
      ironMgPer100g: ironMgPer100g ?? this.ironMgPer100g,
      zincMgPer100g: zincMgPer100g ?? this.zincMgPer100g,
      vitAMcgPer100g: vitAMcgPer100g ?? this.vitAMcgPer100g,
      vitCMgPer100g: vitCMgPer100g ?? this.vitCMgPer100g,
      vitDMcgPer100g: vitDMcgPer100g ?? this.vitDMcgPer100g,
      vitB12McgPer100g: vitB12McgPer100g ?? this.vitB12McgPer100g,
      isCustom: isCustom ?? this.isCustom,
      isRecipe: isRecipe ?? this.isRecipe,
      recipeIngredientsJson:
          recipeIngredientsJson ?? this.recipeIngredientsJson,
      isFavorite: isFavorite ?? this.isFavorite,
      useCount: useCount ?? this.useCount,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (externalId.present) {
      map['external_id'] = Variable<String>(externalId.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (brand.present) {
      map['brand'] = Variable<String>(brand.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (defaultServingG.present) {
      map['default_serving_g'] = Variable<double>(defaultServingG.value);
    }
    if (servingLabel.present) {
      map['serving_label'] = Variable<String>(servingLabel.value);
    }
    if (kcalPer100g.present) {
      map['kcal_per100g'] = Variable<double>(kcalPer100g.value);
    }
    if (proteinPer100g.present) {
      map['protein_per100g'] = Variable<double>(proteinPer100g.value);
    }
    if (carbsPer100g.present) {
      map['carbs_per100g'] = Variable<double>(carbsPer100g.value);
    }
    if (fatPer100g.present) {
      map['fat_per100g'] = Variable<double>(fatPer100g.value);
    }
    if (fiberPer100g.present) {
      map['fiber_per100g'] = Variable<double>(fiberPer100g.value);
    }
    if (sugarPer100g.present) {
      map['sugar_per100g'] = Variable<double>(sugarPer100g.value);
    }
    if (satFatPer100g.present) {
      map['sat_fat_per100g'] = Variable<double>(satFatPer100g.value);
    }
    if (sodiumMgPer100g.present) {
      map['sodium_mg_per100g'] = Variable<double>(sodiumMgPer100g.value);
    }
    if (potassiumMgPer100g.present) {
      map['potassium_mg_per100g'] = Variable<double>(potassiumMgPer100g.value);
    }
    if (magnesiumMgPer100g.present) {
      map['magnesium_mg_per100g'] = Variable<double>(magnesiumMgPer100g.value);
    }
    if (calciumMgPer100g.present) {
      map['calcium_mg_per100g'] = Variable<double>(calciumMgPer100g.value);
    }
    if (ironMgPer100g.present) {
      map['iron_mg_per100g'] = Variable<double>(ironMgPer100g.value);
    }
    if (zincMgPer100g.present) {
      map['zinc_mg_per100g'] = Variable<double>(zincMgPer100g.value);
    }
    if (vitAMcgPer100g.present) {
      map['vit_a_mcg_per100g'] = Variable<double>(vitAMcgPer100g.value);
    }
    if (vitCMgPer100g.present) {
      map['vit_c_mg_per100g'] = Variable<double>(vitCMgPer100g.value);
    }
    if (vitDMcgPer100g.present) {
      map['vit_d_mcg_per100g'] = Variable<double>(vitDMcgPer100g.value);
    }
    if (vitB12McgPer100g.present) {
      map['vit_b12_mcg_per100g'] = Variable<double>(vitB12McgPer100g.value);
    }
    if (isCustom.present) {
      map['is_custom'] = Variable<bool>(isCustom.value);
    }
    if (isRecipe.present) {
      map['is_recipe'] = Variable<bool>(isRecipe.value);
    }
    if (recipeIngredientsJson.present) {
      map['recipe_ingredients_json'] =
          Variable<String>(recipeIngredientsJson.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (useCount.present) {
      map['use_count'] = Variable<int>(useCount.value);
    }
    if (lastUsedAt.present) {
      map['last_used_at'] = Variable<DateTime>(lastUsedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoodItemsCompanion(')
          ..write('id: $id, ')
          ..write('externalId: $externalId, ')
          ..write('barcode: $barcode, ')
          ..write('name: $name, ')
          ..write('brand: $brand, ')
          ..write('category: $category, ')
          ..write('defaultServingG: $defaultServingG, ')
          ..write('servingLabel: $servingLabel, ')
          ..write('kcalPer100g: $kcalPer100g, ')
          ..write('proteinPer100g: $proteinPer100g, ')
          ..write('carbsPer100g: $carbsPer100g, ')
          ..write('fatPer100g: $fatPer100g, ')
          ..write('fiberPer100g: $fiberPer100g, ')
          ..write('sugarPer100g: $sugarPer100g, ')
          ..write('satFatPer100g: $satFatPer100g, ')
          ..write('sodiumMgPer100g: $sodiumMgPer100g, ')
          ..write('potassiumMgPer100g: $potassiumMgPer100g, ')
          ..write('magnesiumMgPer100g: $magnesiumMgPer100g, ')
          ..write('calciumMgPer100g: $calciumMgPer100g, ')
          ..write('ironMgPer100g: $ironMgPer100g, ')
          ..write('zincMgPer100g: $zincMgPer100g, ')
          ..write('vitAMcgPer100g: $vitAMcgPer100g, ')
          ..write('vitCMgPer100g: $vitCMgPer100g, ')
          ..write('vitDMcgPer100g: $vitDMcgPer100g, ')
          ..write('vitB12McgPer100g: $vitB12McgPer100g, ')
          ..write('isCustom: $isCustom, ')
          ..write('isRecipe: $isRecipe, ')
          ..write('recipeIngredientsJson: $recipeIngredientsJson, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('useCount: $useCount, ')
          ..write('lastUsedAt: $lastUsedAt')
          ..write(')'))
        .toString();
  }
}

class $FoodLogsTable extends FoodLogs with TableInfo<$FoodLogsTable, FoodLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoodLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _dateKeyMeta =
      const VerificationMeta('dateKey');
  @override
  late final GeneratedColumn<String> dateKey = GeneratedColumn<String>(
      'date_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _hourSlotMeta =
      const VerificationMeta('hourSlot');
  @override
  late final GeneratedColumn<int> hourSlot = GeneratedColumn<int>(
      'hour_slot', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _mealLabelMeta =
      const VerificationMeta('mealLabel');
  @override
  late final GeneratedColumn<String> mealLabel = GeneratedColumn<String>(
      'meal_label', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('Meal'));
  static const VerificationMeta _foodItemIdMeta =
      const VerificationMeta('foodItemId');
  @override
  late final GeneratedColumn<int> foodItemId = GeneratedColumn<int>(
      'food_item_id', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES food_items (id) ON DELETE SET NULL'));
  static const VerificationMeta _foodNameSnapshotMeta =
      const VerificationMeta('foodNameSnapshot');
  @override
  late final GeneratedColumn<String> foodNameSnapshot = GeneratedColumn<String>(
      'food_name_snapshot', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _quantityGMeta =
      const VerificationMeta('quantityG');
  @override
  late final GeneratedColumn<double> quantityG = GeneratedColumn<double>(
      'quantity_g', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _caloriesMeta =
      const VerificationMeta('calories');
  @override
  late final GeneratedColumn<double> calories = GeneratedColumn<double>(
      'calories', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _proteinGMeta =
      const VerificationMeta('proteinG');
  @override
  late final GeneratedColumn<double> proteinG = GeneratedColumn<double>(
      'protein_g', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _carbsGMeta = const VerificationMeta('carbsG');
  @override
  late final GeneratedColumn<double> carbsG = GeneratedColumn<double>(
      'carbs_g', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _fatGMeta = const VerificationMeta('fatG');
  @override
  late final GeneratedColumn<double> fatG = GeneratedColumn<double>(
      'fat_g', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _fiberGMeta = const VerificationMeta('fiberG');
  @override
  late final GeneratedColumn<double> fiberG = GeneratedColumn<double>(
      'fiber_g', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _microsJsonMeta =
      const VerificationMeta('microsJson');
  @override
  late final GeneratedColumn<String> microsJson = GeneratedColumn<String>(
      'micros_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('{}'));
  static const VerificationMeta _loggedAtMeta =
      const VerificationMeta('loggedAt');
  @override
  late final GeneratedColumn<DateTime> loggedAt = GeneratedColumn<DateTime>(
      'logged_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        dateKey,
        hourSlot,
        mealLabel,
        foodItemId,
        foodNameSnapshot,
        quantityG,
        calories,
        proteinG,
        carbsG,
        fatG,
        fiberG,
        microsJson,
        loggedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'food_logs';
  @override
  VerificationContext validateIntegrity(Insertable<FoodLog> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date_key')) {
      context.handle(_dateKeyMeta,
          dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta));
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    if (data.containsKey('hour_slot')) {
      context.handle(_hourSlotMeta,
          hourSlot.isAcceptableOrUnknown(data['hour_slot']!, _hourSlotMeta));
    } else if (isInserting) {
      context.missing(_hourSlotMeta);
    }
    if (data.containsKey('meal_label')) {
      context.handle(_mealLabelMeta,
          mealLabel.isAcceptableOrUnknown(data['meal_label']!, _mealLabelMeta));
    }
    if (data.containsKey('food_item_id')) {
      context.handle(
          _foodItemIdMeta,
          foodItemId.isAcceptableOrUnknown(
              data['food_item_id']!, _foodItemIdMeta));
    }
    if (data.containsKey('food_name_snapshot')) {
      context.handle(
          _foodNameSnapshotMeta,
          foodNameSnapshot.isAcceptableOrUnknown(
              data['food_name_snapshot']!, _foodNameSnapshotMeta));
    } else if (isInserting) {
      context.missing(_foodNameSnapshotMeta);
    }
    if (data.containsKey('quantity_g')) {
      context.handle(_quantityGMeta,
          quantityG.isAcceptableOrUnknown(data['quantity_g']!, _quantityGMeta));
    } else if (isInserting) {
      context.missing(_quantityGMeta);
    }
    if (data.containsKey('calories')) {
      context.handle(_caloriesMeta,
          calories.isAcceptableOrUnknown(data['calories']!, _caloriesMeta));
    } else if (isInserting) {
      context.missing(_caloriesMeta);
    }
    if (data.containsKey('protein_g')) {
      context.handle(_proteinGMeta,
          proteinG.isAcceptableOrUnknown(data['protein_g']!, _proteinGMeta));
    } else if (isInserting) {
      context.missing(_proteinGMeta);
    }
    if (data.containsKey('carbs_g')) {
      context.handle(_carbsGMeta,
          carbsG.isAcceptableOrUnknown(data['carbs_g']!, _carbsGMeta));
    } else if (isInserting) {
      context.missing(_carbsGMeta);
    }
    if (data.containsKey('fat_g')) {
      context.handle(
          _fatGMeta, fatG.isAcceptableOrUnknown(data['fat_g']!, _fatGMeta));
    } else if (isInserting) {
      context.missing(_fatGMeta);
    }
    if (data.containsKey('fiber_g')) {
      context.handle(_fiberGMeta,
          fiberG.isAcceptableOrUnknown(data['fiber_g']!, _fiberGMeta));
    }
    if (data.containsKey('micros_json')) {
      context.handle(
          _microsJsonMeta,
          microsJson.isAcceptableOrUnknown(
              data['micros_json']!, _microsJsonMeta));
    }
    if (data.containsKey('logged_at')) {
      context.handle(_loggedAtMeta,
          loggedAt.isAcceptableOrUnknown(data['logged_at']!, _loggedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FoodLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FoodLog(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      dateKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date_key'])!,
      hourSlot: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}hour_slot'])!,
      mealLabel: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}meal_label'])!,
      foodItemId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}food_item_id']),
      foodNameSnapshot: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}food_name_snapshot'])!,
      quantityG: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}quantity_g'])!,
      calories: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}calories'])!,
      proteinG: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}protein_g'])!,
      carbsG: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}carbs_g'])!,
      fatG: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}fat_g'])!,
      fiberG: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}fiber_g'])!,
      microsJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}micros_json'])!,
      loggedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}logged_at'])!,
    );
  }

  @override
  $FoodLogsTable createAlias(String alias) {
    return $FoodLogsTable(attachedDatabase, alias);
  }
}

class FoodLog extends DataClass implements Insertable<FoodLog> {
  final int id;

  /// Calendar date identifier (`'YYYY-MM-DD'`).
  final String dateKey;

  /// Hour of day (`0–23`) on the 24-hour food timeline.
  final int hourSlot;
  final String mealLabel;

  /// Nullable reference to [FoodItems] so quick-add calorie/macro entries work standalone.
  final int? foodItemId;
  final String foodNameSnapshot;
  final double quantityG;
  final double calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double fiberG;

  /// JSON object storing scaled micronutrient values for the logged serving.
  final String microsJson;
  final DateTime loggedAt;
  const FoodLog(
      {required this.id,
      required this.dateKey,
      required this.hourSlot,
      required this.mealLabel,
      this.foodItemId,
      required this.foodNameSnapshot,
      required this.quantityG,
      required this.calories,
      required this.proteinG,
      required this.carbsG,
      required this.fatG,
      required this.fiberG,
      required this.microsJson,
      required this.loggedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date_key'] = Variable<String>(dateKey);
    map['hour_slot'] = Variable<int>(hourSlot);
    map['meal_label'] = Variable<String>(mealLabel);
    if (!nullToAbsent || foodItemId != null) {
      map['food_item_id'] = Variable<int>(foodItemId);
    }
    map['food_name_snapshot'] = Variable<String>(foodNameSnapshot);
    map['quantity_g'] = Variable<double>(quantityG);
    map['calories'] = Variable<double>(calories);
    map['protein_g'] = Variable<double>(proteinG);
    map['carbs_g'] = Variable<double>(carbsG);
    map['fat_g'] = Variable<double>(fatG);
    map['fiber_g'] = Variable<double>(fiberG);
    map['micros_json'] = Variable<String>(microsJson);
    map['logged_at'] = Variable<DateTime>(loggedAt);
    return map;
  }

  FoodLogsCompanion toCompanion(bool nullToAbsent) {
    return FoodLogsCompanion(
      id: Value(id),
      dateKey: Value(dateKey),
      hourSlot: Value(hourSlot),
      mealLabel: Value(mealLabel),
      foodItemId: foodItemId == null && nullToAbsent
          ? const Value.absent()
          : Value(foodItemId),
      foodNameSnapshot: Value(foodNameSnapshot),
      quantityG: Value(quantityG),
      calories: Value(calories),
      proteinG: Value(proteinG),
      carbsG: Value(carbsG),
      fatG: Value(fatG),
      fiberG: Value(fiberG),
      microsJson: Value(microsJson),
      loggedAt: Value(loggedAt),
    );
  }

  factory FoodLog.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FoodLog(
      id: serializer.fromJson<int>(json['id']),
      dateKey: serializer.fromJson<String>(json['dateKey']),
      hourSlot: serializer.fromJson<int>(json['hourSlot']),
      mealLabel: serializer.fromJson<String>(json['mealLabel']),
      foodItemId: serializer.fromJson<int?>(json['foodItemId']),
      foodNameSnapshot: serializer.fromJson<String>(json['foodNameSnapshot']),
      quantityG: serializer.fromJson<double>(json['quantityG']),
      calories: serializer.fromJson<double>(json['calories']),
      proteinG: serializer.fromJson<double>(json['proteinG']),
      carbsG: serializer.fromJson<double>(json['carbsG']),
      fatG: serializer.fromJson<double>(json['fatG']),
      fiberG: serializer.fromJson<double>(json['fiberG']),
      microsJson: serializer.fromJson<String>(json['microsJson']),
      loggedAt: serializer.fromJson<DateTime>(json['loggedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'dateKey': serializer.toJson<String>(dateKey),
      'hourSlot': serializer.toJson<int>(hourSlot),
      'mealLabel': serializer.toJson<String>(mealLabel),
      'foodItemId': serializer.toJson<int?>(foodItemId),
      'foodNameSnapshot': serializer.toJson<String>(foodNameSnapshot),
      'quantityG': serializer.toJson<double>(quantityG),
      'calories': serializer.toJson<double>(calories),
      'proteinG': serializer.toJson<double>(proteinG),
      'carbsG': serializer.toJson<double>(carbsG),
      'fatG': serializer.toJson<double>(fatG),
      'fiberG': serializer.toJson<double>(fiberG),
      'microsJson': serializer.toJson<String>(microsJson),
      'loggedAt': serializer.toJson<DateTime>(loggedAt),
    };
  }

  FoodLog copyWith(
          {int? id,
          String? dateKey,
          int? hourSlot,
          String? mealLabel,
          Value<int?> foodItemId = const Value.absent(),
          String? foodNameSnapshot,
          double? quantityG,
          double? calories,
          double? proteinG,
          double? carbsG,
          double? fatG,
          double? fiberG,
          String? microsJson,
          DateTime? loggedAt}) =>
      FoodLog(
        id: id ?? this.id,
        dateKey: dateKey ?? this.dateKey,
        hourSlot: hourSlot ?? this.hourSlot,
        mealLabel: mealLabel ?? this.mealLabel,
        foodItemId: foodItemId.present ? foodItemId.value : this.foodItemId,
        foodNameSnapshot: foodNameSnapshot ?? this.foodNameSnapshot,
        quantityG: quantityG ?? this.quantityG,
        calories: calories ?? this.calories,
        proteinG: proteinG ?? this.proteinG,
        carbsG: carbsG ?? this.carbsG,
        fatG: fatG ?? this.fatG,
        fiberG: fiberG ?? this.fiberG,
        microsJson: microsJson ?? this.microsJson,
        loggedAt: loggedAt ?? this.loggedAt,
      );
  FoodLog copyWithCompanion(FoodLogsCompanion data) {
    return FoodLog(
      id: data.id.present ? data.id.value : this.id,
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      hourSlot: data.hourSlot.present ? data.hourSlot.value : this.hourSlot,
      mealLabel: data.mealLabel.present ? data.mealLabel.value : this.mealLabel,
      foodItemId:
          data.foodItemId.present ? data.foodItemId.value : this.foodItemId,
      foodNameSnapshot: data.foodNameSnapshot.present
          ? data.foodNameSnapshot.value
          : this.foodNameSnapshot,
      quantityG: data.quantityG.present ? data.quantityG.value : this.quantityG,
      calories: data.calories.present ? data.calories.value : this.calories,
      proteinG: data.proteinG.present ? data.proteinG.value : this.proteinG,
      carbsG: data.carbsG.present ? data.carbsG.value : this.carbsG,
      fatG: data.fatG.present ? data.fatG.value : this.fatG,
      fiberG: data.fiberG.present ? data.fiberG.value : this.fiberG,
      microsJson:
          data.microsJson.present ? data.microsJson.value : this.microsJson,
      loggedAt: data.loggedAt.present ? data.loggedAt.value : this.loggedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FoodLog(')
          ..write('id: $id, ')
          ..write('dateKey: $dateKey, ')
          ..write('hourSlot: $hourSlot, ')
          ..write('mealLabel: $mealLabel, ')
          ..write('foodItemId: $foodItemId, ')
          ..write('foodNameSnapshot: $foodNameSnapshot, ')
          ..write('quantityG: $quantityG, ')
          ..write('calories: $calories, ')
          ..write('proteinG: $proteinG, ')
          ..write('carbsG: $carbsG, ')
          ..write('fatG: $fatG, ')
          ..write('fiberG: $fiberG, ')
          ..write('microsJson: $microsJson, ')
          ..write('loggedAt: $loggedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      dateKey,
      hourSlot,
      mealLabel,
      foodItemId,
      foodNameSnapshot,
      quantityG,
      calories,
      proteinG,
      carbsG,
      fatG,
      fiberG,
      microsJson,
      loggedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FoodLog &&
          other.id == this.id &&
          other.dateKey == this.dateKey &&
          other.hourSlot == this.hourSlot &&
          other.mealLabel == this.mealLabel &&
          other.foodItemId == this.foodItemId &&
          other.foodNameSnapshot == this.foodNameSnapshot &&
          other.quantityG == this.quantityG &&
          other.calories == this.calories &&
          other.proteinG == this.proteinG &&
          other.carbsG == this.carbsG &&
          other.fatG == this.fatG &&
          other.fiberG == this.fiberG &&
          other.microsJson == this.microsJson &&
          other.loggedAt == this.loggedAt);
}

class FoodLogsCompanion extends UpdateCompanion<FoodLog> {
  final Value<int> id;
  final Value<String> dateKey;
  final Value<int> hourSlot;
  final Value<String> mealLabel;
  final Value<int?> foodItemId;
  final Value<String> foodNameSnapshot;
  final Value<double> quantityG;
  final Value<double> calories;
  final Value<double> proteinG;
  final Value<double> carbsG;
  final Value<double> fatG;
  final Value<double> fiberG;
  final Value<String> microsJson;
  final Value<DateTime> loggedAt;
  const FoodLogsCompanion({
    this.id = const Value.absent(),
    this.dateKey = const Value.absent(),
    this.hourSlot = const Value.absent(),
    this.mealLabel = const Value.absent(),
    this.foodItemId = const Value.absent(),
    this.foodNameSnapshot = const Value.absent(),
    this.quantityG = const Value.absent(),
    this.calories = const Value.absent(),
    this.proteinG = const Value.absent(),
    this.carbsG = const Value.absent(),
    this.fatG = const Value.absent(),
    this.fiberG = const Value.absent(),
    this.microsJson = const Value.absent(),
    this.loggedAt = const Value.absent(),
  });
  FoodLogsCompanion.insert({
    this.id = const Value.absent(),
    required String dateKey,
    required int hourSlot,
    this.mealLabel = const Value.absent(),
    this.foodItemId = const Value.absent(),
    required String foodNameSnapshot,
    required double quantityG,
    required double calories,
    required double proteinG,
    required double carbsG,
    required double fatG,
    this.fiberG = const Value.absent(),
    this.microsJson = const Value.absent(),
    this.loggedAt = const Value.absent(),
  })  : dateKey = Value(dateKey),
        hourSlot = Value(hourSlot),
        foodNameSnapshot = Value(foodNameSnapshot),
        quantityG = Value(quantityG),
        calories = Value(calories),
        proteinG = Value(proteinG),
        carbsG = Value(carbsG),
        fatG = Value(fatG);
  static Insertable<FoodLog> custom({
    Expression<int>? id,
    Expression<String>? dateKey,
    Expression<int>? hourSlot,
    Expression<String>? mealLabel,
    Expression<int>? foodItemId,
    Expression<String>? foodNameSnapshot,
    Expression<double>? quantityG,
    Expression<double>? calories,
    Expression<double>? proteinG,
    Expression<double>? carbsG,
    Expression<double>? fatG,
    Expression<double>? fiberG,
    Expression<String>? microsJson,
    Expression<DateTime>? loggedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dateKey != null) 'date_key': dateKey,
      if (hourSlot != null) 'hour_slot': hourSlot,
      if (mealLabel != null) 'meal_label': mealLabel,
      if (foodItemId != null) 'food_item_id': foodItemId,
      if (foodNameSnapshot != null) 'food_name_snapshot': foodNameSnapshot,
      if (quantityG != null) 'quantity_g': quantityG,
      if (calories != null) 'calories': calories,
      if (proteinG != null) 'protein_g': proteinG,
      if (carbsG != null) 'carbs_g': carbsG,
      if (fatG != null) 'fat_g': fatG,
      if (fiberG != null) 'fiber_g': fiberG,
      if (microsJson != null) 'micros_json': microsJson,
      if (loggedAt != null) 'logged_at': loggedAt,
    });
  }

  FoodLogsCompanion copyWith(
      {Value<int>? id,
      Value<String>? dateKey,
      Value<int>? hourSlot,
      Value<String>? mealLabel,
      Value<int?>? foodItemId,
      Value<String>? foodNameSnapshot,
      Value<double>? quantityG,
      Value<double>? calories,
      Value<double>? proteinG,
      Value<double>? carbsG,
      Value<double>? fatG,
      Value<double>? fiberG,
      Value<String>? microsJson,
      Value<DateTime>? loggedAt}) {
    return FoodLogsCompanion(
      id: id ?? this.id,
      dateKey: dateKey ?? this.dateKey,
      hourSlot: hourSlot ?? this.hourSlot,
      mealLabel: mealLabel ?? this.mealLabel,
      foodItemId: foodItemId ?? this.foodItemId,
      foodNameSnapshot: foodNameSnapshot ?? this.foodNameSnapshot,
      quantityG: quantityG ?? this.quantityG,
      calories: calories ?? this.calories,
      proteinG: proteinG ?? this.proteinG,
      carbsG: carbsG ?? this.carbsG,
      fatG: fatG ?? this.fatG,
      fiberG: fiberG ?? this.fiberG,
      microsJson: microsJson ?? this.microsJson,
      loggedAt: loggedAt ?? this.loggedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dateKey.present) {
      map['date_key'] = Variable<String>(dateKey.value);
    }
    if (hourSlot.present) {
      map['hour_slot'] = Variable<int>(hourSlot.value);
    }
    if (mealLabel.present) {
      map['meal_label'] = Variable<String>(mealLabel.value);
    }
    if (foodItemId.present) {
      map['food_item_id'] = Variable<int>(foodItemId.value);
    }
    if (foodNameSnapshot.present) {
      map['food_name_snapshot'] = Variable<String>(foodNameSnapshot.value);
    }
    if (quantityG.present) {
      map['quantity_g'] = Variable<double>(quantityG.value);
    }
    if (calories.present) {
      map['calories'] = Variable<double>(calories.value);
    }
    if (proteinG.present) {
      map['protein_g'] = Variable<double>(proteinG.value);
    }
    if (carbsG.present) {
      map['carbs_g'] = Variable<double>(carbsG.value);
    }
    if (fatG.present) {
      map['fat_g'] = Variable<double>(fatG.value);
    }
    if (fiberG.present) {
      map['fiber_g'] = Variable<double>(fiberG.value);
    }
    if (microsJson.present) {
      map['micros_json'] = Variable<String>(microsJson.value);
    }
    if (loggedAt.present) {
      map['logged_at'] = Variable<DateTime>(loggedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoodLogsCompanion(')
          ..write('id: $id, ')
          ..write('dateKey: $dateKey, ')
          ..write('hourSlot: $hourSlot, ')
          ..write('mealLabel: $mealLabel, ')
          ..write('foodItemId: $foodItemId, ')
          ..write('foodNameSnapshot: $foodNameSnapshot, ')
          ..write('quantityG: $quantityG, ')
          ..write('calories: $calories, ')
          ..write('proteinG: $proteinG, ')
          ..write('carbsG: $carbsG, ')
          ..write('fatG: $fatG, ')
          ..write('fiberG: $fiberG, ')
          ..write('microsJson: $microsJson, ')
          ..write('loggedAt: $loggedAt')
          ..write(')'))
        .toString();
  }
}

class $StepLogsTable extends StepLogs with TableInfo<$StepLogsTable, StepLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StepLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _dateKeyMeta =
      const VerificationMeta('dateKey');
  @override
  late final GeneratedColumn<String> dateKey = GeneratedColumn<String>(
      'date_key', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _sensorStepsMeta =
      const VerificationMeta('sensorSteps');
  @override
  late final GeneratedColumn<int> sensorSteps = GeneratedColumn<int>(
      'sensor_steps', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _manualStepsMeta =
      const VerificationMeta('manualSteps');
  @override
  late final GeneratedColumn<int> manualSteps = GeneratedColumn<int>(
      'manual_steps', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _lastHardwareBootReadingMeta =
      const VerificationMeta('lastHardwareBootReading');
  @override
  late final GeneratedColumn<int> lastHardwareBootReading =
      GeneratedColumn<int>('last_hardware_boot_reading', aliasedName, false,
          type: DriftSqlType.int,
          requiredDuringInsert: false,
          defaultValue: const Constant(0));
  static const VerificationMeta _distanceKmMeta =
      const VerificationMeta('distanceKm');
  @override
  late final GeneratedColumn<double> distanceKm = GeneratedColumn<double>(
      'distance_km', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _activeMinutesMeta =
      const VerificationMeta('activeMinutes');
  @override
  late final GeneratedColumn<int> activeMinutes = GeneratedColumn<int>(
      'active_minutes', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _estimatedBurnKcalMeta =
      const VerificationMeta('estimatedBurnKcal');
  @override
  late final GeneratedColumn<double> estimatedBurnKcal =
      GeneratedColumn<double>('estimated_burn_kcal', aliasedName, false,
          type: DriftSqlType.double,
          requiredDuringInsert: false,
          defaultValue: const Constant(0.0));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        dateKey,
        sensorSteps,
        manualSteps,
        lastHardwareBootReading,
        distanceKm,
        activeMinutes,
        estimatedBurnKcal
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'step_logs';
  @override
  VerificationContext validateIntegrity(Insertable<StepLog> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date_key')) {
      context.handle(_dateKeyMeta,
          dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta));
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    if (data.containsKey('sensor_steps')) {
      context.handle(
          _sensorStepsMeta,
          sensorSteps.isAcceptableOrUnknown(
              data['sensor_steps']!, _sensorStepsMeta));
    }
    if (data.containsKey('manual_steps')) {
      context.handle(
          _manualStepsMeta,
          manualSteps.isAcceptableOrUnknown(
              data['manual_steps']!, _manualStepsMeta));
    }
    if (data.containsKey('last_hardware_boot_reading')) {
      context.handle(
          _lastHardwareBootReadingMeta,
          lastHardwareBootReading.isAcceptableOrUnknown(
              data['last_hardware_boot_reading']!,
              _lastHardwareBootReadingMeta));
    }
    if (data.containsKey('distance_km')) {
      context.handle(
          _distanceKmMeta,
          distanceKm.isAcceptableOrUnknown(
              data['distance_km']!, _distanceKmMeta));
    }
    if (data.containsKey('active_minutes')) {
      context.handle(
          _activeMinutesMeta,
          activeMinutes.isAcceptableOrUnknown(
              data['active_minutes']!, _activeMinutesMeta));
    }
    if (data.containsKey('estimated_burn_kcal')) {
      context.handle(
          _estimatedBurnKcalMeta,
          estimatedBurnKcal.isAcceptableOrUnknown(
              data['estimated_burn_kcal']!, _estimatedBurnKcalMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StepLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StepLog(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      dateKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date_key'])!,
      sensorSteps: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sensor_steps'])!,
      manualSteps: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}manual_steps'])!,
      lastHardwareBootReading: attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}last_hardware_boot_reading'])!,
      distanceKm: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}distance_km'])!,
      activeMinutes: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}active_minutes'])!,
      estimatedBurnKcal: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}estimated_burn_kcal'])!,
    );
  }

  @override
  $StepLogsTable createAlias(String alias) {
    return $StepLogsTable(attachedDatabase, alias);
  }
}

class StepLog extends DataClass implements Insertable<StepLog> {
  final int id;

  /// Calendar date identifier (`'YYYY-MM-DD'`), unique per day.
  final String dateKey;
  final int sensorSteps;
  final int manualSteps;
  final int lastHardwareBootReading;
  final double distanceKm;
  final int activeMinutes;
  final double estimatedBurnKcal;
  const StepLog(
      {required this.id,
      required this.dateKey,
      required this.sensorSteps,
      required this.manualSteps,
      required this.lastHardwareBootReading,
      required this.distanceKm,
      required this.activeMinutes,
      required this.estimatedBurnKcal});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date_key'] = Variable<String>(dateKey);
    map['sensor_steps'] = Variable<int>(sensorSteps);
    map['manual_steps'] = Variable<int>(manualSteps);
    map['last_hardware_boot_reading'] = Variable<int>(lastHardwareBootReading);
    map['distance_km'] = Variable<double>(distanceKm);
    map['active_minutes'] = Variable<int>(activeMinutes);
    map['estimated_burn_kcal'] = Variable<double>(estimatedBurnKcal);
    return map;
  }

  StepLogsCompanion toCompanion(bool nullToAbsent) {
    return StepLogsCompanion(
      id: Value(id),
      dateKey: Value(dateKey),
      sensorSteps: Value(sensorSteps),
      manualSteps: Value(manualSteps),
      lastHardwareBootReading: Value(lastHardwareBootReading),
      distanceKm: Value(distanceKm),
      activeMinutes: Value(activeMinutes),
      estimatedBurnKcal: Value(estimatedBurnKcal),
    );
  }

  factory StepLog.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StepLog(
      id: serializer.fromJson<int>(json['id']),
      dateKey: serializer.fromJson<String>(json['dateKey']),
      sensorSteps: serializer.fromJson<int>(json['sensorSteps']),
      manualSteps: serializer.fromJson<int>(json['manualSteps']),
      lastHardwareBootReading:
          serializer.fromJson<int>(json['lastHardwareBootReading']),
      distanceKm: serializer.fromJson<double>(json['distanceKm']),
      activeMinutes: serializer.fromJson<int>(json['activeMinutes']),
      estimatedBurnKcal: serializer.fromJson<double>(json['estimatedBurnKcal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'dateKey': serializer.toJson<String>(dateKey),
      'sensorSteps': serializer.toJson<int>(sensorSteps),
      'manualSteps': serializer.toJson<int>(manualSteps),
      'lastHardwareBootReading':
          serializer.toJson<int>(lastHardwareBootReading),
      'distanceKm': serializer.toJson<double>(distanceKm),
      'activeMinutes': serializer.toJson<int>(activeMinutes),
      'estimatedBurnKcal': serializer.toJson<double>(estimatedBurnKcal),
    };
  }

  StepLog copyWith(
          {int? id,
          String? dateKey,
          int? sensorSteps,
          int? manualSteps,
          int? lastHardwareBootReading,
          double? distanceKm,
          int? activeMinutes,
          double? estimatedBurnKcal}) =>
      StepLog(
        id: id ?? this.id,
        dateKey: dateKey ?? this.dateKey,
        sensorSteps: sensorSteps ?? this.sensorSteps,
        manualSteps: manualSteps ?? this.manualSteps,
        lastHardwareBootReading:
            lastHardwareBootReading ?? this.lastHardwareBootReading,
        distanceKm: distanceKm ?? this.distanceKm,
        activeMinutes: activeMinutes ?? this.activeMinutes,
        estimatedBurnKcal: estimatedBurnKcal ?? this.estimatedBurnKcal,
      );
  StepLog copyWithCompanion(StepLogsCompanion data) {
    return StepLog(
      id: data.id.present ? data.id.value : this.id,
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      sensorSteps:
          data.sensorSteps.present ? data.sensorSteps.value : this.sensorSteps,
      manualSteps:
          data.manualSteps.present ? data.manualSteps.value : this.manualSteps,
      lastHardwareBootReading: data.lastHardwareBootReading.present
          ? data.lastHardwareBootReading.value
          : this.lastHardwareBootReading,
      distanceKm:
          data.distanceKm.present ? data.distanceKm.value : this.distanceKm,
      activeMinutes: data.activeMinutes.present
          ? data.activeMinutes.value
          : this.activeMinutes,
      estimatedBurnKcal: data.estimatedBurnKcal.present
          ? data.estimatedBurnKcal.value
          : this.estimatedBurnKcal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StepLog(')
          ..write('id: $id, ')
          ..write('dateKey: $dateKey, ')
          ..write('sensorSteps: $sensorSteps, ')
          ..write('manualSteps: $manualSteps, ')
          ..write('lastHardwareBootReading: $lastHardwareBootReading, ')
          ..write('distanceKm: $distanceKm, ')
          ..write('activeMinutes: $activeMinutes, ')
          ..write('estimatedBurnKcal: $estimatedBurnKcal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, dateKey, sensorSteps, manualSteps,
      lastHardwareBootReading, distanceKm, activeMinutes, estimatedBurnKcal);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StepLog &&
          other.id == this.id &&
          other.dateKey == this.dateKey &&
          other.sensorSteps == this.sensorSteps &&
          other.manualSteps == this.manualSteps &&
          other.lastHardwareBootReading == this.lastHardwareBootReading &&
          other.distanceKm == this.distanceKm &&
          other.activeMinutes == this.activeMinutes &&
          other.estimatedBurnKcal == this.estimatedBurnKcal);
}

class StepLogsCompanion extends UpdateCompanion<StepLog> {
  final Value<int> id;
  final Value<String> dateKey;
  final Value<int> sensorSteps;
  final Value<int> manualSteps;
  final Value<int> lastHardwareBootReading;
  final Value<double> distanceKm;
  final Value<int> activeMinutes;
  final Value<double> estimatedBurnKcal;
  const StepLogsCompanion({
    this.id = const Value.absent(),
    this.dateKey = const Value.absent(),
    this.sensorSteps = const Value.absent(),
    this.manualSteps = const Value.absent(),
    this.lastHardwareBootReading = const Value.absent(),
    this.distanceKm = const Value.absent(),
    this.activeMinutes = const Value.absent(),
    this.estimatedBurnKcal = const Value.absent(),
  });
  StepLogsCompanion.insert({
    this.id = const Value.absent(),
    required String dateKey,
    this.sensorSteps = const Value.absent(),
    this.manualSteps = const Value.absent(),
    this.lastHardwareBootReading = const Value.absent(),
    this.distanceKm = const Value.absent(),
    this.activeMinutes = const Value.absent(),
    this.estimatedBurnKcal = const Value.absent(),
  }) : dateKey = Value(dateKey);
  static Insertable<StepLog> custom({
    Expression<int>? id,
    Expression<String>? dateKey,
    Expression<int>? sensorSteps,
    Expression<int>? manualSteps,
    Expression<int>? lastHardwareBootReading,
    Expression<double>? distanceKm,
    Expression<int>? activeMinutes,
    Expression<double>? estimatedBurnKcal,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dateKey != null) 'date_key': dateKey,
      if (sensorSteps != null) 'sensor_steps': sensorSteps,
      if (manualSteps != null) 'manual_steps': manualSteps,
      if (lastHardwareBootReading != null)
        'last_hardware_boot_reading': lastHardwareBootReading,
      if (distanceKm != null) 'distance_km': distanceKm,
      if (activeMinutes != null) 'active_minutes': activeMinutes,
      if (estimatedBurnKcal != null) 'estimated_burn_kcal': estimatedBurnKcal,
    });
  }

  StepLogsCompanion copyWith(
      {Value<int>? id,
      Value<String>? dateKey,
      Value<int>? sensorSteps,
      Value<int>? manualSteps,
      Value<int>? lastHardwareBootReading,
      Value<double>? distanceKm,
      Value<int>? activeMinutes,
      Value<double>? estimatedBurnKcal}) {
    return StepLogsCompanion(
      id: id ?? this.id,
      dateKey: dateKey ?? this.dateKey,
      sensorSteps: sensorSteps ?? this.sensorSteps,
      manualSteps: manualSteps ?? this.manualSteps,
      lastHardwareBootReading:
          lastHardwareBootReading ?? this.lastHardwareBootReading,
      distanceKm: distanceKm ?? this.distanceKm,
      activeMinutes: activeMinutes ?? this.activeMinutes,
      estimatedBurnKcal: estimatedBurnKcal ?? this.estimatedBurnKcal,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dateKey.present) {
      map['date_key'] = Variable<String>(dateKey.value);
    }
    if (sensorSteps.present) {
      map['sensor_steps'] = Variable<int>(sensorSteps.value);
    }
    if (manualSteps.present) {
      map['manual_steps'] = Variable<int>(manualSteps.value);
    }
    if (lastHardwareBootReading.present) {
      map['last_hardware_boot_reading'] =
          Variable<int>(lastHardwareBootReading.value);
    }
    if (distanceKm.present) {
      map['distance_km'] = Variable<double>(distanceKm.value);
    }
    if (activeMinutes.present) {
      map['active_minutes'] = Variable<int>(activeMinutes.value);
    }
    if (estimatedBurnKcal.present) {
      map['estimated_burn_kcal'] = Variable<double>(estimatedBurnKcal.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StepLogsCompanion(')
          ..write('id: $id, ')
          ..write('dateKey: $dateKey, ')
          ..write('sensorSteps: $sensorSteps, ')
          ..write('manualSteps: $manualSteps, ')
          ..write('lastHardwareBootReading: $lastHardwareBootReading, ')
          ..write('distanceKm: $distanceKm, ')
          ..write('activeMinutes: $activeMinutes, ')
          ..write('estimatedBurnKcal: $estimatedBurnKcal')
          ..write(')'))
        .toString();
  }
}

class $WaterLogsTable extends WaterLogs
    with TableInfo<$WaterLogsTable, WaterLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WaterLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _dateKeyMeta =
      const VerificationMeta('dateKey');
  @override
  late final GeneratedColumn<String> dateKey = GeneratedColumn<String>(
      'date_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _volumeMlMeta =
      const VerificationMeta('volumeMl');
  @override
  late final GeneratedColumn<int> volumeMl = GeneratedColumn<int>(
      'volume_ml', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _beverageTypeMeta =
      const VerificationMeta('beverageType');
  @override
  late final GeneratedColumn<String> beverageType = GeneratedColumn<String>(
      'beverage_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('water'));
  static const VerificationMeta _effectiveHydrationMlMeta =
      const VerificationMeta('effectiveHydrationMl');
  @override
  late final GeneratedColumn<int> effectiveHydrationMl = GeneratedColumn<int>(
      'effective_hydration_ml', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _loggedAtMeta =
      const VerificationMeta('loggedAt');
  @override
  late final GeneratedColumn<DateTime> loggedAt = GeneratedColumn<DateTime>(
      'logged_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, dateKey, volumeMl, beverageType, effectiveHydrationMl, loggedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'water_logs';
  @override
  VerificationContext validateIntegrity(Insertable<WaterLog> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date_key')) {
      context.handle(_dateKeyMeta,
          dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta));
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    if (data.containsKey('volume_ml')) {
      context.handle(_volumeMlMeta,
          volumeMl.isAcceptableOrUnknown(data['volume_ml']!, _volumeMlMeta));
    } else if (isInserting) {
      context.missing(_volumeMlMeta);
    }
    if (data.containsKey('beverage_type')) {
      context.handle(
          _beverageTypeMeta,
          beverageType.isAcceptableOrUnknown(
              data['beverage_type']!, _beverageTypeMeta));
    }
    if (data.containsKey('effective_hydration_ml')) {
      context.handle(
          _effectiveHydrationMlMeta,
          effectiveHydrationMl.isAcceptableOrUnknown(
              data['effective_hydration_ml']!, _effectiveHydrationMlMeta));
    } else if (isInserting) {
      context.missing(_effectiveHydrationMlMeta);
    }
    if (data.containsKey('logged_at')) {
      context.handle(_loggedAtMeta,
          loggedAt.isAcceptableOrUnknown(data['logged_at']!, _loggedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WaterLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WaterLog(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      dateKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date_key'])!,
      volumeMl: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}volume_ml'])!,
      beverageType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}beverage_type'])!,
      effectiveHydrationMl: attachedDatabase.typeMapping.read(
          DriftSqlType.int, data['${effectivePrefix}effective_hydration_ml'])!,
      loggedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}logged_at'])!,
    );
  }

  @override
  $WaterLogsTable createAlias(String alias) {
    return $WaterLogsTable(attachedDatabase, alias);
  }
}

class WaterLog extends DataClass implements Insertable<WaterLog> {
  final int id;

  /// Calendar date identifier (`'YYYY-MM-DD'`).
  final String dateKey;
  final int volumeMl;

  /// Beverage classification (`'water'` | `'electrolytes'` | `'tea'` | `'coffee'`).
  final String beverageType;

  /// Hydration volume adjusted by beverage retention factor.
  final int effectiveHydrationMl;
  final DateTime loggedAt;
  const WaterLog(
      {required this.id,
      required this.dateKey,
      required this.volumeMl,
      required this.beverageType,
      required this.effectiveHydrationMl,
      required this.loggedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date_key'] = Variable<String>(dateKey);
    map['volume_ml'] = Variable<int>(volumeMl);
    map['beverage_type'] = Variable<String>(beverageType);
    map['effective_hydration_ml'] = Variable<int>(effectiveHydrationMl);
    map['logged_at'] = Variable<DateTime>(loggedAt);
    return map;
  }

  WaterLogsCompanion toCompanion(bool nullToAbsent) {
    return WaterLogsCompanion(
      id: Value(id),
      dateKey: Value(dateKey),
      volumeMl: Value(volumeMl),
      beverageType: Value(beverageType),
      effectiveHydrationMl: Value(effectiveHydrationMl),
      loggedAt: Value(loggedAt),
    );
  }

  factory WaterLog.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WaterLog(
      id: serializer.fromJson<int>(json['id']),
      dateKey: serializer.fromJson<String>(json['dateKey']),
      volumeMl: serializer.fromJson<int>(json['volumeMl']),
      beverageType: serializer.fromJson<String>(json['beverageType']),
      effectiveHydrationMl:
          serializer.fromJson<int>(json['effectiveHydrationMl']),
      loggedAt: serializer.fromJson<DateTime>(json['loggedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'dateKey': serializer.toJson<String>(dateKey),
      'volumeMl': serializer.toJson<int>(volumeMl),
      'beverageType': serializer.toJson<String>(beverageType),
      'effectiveHydrationMl': serializer.toJson<int>(effectiveHydrationMl),
      'loggedAt': serializer.toJson<DateTime>(loggedAt),
    };
  }

  WaterLog copyWith(
          {int? id,
          String? dateKey,
          int? volumeMl,
          String? beverageType,
          int? effectiveHydrationMl,
          DateTime? loggedAt}) =>
      WaterLog(
        id: id ?? this.id,
        dateKey: dateKey ?? this.dateKey,
        volumeMl: volumeMl ?? this.volumeMl,
        beverageType: beverageType ?? this.beverageType,
        effectiveHydrationMl: effectiveHydrationMl ?? this.effectiveHydrationMl,
        loggedAt: loggedAt ?? this.loggedAt,
      );
  WaterLog copyWithCompanion(WaterLogsCompanion data) {
    return WaterLog(
      id: data.id.present ? data.id.value : this.id,
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      volumeMl: data.volumeMl.present ? data.volumeMl.value : this.volumeMl,
      beverageType: data.beverageType.present
          ? data.beverageType.value
          : this.beverageType,
      effectiveHydrationMl: data.effectiveHydrationMl.present
          ? data.effectiveHydrationMl.value
          : this.effectiveHydrationMl,
      loggedAt: data.loggedAt.present ? data.loggedAt.value : this.loggedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WaterLog(')
          ..write('id: $id, ')
          ..write('dateKey: $dateKey, ')
          ..write('volumeMl: $volumeMl, ')
          ..write('beverageType: $beverageType, ')
          ..write('effectiveHydrationMl: $effectiveHydrationMl, ')
          ..write('loggedAt: $loggedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, dateKey, volumeMl, beverageType, effectiveHydrationMl, loggedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WaterLog &&
          other.id == this.id &&
          other.dateKey == this.dateKey &&
          other.volumeMl == this.volumeMl &&
          other.beverageType == this.beverageType &&
          other.effectiveHydrationMl == this.effectiveHydrationMl &&
          other.loggedAt == this.loggedAt);
}

class WaterLogsCompanion extends UpdateCompanion<WaterLog> {
  final Value<int> id;
  final Value<String> dateKey;
  final Value<int> volumeMl;
  final Value<String> beverageType;
  final Value<int> effectiveHydrationMl;
  final Value<DateTime> loggedAt;
  const WaterLogsCompanion({
    this.id = const Value.absent(),
    this.dateKey = const Value.absent(),
    this.volumeMl = const Value.absent(),
    this.beverageType = const Value.absent(),
    this.effectiveHydrationMl = const Value.absent(),
    this.loggedAt = const Value.absent(),
  });
  WaterLogsCompanion.insert({
    this.id = const Value.absent(),
    required String dateKey,
    required int volumeMl,
    this.beverageType = const Value.absent(),
    required int effectiveHydrationMl,
    this.loggedAt = const Value.absent(),
  })  : dateKey = Value(dateKey),
        volumeMl = Value(volumeMl),
        effectiveHydrationMl = Value(effectiveHydrationMl);
  static Insertable<WaterLog> custom({
    Expression<int>? id,
    Expression<String>? dateKey,
    Expression<int>? volumeMl,
    Expression<String>? beverageType,
    Expression<int>? effectiveHydrationMl,
    Expression<DateTime>? loggedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dateKey != null) 'date_key': dateKey,
      if (volumeMl != null) 'volume_ml': volumeMl,
      if (beverageType != null) 'beverage_type': beverageType,
      if (effectiveHydrationMl != null)
        'effective_hydration_ml': effectiveHydrationMl,
      if (loggedAt != null) 'logged_at': loggedAt,
    });
  }

  WaterLogsCompanion copyWith(
      {Value<int>? id,
      Value<String>? dateKey,
      Value<int>? volumeMl,
      Value<String>? beverageType,
      Value<int>? effectiveHydrationMl,
      Value<DateTime>? loggedAt}) {
    return WaterLogsCompanion(
      id: id ?? this.id,
      dateKey: dateKey ?? this.dateKey,
      volumeMl: volumeMl ?? this.volumeMl,
      beverageType: beverageType ?? this.beverageType,
      effectiveHydrationMl: effectiveHydrationMl ?? this.effectiveHydrationMl,
      loggedAt: loggedAt ?? this.loggedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dateKey.present) {
      map['date_key'] = Variable<String>(dateKey.value);
    }
    if (volumeMl.present) {
      map['volume_ml'] = Variable<int>(volumeMl.value);
    }
    if (beverageType.present) {
      map['beverage_type'] = Variable<String>(beverageType.value);
    }
    if (effectiveHydrationMl.present) {
      map['effective_hydration_ml'] = Variable<int>(effectiveHydrationMl.value);
    }
    if (loggedAt.present) {
      map['logged_at'] = Variable<DateTime>(loggedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WaterLogsCompanion(')
          ..write('id: $id, ')
          ..write('dateKey: $dateKey, ')
          ..write('volumeMl: $volumeMl, ')
          ..write('beverageType: $beverageType, ')
          ..write('effectiveHydrationMl: $effectiveHydrationMl, ')
          ..write('loggedAt: $loggedAt')
          ..write(')'))
        .toString();
  }
}

class $FastingSessionsTable extends FastingSessions
    with TableInfo<$FastingSessionsTable, FastingSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FastingSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _protocolMeta =
      const VerificationMeta('protocol');
  @override
  late final GeneratedColumn<String> protocol = GeneratedColumn<String>(
      'protocol', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _targetHoursMeta =
      const VerificationMeta('targetHours');
  @override
  late final GeneratedColumn<int> targetHours = GeneratedColumn<int>(
      'target_hours', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _startedAtMeta =
      const VerificationMeta('startedAt');
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
      'started_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _endedAtMeta =
      const VerificationMeta('endedAt');
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
      'ended_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _isActiveMeta =
      const VerificationMeta('isActive');
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
      'is_active', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_active" IN (0, 1))'),
      defaultValue: const Constant(true));
  @override
  List<GeneratedColumn> get $columns =>
      [id, protocol, targetHours, startedAt, endedAt, isActive];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fasting_sessions';
  @override
  VerificationContext validateIntegrity(Insertable<FastingSession> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('protocol')) {
      context.handle(_protocolMeta,
          protocol.isAcceptableOrUnknown(data['protocol']!, _protocolMeta));
    } else if (isInserting) {
      context.missing(_protocolMeta);
    }
    if (data.containsKey('target_hours')) {
      context.handle(
          _targetHoursMeta,
          targetHours.isAcceptableOrUnknown(
              data['target_hours']!, _targetHoursMeta));
    } else if (isInserting) {
      context.missing(_targetHoursMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(_startedAtMeta,
          startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta));
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(_endedAtMeta,
          endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta));
    }
    if (data.containsKey('is_active')) {
      context.handle(_isActiveMeta,
          isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FastingSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FastingSession(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      protocol: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}protocol'])!,
      targetHours: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}target_hours'])!,
      startedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}started_at'])!,
      endedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}ended_at']),
      isActive: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_active'])!,
    );
  }

  @override
  $FastingSessionsTable createAlias(String alias) {
    return $FastingSessionsTable(attachedDatabase, alias);
  }
}

class FastingSession extends DataClass implements Insertable<FastingSession> {
  final int id;

  /// Protocol preset (`'14:10'` | `'16:8'` | `'18:6'` | `'20:4'` | `'OMAD'` | `'Custom'`).
  final String protocol;
  final int targetHours;
  final DateTime startedAt;
  final DateTime? endedAt;
  final bool isActive;
  const FastingSession(
      {required this.id,
      required this.protocol,
      required this.targetHours,
      required this.startedAt,
      this.endedAt,
      required this.isActive});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['protocol'] = Variable<String>(protocol);
    map['target_hours'] = Variable<int>(targetHours);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<DateTime>(endedAt);
    }
    map['is_active'] = Variable<bool>(isActive);
    return map;
  }

  FastingSessionsCompanion toCompanion(bool nullToAbsent) {
    return FastingSessionsCompanion(
      id: Value(id),
      protocol: Value(protocol),
      targetHours: Value(targetHours),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      isActive: Value(isActive),
    );
  }

  factory FastingSession.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FastingSession(
      id: serializer.fromJson<int>(json['id']),
      protocol: serializer.fromJson<String>(json['protocol']),
      targetHours: serializer.fromJson<int>(json['targetHours']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
      isActive: serializer.fromJson<bool>(json['isActive']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'protocol': serializer.toJson<String>(protocol),
      'targetHours': serializer.toJson<int>(targetHours),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
      'isActive': serializer.toJson<bool>(isActive),
    };
  }

  FastingSession copyWith(
          {int? id,
          String? protocol,
          int? targetHours,
          DateTime? startedAt,
          Value<DateTime?> endedAt = const Value.absent(),
          bool? isActive}) =>
      FastingSession(
        id: id ?? this.id,
        protocol: protocol ?? this.protocol,
        targetHours: targetHours ?? this.targetHours,
        startedAt: startedAt ?? this.startedAt,
        endedAt: endedAt.present ? endedAt.value : this.endedAt,
        isActive: isActive ?? this.isActive,
      );
  FastingSession copyWithCompanion(FastingSessionsCompanion data) {
    return FastingSession(
      id: data.id.present ? data.id.value : this.id,
      protocol: data.protocol.present ? data.protocol.value : this.protocol,
      targetHours:
          data.targetHours.present ? data.targetHours.value : this.targetHours,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FastingSession(')
          ..write('id: $id, ')
          ..write('protocol: $protocol, ')
          ..write('targetHours: $targetHours, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('isActive: $isActive')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, protocol, targetHours, startedAt, endedAt, isActive);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FastingSession &&
          other.id == this.id &&
          other.protocol == this.protocol &&
          other.targetHours == this.targetHours &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.isActive == this.isActive);
}

class FastingSessionsCompanion extends UpdateCompanion<FastingSession> {
  final Value<int> id;
  final Value<String> protocol;
  final Value<int> targetHours;
  final Value<DateTime> startedAt;
  final Value<DateTime?> endedAt;
  final Value<bool> isActive;
  const FastingSessionsCompanion({
    this.id = const Value.absent(),
    this.protocol = const Value.absent(),
    this.targetHours = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.isActive = const Value.absent(),
  });
  FastingSessionsCompanion.insert({
    this.id = const Value.absent(),
    required String protocol,
    required int targetHours,
    required DateTime startedAt,
    this.endedAt = const Value.absent(),
    this.isActive = const Value.absent(),
  })  : protocol = Value(protocol),
        targetHours = Value(targetHours),
        startedAt = Value(startedAt);
  static Insertable<FastingSession> custom({
    Expression<int>? id,
    Expression<String>? protocol,
    Expression<int>? targetHours,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
    Expression<bool>? isActive,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (protocol != null) 'protocol': protocol,
      if (targetHours != null) 'target_hours': targetHours,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (isActive != null) 'is_active': isActive,
    });
  }

  FastingSessionsCompanion copyWith(
      {Value<int>? id,
      Value<String>? protocol,
      Value<int>? targetHours,
      Value<DateTime>? startedAt,
      Value<DateTime?>? endedAt,
      Value<bool>? isActive}) {
    return FastingSessionsCompanion(
      id: id ?? this.id,
      protocol: protocol ?? this.protocol,
      targetHours: targetHours ?? this.targetHours,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (protocol.present) {
      map['protocol'] = Variable<String>(protocol.value);
    }
    if (targetHours.present) {
      map['target_hours'] = Variable<int>(targetHours.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FastingSessionsCompanion(')
          ..write('id: $id, ')
          ..write('protocol: $protocol, ')
          ..write('targetHours: $targetHours, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('isActive: $isActive')
          ..write(')'))
        .toString();
  }
}

class $BodyMeasurementsTable extends BodyMeasurements
    with TableInfo<$BodyMeasurementsTable, BodyMeasurement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BodyMeasurementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _dateKeyMeta =
      const VerificationMeta('dateKey');
  @override
  late final GeneratedColumn<String> dateKey = GeneratedColumn<String>(
      'date_key', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _neckCmMeta = const VerificationMeta('neckCm');
  @override
  late final GeneratedColumn<double> neckCm = GeneratedColumn<double>(
      'neck_cm', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _chestCmMeta =
      const VerificationMeta('chestCm');
  @override
  late final GeneratedColumn<double> chestCm = GeneratedColumn<double>(
      'chest_cm', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _waistCmMeta =
      const VerificationMeta('waistCm');
  @override
  late final GeneratedColumn<double> waistCm = GeneratedColumn<double>(
      'waist_cm', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _hipsCmMeta = const VerificationMeta('hipsCm');
  @override
  late final GeneratedColumn<double> hipsCm = GeneratedColumn<double>(
      'hips_cm', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _leftArmCmMeta =
      const VerificationMeta('leftArmCm');
  @override
  late final GeneratedColumn<double> leftArmCm = GeneratedColumn<double>(
      'left_arm_cm', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _rightArmCmMeta =
      const VerificationMeta('rightArmCm');
  @override
  late final GeneratedColumn<double> rightArmCm = GeneratedColumn<double>(
      'right_arm_cm', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _leftThighCmMeta =
      const VerificationMeta('leftThighCm');
  @override
  late final GeneratedColumn<double> leftThighCm = GeneratedColumn<double>(
      'left_thigh_cm', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _rightThighCmMeta =
      const VerificationMeta('rightThighCm');
  @override
  late final GeneratedColumn<double> rightThighCm = GeneratedColumn<double>(
      'right_thigh_cm', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _shouldersCmMeta =
      const VerificationMeta('shouldersCm');
  @override
  late final GeneratedColumn<double> shouldersCm = GeneratedColumn<double>(
      'shoulders_cm', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _forearmCmMeta =
      const VerificationMeta('forearmCm');
  @override
  late final GeneratedColumn<double> forearmCm = GeneratedColumn<double>(
      'forearm_cm', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _calfCmMeta = const VerificationMeta('calfCm');
  @override
  late final GeneratedColumn<double> calfCm = GeneratedColumn<double>(
      'calf_cm', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _navyBodyFatPctMeta =
      const VerificationMeta('navyBodyFatPct');
  @override
  late final GeneratedColumn<double> navyBodyFatPct = GeneratedColumn<double>(
      'navy_body_fat_pct', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _frontPhotoPathMeta =
      const VerificationMeta('frontPhotoPath');
  @override
  late final GeneratedColumn<String> frontPhotoPath = GeneratedColumn<String>(
      'front_photo_path', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _sidePhotoPathMeta =
      const VerificationMeta('sidePhotoPath');
  @override
  late final GeneratedColumn<String> sidePhotoPath = GeneratedColumn<String>(
      'side_photo_path', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _backPhotoPathMeta =
      const VerificationMeta('backPhotoPath');
  @override
  late final GeneratedColumn<String> backPhotoPath = GeneratedColumn<String>(
      'back_photo_path', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        dateKey,
        neckCm,
        chestCm,
        waistCm,
        hipsCm,
        leftArmCm,
        rightArmCm,
        leftThighCm,
        rightThighCm,
        shouldersCm,
        forearmCm,
        calfCm,
        navyBodyFatPct,
        frontPhotoPath,
        sidePhotoPath,
        backPhotoPath
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'body_measurements';
  @override
  VerificationContext validateIntegrity(Insertable<BodyMeasurement> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date_key')) {
      context.handle(_dateKeyMeta,
          dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta));
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    if (data.containsKey('neck_cm')) {
      context.handle(_neckCmMeta,
          neckCm.isAcceptableOrUnknown(data['neck_cm']!, _neckCmMeta));
    }
    if (data.containsKey('chest_cm')) {
      context.handle(_chestCmMeta,
          chestCm.isAcceptableOrUnknown(data['chest_cm']!, _chestCmMeta));
    }
    if (data.containsKey('waist_cm')) {
      context.handle(_waistCmMeta,
          waistCm.isAcceptableOrUnknown(data['waist_cm']!, _waistCmMeta));
    }
    if (data.containsKey('hips_cm')) {
      context.handle(_hipsCmMeta,
          hipsCm.isAcceptableOrUnknown(data['hips_cm']!, _hipsCmMeta));
    }
    if (data.containsKey('left_arm_cm')) {
      context.handle(
          _leftArmCmMeta,
          leftArmCm.isAcceptableOrUnknown(
              data['left_arm_cm']!, _leftArmCmMeta));
    }
    if (data.containsKey('right_arm_cm')) {
      context.handle(
          _rightArmCmMeta,
          rightArmCm.isAcceptableOrUnknown(
              data['right_arm_cm']!, _rightArmCmMeta));
    }
    if (data.containsKey('left_thigh_cm')) {
      context.handle(
          _leftThighCmMeta,
          leftThighCm.isAcceptableOrUnknown(
              data['left_thigh_cm']!, _leftThighCmMeta));
    }
    if (data.containsKey('right_thigh_cm')) {
      context.handle(
          _rightThighCmMeta,
          rightThighCm.isAcceptableOrUnknown(
              data['right_thigh_cm']!, _rightThighCmMeta));
    }
    if (data.containsKey('shoulders_cm')) {
      context.handle(
          _shouldersCmMeta,
          shouldersCm.isAcceptableOrUnknown(
              data['shoulders_cm']!, _shouldersCmMeta));
    }
    if (data.containsKey('forearm_cm')) {
      context.handle(_forearmCmMeta,
          forearmCm.isAcceptableOrUnknown(data['forearm_cm']!, _forearmCmMeta));
    }
    if (data.containsKey('calf_cm')) {
      context.handle(_calfCmMeta,
          calfCm.isAcceptableOrUnknown(data['calf_cm']!, _calfCmMeta));
    }
    if (data.containsKey('navy_body_fat_pct')) {
      context.handle(
          _navyBodyFatPctMeta,
          navyBodyFatPct.isAcceptableOrUnknown(
              data['navy_body_fat_pct']!, _navyBodyFatPctMeta));
    }
    if (data.containsKey('front_photo_path')) {
      context.handle(
          _frontPhotoPathMeta,
          frontPhotoPath.isAcceptableOrUnknown(
              data['front_photo_path']!, _frontPhotoPathMeta));
    }
    if (data.containsKey('side_photo_path')) {
      context.handle(
          _sidePhotoPathMeta,
          sidePhotoPath.isAcceptableOrUnknown(
              data['side_photo_path']!, _sidePhotoPathMeta));
    }
    if (data.containsKey('back_photo_path')) {
      context.handle(
          _backPhotoPathMeta,
          backPhotoPath.isAcceptableOrUnknown(
              data['back_photo_path']!, _backPhotoPathMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BodyMeasurement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BodyMeasurement(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      dateKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date_key'])!,
      neckCm: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}neck_cm']),
      chestCm: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}chest_cm']),
      waistCm: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}waist_cm']),
      hipsCm: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}hips_cm']),
      leftArmCm: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}left_arm_cm']),
      rightArmCm: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}right_arm_cm']),
      leftThighCm: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}left_thigh_cm']),
      rightThighCm: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}right_thigh_cm']),
      shouldersCm: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}shoulders_cm']),
      forearmCm: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}forearm_cm']),
      calfCm: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}calf_cm']),
      navyBodyFatPct: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}navy_body_fat_pct']),
      frontPhotoPath: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}front_photo_path']),
      sidePhotoPath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}side_photo_path']),
      backPhotoPath: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}back_photo_path']),
    );
  }

  @override
  $BodyMeasurementsTable createAlias(String alias) {
    return $BodyMeasurementsTable(attachedDatabase, alias);
  }
}

class BodyMeasurement extends DataClass implements Insertable<BodyMeasurement> {
  final int id;

  /// Calendar date identifier (`'YYYY-MM-DD'`), unique per day.
  final String dateKey;
  final double? neckCm;
  final double? chestCm;
  final double? waistCm;
  final double? hipsCm;
  final double? leftArmCm;
  final double? rightArmCm;
  final double? leftThighCm;
  final double? rightThighCm;
  final double? shouldersCm;
  final double? forearmCm;
  final double? calfCm;
  final double? navyBodyFatPct;
  final String? frontPhotoPath;
  final String? sidePhotoPath;
  final String? backPhotoPath;
  const BodyMeasurement(
      {required this.id,
      required this.dateKey,
      this.neckCm,
      this.chestCm,
      this.waistCm,
      this.hipsCm,
      this.leftArmCm,
      this.rightArmCm,
      this.leftThighCm,
      this.rightThighCm,
      this.shouldersCm,
      this.forearmCm,
      this.calfCm,
      this.navyBodyFatPct,
      this.frontPhotoPath,
      this.sidePhotoPath,
      this.backPhotoPath});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date_key'] = Variable<String>(dateKey);
    if (!nullToAbsent || neckCm != null) {
      map['neck_cm'] = Variable<double>(neckCm);
    }
    if (!nullToAbsent || chestCm != null) {
      map['chest_cm'] = Variable<double>(chestCm);
    }
    if (!nullToAbsent || waistCm != null) {
      map['waist_cm'] = Variable<double>(waistCm);
    }
    if (!nullToAbsent || hipsCm != null) {
      map['hips_cm'] = Variable<double>(hipsCm);
    }
    if (!nullToAbsent || leftArmCm != null) {
      map['left_arm_cm'] = Variable<double>(leftArmCm);
    }
    if (!nullToAbsent || rightArmCm != null) {
      map['right_arm_cm'] = Variable<double>(rightArmCm);
    }
    if (!nullToAbsent || leftThighCm != null) {
      map['left_thigh_cm'] = Variable<double>(leftThighCm);
    }
    if (!nullToAbsent || rightThighCm != null) {
      map['right_thigh_cm'] = Variable<double>(rightThighCm);
    }
    if (!nullToAbsent || shouldersCm != null) {
      map['shoulders_cm'] = Variable<double>(shouldersCm);
    }
    if (!nullToAbsent || forearmCm != null) {
      map['forearm_cm'] = Variable<double>(forearmCm);
    }
    if (!nullToAbsent || calfCm != null) {
      map['calf_cm'] = Variable<double>(calfCm);
    }
    if (!nullToAbsent || navyBodyFatPct != null) {
      map['navy_body_fat_pct'] = Variable<double>(navyBodyFatPct);
    }
    if (!nullToAbsent || frontPhotoPath != null) {
      map['front_photo_path'] = Variable<String>(frontPhotoPath);
    }
    if (!nullToAbsent || sidePhotoPath != null) {
      map['side_photo_path'] = Variable<String>(sidePhotoPath);
    }
    if (!nullToAbsent || backPhotoPath != null) {
      map['back_photo_path'] = Variable<String>(backPhotoPath);
    }
    return map;
  }

  BodyMeasurementsCompanion toCompanion(bool nullToAbsent) {
    return BodyMeasurementsCompanion(
      id: Value(id),
      dateKey: Value(dateKey),
      neckCm:
          neckCm == null && nullToAbsent ? const Value.absent() : Value(neckCm),
      chestCm: chestCm == null && nullToAbsent
          ? const Value.absent()
          : Value(chestCm),
      waistCm: waistCm == null && nullToAbsent
          ? const Value.absent()
          : Value(waistCm),
      hipsCm:
          hipsCm == null && nullToAbsent ? const Value.absent() : Value(hipsCm),
      leftArmCm: leftArmCm == null && nullToAbsent
          ? const Value.absent()
          : Value(leftArmCm),
      rightArmCm: rightArmCm == null && nullToAbsent
          ? const Value.absent()
          : Value(rightArmCm),
      leftThighCm: leftThighCm == null && nullToAbsent
          ? const Value.absent()
          : Value(leftThighCm),
      rightThighCm: rightThighCm == null && nullToAbsent
          ? const Value.absent()
          : Value(rightThighCm),
      shouldersCm: shouldersCm == null && nullToAbsent
          ? const Value.absent()
          : Value(shouldersCm),
      forearmCm: forearmCm == null && nullToAbsent
          ? const Value.absent()
          : Value(forearmCm),
      calfCm:
          calfCm == null && nullToAbsent ? const Value.absent() : Value(calfCm),
      navyBodyFatPct: navyBodyFatPct == null && nullToAbsent
          ? const Value.absent()
          : Value(navyBodyFatPct),
      frontPhotoPath: frontPhotoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(frontPhotoPath),
      sidePhotoPath: sidePhotoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(sidePhotoPath),
      backPhotoPath: backPhotoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(backPhotoPath),
    );
  }

  factory BodyMeasurement.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BodyMeasurement(
      id: serializer.fromJson<int>(json['id']),
      dateKey: serializer.fromJson<String>(json['dateKey']),
      neckCm: serializer.fromJson<double?>(json['neckCm']),
      chestCm: serializer.fromJson<double?>(json['chestCm']),
      waistCm: serializer.fromJson<double?>(json['waistCm']),
      hipsCm: serializer.fromJson<double?>(json['hipsCm']),
      leftArmCm: serializer.fromJson<double?>(json['leftArmCm']),
      rightArmCm: serializer.fromJson<double?>(json['rightArmCm']),
      leftThighCm: serializer.fromJson<double?>(json['leftThighCm']),
      rightThighCm: serializer.fromJson<double?>(json['rightThighCm']),
      shouldersCm: serializer.fromJson<double?>(json['shouldersCm']),
      forearmCm: serializer.fromJson<double?>(json['forearmCm']),
      calfCm: serializer.fromJson<double?>(json['calfCm']),
      navyBodyFatPct: serializer.fromJson<double?>(json['navyBodyFatPct']),
      frontPhotoPath: serializer.fromJson<String?>(json['frontPhotoPath']),
      sidePhotoPath: serializer.fromJson<String?>(json['sidePhotoPath']),
      backPhotoPath: serializer.fromJson<String?>(json['backPhotoPath']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'dateKey': serializer.toJson<String>(dateKey),
      'neckCm': serializer.toJson<double?>(neckCm),
      'chestCm': serializer.toJson<double?>(chestCm),
      'waistCm': serializer.toJson<double?>(waistCm),
      'hipsCm': serializer.toJson<double?>(hipsCm),
      'leftArmCm': serializer.toJson<double?>(leftArmCm),
      'rightArmCm': serializer.toJson<double?>(rightArmCm),
      'leftThighCm': serializer.toJson<double?>(leftThighCm),
      'rightThighCm': serializer.toJson<double?>(rightThighCm),
      'shouldersCm': serializer.toJson<double?>(shouldersCm),
      'forearmCm': serializer.toJson<double?>(forearmCm),
      'calfCm': serializer.toJson<double?>(calfCm),
      'navyBodyFatPct': serializer.toJson<double?>(navyBodyFatPct),
      'frontPhotoPath': serializer.toJson<String?>(frontPhotoPath),
      'sidePhotoPath': serializer.toJson<String?>(sidePhotoPath),
      'backPhotoPath': serializer.toJson<String?>(backPhotoPath),
    };
  }

  BodyMeasurement copyWith(
          {int? id,
          String? dateKey,
          Value<double?> neckCm = const Value.absent(),
          Value<double?> chestCm = const Value.absent(),
          Value<double?> waistCm = const Value.absent(),
          Value<double?> hipsCm = const Value.absent(),
          Value<double?> leftArmCm = const Value.absent(),
          Value<double?> rightArmCm = const Value.absent(),
          Value<double?> leftThighCm = const Value.absent(),
          Value<double?> rightThighCm = const Value.absent(),
          Value<double?> shouldersCm = const Value.absent(),
          Value<double?> forearmCm = const Value.absent(),
          Value<double?> calfCm = const Value.absent(),
          Value<double?> navyBodyFatPct = const Value.absent(),
          Value<String?> frontPhotoPath = const Value.absent(),
          Value<String?> sidePhotoPath = const Value.absent(),
          Value<String?> backPhotoPath = const Value.absent()}) =>
      BodyMeasurement(
        id: id ?? this.id,
        dateKey: dateKey ?? this.dateKey,
        neckCm: neckCm.present ? neckCm.value : this.neckCm,
        chestCm: chestCm.present ? chestCm.value : this.chestCm,
        waistCm: waistCm.present ? waistCm.value : this.waistCm,
        hipsCm: hipsCm.present ? hipsCm.value : this.hipsCm,
        leftArmCm: leftArmCm.present ? leftArmCm.value : this.leftArmCm,
        rightArmCm: rightArmCm.present ? rightArmCm.value : this.rightArmCm,
        leftThighCm: leftThighCm.present ? leftThighCm.value : this.leftThighCm,
        rightThighCm:
            rightThighCm.present ? rightThighCm.value : this.rightThighCm,
        shouldersCm: shouldersCm.present ? shouldersCm.value : this.shouldersCm,
        forearmCm: forearmCm.present ? forearmCm.value : this.forearmCm,
        calfCm: calfCm.present ? calfCm.value : this.calfCm,
        navyBodyFatPct:
            navyBodyFatPct.present ? navyBodyFatPct.value : this.navyBodyFatPct,
        frontPhotoPath:
            frontPhotoPath.present ? frontPhotoPath.value : this.frontPhotoPath,
        sidePhotoPath:
            sidePhotoPath.present ? sidePhotoPath.value : this.sidePhotoPath,
        backPhotoPath:
            backPhotoPath.present ? backPhotoPath.value : this.backPhotoPath,
      );
  BodyMeasurement copyWithCompanion(BodyMeasurementsCompanion data) {
    return BodyMeasurement(
      id: data.id.present ? data.id.value : this.id,
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      neckCm: data.neckCm.present ? data.neckCm.value : this.neckCm,
      chestCm: data.chestCm.present ? data.chestCm.value : this.chestCm,
      waistCm: data.waistCm.present ? data.waistCm.value : this.waistCm,
      hipsCm: data.hipsCm.present ? data.hipsCm.value : this.hipsCm,
      leftArmCm: data.leftArmCm.present ? data.leftArmCm.value : this.leftArmCm,
      rightArmCm:
          data.rightArmCm.present ? data.rightArmCm.value : this.rightArmCm,
      leftThighCm:
          data.leftThighCm.present ? data.leftThighCm.value : this.leftThighCm,
      rightThighCm: data.rightThighCm.present
          ? data.rightThighCm.value
          : this.rightThighCm,
      shouldersCm:
          data.shouldersCm.present ? data.shouldersCm.value : this.shouldersCm,
      forearmCm: data.forearmCm.present ? data.forearmCm.value : this.forearmCm,
      calfCm: data.calfCm.present ? data.calfCm.value : this.calfCm,
      navyBodyFatPct: data.navyBodyFatPct.present
          ? data.navyBodyFatPct.value
          : this.navyBodyFatPct,
      frontPhotoPath: data.frontPhotoPath.present
          ? data.frontPhotoPath.value
          : this.frontPhotoPath,
      sidePhotoPath: data.sidePhotoPath.present
          ? data.sidePhotoPath.value
          : this.sidePhotoPath,
      backPhotoPath: data.backPhotoPath.present
          ? data.backPhotoPath.value
          : this.backPhotoPath,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BodyMeasurement(')
          ..write('id: $id, ')
          ..write('dateKey: $dateKey, ')
          ..write('neckCm: $neckCm, ')
          ..write('chestCm: $chestCm, ')
          ..write('waistCm: $waistCm, ')
          ..write('hipsCm: $hipsCm, ')
          ..write('leftArmCm: $leftArmCm, ')
          ..write('rightArmCm: $rightArmCm, ')
          ..write('leftThighCm: $leftThighCm, ')
          ..write('rightThighCm: $rightThighCm, ')
          ..write('shouldersCm: $shouldersCm, ')
          ..write('forearmCm: $forearmCm, ')
          ..write('calfCm: $calfCm, ')
          ..write('navyBodyFatPct: $navyBodyFatPct, ')
          ..write('frontPhotoPath: $frontPhotoPath, ')
          ..write('sidePhotoPath: $sidePhotoPath, ')
          ..write('backPhotoPath: $backPhotoPath')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      dateKey,
      neckCm,
      chestCm,
      waistCm,
      hipsCm,
      leftArmCm,
      rightArmCm,
      leftThighCm,
      rightThighCm,
      shouldersCm,
      forearmCm,
      calfCm,
      navyBodyFatPct,
      frontPhotoPath,
      sidePhotoPath,
      backPhotoPath);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BodyMeasurement &&
          other.id == this.id &&
          other.dateKey == this.dateKey &&
          other.neckCm == this.neckCm &&
          other.chestCm == this.chestCm &&
          other.waistCm == this.waistCm &&
          other.hipsCm == this.hipsCm &&
          other.leftArmCm == this.leftArmCm &&
          other.rightArmCm == this.rightArmCm &&
          other.leftThighCm == this.leftThighCm &&
          other.rightThighCm == this.rightThighCm &&
          other.shouldersCm == this.shouldersCm &&
          other.forearmCm == this.forearmCm &&
          other.calfCm == this.calfCm &&
          other.navyBodyFatPct == this.navyBodyFatPct &&
          other.frontPhotoPath == this.frontPhotoPath &&
          other.sidePhotoPath == this.sidePhotoPath &&
          other.backPhotoPath == this.backPhotoPath);
}

class BodyMeasurementsCompanion extends UpdateCompanion<BodyMeasurement> {
  final Value<int> id;
  final Value<String> dateKey;
  final Value<double?> neckCm;
  final Value<double?> chestCm;
  final Value<double?> waistCm;
  final Value<double?> hipsCm;
  final Value<double?> leftArmCm;
  final Value<double?> rightArmCm;
  final Value<double?> leftThighCm;
  final Value<double?> rightThighCm;
  final Value<double?> shouldersCm;
  final Value<double?> forearmCm;
  final Value<double?> calfCm;
  final Value<double?> navyBodyFatPct;
  final Value<String?> frontPhotoPath;
  final Value<String?> sidePhotoPath;
  final Value<String?> backPhotoPath;
  const BodyMeasurementsCompanion({
    this.id = const Value.absent(),
    this.dateKey = const Value.absent(),
    this.neckCm = const Value.absent(),
    this.chestCm = const Value.absent(),
    this.waistCm = const Value.absent(),
    this.hipsCm = const Value.absent(),
    this.leftArmCm = const Value.absent(),
    this.rightArmCm = const Value.absent(),
    this.leftThighCm = const Value.absent(),
    this.rightThighCm = const Value.absent(),
    this.shouldersCm = const Value.absent(),
    this.forearmCm = const Value.absent(),
    this.calfCm = const Value.absent(),
    this.navyBodyFatPct = const Value.absent(),
    this.frontPhotoPath = const Value.absent(),
    this.sidePhotoPath = const Value.absent(),
    this.backPhotoPath = const Value.absent(),
  });
  BodyMeasurementsCompanion.insert({
    this.id = const Value.absent(),
    required String dateKey,
    this.neckCm = const Value.absent(),
    this.chestCm = const Value.absent(),
    this.waistCm = const Value.absent(),
    this.hipsCm = const Value.absent(),
    this.leftArmCm = const Value.absent(),
    this.rightArmCm = const Value.absent(),
    this.leftThighCm = const Value.absent(),
    this.rightThighCm = const Value.absent(),
    this.shouldersCm = const Value.absent(),
    this.forearmCm = const Value.absent(),
    this.calfCm = const Value.absent(),
    this.navyBodyFatPct = const Value.absent(),
    this.frontPhotoPath = const Value.absent(),
    this.sidePhotoPath = const Value.absent(),
    this.backPhotoPath = const Value.absent(),
  }) : dateKey = Value(dateKey);
  static Insertable<BodyMeasurement> custom({
    Expression<int>? id,
    Expression<String>? dateKey,
    Expression<double>? neckCm,
    Expression<double>? chestCm,
    Expression<double>? waistCm,
    Expression<double>? hipsCm,
    Expression<double>? leftArmCm,
    Expression<double>? rightArmCm,
    Expression<double>? leftThighCm,
    Expression<double>? rightThighCm,
    Expression<double>? shouldersCm,
    Expression<double>? forearmCm,
    Expression<double>? calfCm,
    Expression<double>? navyBodyFatPct,
    Expression<String>? frontPhotoPath,
    Expression<String>? sidePhotoPath,
    Expression<String>? backPhotoPath,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dateKey != null) 'date_key': dateKey,
      if (neckCm != null) 'neck_cm': neckCm,
      if (chestCm != null) 'chest_cm': chestCm,
      if (waistCm != null) 'waist_cm': waistCm,
      if (hipsCm != null) 'hips_cm': hipsCm,
      if (leftArmCm != null) 'left_arm_cm': leftArmCm,
      if (rightArmCm != null) 'right_arm_cm': rightArmCm,
      if (leftThighCm != null) 'left_thigh_cm': leftThighCm,
      if (rightThighCm != null) 'right_thigh_cm': rightThighCm,
      if (shouldersCm != null) 'shoulders_cm': shouldersCm,
      if (forearmCm != null) 'forearm_cm': forearmCm,
      if (calfCm != null) 'calf_cm': calfCm,
      if (navyBodyFatPct != null) 'navy_body_fat_pct': navyBodyFatPct,
      if (frontPhotoPath != null) 'front_photo_path': frontPhotoPath,
      if (sidePhotoPath != null) 'side_photo_path': sidePhotoPath,
      if (backPhotoPath != null) 'back_photo_path': backPhotoPath,
    });
  }

  BodyMeasurementsCompanion copyWith(
      {Value<int>? id,
      Value<String>? dateKey,
      Value<double?>? neckCm,
      Value<double?>? chestCm,
      Value<double?>? waistCm,
      Value<double?>? hipsCm,
      Value<double?>? leftArmCm,
      Value<double?>? rightArmCm,
      Value<double?>? leftThighCm,
      Value<double?>? rightThighCm,
      Value<double?>? shouldersCm,
      Value<double?>? forearmCm,
      Value<double?>? calfCm,
      Value<double?>? navyBodyFatPct,
      Value<String?>? frontPhotoPath,
      Value<String?>? sidePhotoPath,
      Value<String?>? backPhotoPath}) {
    return BodyMeasurementsCompanion(
      id: id ?? this.id,
      dateKey: dateKey ?? this.dateKey,
      neckCm: neckCm ?? this.neckCm,
      chestCm: chestCm ?? this.chestCm,
      waistCm: waistCm ?? this.waistCm,
      hipsCm: hipsCm ?? this.hipsCm,
      leftArmCm: leftArmCm ?? this.leftArmCm,
      rightArmCm: rightArmCm ?? this.rightArmCm,
      leftThighCm: leftThighCm ?? this.leftThighCm,
      rightThighCm: rightThighCm ?? this.rightThighCm,
      shouldersCm: shouldersCm ?? this.shouldersCm,
      forearmCm: forearmCm ?? this.forearmCm,
      calfCm: calfCm ?? this.calfCm,
      navyBodyFatPct: navyBodyFatPct ?? this.navyBodyFatPct,
      frontPhotoPath: frontPhotoPath ?? this.frontPhotoPath,
      sidePhotoPath: sidePhotoPath ?? this.sidePhotoPath,
      backPhotoPath: backPhotoPath ?? this.backPhotoPath,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dateKey.present) {
      map['date_key'] = Variable<String>(dateKey.value);
    }
    if (neckCm.present) {
      map['neck_cm'] = Variable<double>(neckCm.value);
    }
    if (chestCm.present) {
      map['chest_cm'] = Variable<double>(chestCm.value);
    }
    if (waistCm.present) {
      map['waist_cm'] = Variable<double>(waistCm.value);
    }
    if (hipsCm.present) {
      map['hips_cm'] = Variable<double>(hipsCm.value);
    }
    if (leftArmCm.present) {
      map['left_arm_cm'] = Variable<double>(leftArmCm.value);
    }
    if (rightArmCm.present) {
      map['right_arm_cm'] = Variable<double>(rightArmCm.value);
    }
    if (leftThighCm.present) {
      map['left_thigh_cm'] = Variable<double>(leftThighCm.value);
    }
    if (rightThighCm.present) {
      map['right_thigh_cm'] = Variable<double>(rightThighCm.value);
    }
    if (shouldersCm.present) {
      map['shoulders_cm'] = Variable<double>(shouldersCm.value);
    }
    if (forearmCm.present) {
      map['forearm_cm'] = Variable<double>(forearmCm.value);
    }
    if (calfCm.present) {
      map['calf_cm'] = Variable<double>(calfCm.value);
    }
    if (navyBodyFatPct.present) {
      map['navy_body_fat_pct'] = Variable<double>(navyBodyFatPct.value);
    }
    if (frontPhotoPath.present) {
      map['front_photo_path'] = Variable<String>(frontPhotoPath.value);
    }
    if (sidePhotoPath.present) {
      map['side_photo_path'] = Variable<String>(sidePhotoPath.value);
    }
    if (backPhotoPath.present) {
      map['back_photo_path'] = Variable<String>(backPhotoPath.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BodyMeasurementsCompanion(')
          ..write('id: $id, ')
          ..write('dateKey: $dateKey, ')
          ..write('neckCm: $neckCm, ')
          ..write('chestCm: $chestCm, ')
          ..write('waistCm: $waistCm, ')
          ..write('hipsCm: $hipsCm, ')
          ..write('leftArmCm: $leftArmCm, ')
          ..write('rightArmCm: $rightArmCm, ')
          ..write('leftThighCm: $leftThighCm, ')
          ..write('rightThighCm: $rightThighCm, ')
          ..write('shouldersCm: $shouldersCm, ')
          ..write('forearmCm: $forearmCm, ')
          ..write('calfCm: $calfCm, ')
          ..write('navyBodyFatPct: $navyBodyFatPct, ')
          ..write('frontPhotoPath: $frontPhotoPath, ')
          ..write('sidePhotoPath: $sidePhotoPath, ')
          ..write('backPhotoPath: $backPhotoPath')
          ..write(')'))
        .toString();
  }
}

class $DailyHabitsTable extends DailyHabits
    with TableInfo<$DailyHabitsTable, DailyHabit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyHabitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _dateKeyMeta =
      const VerificationMeta('dateKey');
  @override
  late final GeneratedColumn<String> dateKey = GeneratedColumn<String>(
      'date_key', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _creatineMeta =
      const VerificationMeta('creatine');
  @override
  late final GeneratedColumn<bool> creatine = GeneratedColumn<bool>(
      'creatine', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("creatine" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _electrolytesMeta =
      const VerificationMeta('electrolytes');
  @override
  late final GeneratedColumn<bool> electrolytes = GeneratedColumn<bool>(
      'electrolytes', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("electrolytes" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _multivitaminMeta =
      const VerificationMeta('multivitamin');
  @override
  late final GeneratedColumn<bool> multivitamin = GeneratedColumn<bool>(
      'multivitamin', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("multivitamin" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _omega3Meta = const VerificationMeta('omega3');
  @override
  late final GeneratedColumn<bool> omega3 = GeneratedColumn<bool>(
      'omega3', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("omega3" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _sleepHoursMeta =
      const VerificationMeta('sleepHours');
  @override
  late final GeneratedColumn<double> sleepHours = GeneratedColumn<double>(
      'sleep_hours', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(7.5));
  static const VerificationMeta _hungerScoreMeta =
      const VerificationMeta('hungerScore');
  @override
  late final GeneratedColumn<int> hungerScore = GeneratedColumn<int>(
      'hunger_score', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(3));
  static const VerificationMeta _energyScoreMeta =
      const VerificationMeta('energyScore');
  @override
  late final GeneratedColumn<int> energyScore = GeneratedColumn<int>(
      'energy_score', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(3));
  static const VerificationMeta _stressScoreMeta =
      const VerificationMeta('stressScore');
  @override
  late final GeneratedColumn<int> stressScore = GeneratedColumn<int>(
      'stress_score', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(3));
  static const VerificationMeta _dayLogStatusMeta =
      const VerificationMeta('dayLogStatus');
  @override
  late final GeneratedColumn<String> dayLogStatus = GeneratedColumn<String>(
      'day_log_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('normal'));
  static const VerificationMeta _foodNoteMeta =
      const VerificationMeta('foodNote');
  @override
  late final GeneratedColumn<String> foodNote = GeneratedColumn<String>(
      'food_note', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        dateKey,
        creatine,
        electrolytes,
        multivitamin,
        omega3,
        sleepHours,
        hungerScore,
        energyScore,
        stressScore,
        dayLogStatus,
        foodNote
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_habits';
  @override
  VerificationContext validateIntegrity(Insertable<DailyHabit> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('date_key')) {
      context.handle(_dateKeyMeta,
          dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta));
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    if (data.containsKey('creatine')) {
      context.handle(_creatineMeta,
          creatine.isAcceptableOrUnknown(data['creatine']!, _creatineMeta));
    }
    if (data.containsKey('electrolytes')) {
      context.handle(
          _electrolytesMeta,
          electrolytes.isAcceptableOrUnknown(
              data['electrolytes']!, _electrolytesMeta));
    }
    if (data.containsKey('multivitamin')) {
      context.handle(
          _multivitaminMeta,
          multivitamin.isAcceptableOrUnknown(
              data['multivitamin']!, _multivitaminMeta));
    }
    if (data.containsKey('omega3')) {
      context.handle(_omega3Meta,
          omega3.isAcceptableOrUnknown(data['omega3']!, _omega3Meta));
    }
    if (data.containsKey('sleep_hours')) {
      context.handle(
          _sleepHoursMeta,
          sleepHours.isAcceptableOrUnknown(
              data['sleep_hours']!, _sleepHoursMeta));
    }
    if (data.containsKey('hunger_score')) {
      context.handle(
          _hungerScoreMeta,
          hungerScore.isAcceptableOrUnknown(
              data['hunger_score']!, _hungerScoreMeta));
    }
    if (data.containsKey('energy_score')) {
      context.handle(
          _energyScoreMeta,
          energyScore.isAcceptableOrUnknown(
              data['energy_score']!, _energyScoreMeta));
    }
    if (data.containsKey('stress_score')) {
      context.handle(
          _stressScoreMeta,
          stressScore.isAcceptableOrUnknown(
              data['stress_score']!, _stressScoreMeta));
    }
    if (data.containsKey('day_log_status')) {
      context.handle(
          _dayLogStatusMeta,
          dayLogStatus.isAcceptableOrUnknown(
              data['day_log_status']!, _dayLogStatusMeta));
    }
    if (data.containsKey('food_note')) {
      context.handle(_foodNoteMeta,
          foodNote.isAcceptableOrUnknown(data['food_note']!, _foodNoteMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DailyHabit map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyHabit(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      dateKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}date_key'])!,
      creatine: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}creatine'])!,
      electrolytes: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}electrolytes'])!,
      multivitamin: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}multivitamin'])!,
      omega3: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}omega3'])!,
      sleepHours: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}sleep_hours'])!,
      hungerScore: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}hunger_score'])!,
      energyScore: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}energy_score'])!,
      stressScore: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}stress_score'])!,
      dayLogStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}day_log_status'])!,
      foodNote: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}food_note'])!,
    );
  }

  @override
  $DailyHabitsTable createAlias(String alias) {
    return $DailyHabitsTable(attachedDatabase, alias);
  }
}

class DailyHabit extends DataClass implements Insertable<DailyHabit> {
  final int id;

  /// Calendar date identifier (`'YYYY-MM-DD'`), unique per day.
  final String dateKey;
  final bool creatine;
  final bool electrolytes;
  final bool multivitamin;
  final bool omega3;
  final double sleepHours;

  /// Subjective hunger rating (`1–5`).
  final int hungerScore;

  /// Subjective energy rating (`1–5`).
  final int energyScore;

  /// Subjective stress rating (`1–5`).
  final int stressScore;

  /// MacroFactor day logging status (`'normal'` | `'fasted'` | `'excluded'`).
  final String dayLogStatus;

  /// Optional daily nutrition & coaching journal note.
  final String foodNote;
  const DailyHabit(
      {required this.id,
      required this.dateKey,
      required this.creatine,
      required this.electrolytes,
      required this.multivitamin,
      required this.omega3,
      required this.sleepHours,
      required this.hungerScore,
      required this.energyScore,
      required this.stressScore,
      required this.dayLogStatus,
      required this.foodNote});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['date_key'] = Variable<String>(dateKey);
    map['creatine'] = Variable<bool>(creatine);
    map['electrolytes'] = Variable<bool>(electrolytes);
    map['multivitamin'] = Variable<bool>(multivitamin);
    map['omega3'] = Variable<bool>(omega3);
    map['sleep_hours'] = Variable<double>(sleepHours);
    map['hunger_score'] = Variable<int>(hungerScore);
    map['energy_score'] = Variable<int>(energyScore);
    map['stress_score'] = Variable<int>(stressScore);
    map['day_log_status'] = Variable<String>(dayLogStatus);
    map['food_note'] = Variable<String>(foodNote);
    return map;
  }

  DailyHabitsCompanion toCompanion(bool nullToAbsent) {
    return DailyHabitsCompanion(
      id: Value(id),
      dateKey: Value(dateKey),
      creatine: Value(creatine),
      electrolytes: Value(electrolytes),
      multivitamin: Value(multivitamin),
      omega3: Value(omega3),
      sleepHours: Value(sleepHours),
      hungerScore: Value(hungerScore),
      energyScore: Value(energyScore),
      stressScore: Value(stressScore),
      dayLogStatus: Value(dayLogStatus),
      foodNote: Value(foodNote),
    );
  }

  factory DailyHabit.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyHabit(
      id: serializer.fromJson<int>(json['id']),
      dateKey: serializer.fromJson<String>(json['dateKey']),
      creatine: serializer.fromJson<bool>(json['creatine']),
      electrolytes: serializer.fromJson<bool>(json['electrolytes']),
      multivitamin: serializer.fromJson<bool>(json['multivitamin']),
      omega3: serializer.fromJson<bool>(json['omega3']),
      sleepHours: serializer.fromJson<double>(json['sleepHours']),
      hungerScore: serializer.fromJson<int>(json['hungerScore']),
      energyScore: serializer.fromJson<int>(json['energyScore']),
      stressScore: serializer.fromJson<int>(json['stressScore']),
      dayLogStatus: serializer.fromJson<String>(json['dayLogStatus']),
      foodNote: serializer.fromJson<String>(json['foodNote']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'dateKey': serializer.toJson<String>(dateKey),
      'creatine': serializer.toJson<bool>(creatine),
      'electrolytes': serializer.toJson<bool>(electrolytes),
      'multivitamin': serializer.toJson<bool>(multivitamin),
      'omega3': serializer.toJson<bool>(omega3),
      'sleepHours': serializer.toJson<double>(sleepHours),
      'hungerScore': serializer.toJson<int>(hungerScore),
      'energyScore': serializer.toJson<int>(energyScore),
      'stressScore': serializer.toJson<int>(stressScore),
      'dayLogStatus': serializer.toJson<String>(dayLogStatus),
      'foodNote': serializer.toJson<String>(foodNote),
    };
  }

  DailyHabit copyWith(
          {int? id,
          String? dateKey,
          bool? creatine,
          bool? electrolytes,
          bool? multivitamin,
          bool? omega3,
          double? sleepHours,
          int? hungerScore,
          int? energyScore,
          int? stressScore,
          String? dayLogStatus,
          String? foodNote}) =>
      DailyHabit(
        id: id ?? this.id,
        dateKey: dateKey ?? this.dateKey,
        creatine: creatine ?? this.creatine,
        electrolytes: electrolytes ?? this.electrolytes,
        multivitamin: multivitamin ?? this.multivitamin,
        omega3: omega3 ?? this.omega3,
        sleepHours: sleepHours ?? this.sleepHours,
        hungerScore: hungerScore ?? this.hungerScore,
        energyScore: energyScore ?? this.energyScore,
        stressScore: stressScore ?? this.stressScore,
        dayLogStatus: dayLogStatus ?? this.dayLogStatus,
        foodNote: foodNote ?? this.foodNote,
      );
  DailyHabit copyWithCompanion(DailyHabitsCompanion data) {
    return DailyHabit(
      id: data.id.present ? data.id.value : this.id,
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      creatine: data.creatine.present ? data.creatine.value : this.creatine,
      electrolytes: data.electrolytes.present
          ? data.electrolytes.value
          : this.electrolytes,
      multivitamin: data.multivitamin.present
          ? data.multivitamin.value
          : this.multivitamin,
      omega3: data.omega3.present ? data.omega3.value : this.omega3,
      sleepHours:
          data.sleepHours.present ? data.sleepHours.value : this.sleepHours,
      hungerScore:
          data.hungerScore.present ? data.hungerScore.value : this.hungerScore,
      energyScore:
          data.energyScore.present ? data.energyScore.value : this.energyScore,
      stressScore:
          data.stressScore.present ? data.stressScore.value : this.stressScore,
      dayLogStatus: data.dayLogStatus.present
          ? data.dayLogStatus.value
          : this.dayLogStatus,
      foodNote: data.foodNote.present ? data.foodNote.value : this.foodNote,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyHabit(')
          ..write('id: $id, ')
          ..write('dateKey: $dateKey, ')
          ..write('creatine: $creatine, ')
          ..write('electrolytes: $electrolytes, ')
          ..write('multivitamin: $multivitamin, ')
          ..write('omega3: $omega3, ')
          ..write('sleepHours: $sleepHours, ')
          ..write('hungerScore: $hungerScore, ')
          ..write('energyScore: $energyScore, ')
          ..write('stressScore: $stressScore, ')
          ..write('dayLogStatus: $dayLogStatus, ')
          ..write('foodNote: $foodNote')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      dateKey,
      creatine,
      electrolytes,
      multivitamin,
      omega3,
      sleepHours,
      hungerScore,
      energyScore,
      stressScore,
      dayLogStatus,
      foodNote);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyHabit &&
          other.id == this.id &&
          other.dateKey == this.dateKey &&
          other.creatine == this.creatine &&
          other.electrolytes == this.electrolytes &&
          other.multivitamin == this.multivitamin &&
          other.omega3 == this.omega3 &&
          other.sleepHours == this.sleepHours &&
          other.hungerScore == this.hungerScore &&
          other.energyScore == this.energyScore &&
          other.stressScore == this.stressScore &&
          other.dayLogStatus == this.dayLogStatus &&
          other.foodNote == this.foodNote);
}

class DailyHabitsCompanion extends UpdateCompanion<DailyHabit> {
  final Value<int> id;
  final Value<String> dateKey;
  final Value<bool> creatine;
  final Value<bool> electrolytes;
  final Value<bool> multivitamin;
  final Value<bool> omega3;
  final Value<double> sleepHours;
  final Value<int> hungerScore;
  final Value<int> energyScore;
  final Value<int> stressScore;
  final Value<String> dayLogStatus;
  final Value<String> foodNote;
  const DailyHabitsCompanion({
    this.id = const Value.absent(),
    this.dateKey = const Value.absent(),
    this.creatine = const Value.absent(),
    this.electrolytes = const Value.absent(),
    this.multivitamin = const Value.absent(),
    this.omega3 = const Value.absent(),
    this.sleepHours = const Value.absent(),
    this.hungerScore = const Value.absent(),
    this.energyScore = const Value.absent(),
    this.stressScore = const Value.absent(),
    this.dayLogStatus = const Value.absent(),
    this.foodNote = const Value.absent(),
  });
  DailyHabitsCompanion.insert({
    this.id = const Value.absent(),
    required String dateKey,
    this.creatine = const Value.absent(),
    this.electrolytes = const Value.absent(),
    this.multivitamin = const Value.absent(),
    this.omega3 = const Value.absent(),
    this.sleepHours = const Value.absent(),
    this.hungerScore = const Value.absent(),
    this.energyScore = const Value.absent(),
    this.stressScore = const Value.absent(),
    this.dayLogStatus = const Value.absent(),
    this.foodNote = const Value.absent(),
  }) : dateKey = Value(dateKey);
  static Insertable<DailyHabit> custom({
    Expression<int>? id,
    Expression<String>? dateKey,
    Expression<bool>? creatine,
    Expression<bool>? electrolytes,
    Expression<bool>? multivitamin,
    Expression<bool>? omega3,
    Expression<double>? sleepHours,
    Expression<int>? hungerScore,
    Expression<int>? energyScore,
    Expression<int>? stressScore,
    Expression<String>? dayLogStatus,
    Expression<String>? foodNote,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dateKey != null) 'date_key': dateKey,
      if (creatine != null) 'creatine': creatine,
      if (electrolytes != null) 'electrolytes': electrolytes,
      if (multivitamin != null) 'multivitamin': multivitamin,
      if (omega3 != null) 'omega3': omega3,
      if (sleepHours != null) 'sleep_hours': sleepHours,
      if (hungerScore != null) 'hunger_score': hungerScore,
      if (energyScore != null) 'energy_score': energyScore,
      if (stressScore != null) 'stress_score': stressScore,
      if (dayLogStatus != null) 'day_log_status': dayLogStatus,
      if (foodNote != null) 'food_note': foodNote,
    });
  }

  DailyHabitsCompanion copyWith(
      {Value<int>? id,
      Value<String>? dateKey,
      Value<bool>? creatine,
      Value<bool>? electrolytes,
      Value<bool>? multivitamin,
      Value<bool>? omega3,
      Value<double>? sleepHours,
      Value<int>? hungerScore,
      Value<int>? energyScore,
      Value<int>? stressScore,
      Value<String>? dayLogStatus,
      Value<String>? foodNote}) {
    return DailyHabitsCompanion(
      id: id ?? this.id,
      dateKey: dateKey ?? this.dateKey,
      creatine: creatine ?? this.creatine,
      electrolytes: electrolytes ?? this.electrolytes,
      multivitamin: multivitamin ?? this.multivitamin,
      omega3: omega3 ?? this.omega3,
      sleepHours: sleepHours ?? this.sleepHours,
      hungerScore: hungerScore ?? this.hungerScore,
      energyScore: energyScore ?? this.energyScore,
      stressScore: stressScore ?? this.stressScore,
      dayLogStatus: dayLogStatus ?? this.dayLogStatus,
      foodNote: foodNote ?? this.foodNote,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dateKey.present) {
      map['date_key'] = Variable<String>(dateKey.value);
    }
    if (creatine.present) {
      map['creatine'] = Variable<bool>(creatine.value);
    }
    if (electrolytes.present) {
      map['electrolytes'] = Variable<bool>(electrolytes.value);
    }
    if (multivitamin.present) {
      map['multivitamin'] = Variable<bool>(multivitamin.value);
    }
    if (omega3.present) {
      map['omega3'] = Variable<bool>(omega3.value);
    }
    if (sleepHours.present) {
      map['sleep_hours'] = Variable<double>(sleepHours.value);
    }
    if (hungerScore.present) {
      map['hunger_score'] = Variable<int>(hungerScore.value);
    }
    if (energyScore.present) {
      map['energy_score'] = Variable<int>(energyScore.value);
    }
    if (stressScore.present) {
      map['stress_score'] = Variable<int>(stressScore.value);
    }
    if (dayLogStatus.present) {
      map['day_log_status'] = Variable<String>(dayLogStatus.value);
    }
    if (foodNote.present) {
      map['food_note'] = Variable<String>(foodNote.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyHabitsCompanion(')
          ..write('id: $id, ')
          ..write('dateKey: $dateKey, ')
          ..write('creatine: $creatine, ')
          ..write('electrolytes: $electrolytes, ')
          ..write('multivitamin: $multivitamin, ')
          ..write('omega3: $omega3, ')
          ..write('sleepHours: $sleepHours, ')
          ..write('hungerScore: $hungerScore, ')
          ..write('energyScore: $energyScore, ')
          ..write('stressScore: $stressScore, ')
          ..write('dayLogStatus: $dayLogStatus, ')
          ..write('foodNote: $foodNote')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UserProfilesTable userProfiles = $UserProfilesTable(this);
  late final $WeightLogsTable weightLogs = $WeightLogsTable(this);
  late final $ExpenditureLogsTable expenditureLogs =
      $ExpenditureLogsTable(this);
  late final $WeeklyProgramsTable weeklyPrograms = $WeeklyProgramsTable(this);
  late final $FoodItemsTable foodItems = $FoodItemsTable(this);
  late final $FoodLogsTable foodLogs = $FoodLogsTable(this);
  late final $StepLogsTable stepLogs = $StepLogsTable(this);
  late final $WaterLogsTable waterLogs = $WaterLogsTable(this);
  late final $FastingSessionsTable fastingSessions =
      $FastingSessionsTable(this);
  late final $BodyMeasurementsTable bodyMeasurements =
      $BodyMeasurementsTable(this);
  late final $DailyHabitsTable dailyHabits = $DailyHabitsTable(this);
  late final Index idxFoodItemsBarcode = Index('idx_food_items_barcode',
      'CREATE INDEX idx_food_items_barcode ON food_items (barcode)');
  late final Index idxFoodItemsName = Index('idx_food_items_name',
      'CREATE INDEX idx_food_items_name ON food_items (name)');
  late final Index idxFoodLogsDateKey = Index('idx_food_logs_date_key',
      'CREATE INDEX idx_food_logs_date_key ON food_logs (date_key)');
  late final Index idxWaterLogsDateKey = Index('idx_water_logs_date_key',
      'CREATE INDEX idx_water_logs_date_key ON water_logs (date_key)');
  late final ProfileDao profileDao = ProfileDao(this as AppDatabase);
  late final NutritionDao nutritionDao = NutritionDao(this as AppDatabase);
  late final ExpenditureDao expenditureDao =
      ExpenditureDao(this as AppDatabase);
  late final WellnessDao wellnessDao = WellnessDao(this as AppDatabase);
  late final MetricsDao metricsDao = MetricsDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        userProfiles,
        weightLogs,
        expenditureLogs,
        weeklyPrograms,
        foodItems,
        foodLogs,
        stepLogs,
        waterLogs,
        fastingSessions,
        bodyMeasurements,
        dailyHabits,
        idxFoodItemsBarcode,
        idxFoodItemsName,
        idxFoodLogsDateKey,
        idxWaterLogsDateKey
      ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules(
        [
          WritePropagation(
            on: TableUpdateQuery.onTableName('food_items',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('food_logs', kind: UpdateKind.update),
            ],
          ),
        ],
      );
}

typedef $$UserProfilesTableCreateCompanionBuilder = UserProfilesCompanion
    Function({
  Value<int> id,
  Value<String> name,
  Value<String> sex,
  Value<int> age,
  Value<double> heightCm,
  Value<double> activityMultiplier,
  Value<String> unitSystem,
  Value<String> goalType,
  Value<double> targetWeeklyRatePct,
  Value<String> coachingMode,
  Value<String> macroPreset,
  Value<double> proteinPerKg,
  Value<int> dailyStepGoal,
  Value<int> dailyWaterGoalMl,
  Value<bool> autoWaterGoal,
  Value<int> waterReminderIntervalMins,
  Value<bool> waterRemindersEnabled,
  Value<int> wakeStartMinutes,
  Value<int> wakeEndMinutes,
  Value<bool> highContrastMode,
  Value<String?> pinHash,
  Value<bool> onboardingCompleted,
  Value<bool> darkThemeMode,
  Value<bool> studioColorMode,
  Value<String> dashboardLayoutJson,
  Value<String> pinnedNutrientsJson,
  Value<String> chartAveragingMode,
  Value<bool> alwaysActiveSteps,
  Value<String> stepSensitivity,
  Value<double?> strideLengthCm,
  Value<double?> goalWeightKg,
});
typedef $$UserProfilesTableUpdateCompanionBuilder = UserProfilesCompanion
    Function({
  Value<int> id,
  Value<String> name,
  Value<String> sex,
  Value<int> age,
  Value<double> heightCm,
  Value<double> activityMultiplier,
  Value<String> unitSystem,
  Value<String> goalType,
  Value<double> targetWeeklyRatePct,
  Value<String> coachingMode,
  Value<String> macroPreset,
  Value<double> proteinPerKg,
  Value<int> dailyStepGoal,
  Value<int> dailyWaterGoalMl,
  Value<bool> autoWaterGoal,
  Value<int> waterReminderIntervalMins,
  Value<bool> waterRemindersEnabled,
  Value<int> wakeStartMinutes,
  Value<int> wakeEndMinutes,
  Value<bool> highContrastMode,
  Value<String?> pinHash,
  Value<bool> onboardingCompleted,
  Value<bool> darkThemeMode,
  Value<bool> studioColorMode,
  Value<String> dashboardLayoutJson,
  Value<String> pinnedNutrientsJson,
  Value<String> chartAveragingMode,
  Value<bool> alwaysActiveSteps,
  Value<String> stepSensitivity,
  Value<double?> strideLengthCm,
  Value<double?> goalWeightKg,
});

class $$UserProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sex => $composableBuilder(
      column: $table.sex, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get age => $composableBuilder(
      column: $table.age, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get heightCm => $composableBuilder(
      column: $table.heightCm, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get activityMultiplier => $composableBuilder(
      column: $table.activityMultiplier,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get unitSystem => $composableBuilder(
      column: $table.unitSystem, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get goalType => $composableBuilder(
      column: $table.goalType, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get targetWeeklyRatePct => $composableBuilder(
      column: $table.targetWeeklyRatePct,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get coachingMode => $composableBuilder(
      column: $table.coachingMode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get macroPreset => $composableBuilder(
      column: $table.macroPreset, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get proteinPerKg => $composableBuilder(
      column: $table.proteinPerKg, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get dailyStepGoal => $composableBuilder(
      column: $table.dailyStepGoal, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get dailyWaterGoalMl => $composableBuilder(
      column: $table.dailyWaterGoalMl,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get autoWaterGoal => $composableBuilder(
      column: $table.autoWaterGoal, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get waterReminderIntervalMins => $composableBuilder(
      column: $table.waterReminderIntervalMins,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get waterRemindersEnabled => $composableBuilder(
      column: $table.waterRemindersEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get wakeStartMinutes => $composableBuilder(
      column: $table.wakeStartMinutes,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get wakeEndMinutes => $composableBuilder(
      column: $table.wakeEndMinutes,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get highContrastMode => $composableBuilder(
      column: $table.highContrastMode,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get pinHash => $composableBuilder(
      column: $table.pinHash, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get onboardingCompleted => $composableBuilder(
      column: $table.onboardingCompleted,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get darkThemeMode => $composableBuilder(
      column: $table.darkThemeMode, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get studioColorMode => $composableBuilder(
      column: $table.studioColorMode,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dashboardLayoutJson => $composableBuilder(
      column: $table.dashboardLayoutJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get pinnedNutrientsJson => $composableBuilder(
      column: $table.pinnedNutrientsJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get chartAveragingMode => $composableBuilder(
      column: $table.chartAveragingMode,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get alwaysActiveSteps => $composableBuilder(
      column: $table.alwaysActiveSteps,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get stepSensitivity => $composableBuilder(
      column: $table.stepSensitivity,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get strideLengthCm => $composableBuilder(
      column: $table.strideLengthCm,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get goalWeightKg => $composableBuilder(
      column: $table.goalWeightKg, builder: (column) => ColumnFilters(column));
}

class $$UserProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sex => $composableBuilder(
      column: $table.sex, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get age => $composableBuilder(
      column: $table.age, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get heightCm => $composableBuilder(
      column: $table.heightCm, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get activityMultiplier => $composableBuilder(
      column: $table.activityMultiplier,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get unitSystem => $composableBuilder(
      column: $table.unitSystem, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get goalType => $composableBuilder(
      column: $table.goalType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get targetWeeklyRatePct => $composableBuilder(
      column: $table.targetWeeklyRatePct,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get coachingMode => $composableBuilder(
      column: $table.coachingMode,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get macroPreset => $composableBuilder(
      column: $table.macroPreset, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get proteinPerKg => $composableBuilder(
      column: $table.proteinPerKg,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get dailyStepGoal => $composableBuilder(
      column: $table.dailyStepGoal,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get dailyWaterGoalMl => $composableBuilder(
      column: $table.dailyWaterGoalMl,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get autoWaterGoal => $composableBuilder(
      column: $table.autoWaterGoal,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get waterReminderIntervalMins => $composableBuilder(
      column: $table.waterReminderIntervalMins,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get waterRemindersEnabled => $composableBuilder(
      column: $table.waterRemindersEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get wakeStartMinutes => $composableBuilder(
      column: $table.wakeStartMinutes,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get wakeEndMinutes => $composableBuilder(
      column: $table.wakeEndMinutes,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get highContrastMode => $composableBuilder(
      column: $table.highContrastMode,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get pinHash => $composableBuilder(
      column: $table.pinHash, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get onboardingCompleted => $composableBuilder(
      column: $table.onboardingCompleted,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get darkThemeMode => $composableBuilder(
      column: $table.darkThemeMode,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get studioColorMode => $composableBuilder(
      column: $table.studioColorMode,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dashboardLayoutJson => $composableBuilder(
      column: $table.dashboardLayoutJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get pinnedNutrientsJson => $composableBuilder(
      column: $table.pinnedNutrientsJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get chartAveragingMode => $composableBuilder(
      column: $table.chartAveragingMode,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get alwaysActiveSteps => $composableBuilder(
      column: $table.alwaysActiveSteps,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get stepSensitivity => $composableBuilder(
      column: $table.stepSensitivity,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get strideLengthCm => $composableBuilder(
      column: $table.strideLengthCm,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get goalWeightKg => $composableBuilder(
      column: $table.goalWeightKg,
      builder: (column) => ColumnOrderings(column));
}

class $$UserProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get sex =>
      $composableBuilder(column: $table.sex, builder: (column) => column);

  GeneratedColumn<int> get age =>
      $composableBuilder(column: $table.age, builder: (column) => column);

  GeneratedColumn<double> get heightCm =>
      $composableBuilder(column: $table.heightCm, builder: (column) => column);

  GeneratedColumn<double> get activityMultiplier => $composableBuilder(
      column: $table.activityMultiplier, builder: (column) => column);

  GeneratedColumn<String> get unitSystem => $composableBuilder(
      column: $table.unitSystem, builder: (column) => column);

  GeneratedColumn<String> get goalType =>
      $composableBuilder(column: $table.goalType, builder: (column) => column);

  GeneratedColumn<double> get targetWeeklyRatePct => $composableBuilder(
      column: $table.targetWeeklyRatePct, builder: (column) => column);

  GeneratedColumn<String> get coachingMode => $composableBuilder(
      column: $table.coachingMode, builder: (column) => column);

  GeneratedColumn<String> get macroPreset => $composableBuilder(
      column: $table.macroPreset, builder: (column) => column);

  GeneratedColumn<double> get proteinPerKg => $composableBuilder(
      column: $table.proteinPerKg, builder: (column) => column);

  GeneratedColumn<int> get dailyStepGoal => $composableBuilder(
      column: $table.dailyStepGoal, builder: (column) => column);

  GeneratedColumn<int> get dailyWaterGoalMl => $composableBuilder(
      column: $table.dailyWaterGoalMl, builder: (column) => column);

  GeneratedColumn<bool> get autoWaterGoal => $composableBuilder(
      column: $table.autoWaterGoal, builder: (column) => column);

  GeneratedColumn<int> get waterReminderIntervalMins => $composableBuilder(
      column: $table.waterReminderIntervalMins, builder: (column) => column);

  GeneratedColumn<bool> get waterRemindersEnabled => $composableBuilder(
      column: $table.waterRemindersEnabled, builder: (column) => column);

  GeneratedColumn<int> get wakeStartMinutes => $composableBuilder(
      column: $table.wakeStartMinutes, builder: (column) => column);

  GeneratedColumn<int> get wakeEndMinutes => $composableBuilder(
      column: $table.wakeEndMinutes, builder: (column) => column);

  GeneratedColumn<bool> get highContrastMode => $composableBuilder(
      column: $table.highContrastMode, builder: (column) => column);

  GeneratedColumn<String> get pinHash =>
      $composableBuilder(column: $table.pinHash, builder: (column) => column);

  GeneratedColumn<bool> get onboardingCompleted => $composableBuilder(
      column: $table.onboardingCompleted, builder: (column) => column);

  GeneratedColumn<bool> get darkThemeMode => $composableBuilder(
      column: $table.darkThemeMode, builder: (column) => column);

  GeneratedColumn<bool> get studioColorMode => $composableBuilder(
      column: $table.studioColorMode, builder: (column) => column);

  GeneratedColumn<String> get dashboardLayoutJson => $composableBuilder(
      column: $table.dashboardLayoutJson, builder: (column) => column);

  GeneratedColumn<String> get pinnedNutrientsJson => $composableBuilder(
      column: $table.pinnedNutrientsJson, builder: (column) => column);

  GeneratedColumn<String> get chartAveragingMode => $composableBuilder(
      column: $table.chartAveragingMode, builder: (column) => column);

  GeneratedColumn<bool> get alwaysActiveSteps => $composableBuilder(
      column: $table.alwaysActiveSteps, builder: (column) => column);

  GeneratedColumn<String> get stepSensitivity => $composableBuilder(
      column: $table.stepSensitivity, builder: (column) => column);

  GeneratedColumn<double> get strideLengthCm => $composableBuilder(
      column: $table.strideLengthCm, builder: (column) => column);

  GeneratedColumn<double> get goalWeightKg => $composableBuilder(
      column: $table.goalWeightKg, builder: (column) => column);
}

class $$UserProfilesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $UserProfilesTable,
    UserProfile,
    $$UserProfilesTableFilterComposer,
    $$UserProfilesTableOrderingComposer,
    $$UserProfilesTableAnnotationComposer,
    $$UserProfilesTableCreateCompanionBuilder,
    $$UserProfilesTableUpdateCompanionBuilder,
    (
      UserProfile,
      BaseReferences<_$AppDatabase, $UserProfilesTable, UserProfile>
    ),
    UserProfile,
    PrefetchHooks Function()> {
  $$UserProfilesTableTableManager(_$AppDatabase db, $UserProfilesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> sex = const Value.absent(),
            Value<int> age = const Value.absent(),
            Value<double> heightCm = const Value.absent(),
            Value<double> activityMultiplier = const Value.absent(),
            Value<String> unitSystem = const Value.absent(),
            Value<String> goalType = const Value.absent(),
            Value<double> targetWeeklyRatePct = const Value.absent(),
            Value<String> coachingMode = const Value.absent(),
            Value<String> macroPreset = const Value.absent(),
            Value<double> proteinPerKg = const Value.absent(),
            Value<int> dailyStepGoal = const Value.absent(),
            Value<int> dailyWaterGoalMl = const Value.absent(),
            Value<bool> autoWaterGoal = const Value.absent(),
            Value<int> waterReminderIntervalMins = const Value.absent(),
            Value<bool> waterRemindersEnabled = const Value.absent(),
            Value<int> wakeStartMinutes = const Value.absent(),
            Value<int> wakeEndMinutes = const Value.absent(),
            Value<bool> highContrastMode = const Value.absent(),
            Value<String?> pinHash = const Value.absent(),
            Value<bool> onboardingCompleted = const Value.absent(),
            Value<bool> darkThemeMode = const Value.absent(),
            Value<bool> studioColorMode = const Value.absent(),
            Value<String> dashboardLayoutJson = const Value.absent(),
            Value<String> pinnedNutrientsJson = const Value.absent(),
            Value<String> chartAveragingMode = const Value.absent(),
            Value<bool> alwaysActiveSteps = const Value.absent(),
            Value<String> stepSensitivity = const Value.absent(),
            Value<double?> strideLengthCm = const Value.absent(),
            Value<double?> goalWeightKg = const Value.absent(),
          }) =>
              UserProfilesCompanion(
            id: id,
            name: name,
            sex: sex,
            age: age,
            heightCm: heightCm,
            activityMultiplier: activityMultiplier,
            unitSystem: unitSystem,
            goalType: goalType,
            targetWeeklyRatePct: targetWeeklyRatePct,
            coachingMode: coachingMode,
            macroPreset: macroPreset,
            proteinPerKg: proteinPerKg,
            dailyStepGoal: dailyStepGoal,
            dailyWaterGoalMl: dailyWaterGoalMl,
            autoWaterGoal: autoWaterGoal,
            waterReminderIntervalMins: waterReminderIntervalMins,
            waterRemindersEnabled: waterRemindersEnabled,
            wakeStartMinutes: wakeStartMinutes,
            wakeEndMinutes: wakeEndMinutes,
            highContrastMode: highContrastMode,
            pinHash: pinHash,
            onboardingCompleted: onboardingCompleted,
            darkThemeMode: darkThemeMode,
            studioColorMode: studioColorMode,
            dashboardLayoutJson: dashboardLayoutJson,
            pinnedNutrientsJson: pinnedNutrientsJson,
            chartAveragingMode: chartAveragingMode,
            alwaysActiveSteps: alwaysActiveSteps,
            stepSensitivity: stepSensitivity,
            strideLengthCm: strideLengthCm,
            goalWeightKg: goalWeightKg,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> sex = const Value.absent(),
            Value<int> age = const Value.absent(),
            Value<double> heightCm = const Value.absent(),
            Value<double> activityMultiplier = const Value.absent(),
            Value<String> unitSystem = const Value.absent(),
            Value<String> goalType = const Value.absent(),
            Value<double> targetWeeklyRatePct = const Value.absent(),
            Value<String> coachingMode = const Value.absent(),
            Value<String> macroPreset = const Value.absent(),
            Value<double> proteinPerKg = const Value.absent(),
            Value<int> dailyStepGoal = const Value.absent(),
            Value<int> dailyWaterGoalMl = const Value.absent(),
            Value<bool> autoWaterGoal = const Value.absent(),
            Value<int> waterReminderIntervalMins = const Value.absent(),
            Value<bool> waterRemindersEnabled = const Value.absent(),
            Value<int> wakeStartMinutes = const Value.absent(),
            Value<int> wakeEndMinutes = const Value.absent(),
            Value<bool> highContrastMode = const Value.absent(),
            Value<String?> pinHash = const Value.absent(),
            Value<bool> onboardingCompleted = const Value.absent(),
            Value<bool> darkThemeMode = const Value.absent(),
            Value<bool> studioColorMode = const Value.absent(),
            Value<String> dashboardLayoutJson = const Value.absent(),
            Value<String> pinnedNutrientsJson = const Value.absent(),
            Value<String> chartAveragingMode = const Value.absent(),
            Value<bool> alwaysActiveSteps = const Value.absent(),
            Value<String> stepSensitivity = const Value.absent(),
            Value<double?> strideLengthCm = const Value.absent(),
            Value<double?> goalWeightKg = const Value.absent(),
          }) =>
              UserProfilesCompanion.insert(
            id: id,
            name: name,
            sex: sex,
            age: age,
            heightCm: heightCm,
            activityMultiplier: activityMultiplier,
            unitSystem: unitSystem,
            goalType: goalType,
            targetWeeklyRatePct: targetWeeklyRatePct,
            coachingMode: coachingMode,
            macroPreset: macroPreset,
            proteinPerKg: proteinPerKg,
            dailyStepGoal: dailyStepGoal,
            dailyWaterGoalMl: dailyWaterGoalMl,
            autoWaterGoal: autoWaterGoal,
            waterReminderIntervalMins: waterReminderIntervalMins,
            waterRemindersEnabled: waterRemindersEnabled,
            wakeStartMinutes: wakeStartMinutes,
            wakeEndMinutes: wakeEndMinutes,
            highContrastMode: highContrastMode,
            pinHash: pinHash,
            onboardingCompleted: onboardingCompleted,
            darkThemeMode: darkThemeMode,
            studioColorMode: studioColorMode,
            dashboardLayoutJson: dashboardLayoutJson,
            pinnedNutrientsJson: pinnedNutrientsJson,
            chartAveragingMode: chartAveragingMode,
            alwaysActiveSteps: alwaysActiveSteps,
            stepSensitivity: stepSensitivity,
            strideLengthCm: strideLengthCm,
            goalWeightKg: goalWeightKg,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$UserProfilesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $UserProfilesTable,
    UserProfile,
    $$UserProfilesTableFilterComposer,
    $$UserProfilesTableOrderingComposer,
    $$UserProfilesTableAnnotationComposer,
    $$UserProfilesTableCreateCompanionBuilder,
    $$UserProfilesTableUpdateCompanionBuilder,
    (
      UserProfile,
      BaseReferences<_$AppDatabase, $UserProfilesTable, UserProfile>
    ),
    UserProfile,
    PrefetchHooks Function()>;
typedef $$WeightLogsTableCreateCompanionBuilder = WeightLogsCompanion Function({
  Value<int> id,
  required String dateKey,
  required double rawWeightKg,
  required double trendWeightKg,
  Value<double?> bodyFatPct,
  Value<String?> note,
  Value<DateTime> createdAt,
});
typedef $$WeightLogsTableUpdateCompanionBuilder = WeightLogsCompanion Function({
  Value<int> id,
  Value<String> dateKey,
  Value<double> rawWeightKg,
  Value<double> trendWeightKg,
  Value<double?> bodyFatPct,
  Value<String?> note,
  Value<DateTime> createdAt,
});

class $$WeightLogsTableFilterComposer
    extends Composer<_$AppDatabase, $WeightLogsTable> {
  $$WeightLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dateKey => $composableBuilder(
      column: $table.dateKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get rawWeightKg => $composableBuilder(
      column: $table.rawWeightKg, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get trendWeightKg => $composableBuilder(
      column: $table.trendWeightKg, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get bodyFatPct => $composableBuilder(
      column: $table.bodyFatPct, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$WeightLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $WeightLogsTable> {
  $$WeightLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dateKey => $composableBuilder(
      column: $table.dateKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get rawWeightKg => $composableBuilder(
      column: $table.rawWeightKg, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get trendWeightKg => $composableBuilder(
      column: $table.trendWeightKg,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get bodyFatPct => $composableBuilder(
      column: $table.bodyFatPct, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$WeightLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WeightLogsTable> {
  $$WeightLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<double> get rawWeightKg => $composableBuilder(
      column: $table.rawWeightKg, builder: (column) => column);

  GeneratedColumn<double> get trendWeightKg => $composableBuilder(
      column: $table.trendWeightKg, builder: (column) => column);

  GeneratedColumn<double> get bodyFatPct => $composableBuilder(
      column: $table.bodyFatPct, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$WeightLogsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $WeightLogsTable,
    WeightLog,
    $$WeightLogsTableFilterComposer,
    $$WeightLogsTableOrderingComposer,
    $$WeightLogsTableAnnotationComposer,
    $$WeightLogsTableCreateCompanionBuilder,
    $$WeightLogsTableUpdateCompanionBuilder,
    (WeightLog, BaseReferences<_$AppDatabase, $WeightLogsTable, WeightLog>),
    WeightLog,
    PrefetchHooks Function()> {
  $$WeightLogsTableTableManager(_$AppDatabase db, $WeightLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WeightLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WeightLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WeightLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> dateKey = const Value.absent(),
            Value<double> rawWeightKg = const Value.absent(),
            Value<double> trendWeightKg = const Value.absent(),
            Value<double?> bodyFatPct = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              WeightLogsCompanion(
            id: id,
            dateKey: dateKey,
            rawWeightKg: rawWeightKg,
            trendWeightKg: trendWeightKg,
            bodyFatPct: bodyFatPct,
            note: note,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String dateKey,
            required double rawWeightKg,
            required double trendWeightKg,
            Value<double?> bodyFatPct = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              WeightLogsCompanion.insert(
            id: id,
            dateKey: dateKey,
            rawWeightKg: rawWeightKg,
            trendWeightKg: trendWeightKg,
            bodyFatPct: bodyFatPct,
            note: note,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$WeightLogsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $WeightLogsTable,
    WeightLog,
    $$WeightLogsTableFilterComposer,
    $$WeightLogsTableOrderingComposer,
    $$WeightLogsTableAnnotationComposer,
    $$WeightLogsTableCreateCompanionBuilder,
    $$WeightLogsTableUpdateCompanionBuilder,
    (WeightLog, BaseReferences<_$AppDatabase, $WeightLogsTable, WeightLog>),
    WeightLog,
    PrefetchHooks Function()>;
typedef $$ExpenditureLogsTableCreateCompanionBuilder = ExpenditureLogsCompanion
    Function({
  Value<int> id,
  required String dateKey,
  required double expenditureKcal,
  required double confidenceScore,
  required double rolling14dIntakeKcal,
  required double rolling14dWeightDeltaKg,
  Value<bool> isCheckIn,
});
typedef $$ExpenditureLogsTableUpdateCompanionBuilder = ExpenditureLogsCompanion
    Function({
  Value<int> id,
  Value<String> dateKey,
  Value<double> expenditureKcal,
  Value<double> confidenceScore,
  Value<double> rolling14dIntakeKcal,
  Value<double> rolling14dWeightDeltaKg,
  Value<bool> isCheckIn,
});

class $$ExpenditureLogsTableFilterComposer
    extends Composer<_$AppDatabase, $ExpenditureLogsTable> {
  $$ExpenditureLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dateKey => $composableBuilder(
      column: $table.dateKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get expenditureKcal => $composableBuilder(
      column: $table.expenditureKcal,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get confidenceScore => $composableBuilder(
      column: $table.confidenceScore,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get rolling14dIntakeKcal => $composableBuilder(
      column: $table.rolling14dIntakeKcal,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get rolling14dWeightDeltaKg => $composableBuilder(
      column: $table.rolling14dWeightDeltaKg,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isCheckIn => $composableBuilder(
      column: $table.isCheckIn, builder: (column) => ColumnFilters(column));
}

class $$ExpenditureLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpenditureLogsTable> {
  $$ExpenditureLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dateKey => $composableBuilder(
      column: $table.dateKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get expenditureKcal => $composableBuilder(
      column: $table.expenditureKcal,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get confidenceScore => $composableBuilder(
      column: $table.confidenceScore,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get rolling14dIntakeKcal => $composableBuilder(
      column: $table.rolling14dIntakeKcal,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get rolling14dWeightDeltaKg => $composableBuilder(
      column: $table.rolling14dWeightDeltaKg,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isCheckIn => $composableBuilder(
      column: $table.isCheckIn, builder: (column) => ColumnOrderings(column));
}

class $$ExpenditureLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpenditureLogsTable> {
  $$ExpenditureLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<double> get expenditureKcal => $composableBuilder(
      column: $table.expenditureKcal, builder: (column) => column);

  GeneratedColumn<double> get confidenceScore => $composableBuilder(
      column: $table.confidenceScore, builder: (column) => column);

  GeneratedColumn<double> get rolling14dIntakeKcal => $composableBuilder(
      column: $table.rolling14dIntakeKcal, builder: (column) => column);

  GeneratedColumn<double> get rolling14dWeightDeltaKg => $composableBuilder(
      column: $table.rolling14dWeightDeltaKg, builder: (column) => column);

  GeneratedColumn<bool> get isCheckIn =>
      $composableBuilder(column: $table.isCheckIn, builder: (column) => column);
}

class $$ExpenditureLogsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ExpenditureLogsTable,
    ExpenditureLog,
    $$ExpenditureLogsTableFilterComposer,
    $$ExpenditureLogsTableOrderingComposer,
    $$ExpenditureLogsTableAnnotationComposer,
    $$ExpenditureLogsTableCreateCompanionBuilder,
    $$ExpenditureLogsTableUpdateCompanionBuilder,
    (
      ExpenditureLog,
      BaseReferences<_$AppDatabase, $ExpenditureLogsTable, ExpenditureLog>
    ),
    ExpenditureLog,
    PrefetchHooks Function()> {
  $$ExpenditureLogsTableTableManager(
      _$AppDatabase db, $ExpenditureLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpenditureLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpenditureLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpenditureLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> dateKey = const Value.absent(),
            Value<double> expenditureKcal = const Value.absent(),
            Value<double> confidenceScore = const Value.absent(),
            Value<double> rolling14dIntakeKcal = const Value.absent(),
            Value<double> rolling14dWeightDeltaKg = const Value.absent(),
            Value<bool> isCheckIn = const Value.absent(),
          }) =>
              ExpenditureLogsCompanion(
            id: id,
            dateKey: dateKey,
            expenditureKcal: expenditureKcal,
            confidenceScore: confidenceScore,
            rolling14dIntakeKcal: rolling14dIntakeKcal,
            rolling14dWeightDeltaKg: rolling14dWeightDeltaKg,
            isCheckIn: isCheckIn,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String dateKey,
            required double expenditureKcal,
            required double confidenceScore,
            required double rolling14dIntakeKcal,
            required double rolling14dWeightDeltaKg,
            Value<bool> isCheckIn = const Value.absent(),
          }) =>
              ExpenditureLogsCompanion.insert(
            id: id,
            dateKey: dateKey,
            expenditureKcal: expenditureKcal,
            confidenceScore: confidenceScore,
            rolling14dIntakeKcal: rolling14dIntakeKcal,
            rolling14dWeightDeltaKg: rolling14dWeightDeltaKg,
            isCheckIn: isCheckIn,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ExpenditureLogsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ExpenditureLogsTable,
    ExpenditureLog,
    $$ExpenditureLogsTableFilterComposer,
    $$ExpenditureLogsTableOrderingComposer,
    $$ExpenditureLogsTableAnnotationComposer,
    $$ExpenditureLogsTableCreateCompanionBuilder,
    $$ExpenditureLogsTableUpdateCompanionBuilder,
    (
      ExpenditureLog,
      BaseReferences<_$AppDatabase, $ExpenditureLogsTable, ExpenditureLog>
    ),
    ExpenditureLog,
    PrefetchHooks Function()>;
typedef $$WeeklyProgramsTableCreateCompanionBuilder = WeeklyProgramsCompanion
    Function({
  Value<int> id,
  required String weekStartDateKey,
  required int baseCalories,
  required int proteinG,
  required int carbsG,
  required int fatG,
  Value<String> dayMultipliersJson,
});
typedef $$WeeklyProgramsTableUpdateCompanionBuilder = WeeklyProgramsCompanion
    Function({
  Value<int> id,
  Value<String> weekStartDateKey,
  Value<int> baseCalories,
  Value<int> proteinG,
  Value<int> carbsG,
  Value<int> fatG,
  Value<String> dayMultipliersJson,
});

class $$WeeklyProgramsTableFilterComposer
    extends Composer<_$AppDatabase, $WeeklyProgramsTable> {
  $$WeeklyProgramsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get weekStartDateKey => $composableBuilder(
      column: $table.weekStartDateKey,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get baseCalories => $composableBuilder(
      column: $table.baseCalories, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get proteinG => $composableBuilder(
      column: $table.proteinG, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get carbsG => $composableBuilder(
      column: $table.carbsG, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get fatG => $composableBuilder(
      column: $table.fatG, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dayMultipliersJson => $composableBuilder(
      column: $table.dayMultipliersJson,
      builder: (column) => ColumnFilters(column));
}

class $$WeeklyProgramsTableOrderingComposer
    extends Composer<_$AppDatabase, $WeeklyProgramsTable> {
  $$WeeklyProgramsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get weekStartDateKey => $composableBuilder(
      column: $table.weekStartDateKey,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get baseCalories => $composableBuilder(
      column: $table.baseCalories,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get proteinG => $composableBuilder(
      column: $table.proteinG, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get carbsG => $composableBuilder(
      column: $table.carbsG, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get fatG => $composableBuilder(
      column: $table.fatG, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dayMultipliersJson => $composableBuilder(
      column: $table.dayMultipliersJson,
      builder: (column) => ColumnOrderings(column));
}

class $$WeeklyProgramsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WeeklyProgramsTable> {
  $$WeeklyProgramsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get weekStartDateKey => $composableBuilder(
      column: $table.weekStartDateKey, builder: (column) => column);

  GeneratedColumn<int> get baseCalories => $composableBuilder(
      column: $table.baseCalories, builder: (column) => column);

  GeneratedColumn<int> get proteinG =>
      $composableBuilder(column: $table.proteinG, builder: (column) => column);

  GeneratedColumn<int> get carbsG =>
      $composableBuilder(column: $table.carbsG, builder: (column) => column);

  GeneratedColumn<int> get fatG =>
      $composableBuilder(column: $table.fatG, builder: (column) => column);

  GeneratedColumn<String> get dayMultipliersJson => $composableBuilder(
      column: $table.dayMultipliersJson, builder: (column) => column);
}

class $$WeeklyProgramsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $WeeklyProgramsTable,
    WeeklyProgram,
    $$WeeklyProgramsTableFilterComposer,
    $$WeeklyProgramsTableOrderingComposer,
    $$WeeklyProgramsTableAnnotationComposer,
    $$WeeklyProgramsTableCreateCompanionBuilder,
    $$WeeklyProgramsTableUpdateCompanionBuilder,
    (
      WeeklyProgram,
      BaseReferences<_$AppDatabase, $WeeklyProgramsTable, WeeklyProgram>
    ),
    WeeklyProgram,
    PrefetchHooks Function()> {
  $$WeeklyProgramsTableTableManager(
      _$AppDatabase db, $WeeklyProgramsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WeeklyProgramsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WeeklyProgramsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WeeklyProgramsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> weekStartDateKey = const Value.absent(),
            Value<int> baseCalories = const Value.absent(),
            Value<int> proteinG = const Value.absent(),
            Value<int> carbsG = const Value.absent(),
            Value<int> fatG = const Value.absent(),
            Value<String> dayMultipliersJson = const Value.absent(),
          }) =>
              WeeklyProgramsCompanion(
            id: id,
            weekStartDateKey: weekStartDateKey,
            baseCalories: baseCalories,
            proteinG: proteinG,
            carbsG: carbsG,
            fatG: fatG,
            dayMultipliersJson: dayMultipliersJson,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String weekStartDateKey,
            required int baseCalories,
            required int proteinG,
            required int carbsG,
            required int fatG,
            Value<String> dayMultipliersJson = const Value.absent(),
          }) =>
              WeeklyProgramsCompanion.insert(
            id: id,
            weekStartDateKey: weekStartDateKey,
            baseCalories: baseCalories,
            proteinG: proteinG,
            carbsG: carbsG,
            fatG: fatG,
            dayMultipliersJson: dayMultipliersJson,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$WeeklyProgramsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $WeeklyProgramsTable,
    WeeklyProgram,
    $$WeeklyProgramsTableFilterComposer,
    $$WeeklyProgramsTableOrderingComposer,
    $$WeeklyProgramsTableAnnotationComposer,
    $$WeeklyProgramsTableCreateCompanionBuilder,
    $$WeeklyProgramsTableUpdateCompanionBuilder,
    (
      WeeklyProgram,
      BaseReferences<_$AppDatabase, $WeeklyProgramsTable, WeeklyProgram>
    ),
    WeeklyProgram,
    PrefetchHooks Function()>;
typedef $$FoodItemsTableCreateCompanionBuilder = FoodItemsCompanion Function({
  Value<int> id,
  Value<String?> externalId,
  Value<String?> barcode,
  required String name,
  Value<String?> brand,
  Value<String> category,
  Value<double> defaultServingG,
  Value<String> servingLabel,
  required double kcalPer100g,
  required double proteinPer100g,
  required double carbsPer100g,
  required double fatPer100g,
  Value<double> fiberPer100g,
  Value<double> sugarPer100g,
  Value<double> satFatPer100g,
  Value<double> sodiumMgPer100g,
  Value<double> potassiumMgPer100g,
  Value<double> magnesiumMgPer100g,
  Value<double> calciumMgPer100g,
  Value<double> ironMgPer100g,
  Value<double> zincMgPer100g,
  Value<double> vitAMcgPer100g,
  Value<double> vitCMgPer100g,
  Value<double> vitDMcgPer100g,
  Value<double> vitB12McgPer100g,
  Value<bool> isCustom,
  Value<bool> isRecipe,
  Value<String?> recipeIngredientsJson,
  Value<bool> isFavorite,
  Value<int> useCount,
  Value<DateTime?> lastUsedAt,
});
typedef $$FoodItemsTableUpdateCompanionBuilder = FoodItemsCompanion Function({
  Value<int> id,
  Value<String?> externalId,
  Value<String?> barcode,
  Value<String> name,
  Value<String?> brand,
  Value<String> category,
  Value<double> defaultServingG,
  Value<String> servingLabel,
  Value<double> kcalPer100g,
  Value<double> proteinPer100g,
  Value<double> carbsPer100g,
  Value<double> fatPer100g,
  Value<double> fiberPer100g,
  Value<double> sugarPer100g,
  Value<double> satFatPer100g,
  Value<double> sodiumMgPer100g,
  Value<double> potassiumMgPer100g,
  Value<double> magnesiumMgPer100g,
  Value<double> calciumMgPer100g,
  Value<double> ironMgPer100g,
  Value<double> zincMgPer100g,
  Value<double> vitAMcgPer100g,
  Value<double> vitCMgPer100g,
  Value<double> vitDMcgPer100g,
  Value<double> vitB12McgPer100g,
  Value<bool> isCustom,
  Value<bool> isRecipe,
  Value<String?> recipeIngredientsJson,
  Value<bool> isFavorite,
  Value<int> useCount,
  Value<DateTime?> lastUsedAt,
});

final class $$FoodItemsTableReferences
    extends BaseReferences<_$AppDatabase, $FoodItemsTable, FoodItem> {
  $$FoodItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$FoodLogsTable, List<FoodLog>> _foodLogsRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.foodLogs,
          aliasName:
              $_aliasNameGenerator(db.foodItems.id, db.foodLogs.foodItemId));

  $$FoodLogsTableProcessedTableManager get foodLogsRefs {
    final manager = $$FoodLogsTableTableManager($_db, $_db.foodLogs)
        .filter((f) => f.foodItemId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_foodLogsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$FoodItemsTableFilterComposer
    extends Composer<_$AppDatabase, $FoodItemsTable> {
  $$FoodItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get externalId => $composableBuilder(
      column: $table.externalId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get barcode => $composableBuilder(
      column: $table.barcode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get brand => $composableBuilder(
      column: $table.brand, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get defaultServingG => $composableBuilder(
      column: $table.defaultServingG,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get servingLabel => $composableBuilder(
      column: $table.servingLabel, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get kcalPer100g => $composableBuilder(
      column: $table.kcalPer100g, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get proteinPer100g => $composableBuilder(
      column: $table.proteinPer100g,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get carbsPer100g => $composableBuilder(
      column: $table.carbsPer100g, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get fatPer100g => $composableBuilder(
      column: $table.fatPer100g, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get fiberPer100g => $composableBuilder(
      column: $table.fiberPer100g, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get sugarPer100g => $composableBuilder(
      column: $table.sugarPer100g, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get satFatPer100g => $composableBuilder(
      column: $table.satFatPer100g, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get sodiumMgPer100g => $composableBuilder(
      column: $table.sodiumMgPer100g,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get potassiumMgPer100g => $composableBuilder(
      column: $table.potassiumMgPer100g,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get magnesiumMgPer100g => $composableBuilder(
      column: $table.magnesiumMgPer100g,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get calciumMgPer100g => $composableBuilder(
      column: $table.calciumMgPer100g,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get ironMgPer100g => $composableBuilder(
      column: $table.ironMgPer100g, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get zincMgPer100g => $composableBuilder(
      column: $table.zincMgPer100g, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get vitAMcgPer100g => $composableBuilder(
      column: $table.vitAMcgPer100g,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get vitCMgPer100g => $composableBuilder(
      column: $table.vitCMgPer100g, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get vitDMcgPer100g => $composableBuilder(
      column: $table.vitDMcgPer100g,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get vitB12McgPer100g => $composableBuilder(
      column: $table.vitB12McgPer100g,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isCustom => $composableBuilder(
      column: $table.isCustom, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isRecipe => $composableBuilder(
      column: $table.isRecipe, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get recipeIngredientsJson => $composableBuilder(
      column: $table.recipeIngredientsJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isFavorite => $composableBuilder(
      column: $table.isFavorite, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get useCount => $composableBuilder(
      column: $table.useCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastUsedAt => $composableBuilder(
      column: $table.lastUsedAt, builder: (column) => ColumnFilters(column));

  Expression<bool> foodLogsRefs(
      Expression<bool> Function($$FoodLogsTableFilterComposer f) f) {
    final $$FoodLogsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.foodLogs,
        getReferencedColumn: (t) => t.foodItemId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$FoodLogsTableFilterComposer(
              $db: $db,
              $table: $db.foodLogs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$FoodItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $FoodItemsTable> {
  $$FoodItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get externalId => $composableBuilder(
      column: $table.externalId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get barcode => $composableBuilder(
      column: $table.barcode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get brand => $composableBuilder(
      column: $table.brand, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get defaultServingG => $composableBuilder(
      column: $table.defaultServingG,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get servingLabel => $composableBuilder(
      column: $table.servingLabel,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get kcalPer100g => $composableBuilder(
      column: $table.kcalPer100g, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get proteinPer100g => $composableBuilder(
      column: $table.proteinPer100g,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get carbsPer100g => $composableBuilder(
      column: $table.carbsPer100g,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get fatPer100g => $composableBuilder(
      column: $table.fatPer100g, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get fiberPer100g => $composableBuilder(
      column: $table.fiberPer100g,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get sugarPer100g => $composableBuilder(
      column: $table.sugarPer100g,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get satFatPer100g => $composableBuilder(
      column: $table.satFatPer100g,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get sodiumMgPer100g => $composableBuilder(
      column: $table.sodiumMgPer100g,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get potassiumMgPer100g => $composableBuilder(
      column: $table.potassiumMgPer100g,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get magnesiumMgPer100g => $composableBuilder(
      column: $table.magnesiumMgPer100g,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get calciumMgPer100g => $composableBuilder(
      column: $table.calciumMgPer100g,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get ironMgPer100g => $composableBuilder(
      column: $table.ironMgPer100g,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get zincMgPer100g => $composableBuilder(
      column: $table.zincMgPer100g,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get vitAMcgPer100g => $composableBuilder(
      column: $table.vitAMcgPer100g,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get vitCMgPer100g => $composableBuilder(
      column: $table.vitCMgPer100g,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get vitDMcgPer100g => $composableBuilder(
      column: $table.vitDMcgPer100g,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get vitB12McgPer100g => $composableBuilder(
      column: $table.vitB12McgPer100g,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isCustom => $composableBuilder(
      column: $table.isCustom, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isRecipe => $composableBuilder(
      column: $table.isRecipe, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get recipeIngredientsJson => $composableBuilder(
      column: $table.recipeIngredientsJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
      column: $table.isFavorite, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get useCount => $composableBuilder(
      column: $table.useCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastUsedAt => $composableBuilder(
      column: $table.lastUsedAt, builder: (column) => ColumnOrderings(column));
}

class $$FoodItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FoodItemsTable> {
  $$FoodItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get externalId => $composableBuilder(
      column: $table.externalId, builder: (column) => column);

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get brand =>
      $composableBuilder(column: $table.brand, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<double> get defaultServingG => $composableBuilder(
      column: $table.defaultServingG, builder: (column) => column);

  GeneratedColumn<String> get servingLabel => $composableBuilder(
      column: $table.servingLabel, builder: (column) => column);

  GeneratedColumn<double> get kcalPer100g => $composableBuilder(
      column: $table.kcalPer100g, builder: (column) => column);

  GeneratedColumn<double> get proteinPer100g => $composableBuilder(
      column: $table.proteinPer100g, builder: (column) => column);

  GeneratedColumn<double> get carbsPer100g => $composableBuilder(
      column: $table.carbsPer100g, builder: (column) => column);

  GeneratedColumn<double> get fatPer100g => $composableBuilder(
      column: $table.fatPer100g, builder: (column) => column);

  GeneratedColumn<double> get fiberPer100g => $composableBuilder(
      column: $table.fiberPer100g, builder: (column) => column);

  GeneratedColumn<double> get sugarPer100g => $composableBuilder(
      column: $table.sugarPer100g, builder: (column) => column);

  GeneratedColumn<double> get satFatPer100g => $composableBuilder(
      column: $table.satFatPer100g, builder: (column) => column);

  GeneratedColumn<double> get sodiumMgPer100g => $composableBuilder(
      column: $table.sodiumMgPer100g, builder: (column) => column);

  GeneratedColumn<double> get potassiumMgPer100g => $composableBuilder(
      column: $table.potassiumMgPer100g, builder: (column) => column);

  GeneratedColumn<double> get magnesiumMgPer100g => $composableBuilder(
      column: $table.magnesiumMgPer100g, builder: (column) => column);

  GeneratedColumn<double> get calciumMgPer100g => $composableBuilder(
      column: $table.calciumMgPer100g, builder: (column) => column);

  GeneratedColumn<double> get ironMgPer100g => $composableBuilder(
      column: $table.ironMgPer100g, builder: (column) => column);

  GeneratedColumn<double> get zincMgPer100g => $composableBuilder(
      column: $table.zincMgPer100g, builder: (column) => column);

  GeneratedColumn<double> get vitAMcgPer100g => $composableBuilder(
      column: $table.vitAMcgPer100g, builder: (column) => column);

  GeneratedColumn<double> get vitCMgPer100g => $composableBuilder(
      column: $table.vitCMgPer100g, builder: (column) => column);

  GeneratedColumn<double> get vitDMcgPer100g => $composableBuilder(
      column: $table.vitDMcgPer100g, builder: (column) => column);

  GeneratedColumn<double> get vitB12McgPer100g => $composableBuilder(
      column: $table.vitB12McgPer100g, builder: (column) => column);

  GeneratedColumn<bool> get isCustom =>
      $composableBuilder(column: $table.isCustom, builder: (column) => column);

  GeneratedColumn<bool> get isRecipe =>
      $composableBuilder(column: $table.isRecipe, builder: (column) => column);

  GeneratedColumn<String> get recipeIngredientsJson => $composableBuilder(
      column: $table.recipeIngredientsJson, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
      column: $table.isFavorite, builder: (column) => column);

  GeneratedColumn<int> get useCount =>
      $composableBuilder(column: $table.useCount, builder: (column) => column);

  GeneratedColumn<DateTime> get lastUsedAt => $composableBuilder(
      column: $table.lastUsedAt, builder: (column) => column);

  Expression<T> foodLogsRefs<T extends Object>(
      Expression<T> Function($$FoodLogsTableAnnotationComposer a) f) {
    final $$FoodLogsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.foodLogs,
        getReferencedColumn: (t) => t.foodItemId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$FoodLogsTableAnnotationComposer(
              $db: $db,
              $table: $db.foodLogs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$FoodItemsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $FoodItemsTable,
    FoodItem,
    $$FoodItemsTableFilterComposer,
    $$FoodItemsTableOrderingComposer,
    $$FoodItemsTableAnnotationComposer,
    $$FoodItemsTableCreateCompanionBuilder,
    $$FoodItemsTableUpdateCompanionBuilder,
    (FoodItem, $$FoodItemsTableReferences),
    FoodItem,
    PrefetchHooks Function({bool foodLogsRefs})> {
  $$FoodItemsTableTableManager(_$AppDatabase db, $FoodItemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FoodItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FoodItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FoodItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String?> externalId = const Value.absent(),
            Value<String?> barcode = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> brand = const Value.absent(),
            Value<String> category = const Value.absent(),
            Value<double> defaultServingG = const Value.absent(),
            Value<String> servingLabel = const Value.absent(),
            Value<double> kcalPer100g = const Value.absent(),
            Value<double> proteinPer100g = const Value.absent(),
            Value<double> carbsPer100g = const Value.absent(),
            Value<double> fatPer100g = const Value.absent(),
            Value<double> fiberPer100g = const Value.absent(),
            Value<double> sugarPer100g = const Value.absent(),
            Value<double> satFatPer100g = const Value.absent(),
            Value<double> sodiumMgPer100g = const Value.absent(),
            Value<double> potassiumMgPer100g = const Value.absent(),
            Value<double> magnesiumMgPer100g = const Value.absent(),
            Value<double> calciumMgPer100g = const Value.absent(),
            Value<double> ironMgPer100g = const Value.absent(),
            Value<double> zincMgPer100g = const Value.absent(),
            Value<double> vitAMcgPer100g = const Value.absent(),
            Value<double> vitCMgPer100g = const Value.absent(),
            Value<double> vitDMcgPer100g = const Value.absent(),
            Value<double> vitB12McgPer100g = const Value.absent(),
            Value<bool> isCustom = const Value.absent(),
            Value<bool> isRecipe = const Value.absent(),
            Value<String?> recipeIngredientsJson = const Value.absent(),
            Value<bool> isFavorite = const Value.absent(),
            Value<int> useCount = const Value.absent(),
            Value<DateTime?> lastUsedAt = const Value.absent(),
          }) =>
              FoodItemsCompanion(
            id: id,
            externalId: externalId,
            barcode: barcode,
            name: name,
            brand: brand,
            category: category,
            defaultServingG: defaultServingG,
            servingLabel: servingLabel,
            kcalPer100g: kcalPer100g,
            proteinPer100g: proteinPer100g,
            carbsPer100g: carbsPer100g,
            fatPer100g: fatPer100g,
            fiberPer100g: fiberPer100g,
            sugarPer100g: sugarPer100g,
            satFatPer100g: satFatPer100g,
            sodiumMgPer100g: sodiumMgPer100g,
            potassiumMgPer100g: potassiumMgPer100g,
            magnesiumMgPer100g: magnesiumMgPer100g,
            calciumMgPer100g: calciumMgPer100g,
            ironMgPer100g: ironMgPer100g,
            zincMgPer100g: zincMgPer100g,
            vitAMcgPer100g: vitAMcgPer100g,
            vitCMgPer100g: vitCMgPer100g,
            vitDMcgPer100g: vitDMcgPer100g,
            vitB12McgPer100g: vitB12McgPer100g,
            isCustom: isCustom,
            isRecipe: isRecipe,
            recipeIngredientsJson: recipeIngredientsJson,
            isFavorite: isFavorite,
            useCount: useCount,
            lastUsedAt: lastUsedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String?> externalId = const Value.absent(),
            Value<String?> barcode = const Value.absent(),
            required String name,
            Value<String?> brand = const Value.absent(),
            Value<String> category = const Value.absent(),
            Value<double> defaultServingG = const Value.absent(),
            Value<String> servingLabel = const Value.absent(),
            required double kcalPer100g,
            required double proteinPer100g,
            required double carbsPer100g,
            required double fatPer100g,
            Value<double> fiberPer100g = const Value.absent(),
            Value<double> sugarPer100g = const Value.absent(),
            Value<double> satFatPer100g = const Value.absent(),
            Value<double> sodiumMgPer100g = const Value.absent(),
            Value<double> potassiumMgPer100g = const Value.absent(),
            Value<double> magnesiumMgPer100g = const Value.absent(),
            Value<double> calciumMgPer100g = const Value.absent(),
            Value<double> ironMgPer100g = const Value.absent(),
            Value<double> zincMgPer100g = const Value.absent(),
            Value<double> vitAMcgPer100g = const Value.absent(),
            Value<double> vitCMgPer100g = const Value.absent(),
            Value<double> vitDMcgPer100g = const Value.absent(),
            Value<double> vitB12McgPer100g = const Value.absent(),
            Value<bool> isCustom = const Value.absent(),
            Value<bool> isRecipe = const Value.absent(),
            Value<String?> recipeIngredientsJson = const Value.absent(),
            Value<bool> isFavorite = const Value.absent(),
            Value<int> useCount = const Value.absent(),
            Value<DateTime?> lastUsedAt = const Value.absent(),
          }) =>
              FoodItemsCompanion.insert(
            id: id,
            externalId: externalId,
            barcode: barcode,
            name: name,
            brand: brand,
            category: category,
            defaultServingG: defaultServingG,
            servingLabel: servingLabel,
            kcalPer100g: kcalPer100g,
            proteinPer100g: proteinPer100g,
            carbsPer100g: carbsPer100g,
            fatPer100g: fatPer100g,
            fiberPer100g: fiberPer100g,
            sugarPer100g: sugarPer100g,
            satFatPer100g: satFatPer100g,
            sodiumMgPer100g: sodiumMgPer100g,
            potassiumMgPer100g: potassiumMgPer100g,
            magnesiumMgPer100g: magnesiumMgPer100g,
            calciumMgPer100g: calciumMgPer100g,
            ironMgPer100g: ironMgPer100g,
            zincMgPer100g: zincMgPer100g,
            vitAMcgPer100g: vitAMcgPer100g,
            vitCMgPer100g: vitCMgPer100g,
            vitDMcgPer100g: vitDMcgPer100g,
            vitB12McgPer100g: vitB12McgPer100g,
            isCustom: isCustom,
            isRecipe: isRecipe,
            recipeIngredientsJson: recipeIngredientsJson,
            isFavorite: isFavorite,
            useCount: useCount,
            lastUsedAt: lastUsedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$FoodItemsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({foodLogsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (foodLogsRefs) db.foodLogs],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (foodLogsRefs)
                    await $_getPrefetchedData<FoodItem, $FoodItemsTable,
                            FoodLog>(
                        currentTable: table,
                        referencedTable:
                            $$FoodItemsTableReferences._foodLogsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$FoodItemsTableReferences(db, table, p0)
                                .foodLogsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.foodItemId == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$FoodItemsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $FoodItemsTable,
    FoodItem,
    $$FoodItemsTableFilterComposer,
    $$FoodItemsTableOrderingComposer,
    $$FoodItemsTableAnnotationComposer,
    $$FoodItemsTableCreateCompanionBuilder,
    $$FoodItemsTableUpdateCompanionBuilder,
    (FoodItem, $$FoodItemsTableReferences),
    FoodItem,
    PrefetchHooks Function({bool foodLogsRefs})>;
typedef $$FoodLogsTableCreateCompanionBuilder = FoodLogsCompanion Function({
  Value<int> id,
  required String dateKey,
  required int hourSlot,
  Value<String> mealLabel,
  Value<int?> foodItemId,
  required String foodNameSnapshot,
  required double quantityG,
  required double calories,
  required double proteinG,
  required double carbsG,
  required double fatG,
  Value<double> fiberG,
  Value<String> microsJson,
  Value<DateTime> loggedAt,
});
typedef $$FoodLogsTableUpdateCompanionBuilder = FoodLogsCompanion Function({
  Value<int> id,
  Value<String> dateKey,
  Value<int> hourSlot,
  Value<String> mealLabel,
  Value<int?> foodItemId,
  Value<String> foodNameSnapshot,
  Value<double> quantityG,
  Value<double> calories,
  Value<double> proteinG,
  Value<double> carbsG,
  Value<double> fatG,
  Value<double> fiberG,
  Value<String> microsJson,
  Value<DateTime> loggedAt,
});

final class $$FoodLogsTableReferences
    extends BaseReferences<_$AppDatabase, $FoodLogsTable, FoodLog> {
  $$FoodLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FoodItemsTable _foodItemIdTable(_$AppDatabase db) =>
      db.foodItems.createAlias(
          $_aliasNameGenerator(db.foodLogs.foodItemId, db.foodItems.id));

  $$FoodItemsTableProcessedTableManager? get foodItemId {
    final $_column = $_itemColumn<int>('food_item_id');
    if ($_column == null) return null;
    final manager = $$FoodItemsTableTableManager($_db, $_db.foodItems)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_foodItemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$FoodLogsTableFilterComposer
    extends Composer<_$AppDatabase, $FoodLogsTable> {
  $$FoodLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dateKey => $composableBuilder(
      column: $table.dateKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get hourSlot => $composableBuilder(
      column: $table.hourSlot, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get mealLabel => $composableBuilder(
      column: $table.mealLabel, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get foodNameSnapshot => $composableBuilder(
      column: $table.foodNameSnapshot,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get quantityG => $composableBuilder(
      column: $table.quantityG, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get calories => $composableBuilder(
      column: $table.calories, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get proteinG => $composableBuilder(
      column: $table.proteinG, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get carbsG => $composableBuilder(
      column: $table.carbsG, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get fatG => $composableBuilder(
      column: $table.fatG, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get fiberG => $composableBuilder(
      column: $table.fiberG, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get microsJson => $composableBuilder(
      column: $table.microsJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get loggedAt => $composableBuilder(
      column: $table.loggedAt, builder: (column) => ColumnFilters(column));

  $$FoodItemsTableFilterComposer get foodItemId {
    final $$FoodItemsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.foodItemId,
        referencedTable: $db.foodItems,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$FoodItemsTableFilterComposer(
              $db: $db,
              $table: $db.foodItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$FoodLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $FoodLogsTable> {
  $$FoodLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dateKey => $composableBuilder(
      column: $table.dateKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get hourSlot => $composableBuilder(
      column: $table.hourSlot, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get mealLabel => $composableBuilder(
      column: $table.mealLabel, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get foodNameSnapshot => $composableBuilder(
      column: $table.foodNameSnapshot,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get quantityG => $composableBuilder(
      column: $table.quantityG, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get calories => $composableBuilder(
      column: $table.calories, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get proteinG => $composableBuilder(
      column: $table.proteinG, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get carbsG => $composableBuilder(
      column: $table.carbsG, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get fatG => $composableBuilder(
      column: $table.fatG, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get fiberG => $composableBuilder(
      column: $table.fiberG, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get microsJson => $composableBuilder(
      column: $table.microsJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get loggedAt => $composableBuilder(
      column: $table.loggedAt, builder: (column) => ColumnOrderings(column));

  $$FoodItemsTableOrderingComposer get foodItemId {
    final $$FoodItemsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.foodItemId,
        referencedTable: $db.foodItems,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$FoodItemsTableOrderingComposer(
              $db: $db,
              $table: $db.foodItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$FoodLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FoodLogsTable> {
  $$FoodLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<int> get hourSlot =>
      $composableBuilder(column: $table.hourSlot, builder: (column) => column);

  GeneratedColumn<String> get mealLabel =>
      $composableBuilder(column: $table.mealLabel, builder: (column) => column);

  GeneratedColumn<String> get foodNameSnapshot => $composableBuilder(
      column: $table.foodNameSnapshot, builder: (column) => column);

  GeneratedColumn<double> get quantityG =>
      $composableBuilder(column: $table.quantityG, builder: (column) => column);

  GeneratedColumn<double> get calories =>
      $composableBuilder(column: $table.calories, builder: (column) => column);

  GeneratedColumn<double> get proteinG =>
      $composableBuilder(column: $table.proteinG, builder: (column) => column);

  GeneratedColumn<double> get carbsG =>
      $composableBuilder(column: $table.carbsG, builder: (column) => column);

  GeneratedColumn<double> get fatG =>
      $composableBuilder(column: $table.fatG, builder: (column) => column);

  GeneratedColumn<double> get fiberG =>
      $composableBuilder(column: $table.fiberG, builder: (column) => column);

  GeneratedColumn<String> get microsJson => $composableBuilder(
      column: $table.microsJson, builder: (column) => column);

  GeneratedColumn<DateTime> get loggedAt =>
      $composableBuilder(column: $table.loggedAt, builder: (column) => column);

  $$FoodItemsTableAnnotationComposer get foodItemId {
    final $$FoodItemsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.foodItemId,
        referencedTable: $db.foodItems,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$FoodItemsTableAnnotationComposer(
              $db: $db,
              $table: $db.foodItems,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$FoodLogsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $FoodLogsTable,
    FoodLog,
    $$FoodLogsTableFilterComposer,
    $$FoodLogsTableOrderingComposer,
    $$FoodLogsTableAnnotationComposer,
    $$FoodLogsTableCreateCompanionBuilder,
    $$FoodLogsTableUpdateCompanionBuilder,
    (FoodLog, $$FoodLogsTableReferences),
    FoodLog,
    PrefetchHooks Function({bool foodItemId})> {
  $$FoodLogsTableTableManager(_$AppDatabase db, $FoodLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FoodLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FoodLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FoodLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> dateKey = const Value.absent(),
            Value<int> hourSlot = const Value.absent(),
            Value<String> mealLabel = const Value.absent(),
            Value<int?> foodItemId = const Value.absent(),
            Value<String> foodNameSnapshot = const Value.absent(),
            Value<double> quantityG = const Value.absent(),
            Value<double> calories = const Value.absent(),
            Value<double> proteinG = const Value.absent(),
            Value<double> carbsG = const Value.absent(),
            Value<double> fatG = const Value.absent(),
            Value<double> fiberG = const Value.absent(),
            Value<String> microsJson = const Value.absent(),
            Value<DateTime> loggedAt = const Value.absent(),
          }) =>
              FoodLogsCompanion(
            id: id,
            dateKey: dateKey,
            hourSlot: hourSlot,
            mealLabel: mealLabel,
            foodItemId: foodItemId,
            foodNameSnapshot: foodNameSnapshot,
            quantityG: quantityG,
            calories: calories,
            proteinG: proteinG,
            carbsG: carbsG,
            fatG: fatG,
            fiberG: fiberG,
            microsJson: microsJson,
            loggedAt: loggedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String dateKey,
            required int hourSlot,
            Value<String> mealLabel = const Value.absent(),
            Value<int?> foodItemId = const Value.absent(),
            required String foodNameSnapshot,
            required double quantityG,
            required double calories,
            required double proteinG,
            required double carbsG,
            required double fatG,
            Value<double> fiberG = const Value.absent(),
            Value<String> microsJson = const Value.absent(),
            Value<DateTime> loggedAt = const Value.absent(),
          }) =>
              FoodLogsCompanion.insert(
            id: id,
            dateKey: dateKey,
            hourSlot: hourSlot,
            mealLabel: mealLabel,
            foodItemId: foodItemId,
            foodNameSnapshot: foodNameSnapshot,
            quantityG: quantityG,
            calories: calories,
            proteinG: proteinG,
            carbsG: carbsG,
            fatG: fatG,
            fiberG: fiberG,
            microsJson: microsJson,
            loggedAt: loggedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$FoodLogsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({foodItemId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (foodItemId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.foodItemId,
                    referencedTable:
                        $$FoodLogsTableReferences._foodItemIdTable(db),
                    referencedColumn:
                        $$FoodLogsTableReferences._foodItemIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$FoodLogsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $FoodLogsTable,
    FoodLog,
    $$FoodLogsTableFilterComposer,
    $$FoodLogsTableOrderingComposer,
    $$FoodLogsTableAnnotationComposer,
    $$FoodLogsTableCreateCompanionBuilder,
    $$FoodLogsTableUpdateCompanionBuilder,
    (FoodLog, $$FoodLogsTableReferences),
    FoodLog,
    PrefetchHooks Function({bool foodItemId})>;
typedef $$StepLogsTableCreateCompanionBuilder = StepLogsCompanion Function({
  Value<int> id,
  required String dateKey,
  Value<int> sensorSteps,
  Value<int> manualSteps,
  Value<int> lastHardwareBootReading,
  Value<double> distanceKm,
  Value<int> activeMinutes,
  Value<double> estimatedBurnKcal,
});
typedef $$StepLogsTableUpdateCompanionBuilder = StepLogsCompanion Function({
  Value<int> id,
  Value<String> dateKey,
  Value<int> sensorSteps,
  Value<int> manualSteps,
  Value<int> lastHardwareBootReading,
  Value<double> distanceKm,
  Value<int> activeMinutes,
  Value<double> estimatedBurnKcal,
});

class $$StepLogsTableFilterComposer
    extends Composer<_$AppDatabase, $StepLogsTable> {
  $$StepLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dateKey => $composableBuilder(
      column: $table.dateKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sensorSteps => $composableBuilder(
      column: $table.sensorSteps, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get manualSteps => $composableBuilder(
      column: $table.manualSteps, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get lastHardwareBootReading => $composableBuilder(
      column: $table.lastHardwareBootReading,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get distanceKm => $composableBuilder(
      column: $table.distanceKm, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get activeMinutes => $composableBuilder(
      column: $table.activeMinutes, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get estimatedBurnKcal => $composableBuilder(
      column: $table.estimatedBurnKcal,
      builder: (column) => ColumnFilters(column));
}

class $$StepLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $StepLogsTable> {
  $$StepLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dateKey => $composableBuilder(
      column: $table.dateKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sensorSteps => $composableBuilder(
      column: $table.sensorSteps, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get manualSteps => $composableBuilder(
      column: $table.manualSteps, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get lastHardwareBootReading => $composableBuilder(
      column: $table.lastHardwareBootReading,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get distanceKm => $composableBuilder(
      column: $table.distanceKm, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get activeMinutes => $composableBuilder(
      column: $table.activeMinutes,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get estimatedBurnKcal => $composableBuilder(
      column: $table.estimatedBurnKcal,
      builder: (column) => ColumnOrderings(column));
}

class $$StepLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StepLogsTable> {
  $$StepLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<int> get sensorSteps => $composableBuilder(
      column: $table.sensorSteps, builder: (column) => column);

  GeneratedColumn<int> get manualSteps => $composableBuilder(
      column: $table.manualSteps, builder: (column) => column);

  GeneratedColumn<int> get lastHardwareBootReading => $composableBuilder(
      column: $table.lastHardwareBootReading, builder: (column) => column);

  GeneratedColumn<double> get distanceKm => $composableBuilder(
      column: $table.distanceKm, builder: (column) => column);

  GeneratedColumn<int> get activeMinutes => $composableBuilder(
      column: $table.activeMinutes, builder: (column) => column);

  GeneratedColumn<double> get estimatedBurnKcal => $composableBuilder(
      column: $table.estimatedBurnKcal, builder: (column) => column);
}

class $$StepLogsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $StepLogsTable,
    StepLog,
    $$StepLogsTableFilterComposer,
    $$StepLogsTableOrderingComposer,
    $$StepLogsTableAnnotationComposer,
    $$StepLogsTableCreateCompanionBuilder,
    $$StepLogsTableUpdateCompanionBuilder,
    (StepLog, BaseReferences<_$AppDatabase, $StepLogsTable, StepLog>),
    StepLog,
    PrefetchHooks Function()> {
  $$StepLogsTableTableManager(_$AppDatabase db, $StepLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StepLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StepLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StepLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> dateKey = const Value.absent(),
            Value<int> sensorSteps = const Value.absent(),
            Value<int> manualSteps = const Value.absent(),
            Value<int> lastHardwareBootReading = const Value.absent(),
            Value<double> distanceKm = const Value.absent(),
            Value<int> activeMinutes = const Value.absent(),
            Value<double> estimatedBurnKcal = const Value.absent(),
          }) =>
              StepLogsCompanion(
            id: id,
            dateKey: dateKey,
            sensorSteps: sensorSteps,
            manualSteps: manualSteps,
            lastHardwareBootReading: lastHardwareBootReading,
            distanceKm: distanceKm,
            activeMinutes: activeMinutes,
            estimatedBurnKcal: estimatedBurnKcal,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String dateKey,
            Value<int> sensorSteps = const Value.absent(),
            Value<int> manualSteps = const Value.absent(),
            Value<int> lastHardwareBootReading = const Value.absent(),
            Value<double> distanceKm = const Value.absent(),
            Value<int> activeMinutes = const Value.absent(),
            Value<double> estimatedBurnKcal = const Value.absent(),
          }) =>
              StepLogsCompanion.insert(
            id: id,
            dateKey: dateKey,
            sensorSteps: sensorSteps,
            manualSteps: manualSteps,
            lastHardwareBootReading: lastHardwareBootReading,
            distanceKm: distanceKm,
            activeMinutes: activeMinutes,
            estimatedBurnKcal: estimatedBurnKcal,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$StepLogsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $StepLogsTable,
    StepLog,
    $$StepLogsTableFilterComposer,
    $$StepLogsTableOrderingComposer,
    $$StepLogsTableAnnotationComposer,
    $$StepLogsTableCreateCompanionBuilder,
    $$StepLogsTableUpdateCompanionBuilder,
    (StepLog, BaseReferences<_$AppDatabase, $StepLogsTable, StepLog>),
    StepLog,
    PrefetchHooks Function()>;
typedef $$WaterLogsTableCreateCompanionBuilder = WaterLogsCompanion Function({
  Value<int> id,
  required String dateKey,
  required int volumeMl,
  Value<String> beverageType,
  required int effectiveHydrationMl,
  Value<DateTime> loggedAt,
});
typedef $$WaterLogsTableUpdateCompanionBuilder = WaterLogsCompanion Function({
  Value<int> id,
  Value<String> dateKey,
  Value<int> volumeMl,
  Value<String> beverageType,
  Value<int> effectiveHydrationMl,
  Value<DateTime> loggedAt,
});

class $$WaterLogsTableFilterComposer
    extends Composer<_$AppDatabase, $WaterLogsTable> {
  $$WaterLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dateKey => $composableBuilder(
      column: $table.dateKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get volumeMl => $composableBuilder(
      column: $table.volumeMl, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get beverageType => $composableBuilder(
      column: $table.beverageType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get effectiveHydrationMl => $composableBuilder(
      column: $table.effectiveHydrationMl,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get loggedAt => $composableBuilder(
      column: $table.loggedAt, builder: (column) => ColumnFilters(column));
}

class $$WaterLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $WaterLogsTable> {
  $$WaterLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dateKey => $composableBuilder(
      column: $table.dateKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get volumeMl => $composableBuilder(
      column: $table.volumeMl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get beverageType => $composableBuilder(
      column: $table.beverageType,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get effectiveHydrationMl => $composableBuilder(
      column: $table.effectiveHydrationMl,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get loggedAt => $composableBuilder(
      column: $table.loggedAt, builder: (column) => ColumnOrderings(column));
}

class $$WaterLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WaterLogsTable> {
  $$WaterLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<int> get volumeMl =>
      $composableBuilder(column: $table.volumeMl, builder: (column) => column);

  GeneratedColumn<String> get beverageType => $composableBuilder(
      column: $table.beverageType, builder: (column) => column);

  GeneratedColumn<int> get effectiveHydrationMl => $composableBuilder(
      column: $table.effectiveHydrationMl, builder: (column) => column);

  GeneratedColumn<DateTime> get loggedAt =>
      $composableBuilder(column: $table.loggedAt, builder: (column) => column);
}

class $$WaterLogsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $WaterLogsTable,
    WaterLog,
    $$WaterLogsTableFilterComposer,
    $$WaterLogsTableOrderingComposer,
    $$WaterLogsTableAnnotationComposer,
    $$WaterLogsTableCreateCompanionBuilder,
    $$WaterLogsTableUpdateCompanionBuilder,
    (WaterLog, BaseReferences<_$AppDatabase, $WaterLogsTable, WaterLog>),
    WaterLog,
    PrefetchHooks Function()> {
  $$WaterLogsTableTableManager(_$AppDatabase db, $WaterLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WaterLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WaterLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WaterLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> dateKey = const Value.absent(),
            Value<int> volumeMl = const Value.absent(),
            Value<String> beverageType = const Value.absent(),
            Value<int> effectiveHydrationMl = const Value.absent(),
            Value<DateTime> loggedAt = const Value.absent(),
          }) =>
              WaterLogsCompanion(
            id: id,
            dateKey: dateKey,
            volumeMl: volumeMl,
            beverageType: beverageType,
            effectiveHydrationMl: effectiveHydrationMl,
            loggedAt: loggedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String dateKey,
            required int volumeMl,
            Value<String> beverageType = const Value.absent(),
            required int effectiveHydrationMl,
            Value<DateTime> loggedAt = const Value.absent(),
          }) =>
              WaterLogsCompanion.insert(
            id: id,
            dateKey: dateKey,
            volumeMl: volumeMl,
            beverageType: beverageType,
            effectiveHydrationMl: effectiveHydrationMl,
            loggedAt: loggedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$WaterLogsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $WaterLogsTable,
    WaterLog,
    $$WaterLogsTableFilterComposer,
    $$WaterLogsTableOrderingComposer,
    $$WaterLogsTableAnnotationComposer,
    $$WaterLogsTableCreateCompanionBuilder,
    $$WaterLogsTableUpdateCompanionBuilder,
    (WaterLog, BaseReferences<_$AppDatabase, $WaterLogsTable, WaterLog>),
    WaterLog,
    PrefetchHooks Function()>;
typedef $$FastingSessionsTableCreateCompanionBuilder = FastingSessionsCompanion
    Function({
  Value<int> id,
  required String protocol,
  required int targetHours,
  required DateTime startedAt,
  Value<DateTime?> endedAt,
  Value<bool> isActive,
});
typedef $$FastingSessionsTableUpdateCompanionBuilder = FastingSessionsCompanion
    Function({
  Value<int> id,
  Value<String> protocol,
  Value<int> targetHours,
  Value<DateTime> startedAt,
  Value<DateTime?> endedAt,
  Value<bool> isActive,
});

class $$FastingSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $FastingSessionsTable> {
  $$FastingSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get protocol => $composableBuilder(
      column: $table.protocol, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get targetHours => $composableBuilder(
      column: $table.targetHours, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
      column: $table.startedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
      column: $table.endedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnFilters(column));
}

class $$FastingSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $FastingSessionsTable> {
  $$FastingSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get protocol => $composableBuilder(
      column: $table.protocol, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get targetHours => $composableBuilder(
      column: $table.targetHours, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
      column: $table.startedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
      column: $table.endedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isActive => $composableBuilder(
      column: $table.isActive, builder: (column) => ColumnOrderings(column));
}

class $$FastingSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FastingSessionsTable> {
  $$FastingSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get protocol =>
      $composableBuilder(column: $table.protocol, builder: (column) => column);

  GeneratedColumn<int> get targetHours => $composableBuilder(
      column: $table.targetHours, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);
}

class $$FastingSessionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $FastingSessionsTable,
    FastingSession,
    $$FastingSessionsTableFilterComposer,
    $$FastingSessionsTableOrderingComposer,
    $$FastingSessionsTableAnnotationComposer,
    $$FastingSessionsTableCreateCompanionBuilder,
    $$FastingSessionsTableUpdateCompanionBuilder,
    (
      FastingSession,
      BaseReferences<_$AppDatabase, $FastingSessionsTable, FastingSession>
    ),
    FastingSession,
    PrefetchHooks Function()> {
  $$FastingSessionsTableTableManager(
      _$AppDatabase db, $FastingSessionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FastingSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FastingSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FastingSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> protocol = const Value.absent(),
            Value<int> targetHours = const Value.absent(),
            Value<DateTime> startedAt = const Value.absent(),
            Value<DateTime?> endedAt = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
          }) =>
              FastingSessionsCompanion(
            id: id,
            protocol: protocol,
            targetHours: targetHours,
            startedAt: startedAt,
            endedAt: endedAt,
            isActive: isActive,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String protocol,
            required int targetHours,
            required DateTime startedAt,
            Value<DateTime?> endedAt = const Value.absent(),
            Value<bool> isActive = const Value.absent(),
          }) =>
              FastingSessionsCompanion.insert(
            id: id,
            protocol: protocol,
            targetHours: targetHours,
            startedAt: startedAt,
            endedAt: endedAt,
            isActive: isActive,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$FastingSessionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $FastingSessionsTable,
    FastingSession,
    $$FastingSessionsTableFilterComposer,
    $$FastingSessionsTableOrderingComposer,
    $$FastingSessionsTableAnnotationComposer,
    $$FastingSessionsTableCreateCompanionBuilder,
    $$FastingSessionsTableUpdateCompanionBuilder,
    (
      FastingSession,
      BaseReferences<_$AppDatabase, $FastingSessionsTable, FastingSession>
    ),
    FastingSession,
    PrefetchHooks Function()>;
typedef $$BodyMeasurementsTableCreateCompanionBuilder
    = BodyMeasurementsCompanion Function({
  Value<int> id,
  required String dateKey,
  Value<double?> neckCm,
  Value<double?> chestCm,
  Value<double?> waistCm,
  Value<double?> hipsCm,
  Value<double?> leftArmCm,
  Value<double?> rightArmCm,
  Value<double?> leftThighCm,
  Value<double?> rightThighCm,
  Value<double?> shouldersCm,
  Value<double?> forearmCm,
  Value<double?> calfCm,
  Value<double?> navyBodyFatPct,
  Value<String?> frontPhotoPath,
  Value<String?> sidePhotoPath,
  Value<String?> backPhotoPath,
});
typedef $$BodyMeasurementsTableUpdateCompanionBuilder
    = BodyMeasurementsCompanion Function({
  Value<int> id,
  Value<String> dateKey,
  Value<double?> neckCm,
  Value<double?> chestCm,
  Value<double?> waistCm,
  Value<double?> hipsCm,
  Value<double?> leftArmCm,
  Value<double?> rightArmCm,
  Value<double?> leftThighCm,
  Value<double?> rightThighCm,
  Value<double?> shouldersCm,
  Value<double?> forearmCm,
  Value<double?> calfCm,
  Value<double?> navyBodyFatPct,
  Value<String?> frontPhotoPath,
  Value<String?> sidePhotoPath,
  Value<String?> backPhotoPath,
});

class $$BodyMeasurementsTableFilterComposer
    extends Composer<_$AppDatabase, $BodyMeasurementsTable> {
  $$BodyMeasurementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dateKey => $composableBuilder(
      column: $table.dateKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get neckCm => $composableBuilder(
      column: $table.neckCm, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get chestCm => $composableBuilder(
      column: $table.chestCm, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get waistCm => $composableBuilder(
      column: $table.waistCm, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get hipsCm => $composableBuilder(
      column: $table.hipsCm, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get leftArmCm => $composableBuilder(
      column: $table.leftArmCm, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get rightArmCm => $composableBuilder(
      column: $table.rightArmCm, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get leftThighCm => $composableBuilder(
      column: $table.leftThighCm, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get rightThighCm => $composableBuilder(
      column: $table.rightThighCm, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get shouldersCm => $composableBuilder(
      column: $table.shouldersCm, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get forearmCm => $composableBuilder(
      column: $table.forearmCm, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get calfCm => $composableBuilder(
      column: $table.calfCm, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get navyBodyFatPct => $composableBuilder(
      column: $table.navyBodyFatPct,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get frontPhotoPath => $composableBuilder(
      column: $table.frontPhotoPath,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sidePhotoPath => $composableBuilder(
      column: $table.sidePhotoPath, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get backPhotoPath => $composableBuilder(
      column: $table.backPhotoPath, builder: (column) => ColumnFilters(column));
}

class $$BodyMeasurementsTableOrderingComposer
    extends Composer<_$AppDatabase, $BodyMeasurementsTable> {
  $$BodyMeasurementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dateKey => $composableBuilder(
      column: $table.dateKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get neckCm => $composableBuilder(
      column: $table.neckCm, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get chestCm => $composableBuilder(
      column: $table.chestCm, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get waistCm => $composableBuilder(
      column: $table.waistCm, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get hipsCm => $composableBuilder(
      column: $table.hipsCm, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get leftArmCm => $composableBuilder(
      column: $table.leftArmCm, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get rightArmCm => $composableBuilder(
      column: $table.rightArmCm, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get leftThighCm => $composableBuilder(
      column: $table.leftThighCm, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get rightThighCm => $composableBuilder(
      column: $table.rightThighCm,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get shouldersCm => $composableBuilder(
      column: $table.shouldersCm, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get forearmCm => $composableBuilder(
      column: $table.forearmCm, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get calfCm => $composableBuilder(
      column: $table.calfCm, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get navyBodyFatPct => $composableBuilder(
      column: $table.navyBodyFatPct,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get frontPhotoPath => $composableBuilder(
      column: $table.frontPhotoPath,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sidePhotoPath => $composableBuilder(
      column: $table.sidePhotoPath,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get backPhotoPath => $composableBuilder(
      column: $table.backPhotoPath,
      builder: (column) => ColumnOrderings(column));
}

class $$BodyMeasurementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BodyMeasurementsTable> {
  $$BodyMeasurementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<double> get neckCm =>
      $composableBuilder(column: $table.neckCm, builder: (column) => column);

  GeneratedColumn<double> get chestCm =>
      $composableBuilder(column: $table.chestCm, builder: (column) => column);

  GeneratedColumn<double> get waistCm =>
      $composableBuilder(column: $table.waistCm, builder: (column) => column);

  GeneratedColumn<double> get hipsCm =>
      $composableBuilder(column: $table.hipsCm, builder: (column) => column);

  GeneratedColumn<double> get leftArmCm =>
      $composableBuilder(column: $table.leftArmCm, builder: (column) => column);

  GeneratedColumn<double> get rightArmCm => $composableBuilder(
      column: $table.rightArmCm, builder: (column) => column);

  GeneratedColumn<double> get leftThighCm => $composableBuilder(
      column: $table.leftThighCm, builder: (column) => column);

  GeneratedColumn<double> get rightThighCm => $composableBuilder(
      column: $table.rightThighCm, builder: (column) => column);

  GeneratedColumn<double> get shouldersCm => $composableBuilder(
      column: $table.shouldersCm, builder: (column) => column);

  GeneratedColumn<double> get forearmCm =>
      $composableBuilder(column: $table.forearmCm, builder: (column) => column);

  GeneratedColumn<double> get calfCm =>
      $composableBuilder(column: $table.calfCm, builder: (column) => column);

  GeneratedColumn<double> get navyBodyFatPct => $composableBuilder(
      column: $table.navyBodyFatPct, builder: (column) => column);

  GeneratedColumn<String> get frontPhotoPath => $composableBuilder(
      column: $table.frontPhotoPath, builder: (column) => column);

  GeneratedColumn<String> get sidePhotoPath => $composableBuilder(
      column: $table.sidePhotoPath, builder: (column) => column);

  GeneratedColumn<String> get backPhotoPath => $composableBuilder(
      column: $table.backPhotoPath, builder: (column) => column);
}

class $$BodyMeasurementsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $BodyMeasurementsTable,
    BodyMeasurement,
    $$BodyMeasurementsTableFilterComposer,
    $$BodyMeasurementsTableOrderingComposer,
    $$BodyMeasurementsTableAnnotationComposer,
    $$BodyMeasurementsTableCreateCompanionBuilder,
    $$BodyMeasurementsTableUpdateCompanionBuilder,
    (
      BodyMeasurement,
      BaseReferences<_$AppDatabase, $BodyMeasurementsTable, BodyMeasurement>
    ),
    BodyMeasurement,
    PrefetchHooks Function()> {
  $$BodyMeasurementsTableTableManager(
      _$AppDatabase db, $BodyMeasurementsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BodyMeasurementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BodyMeasurementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BodyMeasurementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> dateKey = const Value.absent(),
            Value<double?> neckCm = const Value.absent(),
            Value<double?> chestCm = const Value.absent(),
            Value<double?> waistCm = const Value.absent(),
            Value<double?> hipsCm = const Value.absent(),
            Value<double?> leftArmCm = const Value.absent(),
            Value<double?> rightArmCm = const Value.absent(),
            Value<double?> leftThighCm = const Value.absent(),
            Value<double?> rightThighCm = const Value.absent(),
            Value<double?> shouldersCm = const Value.absent(),
            Value<double?> forearmCm = const Value.absent(),
            Value<double?> calfCm = const Value.absent(),
            Value<double?> navyBodyFatPct = const Value.absent(),
            Value<String?> frontPhotoPath = const Value.absent(),
            Value<String?> sidePhotoPath = const Value.absent(),
            Value<String?> backPhotoPath = const Value.absent(),
          }) =>
              BodyMeasurementsCompanion(
            id: id,
            dateKey: dateKey,
            neckCm: neckCm,
            chestCm: chestCm,
            waistCm: waistCm,
            hipsCm: hipsCm,
            leftArmCm: leftArmCm,
            rightArmCm: rightArmCm,
            leftThighCm: leftThighCm,
            rightThighCm: rightThighCm,
            shouldersCm: shouldersCm,
            forearmCm: forearmCm,
            calfCm: calfCm,
            navyBodyFatPct: navyBodyFatPct,
            frontPhotoPath: frontPhotoPath,
            sidePhotoPath: sidePhotoPath,
            backPhotoPath: backPhotoPath,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String dateKey,
            Value<double?> neckCm = const Value.absent(),
            Value<double?> chestCm = const Value.absent(),
            Value<double?> waistCm = const Value.absent(),
            Value<double?> hipsCm = const Value.absent(),
            Value<double?> leftArmCm = const Value.absent(),
            Value<double?> rightArmCm = const Value.absent(),
            Value<double?> leftThighCm = const Value.absent(),
            Value<double?> rightThighCm = const Value.absent(),
            Value<double?> shouldersCm = const Value.absent(),
            Value<double?> forearmCm = const Value.absent(),
            Value<double?> calfCm = const Value.absent(),
            Value<double?> navyBodyFatPct = const Value.absent(),
            Value<String?> frontPhotoPath = const Value.absent(),
            Value<String?> sidePhotoPath = const Value.absent(),
            Value<String?> backPhotoPath = const Value.absent(),
          }) =>
              BodyMeasurementsCompanion.insert(
            id: id,
            dateKey: dateKey,
            neckCm: neckCm,
            chestCm: chestCm,
            waistCm: waistCm,
            hipsCm: hipsCm,
            leftArmCm: leftArmCm,
            rightArmCm: rightArmCm,
            leftThighCm: leftThighCm,
            rightThighCm: rightThighCm,
            shouldersCm: shouldersCm,
            forearmCm: forearmCm,
            calfCm: calfCm,
            navyBodyFatPct: navyBodyFatPct,
            frontPhotoPath: frontPhotoPath,
            sidePhotoPath: sidePhotoPath,
            backPhotoPath: backPhotoPath,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$BodyMeasurementsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $BodyMeasurementsTable,
    BodyMeasurement,
    $$BodyMeasurementsTableFilterComposer,
    $$BodyMeasurementsTableOrderingComposer,
    $$BodyMeasurementsTableAnnotationComposer,
    $$BodyMeasurementsTableCreateCompanionBuilder,
    $$BodyMeasurementsTableUpdateCompanionBuilder,
    (
      BodyMeasurement,
      BaseReferences<_$AppDatabase, $BodyMeasurementsTable, BodyMeasurement>
    ),
    BodyMeasurement,
    PrefetchHooks Function()>;
typedef $$DailyHabitsTableCreateCompanionBuilder = DailyHabitsCompanion
    Function({
  Value<int> id,
  required String dateKey,
  Value<bool> creatine,
  Value<bool> electrolytes,
  Value<bool> multivitamin,
  Value<bool> omega3,
  Value<double> sleepHours,
  Value<int> hungerScore,
  Value<int> energyScore,
  Value<int> stressScore,
  Value<String> dayLogStatus,
  Value<String> foodNote,
});
typedef $$DailyHabitsTableUpdateCompanionBuilder = DailyHabitsCompanion
    Function({
  Value<int> id,
  Value<String> dateKey,
  Value<bool> creatine,
  Value<bool> electrolytes,
  Value<bool> multivitamin,
  Value<bool> omega3,
  Value<double> sleepHours,
  Value<int> hungerScore,
  Value<int> energyScore,
  Value<int> stressScore,
  Value<String> dayLogStatus,
  Value<String> foodNote,
});

class $$DailyHabitsTableFilterComposer
    extends Composer<_$AppDatabase, $DailyHabitsTable> {
  $$DailyHabitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dateKey => $composableBuilder(
      column: $table.dateKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get creatine => $composableBuilder(
      column: $table.creatine, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get electrolytes => $composableBuilder(
      column: $table.electrolytes, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get multivitamin => $composableBuilder(
      column: $table.multivitamin, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get omega3 => $composableBuilder(
      column: $table.omega3, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get sleepHours => $composableBuilder(
      column: $table.sleepHours, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get hungerScore => $composableBuilder(
      column: $table.hungerScore, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get energyScore => $composableBuilder(
      column: $table.energyScore, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get stressScore => $composableBuilder(
      column: $table.stressScore, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dayLogStatus => $composableBuilder(
      column: $table.dayLogStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get foodNote => $composableBuilder(
      column: $table.foodNote, builder: (column) => ColumnFilters(column));
}

class $$DailyHabitsTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyHabitsTable> {
  $$DailyHabitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dateKey => $composableBuilder(
      column: $table.dateKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get creatine => $composableBuilder(
      column: $table.creatine, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get electrolytes => $composableBuilder(
      column: $table.electrolytes,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get multivitamin => $composableBuilder(
      column: $table.multivitamin,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get omega3 => $composableBuilder(
      column: $table.omega3, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get sleepHours => $composableBuilder(
      column: $table.sleepHours, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get hungerScore => $composableBuilder(
      column: $table.hungerScore, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get energyScore => $composableBuilder(
      column: $table.energyScore, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get stressScore => $composableBuilder(
      column: $table.stressScore, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dayLogStatus => $composableBuilder(
      column: $table.dayLogStatus,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get foodNote => $composableBuilder(
      column: $table.foodNote, builder: (column) => ColumnOrderings(column));
}

class $$DailyHabitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyHabitsTable> {
  $$DailyHabitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<bool> get creatine =>
      $composableBuilder(column: $table.creatine, builder: (column) => column);

  GeneratedColumn<bool> get electrolytes => $composableBuilder(
      column: $table.electrolytes, builder: (column) => column);

  GeneratedColumn<bool> get multivitamin => $composableBuilder(
      column: $table.multivitamin, builder: (column) => column);

  GeneratedColumn<bool> get omega3 =>
      $composableBuilder(column: $table.omega3, builder: (column) => column);

  GeneratedColumn<double> get sleepHours => $composableBuilder(
      column: $table.sleepHours, builder: (column) => column);

  GeneratedColumn<int> get hungerScore => $composableBuilder(
      column: $table.hungerScore, builder: (column) => column);

  GeneratedColumn<int> get energyScore => $composableBuilder(
      column: $table.energyScore, builder: (column) => column);

  GeneratedColumn<int> get stressScore => $composableBuilder(
      column: $table.stressScore, builder: (column) => column);

  GeneratedColumn<String> get dayLogStatus => $composableBuilder(
      column: $table.dayLogStatus, builder: (column) => column);

  GeneratedColumn<String> get foodNote =>
      $composableBuilder(column: $table.foodNote, builder: (column) => column);
}

class $$DailyHabitsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $DailyHabitsTable,
    DailyHabit,
    $$DailyHabitsTableFilterComposer,
    $$DailyHabitsTableOrderingComposer,
    $$DailyHabitsTableAnnotationComposer,
    $$DailyHabitsTableCreateCompanionBuilder,
    $$DailyHabitsTableUpdateCompanionBuilder,
    (DailyHabit, BaseReferences<_$AppDatabase, $DailyHabitsTable, DailyHabit>),
    DailyHabit,
    PrefetchHooks Function()> {
  $$DailyHabitsTableTableManager(_$AppDatabase db, $DailyHabitsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyHabitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyHabitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyHabitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> dateKey = const Value.absent(),
            Value<bool> creatine = const Value.absent(),
            Value<bool> electrolytes = const Value.absent(),
            Value<bool> multivitamin = const Value.absent(),
            Value<bool> omega3 = const Value.absent(),
            Value<double> sleepHours = const Value.absent(),
            Value<int> hungerScore = const Value.absent(),
            Value<int> energyScore = const Value.absent(),
            Value<int> stressScore = const Value.absent(),
            Value<String> dayLogStatus = const Value.absent(),
            Value<String> foodNote = const Value.absent(),
          }) =>
              DailyHabitsCompanion(
            id: id,
            dateKey: dateKey,
            creatine: creatine,
            electrolytes: electrolytes,
            multivitamin: multivitamin,
            omega3: omega3,
            sleepHours: sleepHours,
            hungerScore: hungerScore,
            energyScore: energyScore,
            stressScore: stressScore,
            dayLogStatus: dayLogStatus,
            foodNote: foodNote,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String dateKey,
            Value<bool> creatine = const Value.absent(),
            Value<bool> electrolytes = const Value.absent(),
            Value<bool> multivitamin = const Value.absent(),
            Value<bool> omega3 = const Value.absent(),
            Value<double> sleepHours = const Value.absent(),
            Value<int> hungerScore = const Value.absent(),
            Value<int> energyScore = const Value.absent(),
            Value<int> stressScore = const Value.absent(),
            Value<String> dayLogStatus = const Value.absent(),
            Value<String> foodNote = const Value.absent(),
          }) =>
              DailyHabitsCompanion.insert(
            id: id,
            dateKey: dateKey,
            creatine: creatine,
            electrolytes: electrolytes,
            multivitamin: multivitamin,
            omega3: omega3,
            sleepHours: sleepHours,
            hungerScore: hungerScore,
            energyScore: energyScore,
            stressScore: stressScore,
            dayLogStatus: dayLogStatus,
            foodNote: foodNote,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$DailyHabitsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $DailyHabitsTable,
    DailyHabit,
    $$DailyHabitsTableFilterComposer,
    $$DailyHabitsTableOrderingComposer,
    $$DailyHabitsTableAnnotationComposer,
    $$DailyHabitsTableCreateCompanionBuilder,
    $$DailyHabitsTableUpdateCompanionBuilder,
    (DailyHabit, BaseReferences<_$AppDatabase, $DailyHabitsTable, DailyHabit>),
    DailyHabit,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UserProfilesTableTableManager get userProfiles =>
      $$UserProfilesTableTableManager(_db, _db.userProfiles);
  $$WeightLogsTableTableManager get weightLogs =>
      $$WeightLogsTableTableManager(_db, _db.weightLogs);
  $$ExpenditureLogsTableTableManager get expenditureLogs =>
      $$ExpenditureLogsTableTableManager(_db, _db.expenditureLogs);
  $$WeeklyProgramsTableTableManager get weeklyPrograms =>
      $$WeeklyProgramsTableTableManager(_db, _db.weeklyPrograms);
  $$FoodItemsTableTableManager get foodItems =>
      $$FoodItemsTableTableManager(_db, _db.foodItems);
  $$FoodLogsTableTableManager get foodLogs =>
      $$FoodLogsTableTableManager(_db, _db.foodLogs);
  $$StepLogsTableTableManager get stepLogs =>
      $$StepLogsTableTableManager(_db, _db.stepLogs);
  $$WaterLogsTableTableManager get waterLogs =>
      $$WaterLogsTableTableManager(_db, _db.waterLogs);
  $$FastingSessionsTableTableManager get fastingSessions =>
      $$FastingSessionsTableTableManager(_db, _db.fastingSessions);
  $$BodyMeasurementsTableTableManager get bodyMeasurements =>
      $$BodyMeasurementsTableTableManager(_db, _db.bodyMeasurements);
  $$DailyHabitsTableTableManager get dailyHabits =>
      $$DailyHabitsTableTableManager(_db, _db.dailyHabits);
}
