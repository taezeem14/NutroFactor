import 'dart:math' as math;

import 'tdee_engine.dart';

/// Daily energy and macronutrient targets produced by [MacroAllocator].
class MacroTargets {
  const MacroTargets({
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.dailyCaloricDelta,
    required this.floorApplied,
  });

  final int calories;
  final int proteinG;
  final int carbsG;
  final int fatG;
  final double dailyCaloricDelta;
  final bool floorApplied;

  /// Actual kcal summed from rounded macro grams (`4*P + 4*C + 9*F`).
  int get macroCalories => proteinG * 4 + carbsG * 4 + fatG * 9;

  MacroTargets copyWith({
    int? calories,
    int? proteinG,
    int? carbsG,
    int? fatG,
    double? dailyCaloricDelta,
    bool? floorApplied,
  }) {
    return MacroTargets(
      calories: calories ?? this.calories,
      proteinG: proteinG ?? this.proteinG,
      carbsG: carbsG ?? this.carbsG,
      fatG: fatG ?? this.fatG,
      dailyCaloricDelta: dailyCaloricDelta ?? this.dailyCaloricDelta,
      floorApplied: floorApplied ?? this.floorApplied,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MacroTargets &&
        other.calories == calories &&
        other.proteinG == proteinG &&
        other.carbsG == carbsG &&
        other.fatG == fatG &&
        other.dailyCaloricDelta == dailyCaloricDelta &&
        other.floorApplied == floorApplied;
  }

  @override
  int get hashCode => Object.hash(
        calories,
        proteinG,
        carbsG,
        fatG,
        dailyCaloricDelta,
        floorApplied,
      );

  @override
  String toString() =>
      'MacroTargets(calories: $calories, P: ${proteinG}g, C: ${carbsG}g, '
      'F: ${fatG}g, dailyCaloricDelta: ${dailyCaloricDelta.toStringAsFixed(1)}, '
      'floorApplied: $floorApplied)';
}

/// Complete coaching check-in proposal comparing prior and updated expenditure
/// and macro targets alongside a human-readable scientific rationale.
class WeeklyCheckInRecommendation {
  const WeeklyCheckInRecommendation({
    required this.previousTdee,
    required this.newTdee,
    required this.tdeeDelta,
    required this.confidenceScore,
    required this.weeklyWeightDeltaKg,
    required this.previousTargets,
    required this.recommendedTargets,
    required this.rationale,
  });

  final double previousTdee;
  final double newTdee;
  final double tdeeDelta;
  final double confidenceScore;
  final double weeklyWeightDeltaKg;
  final MacroTargets previousTargets;
  final MacroTargets recommendedTargets;
  final String rationale;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WeeklyCheckInRecommendation &&
        other.previousTdee == previousTdee &&
        other.newTdee == newTdee &&
        other.tdeeDelta == tdeeDelta &&
        other.confidenceScore == confidenceScore &&
        other.weeklyWeightDeltaKg == weeklyWeightDeltaKg &&
        other.previousTargets == previousTargets &&
        other.recommendedTargets == recommendedTargets &&
        other.rationale == rationale;
  }

  @override
  int get hashCode => Object.hash(
        previousTdee,
        newTdee,
        tdeeDelta,
        confidenceScore,
        weeklyWeightDeltaKg,
        previousTargets,
        recommendedTargets,
        rationale,
      );

  @override
  String toString() =>
      'WeeklyCheckInRecommendation(previousTdee: ${previousTdee.toStringAsFixed(1)}, '
      'newTdee: ${newTdee.toStringAsFixed(1)}, tdeeDelta: ${tdeeDelta.toStringAsFixed(1)}, '
      'confidenceScore: ${confidenceScore.toStringAsFixed(2)}, '
      'weeklyWeightDeltaKg: ${weeklyWeightDeltaKg.toStringAsFixed(2)})';
}

/// Collaborative macro allocation, weekly calorie day-shifting, check-in coaching,
/// hydration goal, and pedometer energy/distance estimators.
class MacroAllocator {
  const MacroAllocator._();

  static const double minDayMultiplier = 0.65;
  static const double maxDayMultiplier = 1.45;
  static const double weeklyMultiplierSum = 7.0;
  static const int _ketoMaxCarbsG = 30;
  static const int _minProteinG = 40;
  static const double _maxProteinCalorieShare = 0.55;

  /// Allocates daily calorie and protein/carb/fat targets from adaptive [tdeeKcal]
  /// and goal parameters while respecting safety floors and essential dietary fats.
  static MacroTargets allocate({
    required double tdeeKcal,
    required double trendWeightKg,
    required String sex,
    int? age,
    required String goalType,
    required double targetWeeklyRatePct,
    required String macroPreset,
    required double proteinPerKg,
    bool allowBelowSafetyFloor = false,
  }) {
    final String normalizedGoal = goalType.toLowerCase().trim();
    final double effectiveRatePct = switch (normalizedGoal) {
      'maintain' => 0.0,
      'lose' => -targetWeeklyRatePct.abs(),
      'gain' => targetWeeklyRatePct.abs(),
      'reverse' => targetWeeklyRatePct.abs().clamp(0.0, 0.25).toDouble(),
      _ => 0.0,
    };

    final double safeWeightKg = trendWeightKg > 0 ? trendWeightKg : 0.0;
    final double dailyDelta = (safeWeightKg *
            (effectiveRatePct / 100.0) *
            TdeeEngine.kcalPerKgTissue) /
        7.0;

    final int adultSafetyFloor =
        sex.toLowerCase().trim() == 'female' ? 1200 : 1500;
    // Pediatric/youth profiles (age < 16) have lower natural TDEE; scale floor
    // gracefully so maintenance & mild goals are not artificially inflated above TDEE.
    final int youthScaledFloor = (age != null && age < 16)
        ? math.min(
            adultSafetyFloor,
            math.max(950, (tdeeKcal * 0.88).round()),
          )
        : adultSafetyFloor;
    final int effectiveFloor = allowBelowSafetyFloor ? 800 : youthScaledFloor;
    final int rawTarget = (tdeeKcal + dailyDelta).round();
    final bool floorApplied = rawTarget < effectiveFloor;
    final int targetCalories = math.max(effectiveFloor, rawTarget);
    final double effectiveDailyDelta =
        floorApplied ? (targetCalories - tdeeKcal) : dailyDelta;

    final String preset = macroPreset.toLowerCase().trim();
    final double effectiveProteinPerKg = preset == 'high_protein'
        ? math.max(proteinPerKg, 2.4)
        : proteinPerKg;

    final int maxProteinG = math.max(
      _minProteinG,
      (targetCalories * _maxProteinCalorieShare / 4.0).round(),
    );
    final int proteinG = (safeWeightKg * effectiveProteinPerKg)
        .round()
        .clamp(_minProteinG, maxProteinG);
    final int proteinKcal = proteinG * 4;
    final int remainingKcal = math.max(0, targetCalories - proteinKcal);

    final int rawMinFatG = (safeWeightKg * 0.5).round();
    final int maxPossibleFatG = remainingKcal ~/ 9;
    final int effectiveMinFatG = math.min(
      math.max(0, rawMinFatG),
      maxPossibleFatG,
    );

    final int fatG;
    final int carbsG;

    if (preset == 'keto') {
      int initialCarbs = _ketoMaxCarbsG;
      final int maxCarbsAfterFatFloor =
          math.max(0, (remainingKcal - effectiveMinFatG * 9) ~/ 4);
      if (initialCarbs > maxCarbsAfterFatFloor) {
        initialCarbs = maxCarbsAfterFatFloor;
      }

      fatG = ((remainingKcal - initialCarbs * 4) / 9.0)
          .round()
          .clamp(effectiveMinFatG, maxPossibleFatG);

      // Fine-tune keto carbs within [0, 30]g to keep 4*P + 4*C + 9*F aligned with targetCalories.
      carbsG = ((remainingKcal - fatG * 9) / 4.0)
          .round()
          .clamp(0, _ketoMaxCarbsG);
    } else {
      final double fatShare = switch (preset) {
        'balanced' => 0.35,
        'high_protein' => 0.30,
        'low_carb' => 0.55,
        'low_fat' => 0.22,
        'custom' => 0.35,
        _ => 0.35,
      };

      fatG = ((remainingKcal * fatShare) / 9.0)
          .round()
          .clamp(effectiveMinFatG, maxPossibleFatG);
      carbsG = math.max(0, ((remainingKcal - fatG * 9) / 4.0).round());
    }

    return MacroTargets(
      calories: targetCalories,
      proteinG: proteinG,
      carbsG: carbsG,
      fatG: fatG,
      dailyCaloricDelta: effectiveDailyDelta,
      floorApplied: floorApplied,
    );
  }

  /// Even 1.0x multiplier distribution across ISO weekdays `1` (Mon) through `7` (Sun).
  static Map<int, double> defaultDayMultipliers() => <int, double>{
        1: 1.0,
        2: 1.0,
        3: 1.0,
        4: 1.0,
        5: 1.0,
        6: 1.0,
        7: 1.0,
      };

  /// Higher-calorie weekend preset (Mon–Fri 0.92x, Sat–Sun 1.20x; sum == 7.0).
  static Map<int, double> weekendShiftPreset() => <int, double>{
        1: 0.92,
        2: 0.92,
        3: 0.92,
        4: 0.92,
        5: 0.92,
        6: 1.20,
        7: 1.20,
      };

  /// Training-day calorie cycling preset (Mon/Wed/Fri/Sat 1.06x, Tue/Thu/Sun 0.92x; sum == 7.0).
  static Map<int, double> trainingDayPreset() => <int, double>{
        1: 1.06,
        2: 0.92,
        3: 1.06,
        4: 0.92,
        5: 1.06,
        6: 1.06,
        7: 0.92,
      };

  /// Collaborative day-shifting rebalancer.
  ///
  /// Ensures all 7 weekday keys (`1..7`) exist, bounds every day to `[0.65, 1.45]`,
  /// respects [lockedWeekdays] whenever mathematically feasible, and redistributes
  /// remaining budget across unlocked days proportionally so the sum across all
  /// 7 weekdays is strictly `7.0`.
  static Map<int, double> rebalanceDayMultipliers({
    required Map<int, double> current,
    required int changedWeekday,
    required double newMultiplier,
    Set<int> lockedWeekdays = const <int>{},
  }) {
    final Map<int, double> result = <int, double>{
      for (int d = 1; d <= 7; d++)
        d: (current[d] ?? 1.0)
            .clamp(minDayMultiplier, maxDayMultiplier)
            .toDouble(),
    };

    final bool validChanged = changedWeekday >= 1 && changedWeekday <= 7;
    final Set<int> effectiveLocked = <int>{
      for (final int d in lockedWeekdays)
        if (d >= 1 && d <= 7 && d != changedWeekday) d,
    };
    final List<int> unlocked = <int>[
      for (int d = 1; d <= 7; d++)
        if (d != changedWeekday && !effectiveLocked.contains(d)) d,
    ];

    if (!validChanged) {
      final List<int> adjustable =
          unlocked.isNotEmpty ? unlocked : <int>[1, 2, 3, 4, 5, 6, 7];
      final double lockedSum = <int>[
        for (int d = 1; d <= 7; d++)
          if (!adjustable.contains(d)) d,
      ].fold<double>(0.0, (double s, int d) => s + result[d]!);
      _distributeProportionally(
        result: result,
        adjustableDays: adjustable,
        targetBudget: weeklyMultiplierSum - lockedSum,
      );
      return result;
    }

    final double lockedSum = effectiveLocked.fold<double>(
      0.0,
      (double sum, int d) => sum + result[d]!,
    );

    final double minFeasibleChanged = math.max(
      minDayMultiplier,
      weeklyMultiplierSum - lockedSum - unlocked.length * maxDayMultiplier,
    );
    final double maxFeasibleChanged = math.min(
      maxDayMultiplier,
      weeklyMultiplierSum - lockedSum - unlocked.length * minDayMultiplier,
    );

    if (minFeasibleChanged <= maxFeasibleChanged + 1e-12) {
      final double safeMin = math.min(minFeasibleChanged, maxFeasibleChanged);
      final double safeMax = math.max(minFeasibleChanged, maxFeasibleChanged);
      final double clampedChanged =
          newMultiplier.clamp(safeMin, safeMax).toDouble();
      result[changedWeekday] = clampedChanged;

      final double remainingBudget =
          weeklyMultiplierSum - lockedSum - clampedChanged;
      _distributeProportionally(
        result: result,
        adjustableDays: unlocked,
        targetBudget: remainingBudget,
      );
    } else {
      // Locked days alone cannot satisfy the [0.65, 1.45] simplex constraint;
      // unlock other days so the invariant sum == 7.0 always holds cleanly.
      final double clampedChanged = newMultiplier
          .clamp(minDayMultiplier, maxDayMultiplier)
          .toDouble();
      result[changedWeekday] = clampedChanged;
      final List<int> allOtherDays = <int>[
        for (int d = 1; d <= 7; d++)
          if (d != changedWeekday) d,
      ];
      _distributeProportionally(
        result: result,
        adjustableDays: allOtherDays,
        targetBudget: weeklyMultiplierSum - clampedChanged,
      );
    }

    // Absorb any sub-epsilon IEEE-754 rounding drift on an adjustable day with slack.
    final double totalSum = result.values.fold<double>(0.0, (double a, double b) => a + b);
    final double residual = weeklyMultiplierSum - totalSum;
    if (residual.abs() > 0.0) {
      final List<int> candidates = <int>[
        ...unlocked,
        changedWeekday,
        for (int d = 1; d <= 7; d++) d,
      ];
      for (final int d in candidates) {
        final double candidateVal = result[d]! + residual;
        if (candidateVal >= minDayMultiplier - 1e-12 &&
            candidateVal <= maxDayMultiplier + 1e-12) {
          result[d] = candidateVal
              .clamp(minDayMultiplier, maxDayMultiplier)
              .toDouble();
          break;
        }
      }
    }

    return result;
  }

  /// Computes weekday-specific targets by keeping [MacroTargets.proteinG] fixed
  /// across the entire week while scaling carbohydrate and fat intake proportionally
  /// to meet `(baseTargets.calories * multiplier).round()`.
  static MacroTargets targetsForWeekday({
    required MacroTargets baseTargets,
    required Map<int, double> multipliers,
    required int weekday,
  }) {
    final double mult = (multipliers[weekday] ?? 1.0)
        .clamp(minDayMultiplier, maxDayMultiplier)
        .toDouble();

    if ((mult - 1.0).abs() < 1e-9) {
      return baseTargets;
    }

    final int targetCalories = math.max(400, (baseTargets.calories * mult).round());
    final int proteinG = math.min(baseTargets.proteinG, targetCalories ~/ 4);
    final int remainingKcal = math.max(0, targetCalories - proteinG * 4);

    final int baseFatKcal = baseTargets.fatG * 9;
    final int baseCarbsKcal = baseTargets.carbsG * 4;
    final int baseNonProteinKcal = baseFatKcal + baseCarbsKcal;

    final double fatShare =
        baseNonProteinKcal > 0 ? baseFatKcal / baseNonProteinKcal : 0.35;

    final int maxPossibleFatG = remainingKcal ~/ 9;
    final int fatG = ((remainingKcal * fatShare) / 9.0)
        .round()
        .clamp(0, maxPossibleFatG);
    final int carbsG = math.max(0, ((remainingKcal - fatG * 9) / 4.0).round());

    final double dayCaloricDelta =
        baseTargets.dailyCaloricDelta + (targetCalories - baseTargets.calories);

    return MacroTargets(
      calories: targetCalories,
      proteinG: proteinG,
      carbsG: carbsG,
      fatG: fatG,
      dailyCaloricDelta: dayCaloricDelta,
      floorApplied: baseTargets.floorApplied,
    );
  }

  /// Generates a weekly coaching check-in proposal with updated macro targets
  /// and clear, science-backed rationale explaining the expenditure shift.
  static WeeklyCheckInRecommendation buildWeeklyCheckIn({
    required double previousTdee,
    required double newTdee,
    required double confidenceScore,
    required double weeklyWeightDeltaKg,
    required double trendWeightKg,
    required String sex,
    int? age,
    required String goalType,
    required double targetWeeklyRatePct,
    required String macroPreset,
    required double proteinPerKg,
    required MacroTargets previousTargets,
    bool allowBelowSafetyFloor = false,
  }) {
    final double tdeeDelta = newTdee - previousTdee;
    final MacroTargets recommendedTargets = allocate(
      tdeeKcal: newTdee,
      trendWeightKg: trendWeightKg,
      sex: sex,
      age: age,
      goalType: goalType,
      targetWeeklyRatePct: targetWeeklyRatePct,
      macroPreset: macroPreset,
      proteinPerKg: proteinPerKg,
      allowBelowSafetyFloor: allowBelowSafetyFloor,
    );

    final String rationale = _buildRationale(
      previousTdee: previousTdee,
      newTdee: newTdee,
      tdeeDelta: tdeeDelta,
      confidenceScore: confidenceScore,
      weeklyWeightDeltaKg: weeklyWeightDeltaKg,
      goalType: goalType,
      previousTargets: previousTargets,
      recommendedTargets: recommendedTargets,
    );

    return WeeklyCheckInRecommendation(
      previousTdee: previousTdee,
      newTdee: newTdee,
      tdeeDelta: tdeeDelta,
      confidenceScore: confidenceScore,
      weeklyWeightDeltaKg: weeklyWeightDeltaKg,
      previousTargets: previousTargets,
      recommendedTargets: recommendedTargets,
      rationale: rationale,
    );
  }

  /// Dynamic daily hydration goal in milliliters, scaled by body mass and activity.
  static int calculateDynamicWaterGoalMl({
    required double weightKg,
    required int steps,
  }) {
    final double safeWeight = weightKg > 0 ? weightKg : 0.0;
    final int safeSteps = steps > 0 ? steps : 0;
    return (35.0 * safeWeight + (safeSteps / 1000.0) * 50.0)
        .round()
        .clamp(1500, 6000);
  }

  /// Estimates active energy burned from step count and body weight (kcal).
  static double estimateStepCalories({
    required int steps,
    required double weightKg,
  }) {
    if (steps <= 0 || weightKg <= 0) return 0.0;
    return steps * weightKg * 0.00057;
  }

  /// Estimates walking distance in kilometers from steps and stature (cm)
  /// or an explicit calibrated [customStrideCm].
  static double estimateStepDistanceKm({
    required int steps,
    required double heightCm,
    double? customStrideCm,
  }) {
    if (steps <= 0 || heightCm <= 0) return 0.0;
    final double strideCm = (customStrideCm != null && customStrideCm > 0)
        ? customStrideCm
        : heightCm * 0.414;
    return steps * (strideCm / 100000.0);
  }

  /// Estimates brisk active minutes from daily step count (~100 steps/min).
  static int estimateActiveMinutes(int steps) {
    if (steps <= 0) return 0;
    return (steps / 100.0).round();
  }

  /// Bounded proportional simplex solver (water-filling) guaranteeing every day
  /// stays within `[minDayMultiplier, maxDayMultiplier]` and sums exactly to [targetBudget].
  static void _distributeProportionally({
    required Map<int, double> result,
    required List<int> adjustableDays,
    required double targetBudget,
  }) {
    if (adjustableDays.isEmpty) {
      return;
    }

    final List<int> active = List<int>.of(adjustableDays);
    double remaining = targetBudget.clamp(
      active.length * minDayMultiplier,
      active.length * maxDayMultiplier,
    ).toDouble();

    while (active.isNotEmpty) {
      final int count = active.length;
      final double currentSum = active.fold<double>(
        0.0,
        (double sum, int d) => sum + result[d]!,
      );

      final Map<int, double> proposed = <int, double>{};
      for (final int d in active) {
        if (currentSum > 1e-9) {
          proposed[d] = remaining * (result[d]! / currentSum);
        } else {
          proposed[d] = remaining / count;
        }
      }

      // Clamp the single most-violating day whose boundary assignment keeps the
      // remaining (count - 1) days strictly feasible within [L, U].
      int? dayToClamp;
      double clampValue = 0.0;
      double worstViolation = 0.0;

      for (final int d in active) {
        final double val = proposed[d]!;
        if (val < minDayMultiplier) {
          final double violation = minDayMultiplier - val;
          final double nextBudget = remaining - minDayMultiplier;
          final bool feasible = count == 1 ||
              (nextBudget >= (count - 1) * minDayMultiplier - 1e-12 &&
                  nextBudget <= (count - 1) * maxDayMultiplier + 1e-12);
          if (feasible && violation > worstViolation) {
            worstViolation = violation;
            dayToClamp = d;
            clampValue = minDayMultiplier;
          }
        } else if (val > maxDayMultiplier) {
          final double violation = val - maxDayMultiplier;
          final double nextBudget = remaining - maxDayMultiplier;
          final bool feasible = count == 1 ||
              (nextBudget >= (count - 1) * minDayMultiplier - 1e-12 &&
                  nextBudget <= (count - 1) * maxDayMultiplier + 1e-12);
          if (feasible && violation > worstViolation) {
            worstViolation = violation;
            dayToClamp = d;
            clampValue = maxDayMultiplier;
          }
        }
      }

      if (dayToClamp == null) {
        for (final int d in active) {
          result[d] = proposed[d]!
              .clamp(minDayMultiplier, maxDayMultiplier)
              .toDouble();
        }
        break;
      }

      result[dayToClamp] = clampValue;
      remaining -= clampValue;
      active.remove(dayToClamp);
    }
  }

  static String _buildRationale({
    required double previousTdee,
    required double newTdee,
    required double tdeeDelta,
    required double confidenceScore,
    required double weeklyWeightDeltaKg,
    required String goalType,
    required MacroTargets previousTargets,
    required MacroTargets recommendedTargets,
  }) {
    final int newTdeeRounded = newTdee.round();
    final int prevTdeeRounded = previousTdee.round();
    final int tdeeShift = tdeeDelta.round();
    final int calorieShift =
        recommendedTargets.calories - previousTargets.calories;
    final int confidencePct = (confidenceScore.clamp(0.0, 1.0) * 100).round();

    final String goalLabel = switch (goalType.toLowerCase().trim()) {
      'lose' => 'fat loss',
      'gain' => 'lean mass gain',
      'reverse' => 'reverse-diet recovery',
      _ => 'weight maintenance',
    };

    final String weightSign = weeklyWeightDeltaKg >= 0 ? '+' : '';
    final String weightVelocityStr =
        '$weightSign${weeklyWeightDeltaKg.toStringAsFixed(2)} kg/wk';

    if (confidenceScore < 0.35) {
      return 'Tracking coverage was limited this cycle ($confidencePct% confidence), '
          'so your estimated expenditure stayed anchored near $newTdeeRounded kcal/day '
          '(from $prevTdeeRounded kcal/day) to avoid reacting to incomplete data. '
          'Log daily calories and regular morning weigh-ins to sharpen next week\'s '
          '$goalLabel adaptation.';
    }

    final String tdeePhrase;
    if (tdeeShift.abs() < 15) {
      tdeePhrase =
          'Your adaptive expenditure held steady at $newTdeeRounded kcal/day '
          '($confidencePct% confidence)';
    } else if (tdeeShift > 0) {
      tdeePhrase =
          'Your adaptive expenditure rose by +$tdeeShift kcal to $newTdeeRounded kcal/day '
          '($confidencePct% confidence)';
    } else {
      tdeePhrase =
          'Your adaptive expenditure adapted down by $tdeeShift kcal to $newTdeeRounded kcal/day '
          '($confidencePct% confidence)';
    }

    final String targetPhrase;
    if (recommendedTargets.floorApplied) {
      targetPhrase =
          'Your target is held at the ${recommendedTargets.calories} kcal/day safety floor '
          '(protein ${recommendedTargets.proteinG}g) to protect lean tissue and nutrient sufficiency.';
    } else if (calorieShift.abs() < 10) {
      targetPhrase =
          'Your daily target stays at ${recommendedTargets.calories} kcal/day '
          '(protein ${recommendedTargets.proteinG}g) to keep your $goalLabel pace on track.';
    } else if (calorieShift > 0) {
      targetPhrase =
          'Your daily target increases by +$calorieShift kcal to ${recommendedTargets.calories} kcal/day '
          '(protein anchored at ${recommendedTargets.proteinG}g) to match your updated metabolism for $goalLabel.';
    } else {
      targetPhrase =
          'Your daily target adjusts by $calorieShift kcal to ${recommendedTargets.calories} kcal/day '
          '(protein anchored at ${recommendedTargets.proteinG}g) to keep your $goalLabel rate on schedule.';
    }

    return '$tdeePhrase while trend weight moved $weightVelocityStr. $targetPhrase';
  }
}
