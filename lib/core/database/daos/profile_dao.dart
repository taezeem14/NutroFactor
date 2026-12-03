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
}
