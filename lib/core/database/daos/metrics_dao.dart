import 'package:drift/drift.dart';

import '../app_database.dart';

part 'metrics_dao.g.dart';

/// Data Access Object for 8-site body circumference logs and progress vault photos.
@DriftAccessor(tables: [BodyMeasurements])
class MetricsDao extends DatabaseAccessor<AppDatabase> with _$MetricsDaoMixin {
  MetricsDao(super.attachedDatabase);

  /// Reactively watches up to [limit] body measurement entries ordered newest first.
  Stream<List<BodyMeasurement>> watchBodyMeasurements({int limit = 60}) {
    return (select(bodyMeasurements)
          ..orderBy([(BodyMeasurements t) => OrderingTerm.desc(t.dateKey)])
          ..limit(limit))
        .watch();
  }

  /// Fetches the body measurement record for a specific `'YYYY-MM-DD'` [dateKey].
  Future<BodyMeasurement?> getMeasurementForDate(String dateKey) {
    return (select(bodyMeasurements)
          ..where((BodyMeasurements t) => t.dateKey.equals(dateKey))
          ..limit(1))
        .getSingleOrNull();
  }

  /// Fetches the most recent body measurement entry across all dates.
  Future<BodyMeasurement?> getLatestMeasurement() {
    return (select(bodyMeasurements)
          ..orderBy([(BodyMeasurements t) => OrderingTerm.desc(t.dateKey)])
          ..limit(1))
        .getSingleOrNull();
  }

  /// Inserts or partially updates a body measurement row keyed by `dateKey` or `id`.
  Future<int> upsertBodyMeasurement(BodyMeasurementsCompanion entry) {
    return transaction(() async {
      if (entry.dateKey.present) {
        final BodyMeasurement? existing =
            await getMeasurementForDate(entry.dateKey.value);
        if (existing != null) {
          await (update(bodyMeasurements)
                ..where((BodyMeasurements t) => t.id.equals(existing.id)))
              .write(entry.copyWith(id: const Value.absent()));
          return existing.id;
        }
      } else if (entry.id.present) {
        final BodyMeasurement? existing = await (select(bodyMeasurements)
              ..where((BodyMeasurements t) => t.id.equals(entry.id.value))
              ..limit(1))
            .getSingleOrNull();
        if (existing != null) {
          await (update(bodyMeasurements)
                ..where((BodyMeasurements t) => t.id.equals(existing.id)))
              .write(entry.copyWith(id: const Value.absent()));
          return existing.id;
        }
      }
      return into(bodyMeasurements).insert(entry);
    });
  }

  /// Deletes a body measurement row by primary key [id] and returns deleted row count.
  Future<int> deleteBodyMeasurement(int id) {
    return (delete(bodyMeasurements)
          ..where((BodyMeasurements t) => t.id.equals(id)))
        .go();
  }
}
