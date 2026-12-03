import 'package:flutter/services.dart';

/// Centralized tactile feedback wrappers around Flutter's [HapticFeedback].
abstract final class HapticService {
  /// Global kill switch synced with user preferences.
  static bool enabled = true;

  static Future<void> light() async {
    if (!enabled) return;
    await HapticFeedback.lightImpact();
  }

  static Future<void> medium() async {
    if (!enabled) return;
    await HapticFeedback.mediumImpact();
  }

  static Future<void> heavy() async {
    if (!enabled) return;
    await HapticFeedback.heavyImpact();
  }

  static Future<void> selection() async {
    if (!enabled) return;
    await HapticFeedback.selectionClick();
  }

  static Future<void> vibrate() async {
    if (!enabled) return;
    await HapticFeedback.vibrate();
  }
}
