import 'package:drift/drift.dart';

import '../app_database.dart';

part 'profile_dao.g.dart';

/// Data Access Object for singleton user profile and app preferences.
@DriftAccessor(tables: [UserProfiles])
class ProfileDao extends DatabaseAccessor<AppDatabase> with _$ProfileDaoMixin {
  ProfileDao(super.attachedDatabase);

  /// Reactively watches the active user profile row, or `null` before creation.
  Stream<UserProfile?> watchProfile() {
    return (select(userProfiles)
          ..orderBy([(UserProfiles t) => OrderingTerm.asc(t.id)])
          ..limit(1))
        .watchSingleOrNull();
  }

  /// Fetches the active user profile row once, or `null` if not yet created.
  Future<UserProfile?> getProfile() {
    return (select(userProfiles)
          ..orderBy([(UserProfiles t) => OrderingTerm.asc(t.id)])
          ..limit(1))
        .getSingleOrNull();
  }

  /// Inserts a new profile if none exists, or updates only the provided columns
  /// on the existing singleton profile without overwriting omitted fields.
  Future<int> upsertProfile(UserProfilesCompanion entry) {
    return transaction(() async {
      final UserProfile? existing = await getProfile();
      if (existing != null) {
        await (update(userProfiles)
              ..where((UserProfiles t) => t.id.equals(existing.id)))
            .write(entry.copyWith(id: const Value.absent()));
        return existing.id;
      }
      return into(userProfiles).insert(entry);
    });
  }

  /// Persists or clears the SHA-256 PIN hash for the progress photo vault.
  Future<void> updatePinHash(String? pinHash) async {
    await upsertProfile(UserProfilesCompanion(pinHash: Value(pinHash)));
  }

  /// Toggles monochromatic high-contrast accessibility mode.
  Future<void> setHighContrast(bool enabled) async {
    await upsertProfile(
      UserProfilesCompanion(highContrastMode: Value(enabled)),
    );
  }

  /// Toggles Dark Obsidian (`true`) vs Light Monochrome (`false`) theme polarity.
  Future<void> setDarkTheme(bool enabled) async {
    await upsertProfile(UserProfilesCompanion(darkThemeMode: Value(enabled)));
  }

  /// Updates one or more hydration targets and wake-window reminder preferences.
  Future<void> updateHydrationSettings({
    int? dailyWaterGoalMl,
    bool? autoWaterGoal,
    int? waterReminderIntervalMins,
    bool? waterRemindersEnabled,
    int? wakeStartMinutes,
    int? wakeEndMinutes,
  }) async {
    final UserProfilesCompanion companion = UserProfilesCompanion(
      dailyWaterGoalMl: dailyWaterGoalMl != null
          ? Value(dailyWaterGoalMl.clamp(1500, 6000))
          : const Value.absent(),
      autoWaterGoal: autoWaterGoal != null
          ? Value(autoWaterGoal)
          : const Value.absent(),
      waterReminderIntervalMins: waterReminderIntervalMins != null
          ? Value(waterReminderIntervalMins.clamp(15, 240))
          : const Value.absent(),
      waterRemindersEnabled: waterRemindersEnabled != null
          ? Value(waterRemindersEnabled)
          : const Value.absent(),
      wakeStartMinutes: wakeStartMinutes != null
          ? Value(wakeStartMinutes.clamp(0, 1439))
          : const Value.absent(),
      wakeEndMinutes: wakeEndMinutes != null
          ? Value(wakeEndMinutes.clamp(0, 1439))
          : const Value.absent(),
    );
    await upsertProfile(companion);
  }

  /// Toggles MacroFactor Studio accent color mode (`true`) vs pure monochrome (`false`).
  Future<void> setStudioColorMode(bool enabled) async {
    await upsertProfile(
      UserProfilesCompanion(studioColorMode: Value(enabled)),
    );
  }

  /// Persists the serialized dashboard card ordering and hidden sections JSON.
  Future<void> updateDashboardLayoutJson(String json) async {
    final String trimmed = json.trim();
    if (trimmed.isEmpty) {
      return;
    }
    await upsertProfile(
      UserProfilesCompanion(dashboardLayoutJson: Value(trimmed)),
    );
  }

  /// Persists the serialized list of pinned dashboard nutrient keys JSON.
  Future<void> updatePinnedNutrientsJson(String json) async {
    final String trimmed = json.trim();
    if (trimmed.isEmpty) {
      return;
    }
    await upsertProfile(
      UserProfilesCompanion(pinnedNutrientsJson: Value(trimmed)),
    );
  }

  /// Updates the analytics chart averaging window (`'D'` | `'W'` | `'M'`).
  Future<void> updateChartAveragingMode(String mode) async {
    final String normalized = mode.trim().toUpperCase();
    final String safeMode = switch (normalized) {
      'D' || 'W' || 'M' => normalized,
      _ => 'D',
    };
    await upsertProfile(
      UserProfilesCompanion(chartAveragingMode: Value(safeMode)),
    );
  }

  /// Updates background step tracking sensitivity and custom stride length settings.
  Future<void> updateStepSettings({
    bool? alwaysActiveSteps,
    String? stepSensitivity,
    double? strideLengthCm,
    bool clearCustomStride = false,
  }) async {
    if (alwaysActiveSteps == null &&
        stepSensitivity == null &&
        strideLengthCm == null &&
        !clearCustomStride) {
      return;
    }

    Value<String> sensitivityValue = const Value<String>.absent();
    if (stepSensitivity != null) {
      final String normalized = stepSensitivity.trim().toLowerCase();
      final String safeSensitivity = switch (normalized) {
        'strict' || 'balanced' || 'high' => normalized,
        _ => 'balanced',
      };
      sensitivityValue = Value<String>(safeSensitivity);
    }

    final Value<double?> strideValue;
    if (clearCustomStride) {
      strideValue = const Value<double?>(null);
    } else if (strideLengthCm != null) {
      strideValue = Value<double?>(strideLengthCm.clamp(25.0, 200.0).toDouble());
    } else {
      strideValue = const Value<double?>.absent();
    }

    await upsertProfile(
      UserProfilesCompanion(
        alwaysActiveSteps: alwaysActiveSteps != null
            ? Value<bool>(alwaysActiveSteps)
            : const Value<bool>.absent(),
        stepSensitivity: sensitivityValue,
        strideLengthCm: strideValue,
      ),
    );
  }

  /// Sets or clears the user's target goal weight in kilograms.
  Future<void> setGoalWeightKg(double? goalWeightKg) async {
    final Value<double?> value = (goalWeightKg != null && goalWeightKg > 0)
        ? Value<double?>(goalWeightKg.clamp(30.0, 250.0).toDouble())
        : const Value<double?>(null);
    await upsertProfile(UserProfilesCompanion(goalWeightKg: value));
  }
}
