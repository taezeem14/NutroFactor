import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:nutrofactor/core/providers/app_providers.dart';
import 'package:nutrofactor/core/services/notification_service.dart';
import 'package:nutrofactor/core/services/pedometer_service.dart';
import 'package:nutrofactor/core/services/recipe_share_service.dart';
import 'package:nutrofactor/features/expenditure/macro_allocator.dart';
import 'package:nutrofactor/features/expenditure/tdee_engine.dart';
import 'package:nutrofactor/features/onboarding/onboarding_controller.dart';
import 'package:nutrofactor/features/wellness/fasting_stage.dart';

void main() {
  group('TdeeEngine', () {
    test('constants match exact specifications', () {
      expect(TdeeEngine.ewmaAlpha, closeTo(2.0 / 11.0, 1e-12));
      expect(TdeeEngine.kcalPerKgTissue, 7700.0);
    });

    test('Katch-McArdle BMR computes lean mass accurately and clamps BF%', () {
      expect(
        TdeeEngine.calculateKatchMcArdleBmr(weightKg: 80.0, bodyFatPct: 15.0),
        closeTo(370.0 + 21.6 * 80.0 * 0.85, 1e-9),
      );
      expect(
        TdeeEngine.calculateKatchMcArdleBmr(weightKg: 80.0, bodyFatPct: 1.0),
        closeTo(370.0 + 21.6 * 80.0 * 0.97, 1e-9),
      );
      expect(
        TdeeEngine.calculateKatchMcArdleBmr(weightKg: 80.0, bodyFatPct: 80.0),
        closeTo(370.0 + 21.6 * 80.0 * 0.35, 1e-9),
      );
    });

    test('Mifflin-St Jeor BMR distinguishes male and female exact equations',
        () {
      expect(
        TdeeEngine.calculateMifflinStJeorBmr(
          weightKg: 80.0,
          heightCm: 180.0,
          age: 30,
          sex: 'male',
        ),
        closeTo(10 * 80 + 6.25 * 180 - 5 * 30 + 5, 1e-9),
      );
      expect(
        TdeeEngine.calculateMifflinStJeorBmr(
          weightKg: 60.0,
          heightCm: 165.0,
          age: 28,
          sex: 'female',
        ),
        closeTo(10 * 60 + 6.25 * 165 - 5 * 28 - 161, 1e-9),
      );
    });

    test('calculateBmr selects Katch-McArdle only when bodyFatPct > 0', () {
      final double withBf = TdeeEngine.calculateBmr(
        weightKg: 80.0,
        heightCm: 180.0,
        age: 30,
        sex: 'male',
        bodyFatPct: 18.0,
      );
      expect(
        withBf,
        closeTo(
          TdeeEngine.calculateKatchMcArdleBmr(weightKg: 80.0, bodyFatPct: 18.0),
          1e-9,
        ),
      );

      final double withoutBf = TdeeEngine.calculateBmr(
        weightKg: 80.0,
        heightCm: 180.0,
        age: 30,
        sex: 'male',
        bodyFatPct: null,
      );
      expect(
        withoutBf,
        closeTo(
          TdeeEngine.calculateMifflinStJeorBmr(
            weightKg: 80.0,
            heightCm: 180.0,
            age: 30,
            sex: 'male',
          ),
          1e-9,
        ),
      );

      final double zeroBf = TdeeEngine.calculateBmr(
        weightKg: 80.0,
        heightCm: 180.0,
        age: 30,
        sex: 'male',
        bodyFatPct: 0.0,
      );
      expect(zeroBf, closeTo(withoutBf, 1e-9));
    });

    test('calculateColdStartTdee clamps activity multiplier to [1.2, 2.2]', () {
      final double bmr = TdeeEngine.calculateMifflinStJeorBmr(
        weightKg: 75.0,
        heightCm: 175.0,
        age: 30,
        sex: 'male',
      );
      expect(
        TdeeEngine.calculateColdStartTdee(
          weightKg: 75.0,
          heightCm: 175.0,
          age: 30,
          sex: 'male',
          activityMultiplier: 0.8,
        ),
        closeTo(bmr * 1.2, 1e-9),
      );
      expect(
        TdeeEngine.calculateColdStartTdee(
          weightKg: 75.0,
          heightCm: 175.0,
          age: 30,
          sex: 'male',
          activityMultiplier: 3.0,
        ),
        closeTo(bmr * 2.2, 1e-9),
      );
    });

    test('gap-interpolated EWMA trend weight and series sorting work cleanly',
        () {
      const double alpha = TdeeEngine.ewmaAlpha;
      final double step1 = TdeeEngine.calculateEwmaTrendWeight(
        previousTrendKg: 80.0,
        rawWeightKg: 81.0,
        daysGap: 1,
      );
      expect(step1, closeTo(80.0 + alpha, 1e-12));

      final double step3 = TdeeEngine.calculateEwmaTrendWeight(
        previousTrendKg: 80.0,
        rawWeightKg: 81.0,
        daysGap: 3,
      );
      expect(step3, closeTo(80.0 + (1.0 - math.pow(1.0 - alpha, 3)), 1e-12));

      final List<WeightPoint> series = TdeeEngine.recomputeTrendSeries([
        WeightPoint(date: DateTime(2026, 3, 10), rawWeightKg: 79.0),
        WeightPoint(date: DateTime(2026, 3, 6), rawWeightKg: 80.0),
        WeightPoint(date: DateTime(2026, 3, 7), rawWeightKg: 79.5),
      ]);
      expect(series.length, 3);
      expect(series[0].date, DateTime(2026, 3, 6));
      expect(series[0].trendWeightKg, 80.0);
      final double expectedDay2 = 80.0 + alpha * (79.5 - 80.0);
      expect(series[1].trendWeightKg, closeTo(expectedDay2, 1e-12));
      final double expectedDay3 = expectedDay2 +
          (1.0 - math.pow(1.0 - alpha, 3)) * (79.0 - expectedDay2);
      expect(series[2].trendWeightKg, closeTo(expectedDay3, 1e-12));
    });

    test('solveAdaptiveTdee converges toward true expenditure during fat loss',
        () {
      final DateTime start = DateTime(2026, 4, 1);
      final DateTime asOf = DateTime(2026, 4, 14);
      final List<DailyIntakePoint> intakes = List<DailyIntakePoint>.generate(
        14,
        (int i) => DailyIntakePoint(
          date: start.add(Duration(days: i)),
          calories: 2000.0,
        ),
      );
      final List<WeightPoint> weights = List<WeightPoint>.generate(
        14,
        (int i) => WeightPoint(
          date: start.add(Duration(days: i)),
          rawWeightKg: 80.0 - i * 0.1,
          trendWeightKg: 80.0 - i * 0.1,
        ),
      );

      final TdeeUpdateResult res = TdeeEngine.solveAdaptiveTdee(
        previousTdeeKcal: 2400.0,
        bmrKcal: 1750.0,
        targetCaloriesKcal: 2000.0,
        recentIntakes: intakes,
        trendWeights: weights,
        asOfDate: asOf,
      );

      expect(res.validNutritionDays, 14);
      expect(res.weighInDays, 14);
      expect(res.confidenceScore, closeTo(1.0, 1e-9));
      expect(res.impliedTdeeKcal, closeTo(2770.0, 1e-6));
      expect(
        res.expenditureKcal,
        closeTo(0.85 * 2400.0 + 0.15 * 2770.0, 1e-6),
      );
    });

    test(
        'solveAdaptiveTdee ignores partial nutrition days < 40% target & uses 21d fallback',
        () {
      final DateTime asOf = DateTime(2026, 5, 21);
      final List<DailyIntakePoint> intakes = <DailyIntakePoint>[
        DailyIntakePoint(date: DateTime(2026, 5, 2), calories: 2200),
        DailyIntakePoint(date: DateTime(2026, 5, 4), calories: 2200),
        DailyIntakePoint(date: DateTime(2026, 5, 6), calories: 2200),
        DailyIntakePoint(date: DateTime(2026, 5, 7), calories: 2200),
        DailyIntakePoint(date: DateTime(2026, 5, 10), calories: 500),
        DailyIntakePoint(date: DateTime(2026, 5, 12), calories: 2200),
        DailyIntakePoint(date: DateTime(2026, 5, 16), calories: 2200),
        DailyIntakePoint(date: DateTime(2026, 5, 20), calories: 2200),
      ];
      final List<WeightPoint> weights = <WeightPoint>[
        WeightPoint(
          date: DateTime(2026, 5, 1),
          rawWeightKg: 80.0,
          trendWeightKg: 80.0,
        ),
        WeightPoint(
          date: DateTime(2026, 5, 10),
          rawWeightKg: 79.5,
          trendWeightKg: 79.5,
        ),
        WeightPoint(
          date: DateTime(2026, 5, 21),
          rawWeightKg: 79.0,
          trendWeightKg: 79.0,
        ),
      ];

      final TdeeUpdateResult res = TdeeEngine.solveAdaptiveTdee(
        previousTdeeKcal: 2400.0,
        bmrKcal: 1700.0,
        targetCaloriesKcal: 2000.0,
        recentIntakes: intakes,
        trendWeights: weights,
        asOfDate: asOf,
      );

      expect(res.validNutritionDays, 7);
      expect(res.weighInDays, 3);
      expect(
        res.impliedTdeeKcal,
        closeTo(2200.0 - (-1.0 * 7700.0) / 20.0, 1e-6),
      );
    });

    test('solveAdaptiveTdee clamps extreme implied expenditure to BMR bounds',
        () {
      final DateTime start = DateTime(2026, 6, 1);
      final DateTime asOf = DateTime(2026, 6, 14);
      final List<DailyIntakePoint> intakes = List<DailyIntakePoint>.generate(
        14,
        (int i) => DailyIntakePoint(
          date: start.add(Duration(days: i)),
          calories: 6000.0,
        ),
      );
      final List<WeightPoint> weights = List<WeightPoint>.generate(
        14,
        (int i) => WeightPoint(
          date: start.add(Duration(days: i)),
          rawWeightKg: 80.0 - i * 0.2,
          trendWeightKg: 80.0 - i * 0.2,
        ),
      );

      final TdeeUpdateResult res = TdeeEngine.solveAdaptiveTdee(
        previousTdeeKcal: 2400.0,
        bmrKcal: 1600.0,
        targetCaloriesKcal: 2400.0,
        recentIntakes: intakes,
        trendWeights: weights,
        asOfDate: asOf,
      );

      final double upperBound = 1600.0 * 2.60;
      expect(
        res.expenditureKcal,
        closeTo(0.85 * 2400.0 + 0.15 * upperBound, 1e-6),
      );
    });

    test('solveAdaptiveTdee preserves previousTdee when data is insufficient',
        () {
      final DateTime asOf = DateTime(2026, 4, 14);
      final TdeeUpdateResult res = TdeeEngine.solveAdaptiveTdee(
        previousTdeeKcal: 2350.0,
        bmrKcal: 1700.0,
        targetCaloriesKcal: 2000.0,
        recentIntakes: <DailyIntakePoint>[
          DailyIntakePoint(date: DateTime(2026, 4, 13), calories: 2000),
          DailyIntakePoint(date: DateTime(2026, 4, 14), calories: 2000),
        ],
        trendWeights: <WeightPoint>[
          WeightPoint(
            date: DateTime(2026, 4, 14),
            rawWeightKg: 80.0,
            trendWeightKg: 80.0,
          ),
        ],
        asOfDate: asOf,
      );

      expect(res.expenditureKcal, 2350.0);
      expect(res.impliedTdeeKcal, 2350.0);
      expect(res.confidenceScore, lessThan(0.35));
    });

    test('calculateWeeklyVelocityKg computes kg/week cleanly', () {
      final DateTime start = DateTime(2026, 4, 1);
      final List<WeightPoint> weights = List<WeightPoint>.generate(
        15,
        (int i) => WeightPoint(
          date: start.add(Duration(days: i)),
          rawWeightKg: 80.0 - i * (0.5 / 7.0),
          trendWeightKg: 80.0 - i * (0.5 / 7.0),
        ),
      );
      expect(
        TdeeEngine.calculateWeeklyVelocityKg(weights),
        closeTo(-0.5, 1e-9),
      );
      expect(TdeeEngine.calculateWeeklyVelocityKg(const <WeightPoint>[]), 0.0);
    });

    test(
        'calculateNavyBodyFatPct validates male, female, and invalid geometries',
        () {
      final double? maleBf = TdeeEngine.calculateNavyBodyFatPct(
        sex: 'male',
        heightCm: 180.0,
        neckCm: 38.0,
        waistCm: 84.0,
      );
      expect(maleBf, isNotNull);
      expect(maleBf!, closeTo(15.33, 0.1));

      final double? femaleBf = TdeeEngine.calculateNavyBodyFatPct(
        sex: 'female',
        heightCm: 165.0,
        neckCm: 33.0,
        waistCm: 72.0,
        hipsCm: 98.0,
      );
      expect(femaleBf, isNotNull);
      expect(femaleBf!, closeTo(26.92, 0.1));

      expect(
        TdeeEngine.calculateNavyBodyFatPct(
          sex: 'male',
          heightCm: 180.0,
          neckCm: 40.0,
          waistCm: 40.0,
        ),
        isNull,
      );
      expect(
        TdeeEngine.calculateNavyBodyFatPct(
          sex: 'female',
          heightCm: 165.0,
          neckCm: 33.0,
          waistCm: 72.0,
        ),
        isNull,
      );
    });
  });

  group('MacroAllocator', () {
    test('allocate enforces safety floor and computes accurate macro split',
        () {
      final MacroTargets balanced = MacroAllocator.allocate(
        tdeeKcal: 2500,
        trendWeightKg: 80,
        sex: 'male',
        goalType: 'maintain',
        targetWeeklyRatePct: 0.5,
        macroPreset: 'balanced',
        proteinPerKg: 2.0,
      );
      expect(balanced.calories, 2500);
      expect(balanced.proteinG, 160);
      expect(balanced.floorApplied, isFalse);
      expect(
        (balanced.macroCalories - balanced.calories).abs(),
        lessThanOrEqualTo(4),
      );

      final MacroTargets flooredFemale = MacroAllocator.allocate(
        tdeeKcal: 1400,
        trendWeightKg: 60,
        sex: 'female',
        goalType: 'lose',
        targetWeeklyRatePct: 1.0,
        macroPreset: 'balanced',
        proteinPerKg: 2.0,
      );
      expect(flooredFemale.calories, 1200);
      expect(flooredFemale.floorApplied, isTrue);

      final MacroTargets keto = MacroAllocator.allocate(
        tdeeKcal: 2400,
        trendWeightKg: 80,
        sex: 'male',
        goalType: 'maintain',
        targetWeeklyRatePct: 0.0,
        macroPreset: 'keto',
        proteinPerKg: 1.8,
      );
      expect(keto.carbsG, lessThanOrEqualTo(30));
      expect((keto.macroCalories - keto.calories).abs(), lessThanOrEqualTo(4));

      final MacroTargets hp = MacroAllocator.allocate(
        tdeeKcal: 2600,
        trendWeightKg: 80,
        sex: 'male',
        goalType: 'maintain',
        targetWeeklyRatePct: 0.0,
        macroPreset: 'high_protein',
        proteinPerKg: 1.8,
      );
      expect(hp.proteinG, (80 * 2.4).round());

      final MacroTargets reverse = MacroAllocator.allocate(
        tdeeKcal: 2000,
        trendWeightKg: 80,
        sex: 'male',
        goalType: 'reverse',
        targetWeeklyRatePct: 1.0,
        macroPreset: 'balanced',
        proteinPerKg: 2.0,
      );
      expect(
        reverse.dailyCaloricDelta,
        closeTo((80 * 0.0025 * 7700) / 7, 1e-6),
      );
    });

    test('day multiplier presets and collaborative rebalancer always sum to 7.0',
        () {
      for (final Map<int, double> preset in <Map<int, double>>[
        MacroAllocator.defaultDayMultipliers(),
        MacroAllocator.weekendShiftPreset(),
        MacroAllocator.trainingDayPreset(),
      ]) {
        expect(preset.length, 7);
        final double sum = preset.values.reduce((double a, double b) => a + b);
        expect(sum, closeTo(7.0, 1e-9));
      }

      final Map<int, double> rebalanced =
          MacroAllocator.rebalanceDayMultipliers(
        current: MacroAllocator.defaultDayMultipliers(),
        changedWeekday: 6,
        newMultiplier: 1.35,
        lockedWeekdays: <int>{5},
      );
      expect(rebalanced[6], closeTo(1.35, 1e-9));
      expect(rebalanced[5], closeTo(1.0, 1e-9));
      expect(
        rebalanced.values.reduce((double a, double b) => a + b),
        closeTo(7.0, 1e-9),
      );
      for (final double v in rebalanced.values) {
        expect(v, inInclusiveRange(0.65 - 1e-9, 1.45 + 1e-9));
      }

      final Map<int, double> stressed = MacroAllocator.rebalanceDayMultipliers(
        current: <int, double>{
          1: 1.45,
          2: 1.45,
          3: 1.45,
          4: 1.45,
          5: 1.45,
          6: 0.65,
          7: 0.65,
        },
        changedWeekday: 7,
        newMultiplier: 1.40,
        lockedWeekdays: <int>{1, 2, 3, 4, 5},
      );
      expect(
        stressed.values.reduce((double a, double b) => a + b),
        closeTo(7.0, 1e-9),
      );
      for (final double v in stressed.values) {
        expect(v, inInclusiveRange(0.65 - 1e-9, 1.45 + 1e-9));
      }
    });

    test('targetsForWeekday keeps protein constant and scales carbs/fats', () {
      final MacroTargets base = MacroAllocator.allocate(
        tdeeKcal: 2400,
        trendWeightKg: 80,
        sex: 'male',
        goalType: 'maintain',
        targetWeeklyRatePct: 0.0,
        macroPreset: 'balanced',
        proteinPerKg: 2.0,
      );
      final Map<int, double> weekend = MacroAllocator.weekendShiftPreset();
      final MacroTargets monday = MacroAllocator.targetsForWeekday(
        baseTargets: base,
        multipliers: weekend,
        weekday: 1,
      );
      final MacroTargets saturday = MacroAllocator.targetsForWeekday(
        baseTargets: base,
        multipliers: weekend,
        weekday: 6,
      );
      expect(monday.proteinG, base.proteinG);
      expect(saturday.proteinG, base.proteinG);
      expect(monday.calories, (base.calories * 0.92).round());
      expect(saturday.calories, (base.calories * 1.20).round());
      expect(saturday.carbsG, greaterThan(monday.carbsG));
      expect(saturday.fatG, greaterThan(monday.fatG));
    });

    test('buildWeeklyCheckIn and wellness helpers work accurately', () {
      final MacroTargets prev = MacroAllocator.allocate(
        tdeeKcal: 2400,
        trendWeightKg: 80,
        sex: 'male',
        goalType: 'lose',
        targetWeeklyRatePct: 0.5,
        macroPreset: 'balanced',
        proteinPerKg: 2.0,
      );
      final WeeklyCheckInRecommendation rec = MacroAllocator.buildWeeklyCheckIn(
        previousTdee: 2400,
        newTdee: 2520,
        confidenceScore: 0.88,
        weeklyWeightDeltaKg: -0.62,
        trendWeightKg: 79.4,
        sex: 'male',
        goalType: 'lose',
        targetWeeklyRatePct: 0.5,
        macroPreset: 'balanced',
        proteinPerKg: 2.0,
        previousTargets: prev,
      );
      expect(rec.tdeeDelta, closeTo(120.0, 1e-9));
      expect(rec.recommendedTargets.calories, greaterThan(prev.calories));
      expect(rec.rationale, contains('2520'));

      expect(
        MacroAllocator.calculateDynamicWaterGoalMl(weightKg: 75, steps: 10000),
        3125,
      );
      expect(
        MacroAllocator.calculateDynamicWaterGoalMl(weightKg: 30, steps: 0),
        1500,
      );
      expect(
        MacroAllocator.estimateStepCalories(steps: 10000, weightKg: 75),
        closeTo(427.5, 1e-9),
      );
      expect(
        MacroAllocator.estimateStepDistanceKm(steps: 10000, heightCm: 175),
        closeTo(7.245, 1e-9),
      );
      expect(MacroAllocator.estimateActiveMinutes(8550), 86);
    });
  });

  group('FastingStage', () {
    test('stageForElapsed resolves all 4 physiological stages accurately', () {
      expect(FastingStage.stageForElapsed(Duration.zero).name, 'Anabolic');
      expect(
        FastingStage.stageForElapsed(const Duration(hours: 3, minutes: 59)).name,
        'Anabolic',
      );
      expect(
        FastingStage.stageForElapsed(const Duration(hours: 4)).name,
        'Catabolic',
      );
      expect(
        FastingStage.stageForElapsed(const Duration(hours: 11, minutes: 59))
            .name,
        'Catabolic',
      );
      expect(
        FastingStage.stageForElapsed(const Duration(hours: 12)).name,
        'Fat Burning',
      );
      expect(
        FastingStage.stageForElapsed(const Duration(hours: 15, minutes: 59))
            .name,
        'Fat Burning',
      );
      expect(
        FastingStage.stageForElapsed(const Duration(hours: 16)).name,
        'Ketosis & Autophagy',
      );
      expect(
        FastingStage.stageForElapsed(const Duration(hours: 24)).maxHours,
        isNull,
      );
    });

    test('presets expose all 6 intermittent fasting protocols', () {
      expect(
        FastingStage.presets.map((p) => p.protocol).toList(),
        <String>['14:10', '16:8', '18:6', '20:4', 'OMAD', 'Custom'],
      );
      expect(
        FastingStage.timeUntilNextStage(const Duration(hours: 10)),
        const Duration(hours: 2),
      );
      expect(FastingStage.nextStageFor(const Duration(hours: 18)), isNull);
    });
  });

  group('PedometerService.computeSensorDelta', () {
    test('handles first reading, same-day increment, mid-day reboot, and rollover',
        () {
      // 1. First reading anchors baseline at rawReading with 0 today steps
      final first = PedometerService.computeSensorDelta(
        rawReading: 4200,
        currentDateKey: '2026-12-03',
        savedDateKey: null,
        savedBaseline: 0,
        savedLastRaw: 0,
        savedOffset: 0,
      );
      expect(first.todaySteps, 0);
      expect(first.baseline, 4200);
      expect(first.offset, 0);

      // 2. Normal same-day increment
      final walk = PedometerService.computeSensorDelta(
        rawReading: 6700,
        currentDateKey: '2026-12-03',
        savedDateKey: '2026-12-03',
        savedBaseline: first.baseline,
        savedLastRaw: 4200,
        savedOffset: first.offset,
      );
      expect(walk.todaySteps, 2500);
      expect(walk.baseline, 4200);
      expect(walk.offset, 0);

      // 3. Mid-day device reboot (counter resets to 310 < 6700)
      final reboot = PedometerService.computeSensorDelta(
        rawReading: 310,
        currentDateKey: '2026-12-03',
        savedDateKey: '2026-12-03',
        savedBaseline: walk.baseline,
        savedLastRaw: 6700,
        savedOffset: walk.offset,
      );
      expect(reboot.offset, 2500);
      expect(reboot.baseline, 0);
      expect(reboot.todaySteps, 2810);

      // 4. Midnight calendar rollover
      final midnight = PedometerService.computeSensorDelta(
        rawReading: 310,
        currentDateKey: '2026-12-04',
        savedDateKey: '2026-12-03',
        savedBaseline: reboot.baseline,
        savedLastRaw: 310,
        savedOffset: reboot.offset,
      );
      expect(midnight.todaySteps, 0);
      expect(midnight.baseline, 310);
      expect(midnight.offset, 0);
    });
  });

  group('NotificationService.computeWakeWindowSlots', () {
    test('schedules within wake window and rolls to tomorrow when 100% hydrated',
        () {
      final DateTime morning = DateTime(2026, 12, 3, 10, 0);
      final List<DateTime> slots = NotificationService.computeWakeWindowSlots(
        now: morning,
        wakeStartMinutes: 450, // 07:30
        wakeEndMinutes: 1380, // 23:00
        intervalMins: 90,
      );
      expect(slots, isNotEmpty);
      expect(slots.first, DateTime(2026, 12, 3, 10, 30));
      expect(slots.last, DateTime(2026, 12, 3, 22, 30));
      for (final DateTime slot in slots) {
        expect(slot.isAfter(morning), isTrue);
        final int mins = slot.hour * 60 + slot.minute;
        expect(mins, inInclusiveRange(450, 1380));
      }

      // When hydration reaches 100% (`skipToday: true`), only tomorrow slots emit
      final List<DateTime> tomorrowSlots =
          NotificationService.computeWakeWindowSlots(
        now: morning,
        wakeStartMinutes: 450,
        wakeEndMinutes: 1380,
        intervalMins: 90,
        skipToday: true,
      );
      expect(tomorrowSlots, isNotEmpty);
      expect(tomorrowSlots.first, DateTime(2026, 12, 4, 7, 30));
      expect(
        tomorrowSlots.every((DateTime d) => d.day == 4),
        isTrue,
      );
    });
  });

  group('MacroAllocator.estimateStepDistanceKm & Studio Config', () {
    test('uses customStrideCm when provided and heightCm fallback otherwise', () {
      final double autoDist = MacroAllocator.estimateStepDistanceKm(
        steps: 10000,
        heightCm: 180.0,
      );
      expect(autoDist, closeTo(10000 * (180.0 * 0.414) / 100000.0, 1e-6));

      final double customDist = MacroAllocator.estimateStepDistanceKm(
        steps: 10000,
        heightCm: 180.0,
        customStrideCm: 80.0,
      );
      expect(customDist, closeTo(8.0, 1e-6));
    });

    test('DashboardLayoutConfig round-trips order, hidden modules, and fallbacks',
        () {
      const String customJson =
          '{"order":["steps","expenditure","unknown_module"],"hidden":["hydration","invalid"]}';
      final DashboardLayoutConfig config =
          DashboardLayoutConfig.fromJson(customJson);

      expect(config.order.first, 'steps');
      expect(config.order[1], 'expenditure');
      expect(
        config.order.length,
        DashboardLayoutConfig.allModuleIds.length,
      );
      expect(config.order.contains('unknown_module'), isFalse);
      expect(config.hidden, <String>{'hydration'});
      expect(config.isVisible('hydration'), isFalse);
      expect(config.isVisible('steps'), isTrue);
      expect(config.visibleOrder.contains('hydration'), isFalse);

      final DashboardLayoutConfig reparsed =
          DashboardLayoutConfig.fromJson(config.toJsonString());
      expect(reparsed.order, config.order);
      expect(reparsed.hidden, config.hidden);

      final DashboardLayoutConfig fallback =
          DashboardLayoutConfig.fromJson('{malformed json');
      expect(fallback.order, DashboardLayoutConfig.allModuleIds);
      expect(fallback.hidden, isEmpty);
    });

    test('parsePinnedNutrientsJson filters invalid entries and deduplicates', () {
      expect(parsePinnedNutrientsJson(null), defaultPinnedNutrients);
      expect(parsePinnedNutrientsJson('[]'), defaultPinnedNutrients);
      expect(parsePinnedNutrientsJson('not-json'), defaultPinnedNutrients);
      expect(
        parsePinnedNutrientsJson('["proteinG","fiberG","proteinG",""]'),
        <String>['proteinG', 'fiberG'],
      );
    });
  });

  group('TdeeEngine Day Status & Goal Trajectory Forecaster', () {
    test('solveAdaptiveTdee counts fastedDates as valid 0-kcal days and skips excludedDates',
        () {
      final DateTime start = DateTime(2026, 7, 1);
      final DateTime asOf = DateTime(2026, 7, 14);
      final List<WeightPoint> weights = List<WeightPoint>.generate(
        14,
        (int i) => WeightPoint(
          date: start.add(Duration(days: i)),
          rawWeightKg: 80.0,
          trendWeightKg: 80.0,
        ),
      );
      final List<DailyIntakePoint> intakes = List<DailyIntakePoint>.generate(
        14,
        (int i) => DailyIntakePoint(
          date: start.add(Duration(days: i)),
          calories: i == 5 ? 0.0 : (i == 6 ? 200.0 : 2200.0),
        ),
      );

      final TdeeUpdateResult res = TdeeEngine.solveAdaptiveTdee(
        previousTdeeKcal: 2200.0,
        bmrKcal: 1700.0,
        targetCaloriesKcal: 2200.0,
        recentIntakes: intakes,
        trendWeights: weights,
        asOfDate: asOf,
        fastedDates: <DateTime>{start.add(const Duration(days: 5))},
        excludedDates: <DateTime>{start.add(const Duration(days: 6))},
      );

      // Day 6 is excluded; Days 0..4, 7..13 (12) + fasted Day 5 (1) = 13 valid days.
      expect(res.validNutritionDays, 13);
      expect(res.rolling14dIntakeKcal, closeTo((12 * 2200.0) / 13.0, 1e-6));
    });

    test('estimateGoalTrajectory projects fat-loss ETA and flags misalignment', () {
      final GoalTrajectoryProjection cut = TdeeEngine.estimateGoalTrajectory(
        currentTrendKg: 80.0,
        goalWeightKg: 74.0,
        weeklyRatePct: 0.75,
        goalType: 'lose',
        asOfDate: DateTime(2026, 12, 1),
      );
      expect(cut.isAchieved, isFalse);
      expect(cut.isAlignedWithGoal, isTrue);
      expect(cut.weeklyRateKg, closeTo(-0.60, 1e-6));
      expect(cut.estimatedDays, 70);
      expect(cut.estimatedArrivalDate, DateTime(2027, 2, 9));

      final GoalTrajectoryProjection misaligned =
          TdeeEngine.estimateGoalTrajectory(
        currentTrendKg: 72.0,
        goalWeightKg: 78.0,
        weeklyRatePct: 0.5,
        goalType: 'lose',
      );
      expect(misaligned.isAlignedWithGoal, isFalse);
      expect(misaligned.estimatedDays, 0);
    });
  });

  group('RecipeShareService compact codes & JSON', () {
    test('round-trips NFREC1 compact share code and pretty JSON with full macros',
        () {
      const SharedRecipePayload payload = SharedRecipePayload(
        name: 'High-Protein Paneer Bowl',
        servings: 2,
        yieldWeightG: 480.0,
        ingredients: <SharedIngredientSpec>[
          SharedIngredientSpec(
            name: 'Paneer, Low Fat',
            grams: 200.0,
            kcalPer100g: 210.0,
            proteinPer100g: 20.0,
            carbsPer100g: 3.5,
            fatPer100g: 12.0,
            calciumMgPer100g: 380.0,
          ),
          SharedIngredientSpec(
            name: 'Basmati Rice, Cooked',
            grams: 280.0,
            kcalPer100g: 130.0,
            proteinPer100g: 2.7,
            carbsPer100g: 28.0,
            fatPer100g: 0.3,
            fiberPer100g: 0.6,
          ),
        ],
      );

      final String compact = payload.toCompactShareCode();
      expect(compact.startsWith(RecipeShareService.codePrefix), isTrue);
      expect(RecipeShareService.looksLikeSharePayload(compact), isTrue);

      final SharedRecipePayload fromCode = RecipeShareService.decode(compact);
      expect(fromCode.name, payload.name);
      expect(fromCode.servings, 2);
      expect(fromCode.yieldWeightG, closeTo(480.0, 0.1));
      expect(fromCode.ingredients.length, 2);
      expect(fromCode.ingredients.first.calciumMgPer100g, closeTo(380.0, 0.1));

      final String json = payload.toPrettyJson();
      expect(RecipeShareService.looksLikeSharePayload(json), isTrue);
      final SharedRecipePayload fromJson = RecipeShareService.decode(json);
      expect(fromJson.name, payload.name);
      expect(fromJson.perServingCalories, closeTo(payload.perServingCalories, 0.2));

      expect(
        () => RecipeShareService.decode('NFREC1:not-valid-base64!!!'),
        throwsA(isA<RecipeShareParseException>()),
      );
    });
  });

  group('Youth Biometrics & Age Support (8-110)', () {
    test('OnboardingController supports ages 8, 9, 10 and youth stature/weight',
        () {
      final OnboardingController ctrl = OnboardingController();
      ctrl.setAge(9);
      ctrl.setHeightCm(132.0);
      ctrl.setWeightKg(29.0);
      ctrl.setGoalType('maintain');

      expect(ctrl.state.age, 9);
      expect(ctrl.state.heightCm, 132.0);
      expect(ctrl.state.weightKg, 29.0);

      ctrl.setAge(10);
      expect(ctrl.state.age, 10);

      ctrl.setAge(5);
      expect(ctrl.state.age, 8);

      ctrl.setHeightCm(90.0);
      expect(ctrl.state.heightCm, 100.0);

      ctrl.setWeightKg(15.0);
      expect(ctrl.state.weightKg, 20.0);

      ctrl.setAge(9);
      ctrl.setHeightCm(132.0);
      ctrl.setWeightKg(29.0);
      final MacroTargets youthTargets = ctrl.state.initialTargets;
      expect(youthTargets.calories, closeTo(ctrl.state.coldStartTdee.round(), 5));
      expect(youthTargets.floorApplied, isFalse);
    });

    test('MacroAllocator scales floor responsibly for age < 16 while preserving adult floors',
        () {
      final MacroTargets childMaintain = MacroAllocator.allocate(
        tdeeKcal: 1320,
        trendWeightKg: 30,
        sex: 'male',
        age: 9,
        goalType: 'maintain',
        targetWeeklyRatePct: 0.0,
        macroPreset: 'balanced',
        proteinPerKg: 1.6,
      );
      expect(childMaintain.calories, 1320);
      expect(childMaintain.floorApplied, isFalse);

      final MacroTargets adultFloored = MacroAllocator.allocate(
        tdeeKcal: 1400,
        trendWeightKg: 60,
        sex: 'male',
        age: 30,
        goalType: 'lose',
        targetWeeklyRatePct: 1.0,
        macroPreset: 'balanced',
        proteinPerKg: 2.0,
      );
      expect(adultFloored.calories, 1500);
      expect(adultFloored.floorApplied, isTrue);
    });
  });
}
