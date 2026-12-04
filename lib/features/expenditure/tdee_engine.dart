import 'dart:math' as math;

/// A single body-weight observation paired with its smoothed EWMA trend weight.
class WeightPoint {
  const WeightPoint({
    required this.date,
    required this.rawWeightKg,
    this.trendWeightKg,
  });

  final DateTime date;
  final double rawWeightKg;
  final double? trendWeightKg;

  /// Returns [trendWeightKg] when available, otherwise falls back to [rawWeightKg].
  double get effectiveWeightKg => trendWeightKg ?? rawWeightKg;

  WeightPoint copyWith({
    DateTime? date,
    double? rawWeightKg,
    double? trendWeightKg,
  }) {
    return WeightPoint(
      date: date ?? this.date,
      rawWeightKg: rawWeightKg ?? this.rawWeightKg,
      trendWeightKg: trendWeightKg ?? this.trendWeightKg,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WeightPoint &&
        other.date == date &&
        other.rawWeightKg == rawWeightKg &&
        other.trendWeightKg == trendWeightKg;
  }

  @override
  int get hashCode => Object.hash(date, rawWeightKg, trendWeightKg);

  @override
  String toString() =>
      'WeightPoint(date: $date, rawWeightKg: $rawWeightKg, trendWeightKg: $trendWeightKg)';
}

/// Total logged caloric intake for a calendar day.
class DailyIntakePoint {
  const DailyIntakePoint({
    required this.date,
    required this.calories,
  });

  final DateTime date;
  final double calories;

  DailyIntakePoint copyWith({
    DateTime? date,
    double? calories,
  }) {
    return DailyIntakePoint(
      date: date ?? this.date,
      calories: calories ?? this.calories,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DailyIntakePoint &&
        other.date == date &&
        other.calories == calories;
  }

  @override
  int get hashCode => Object.hash(date, calories);

  @override
  String toString() => 'DailyIntakePoint(date: $date, calories: $calories)';
}

/// Output snapshot from a single adaptive TDEE expenditure update step.
class TdeeUpdateResult {
  const TdeeUpdateResult({
    required this.expenditureKcal,
    required this.impliedTdeeKcal,
    required this.confidenceScore,
    required this.rolling14dIntakeKcal,
    required this.rolling14dWeightDeltaKg,
    required this.validNutritionDays,
    required this.weighInDays,
  });

  final double expenditureKcal;
  final double impliedTdeeKcal;
  final double confidenceScore;
  final double rolling14dIntakeKcal;
  final double rolling14dWeightDeltaKg;
  final int validNutritionDays;
  final int weighInDays;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TdeeUpdateResult &&
        other.expenditureKcal == expenditureKcal &&
        other.impliedTdeeKcal == impliedTdeeKcal &&
        other.confidenceScore == confidenceScore &&
        other.rolling14dIntakeKcal == rolling14dIntakeKcal &&
        other.rolling14dWeightDeltaKg == rolling14dWeightDeltaKg &&
        other.validNutritionDays == validNutritionDays &&
        other.weighInDays == weighInDays;
  }

  @override
  int get hashCode => Object.hash(
        expenditureKcal,
        impliedTdeeKcal,
        confidenceScore,
        rolling14dIntakeKcal,
        rolling14dWeightDeltaKg,
        validNutritionDays,
        weighInDays,
      );

  @override
  String toString() =>
      'TdeeUpdateResult(expenditureKcal: ${expenditureKcal.toStringAsFixed(1)}, '
      'impliedTdeeKcal: ${impliedTdeeKcal.toStringAsFixed(1)}, '
      'confidenceScore: ${confidenceScore.toStringAsFixed(2)}, '
      'rolling14dIntakeKcal: ${rolling14dIntakeKcal.toStringAsFixed(1)}, '
      'rolling14dWeightDeltaKg: ${rolling14dWeightDeltaKg.toStringAsFixed(3)}, '
      'validNutritionDays: $validNutritionDays, weighInDays: $weighInDays)';
}

/// Trajectory forecast for reaching a target [goalWeightKg] from current trend weight.
class GoalTrajectoryProjection {
  const GoalTrajectoryProjection({
    required this.currentTrendKg,
    required this.goalWeightKg,
    required this.remainingDeltaKg,
    required this.weeklyRateKg,
    required this.estimatedDays,
    required this.estimatedArrivalDate,
    required this.isAlignedWithGoal,
    required this.isAchieved,
  });

  final double currentTrendKg;
  final double goalWeightKg;
  final double remainingDeltaKg;
  final double weeklyRateKg;
  final int estimatedDays;
  final DateTime estimatedArrivalDate;
  final bool isAlignedWithGoal;
  final bool isAchieved;
}

/// Pure-Dart metabolic science engine implementing MacroFactor-inspired
/// BMR equations, gap-interpolated EWMA trend weight smoothing, rolling
/// Bayesian/EMA dynamic expenditure solving, weekly velocity, and US Navy BF%.
class TdeeEngine {
  const TdeeEngine._();

  /// 10-day Exponentially Weighted Moving Average smoothing factor (~0.181818).
  static const double ewmaAlpha = 2.0 / (10.0 + 1.0);

  /// Approximate metabolizable energy equivalence per kilogram of body tissue.
  static const double kcalPerKgTissue = 7700.0;

  static const double _minBmrMultiplier = 1.05;
  static const double _maxBmrMultiplier = 2.60;
  static const double _validNutritionFraction = 0.40;
  static const double _maxGamma = 0.15;
  static const int _stabilizationWindowDays = 21;
  static const int _minPreferredNutritionDays = 5;

  /// Katch-McArdle resting metabolic rate using lean body mass.
  ///
  /// [bodyFatPct] is clamped to physiological limits `[3.0, 65.0]`.
  static double calculateKatchMcArdleBmr({
    required double weightKg,
    required double bodyFatPct,
  }) {
    final double clampedBf = bodyFatPct.clamp(3.0, 65.0).toDouble();
    final double leanBodyMassKg = weightKg * (1.0 - clampedBf / 100.0);
    return 370.0 + 21.6 * leanBodyMassKg;
  }

  /// Mifflin-St Jeor resting metabolic rate equation.
  static double calculateMifflinStJeorBmr({
    required double weightKg,
    required double heightCm,
    required int age,
    required String sex,
  }) {
    final double sexConstant =
        sex.toLowerCase().trim() == 'female' ? -161.0 : 5.0;
    return 10.0 * weightKg + 6.25 * heightCm - 5.0 * age + sexConstant;
  }

  /// Selects Katch-McArdle when a valid positive [bodyFatPct] is supplied,
  /// otherwise falls back to Mifflin-St Jeor.
  static double calculateBmr({
    required double weightKg,
    required double heightCm,
    required int age,
    required String sex,
    double? bodyFatPct,
  }) {
    if (bodyFatPct != null && bodyFatPct > 0) {
      return calculateKatchMcArdleBmr(
        weightKg: weightKg,
        bodyFatPct: bodyFatPct,
      );
    }
    return calculateMifflinStJeorBmr(
      weightKg: weightKg,
      heightCm: heightCm,
      age: age,
      sex: sex,
    );
  }

  /// Initial TDEE prior prior to accumulating real-world weigh-in and intake data.
  static double calculateColdStartTdee({
    required double weightKg,
    required double heightCm,
    required int age,
    required String sex,
    required double activityMultiplier,
    double? bodyFatPct,
  }) {
    final double bmr = calculateBmr(
      weightKg: weightKg,
      heightCm: heightCm,
      age: age,
      sex: sex,
      bodyFatPct: bodyFatPct,
    );
    final double clampedMultiplier = activityMultiplier.clamp(1.2, 2.2).toDouble();
    return bmr * clampedMultiplier;
  }

  /// Gap-interpolated Exponentially Weighted Moving Average step for scale weight.
  ///
  /// Uses exact continuous compounding `1 - (1 - alpha)^k` over [daysGap] days
  /// so missed weigh-in days decay smoothly without bias.
  static double calculateEwmaTrendWeight({
    required double previousTrendKg,
    required double rawWeightKg,
    required int daysGap,
  }) {
    final int k = daysGap < 1 ? 1 : daysGap;
    final double effectiveAlpha =
        1.0 - math.pow(1.0 - ewmaAlpha, k).toDouble();
    return previousTrendKg + effectiveAlpha * (rawWeightKg - previousTrendKg);
  }

  /// Chronologically sorts [rawWeights] by calendar day and computes the full
  /// gap-interpolated EWMA [WeightPoint.trendWeightKg] series.
  static List<WeightPoint> recomputeTrendSeries(List<WeightPoint> rawWeights) {
    if (rawWeights.isEmpty) {
      return const <WeightPoint>[];
    }

    final List<WeightPoint> sorted = List<WeightPoint>.of(rawWeights)
      ..sort((WeightPoint a, WeightPoint b) {
        final int dayCmp = _dayIndex(a.date).compareTo(_dayIndex(b.date));
        if (dayCmp != 0) return dayCmp;
        return a.date.compareTo(b.date);
      });

    final List<WeightPoint> result = <WeightPoint>[];
    double currentTrend = sorted.first.rawWeightKg;
    int prevDay = _dayIndex(sorted.first.date);

    result.add(sorted.first.copyWith(trendWeightKg: currentTrend));

    for (int i = 1; i < sorted.length; i++) {
      final WeightPoint point = sorted[i];
      final int currentDay = _dayIndex(point.date);
      final int daysGap = currentDay - prevDay;
      currentTrend = calculateEwmaTrendWeight(
        previousTrendKg: currentTrend,
        rawWeightKg: point.rawWeightKg,
        daysGap: daysGap,
      );
      result.add(point.copyWith(trendWeightKg: currentTrend));
      prevDay = currentDay;
    }

    return result;
  }

  /// Solves adaptive dynamic expenditure (TDEE) over a rolling window ending on
  /// [asOfDate] using energy-balance inversion with confidence-scaled EMA damping.
  ///
  /// Automatically evaluates a 21-day stabilization window when fewer than 5 valid
  /// nutrition days exist in the default [windowDays] window.
  static TdeeUpdateResult solveAdaptiveTdee({
    required double previousTdeeKcal,
    required double bmrKcal,
    required double targetCaloriesKcal,
    required List<DailyIntakePoint> recentIntakes,
    required List<WeightPoint> trendWeights,
    required DateTime asOfDate,
    int windowDays = 14,
    Set<DateTime> fastedDates = const <DateTime>{},
    Set<DateTime> excludedDates = const <DateTime>{},
  }) {
    final int baseWindowDays = windowDays < 1 ? 14 : windowDays;
    final int endDay = _dayIndex(asOfDate);
    final double minValidCalories = targetCaloriesKcal > 0
        ? targetCaloriesKcal * _validNutritionFraction
        : 1.0;

    final Set<int> fastedDayIndices = <int>{
      for (final DateTime d in fastedDates) _dayIndex(d),
    };
    final Set<int> excludedDayIndices = <int>{
      for (final DateTime d in excludedDates) _dayIndex(d),
    };

    // Aggregate daily intakes by calendar day so multi-entry days are summed cleanly.
    final Map<int, double> dailyIntakeMap = <int, double>{};
    for (final DailyIntakePoint point in recentIntakes) {
      final int day = _dayIndex(point.date);
      if (excludedDayIndices.contains(day)) continue;
      dailyIntakeMap[day] = (dailyIntakeMap[day] ?? 0.0) + point.calories;
    }
    for (final int fastedDay in fastedDayIndices) {
      if (!excludedDayIndices.contains(fastedDay)) {
        dailyIntakeMap.putIfAbsent(fastedDay, () => 0.0);
      }
    }

    // Ensure every weight point has a valid trend weight without mutating precomputed history.
    final List<WeightPoint> preparedWeights;
    if (trendWeights.isEmpty) {
      preparedWeights = const <WeightPoint>[];
    } else if (trendWeights.any((WeightPoint w) => w.trendWeightKg == null)) {
      preparedWeights = recomputeTrendSeries(trendWeights);
    } else {
      preparedWeights = List<WeightPoint>.of(trendWeights)
        ..sort((WeightPoint a, WeightPoint b) {
          final int dayCmp = _dayIndex(a.date).compareTo(_dayIndex(b.date));
          if (dayCmp != 0) return dayCmp;
          return a.date.compareTo(b.date);
        });
    }

    // Collapse multiple same-day weigh-ins to the latest entry for that calendar day.
    final Map<int, WeightPoint> dailyWeightMap = <int, WeightPoint>{};
    for (final WeightPoint point in preparedWeights) {
      dailyWeightMap[_dayIndex(point.date)] = point;
    }
    final List<int> sortedWeightDays = dailyWeightMap.keys.toList()..sort();

    _WindowStats activeStats = _evaluateWindow(
      windowDays: baseWindowDays,
      endDay: endDay,
      minValidCalories: minValidCalories,
      dailyIntakeMap: dailyIntakeMap,
      fastedDayIndices: fastedDayIndices,
      excludedDayIndices: excludedDayIndices,
      dailyWeightMap: dailyWeightMap,
      sortedWeightDays: sortedWeightDays,
    );

    // Check 21-day stabilization window when fewer than 5 valid nutrition days in base window.
    if (activeStats.validNutritionDays < _minPreferredNutritionDays &&
        baseWindowDays < _stabilizationWindowDays) {
      final _WindowStats stabilizedStats = _evaluateWindow(
        windowDays: _stabilizationWindowDays,
        endDay: endDay,
        minValidCalories: minValidCalories,
        dailyIntakeMap: dailyIntakeMap,
        fastedDayIndices: fastedDayIndices,
        excludedDayIndices: excludedDayIndices,
        dailyWeightMap: dailyWeightMap,
        sortedWeightDays: sortedWeightDays,
      );

      final bool improvesNutrition =
          stabilizedStats.validNutritionDays > activeStats.validNutritionDays;
      final bool unlocksSufficientWeights =
          activeStats.weighInDays < 2 && stabilizedStats.weighInDays >= 2;
      if (improvesNutrition || unlocksSufficientWeights) {
        activeStats = stabilizedStats;
      }
    }

    final double nutritionRatio =
        (activeStats.validNutritionDays / activeStats.windowDays)
            .clamp(0.0, 1.0)
            .toDouble();
    final double weighInRatio =
        (activeStats.weighInDays / (activeStats.windowDays * 0.5))
            .clamp(0.0, 1.0)
            .toDouble();
    final double completenessRatio =
        (0.65 * nutritionRatio + 0.35 * weighInRatio)
            .clamp(0.0, 1.0)
            .toDouble();

    final bool insufficientData = activeStats.validNutritionDays < 3 ||
        activeStats.weighInDays < 2 ||
        activeStats.spanDays < 3;

    if (insufficientData) {
      final double lowConfidence =
          (completenessRatio * 0.5).clamp(0.0, 0.35).toDouble();
      return TdeeUpdateResult(
        expenditureKcal: previousTdeeKcal,
        impliedTdeeKcal: previousTdeeKcal,
        confidenceScore: lowConfidence,
        rolling14dIntakeKcal: activeStats.avgIntakeKcal,
        rolling14dWeightDeltaKg: activeStats.deltaTrendKg,
        validNutritionDays: activeStats.validNutritionDays,
        weighInDays: activeStats.weighInDays,
      );
    }

    final double impliedTdee = activeStats.avgIntakeKcal -
        (activeStats.deltaTrendKg * kcalPerKgTissue) / activeStats.spanDays;

    final double minTdee = bmrKcal > 0
        ? bmrKcal * _minBmrMultiplier
        : math.max(800.0, previousTdeeKcal * 0.5);
    final double maxTdee = bmrKcal > 0
        ? bmrKcal * _maxBmrMultiplier
        : math.max(minTdee + 100.0, previousTdeeKcal * 2.0);
    final double clampedImplied = impliedTdee.clamp(minTdee, maxTdee).toDouble();

    final double gamma = _maxGamma * completenessRatio;
    final double newTdee =
        (1.0 - gamma) * previousTdeeKcal + gamma * clampedImplied;

    return TdeeUpdateResult(
      expenditureKcal: newTdee,
      impliedTdeeKcal: clampedImplied,
      confidenceScore: completenessRatio,
      rolling14dIntakeKcal: activeStats.avgIntakeKcal,
      rolling14dWeightDeltaKg: activeStats.deltaTrendKg,
      validNutritionDays: activeStats.validNutritionDays,
      weighInDays: activeStats.weighInDays,
    );
  }

  /// Computes weekly trend weight velocity (`kg/week`) across the most recent
  /// 7–14 days of trend weights.
  static double calculateWeeklyVelocityKg(List<WeightPoint> trendWeights) {
    if (trendWeights.length < 2) {
      return 0.0;
    }

    final List<WeightPoint> series =
        trendWeights.any((WeightPoint w) => w.trendWeightKg == null)
            ? recomputeTrendSeries(trendWeights)
            : (List<WeightPoint>.of(trendWeights)
              ..sort((WeightPoint a, WeightPoint b) {
                final int dayCmp =
                    _dayIndex(a.date).compareTo(_dayIndex(b.date));
                if (dayCmp != 0) return dayCmp;
                return a.date.compareTo(b.date);
              }));

    final Map<int, WeightPoint> dailyMap = <int, WeightPoint>{};
    for (final WeightPoint point in series) {
      dailyMap[_dayIndex(point.date)] = point;
    }
    if (dailyMap.length < 2) {
      return 0.0;
    }

    final List<int> sortedDays = dailyMap.keys.toList()..sort();
    final int latestDay = sortedDays.last;
    final WeightPoint latestPoint = dailyMap[latestDay]!;

    final int windowMinDay = latestDay - 14;
    final int windowMaxDay = latestDay - 7;

    int? referenceDay;

    // Prefer the earliest trend weight inside [latestDay - 14 .. latestDay - 7]
    // for maximum stability across the 7-14 day lookback window.
    for (final int day in sortedDays) {
      if (day >= windowMinDay && day <= windowMaxDay) {
        referenceDay = day;
        break;
      }
    }

    // If no points exist in [latestDay - 14 .. latestDay - 7], pick the earliest
    // point within the last 7 days (short tracking history).
    if (referenceDay == null) {
      for (final int day in sortedDays) {
        if (day > windowMaxDay && day < latestDay) {
          referenceDay = day;
          break;
        }
      }
    }

    // If the prior weigh-in was more than 14 days ago, use the closest prior point.
    referenceDay ??= sortedDays[sortedDays.length - 2];

    final int spanDays = latestDay - referenceDay;
    if (spanDays <= 0) {
      return 0.0;
    }

    final WeightPoint refPoint = dailyMap[referenceDay]!;
    final double deltaKg =
        latestPoint.effectiveWeightKg - refPoint.effectiveWeightKg;
    return (deltaKg / spanDays) * 7.0;
  }

  /// Estimates body fat percentage using the official US Navy circumference equations.
  ///
  /// Returns `null` when anthropometric inputs are missing or geometrically invalid
  /// (e.g., `waistCm <= neckCm` for males or missing [hipsCm] for females).
  /// Valid outputs are clamped to `[3.0, 60.0]`.
  static double? calculateNavyBodyFatPct({
    required String sex,
    required double heightCm,
    required double neckCm,
    required double waistCm,
    double? hipsCm,
  }) {
    if (heightCm <= 0 || neckCm <= 0 || waistCm <= 0) {
      return null;
    }

    final bool isFemale = sex.toLowerCase().trim() == 'female';
    final double denom;

    if (isFemale) {
      if (hipsCm == null || hipsCm <= 0) {
        return null;
      }
      final double circumferenceTerm = waistCm + hipsCm - neckCm;
      if (circumferenceTerm <= 0) {
        return null;
      }
      denom = 1.29579 -
          0.35004 * _log10(circumferenceTerm) +
          0.22100 * _log10(heightCm);
    } else {
      final double circumferenceTerm = waistCm - neckCm;
      if (circumferenceTerm <= 0) {
        return null;
      }
      denom = 1.0324 -
          0.19077 * _log10(circumferenceTerm) +
          0.15456 * _log10(heightCm);
    }

    if (denom <= 0 || denom.isNaN || denom.isInfinite) {
      return null;
    }

    final double bodyFatPct = 495.0 / denom - 450.0;
    if (bodyFatPct.isNaN || bodyFatPct.isInfinite) {
      return null;
    }
    return bodyFatPct.clamp(3.0, 60.0).toDouble();
  }

  /// Projects goal arrival timeline from [currentTrendKg] toward [goalWeightKg]
  /// using the active [weeklyRatePct] phase velocity.
  static GoalTrajectoryProjection estimateGoalTrajectory({
    required double currentTrendKg,
    required double goalWeightKg,
    required double weeklyRatePct,
    required String goalType,
    DateTime? asOfDate,
  }) {
    final DateTime anchor = asOfDate ?? DateTime.now();
    final DateTime startDay = DateTime(anchor.year, anchor.month, anchor.day);
    final double remainingDelta = goalWeightKg - currentTrendKg;
    final bool isAchieved = remainingDelta.abs() <= 0.25;

    final String phase = goalType.toLowerCase().trim();
    double signedWeeklyKg;
    if (phase == 'maintain') {
      signedWeeklyKg = 0.0;
    } else if (phase == 'lose') {
      signedWeeklyKg = -(currentTrendKg * weeklyRatePct.abs() / 100.0);
    } else {
      signedWeeklyKg = currentTrendKg * weeklyRatePct.abs() / 100.0;
    }

    final bool isAligned = isAchieved ||
        (phase == 'lose' && remainingDelta < 0 && signedWeeklyKg < -0.01) ||
        ((phase == 'gain' || phase == 'reverse') &&
            remainingDelta > 0 &&
            signedWeeklyKg > 0.01);

    int estimatedDays = 0;
    if (!isAchieved && isAligned && signedWeeklyKg.abs() > 0.01) {
      estimatedDays =
          ((remainingDelta / signedWeeklyKg) * 7.0).ceil().clamp(1, 1825);
    }

    return GoalTrajectoryProjection(
      currentTrendKg: currentTrendKg,
      goalWeightKg: goalWeightKg,
      remainingDeltaKg: remainingDelta,
      weeklyRateKg: signedWeeklyKg,
      estimatedDays: estimatedDays,
      estimatedArrivalDate: startDay.add(Duration(days: estimatedDays)),
      isAlignedWithGoal: isAligned,
      isAchieved: isAchieved,
    );
  }

  /// Evaluates nutrition validity and boundary trend weights for a rolling window.
  static _WindowStats _evaluateWindow({
    required int windowDays,
    required int endDay,
    required double minValidCalories,
    required Map<int, double> dailyIntakeMap,
    required Set<int> fastedDayIndices,
    required Set<int> excludedDayIndices,
    required Map<int, WeightPoint> dailyWeightMap,
    required List<int> sortedWeightDays,
  }) {
    final int startDay = endDay - (windowDays - 1);

    int validNutritionDays = 0;
    double totalValidCalories = 0.0;
    dailyIntakeMap.forEach((int day, double calories) {
      if (day < startDay || day > endDay) return;
      if (excludedDayIndices.contains(day)) return;
      final bool isIntentionalFast = fastedDayIndices.contains(day);
      if (isIntentionalFast || calories >= minValidCalories) {
        validNutritionDays++;
        totalValidCalories += calories;
      }
    });

    final double avgIntakeKcal =
        validNutritionDays > 0 ? totalValidCalories / validNutritionDays : 0.0;

    final List<int> inWindowWeightDays = <int>[];
    for (final int day in sortedWeightDays) {
      if (day >= startDay && day <= endDay) {
        inWindowWeightDays.add(day);
      }
    }

    final int weighInDays = inWindowWeightDays.length;
    if (inWindowWeightDays.isEmpty) {
      return _WindowStats(
        windowDays: windowDays,
        validNutritionDays: validNutritionDays,
        weighInDays: 0,
        avgIntakeKcal: avgIntakeKcal,
        deltaTrendKg: 0.0,
        spanDays: 0,
      );
    }

    final int endWeightDay = inWindowWeightDays.last;

    // Locate the nearest trend weight to startDay (allowing a small baseline anchor
    // up to 2 days before startDay if no weigh-in landed near the window start).
    int? startWeightDay;
    int bestDistance = 1 << 30;
    for (final int day in sortedWeightDays) {
      if (day < startDay - 2 || day >= endWeightDay) {
        continue;
      }
      final int distance = (day - startDay).abs();
      final bool preferInsideWindowOnTie =
          distance == bestDistance && day >= startDay && (startWeightDay ?? -1) < startDay;
      if (distance < bestDistance || preferInsideWindowOnTie) {
        bestDistance = distance;
        startWeightDay = day;
      }
    }

    if (startWeightDay == null) {
      return _WindowStats(
        windowDays: windowDays,
        validNutritionDays: validNutritionDays,
        weighInDays: weighInDays,
        avgIntakeKcal: avgIntakeKcal,
        deltaTrendKg: 0.0,
        spanDays: 0,
      );
    }

    final int spanDays = endWeightDay - startWeightDay;
    final double startTrend = dailyWeightMap[startWeightDay]!.effectiveWeightKg;
    final double endTrend = dailyWeightMap[endWeightDay]!.effectiveWeightKg;

    return _WindowStats(
      windowDays: windowDays,
      validNutritionDays: validNutritionDays,
      weighInDays: weighInDays,
      avgIntakeKcal: avgIntakeKcal,
      deltaTrendKg: endTrend - startTrend,
      spanDays: spanDays,
    );
  }

  /// DST-safe integer day index derived from calendar year/month/day in UTC.
  static int _dayIndex(DateTime date) {
    return DateTime.utc(date.year, date.month, date.day)
            .millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
  }

  static double _log10(double value) => math.log(value) / math.ln10;
}

class _WindowStats {
  const _WindowStats({
    required this.windowDays,
    required this.validNutritionDays,
    required this.weighInDays,
    required this.avgIntakeKcal,
    required this.deltaTrendKg,
    required this.spanDays,
  });

  final int windowDays;
  final int validNutritionDays;
  final int weighInDays;
  final double avgIntakeKcal;
  final double deltaTrendKg;
  final int spanDays;
}
