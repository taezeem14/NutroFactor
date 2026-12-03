import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/backup_service.dart';
import 'app_database.dart';

/// Singleton [AppDatabase] provider automatically closed on container disposal.
final Provider<AppDatabase> appDatabaseProvider = Provider<AppDatabase>(
  (Ref ref) {
    final AppDatabase database = AppDatabase();
    ref.onDispose(database.close);
    return database;
  },
);

/// Provider exposing [ProfileDao].
final Provider<ProfileDao> profileDaoProvider = Provider<ProfileDao>(
  (Ref ref) => ref.watch(appDatabaseProvider).profileDao,
);

/// Provider exposing [NutritionDao].
final Provider<NutritionDao> nutritionDaoProvider = Provider<NutritionDao>(
  (Ref ref) => ref.watch(appDatabaseProvider).nutritionDao,
);

/// Provider exposing [ExpenditureDao].
final Provider<ExpenditureDao> expenditureDaoProvider =
    Provider<ExpenditureDao>(
  (Ref ref) => ref.watch(appDatabaseProvider).expenditureDao,
);

/// Provider exposing [WellnessDao].
final Provider<WellnessDao> wellnessDaoProvider = Provider<WellnessDao>(
  (Ref ref) => ref.watch(appDatabaseProvider).wellnessDao,
);

/// Provider exposing [MetricsDao].
final Provider<MetricsDao> metricsDaoProvider = Provider<MetricsDao>(
  (Ref ref) => ref.watch(appDatabaseProvider).metricsDao,
);

/// Provider exposing [BackupService] for JSON/CSV backup and vault PIN lock.
final Provider<BackupService> backupServiceProvider = Provider<BackupService>(
  (Ref ref) => BackupService(ref.watch(appDatabaseProvider)),
);

/// Reactive stream of the singleton [UserProfile].
final StreamProvider<UserProfile?> userProfileStreamProvider =
    StreamProvider<UserProfile?>(
  (Ref ref) => ref.watch(profileDaoProvider).watchProfile(),
);

/// Reactive stream of the latest [WeeklyProgram].
final StreamProvider<WeeklyProgram?> latestProgramStreamProvider =
    StreamProvider<WeeklyProgram?>(
  (Ref ref) => ref.watch(expenditureDaoProvider).watchLatestProgram(),
);

/// Reactive stream of recent [ExpenditureLog] entries (newest first).
final StreamProvider<List<ExpenditureLog>> expenditureLogsStreamProvider =
    StreamProvider<List<ExpenditureLog>>(
  (Ref ref) => ref.watch(expenditureDaoProvider).watchExpenditureLogs(),
);

/// Reactive stream of recent [WeightLog] entries (newest first).
final StreamProvider<List<WeightLog>> weightLogsStreamProvider =
    StreamProvider<List<WeightLog>>(
  (Ref ref) => ref.watch(expenditureDaoProvider).watchWeightLogs(),
);

/// Reactive stream of the currently active [FastingSession], if any.
final StreamProvider<FastingSession?> activeFastingSessionStreamProvider =
    StreamProvider<FastingSession?>(
  (Ref ref) => ref.watch(wellnessDaoProvider).watchActiveFastingSession(),
);
