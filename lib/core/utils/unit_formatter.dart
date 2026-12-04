/// Metric / Imperial conversion and formatting utilities for NutroFactor.
class UnitFormatter {
  UnitFormatter._();

  static const double kgToLb = 2.2046226218;
  static const double cmToIn = 0.3937007874;
  static const double kmToMi = 0.6213711922;
  static const double mlToFlOz = 0.0338140227;

  static bool isImperial(String? unitSystem) => unitSystem == 'imperial';

  static double displayWeight(double kg, String? unitSystem) =>
      isImperial(unitSystem) ? kg * kgToLb : kg;

  static double inputWeightToKg(double value, String? unitSystem) =>
      isImperial(unitSystem) ? value / kgToLb : value;

  static String weightUnit(String? unitSystem) =>
      isImperial(unitSystem) ? 'lb' : 'kg';

  static String formatWeight(
    double kg,
    String? unitSystem, {
    int decimals = 1,
    bool withUnit = true,
  }) {
    final val = displayWeight(kg, unitSystem).toStringAsFixed(decimals);
    return withUnit ? '$val ${weightUnit(unitSystem)}' : val;
  }

  static double displayLength(double cm, String? unitSystem) =>
      isImperial(unitSystem) ? cm * cmToIn : cm;

  static double inputLengthToCm(double value, String? unitSystem) =>
      isImperial(unitSystem) ? value / cmToIn : value;

  static String lengthUnit(String? unitSystem) =>
      isImperial(unitSystem) ? 'in' : 'cm';

  static String formatLength(
    double cm,
    String? unitSystem, {
    int decimals = 1,
    bool withUnit = true,
  }) {
    final val = displayLength(cm, unitSystem).toStringAsFixed(decimals);
    return withUnit ? '$val ${lengthUnit(unitSystem)}' : val;
  }

  static String formatDistance(double km, String? unitSystem) {
    if (isImperial(unitSystem)) {
      return '${(km * kmToMi).toStringAsFixed(2)} mi';
    }
    return '${km.toStringAsFixed(2)} km';
  }

  static String formatVolume(int ml, String? unitSystem) {
    if (isImperial(unitSystem)) {
      return '${(ml * mlToFlOz).toStringAsFixed(0)} oz';
    }
    if (ml >= 1000 && ml % 100 == 0) {
      return '${(ml / 1000.0).toStringAsFixed(1)} L';
    }
    return '$ml ml';
  }

  static String volumeUnit(String? unitSystem) =>
      isImperial(unitSystem) ? 'oz' : 'ml';

  static String formatMinutesOfDay(int minutes) {
    final clamped = minutes.clamp(0, 1439);
    final h = clamped ~/ 60;
    final m = clamped % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }

  static String weekdayShort(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'Mon';
      case DateTime.tuesday:
        return 'Tue';
      case DateTime.wednesday:
        return 'Wed';
      case DateTime.thursday:
        return 'Thu';
      case DateTime.friday:
        return 'Fri';
      case DateTime.saturday:
        return 'Sat';
      case DateTime.sunday:
        return 'Sun';
      default:
        return 'Day';
    }
  }
}
