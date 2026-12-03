import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutrofactor/core/database/app_database.dart';
import 'package:nutrofactor/core/providers/app_providers.dart';

typedef DateRangeKey = ({String start, String end});

/// Reactive food log stream for an inclusive `YYYY-MM-DD` date range.
final foodLogsRangeProvider = StreamProvider.autoDispose
    .family<List<FoodLog>, DateRangeKey>((Ref ref, DateRangeKey range) {
  return ref
      .watch(nutritionDaoProvider)
      .watchFoodLogsRange(range.start, range.end);
});

/// Reactive step log stream for an inclusive `YYYY-MM-DD` date range.
final stepLogsRangeProvider = StreamProvider.autoDispose
    .family<List<StepLog>, DateRangeKey>((Ref ref, DateRangeKey range) {
  return ref
      .watch(wellnessDaoProvider)
      .watchStepLogsRange(range.start, range.end);
});

/// Reactive hydration log stream for an inclusive `YYYY-MM-DD` date range.
final waterLogsRangeProvider = StreamProvider.autoDispose
    .family<List<WaterLog>, DateRangeKey>((Ref ref, DateRangeKey range) {
  return ref
      .watch(wellnessDaoProvider)
      .watchWaterLogsRange(range.start, range.end);
});

/// Returns a chronological list of [days] calendar dates ending on [endDate]
/// along with formatted `YYYY-MM-DD` bounds.
({List<DateTime> dates, List<String> keys, DateRangeKey range})
    buildDashboardDateWindow(DateTime endDate, int days) {
  final DateTime normalizedEnd = DateTime(
    endDate.year,
    endDate.month,
    endDate.day,
  );
  final List<DateTime> dates = <DateTime>[
    for (int i = days - 1; i >= 0; i--)
      DateTime(
        normalizedEnd.year,
        normalizedEnd.month,
        normalizedEnd.day - i,
      ),
  ];
  final List<String> keys =
      dates.map(AppDatabase.formatDateKey).toList(growable: false);
  return (
    dates: dates,
    keys: keys,
    range: (start: keys.first, end: keys.last),
  );
}
