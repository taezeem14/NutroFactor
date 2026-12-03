import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:nutrofactor/features/expenditure/macro_allocator.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Immutable snapshot emitted whenever the hardware step counter reports
/// an updated cumulative step reading for the current calendar day.
class StepUpdate {
  const StepUpdate({
    required this.todaySensorSteps,
    required this.rawBootReading,
    required this.dateKey,
  });

  /// Normalized steps walked during [dateKey], surviving mid-day reboots and
  /// resetting cleanly at midnight rollover.
  final int todaySensorSteps;

  /// Raw cumulative hardware counter reported since the last device boot.
  final int rawBootReading;

  /// Calendar date string in `'YYYY-MM-DD'` format.
  final String dateKey;

  /// Estimated active kilocalories burned from [todaySensorSteps] and [weightKg].
  double estimatedCalories(double weightKg) =>
      MacroAllocator.estimateStepCalories(
        steps: todaySensorSteps,
        weightKg: weightKg,
      );

  /// Estimated walking distance in kilometers from [todaySensorSteps] and [heightCm].
  double estimatedDistanceKm(double heightCm) =>
      MacroAllocator.estimateStepDistanceKm(
        steps: todaySensorSteps,
        heightCm: heightCm,
      );

  /// Estimated active minutes from [todaySensorSteps].
  int get estimatedActiveMinutes =>
      MacroAllocator.estimateActiveMinutes(todaySensorSteps);

  StepUpdate copyWith({
    int? todaySensorSteps,
    int? rawBootReading,
    String? dateKey,
  }) {
    return StepUpdate(
      todaySensorSteps: todaySensorSteps ?? this.todaySensorSteps,
      rawBootReading: rawBootReading ?? this.rawBootReading,
      dateKey: dateKey ?? this.dateKey,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StepUpdate &&
        other.todaySensorSteps == todaySensorSteps &&
        other.rawBootReading == rawBootReading &&
        other.dateKey == dateKey;
  }

  @override
  int get hashCode => Object.hash(todaySensorSteps, rawBootReading, dateKey);

  @override
  String toString() =>
      'StepUpdate(todaySensorSteps: $todaySensorSteps, '
      'rawBootReading: $rawBootReading, dateKey: $dateKey)';
}

/// Hardware step counter service wrapping [Pedometer.stepCountStream] with
/// deterministic midnight rollover and mid-day device reboot resilience.
///
/// Persists daily baseline and reboot offset state in [SharedPreferences] so
/// step totals stay accurate across app restarts and device reboots, while
/// degrading safely on desktop, web, emulator, and test environments lacking
/// physical step hardware.
class PedometerService {
  PedometerService({
    Stream<StepCount> Function()? stepStreamProvider,
    Future<SharedPreferences> Function()? preferencesProvider,
    DateTime Function()? nowProvider,
    Future<bool> Function()? permissionRequester,
  })  : _stepStreamProvider = stepStreamProvider,
        _preferencesProvider =
            preferencesProvider ?? SharedPreferences.getInstance,
        _nowProvider = nowProvider ?? DateTime.now,
        _permissionRequester = permissionRequester;

  /// Persisted last tracked calendar date (`'YYYY-MM-DD'`).
  static const String prefDateKey = 'nf_step_date_key';

  /// Persisted cumulative hardware counter value anchored at start of day.
  static const String prefBootBaseline = 'nf_step_boot_baseline';

  /// Persisted most recent raw hardware counter reading.
  static const String prefLastRaw = 'nf_step_last_raw';

  /// Persisted pre-reboot step total accumulated earlier on the same day.
  static const String prefDayOffset = 'nf_step_day_offset';

  final Stream<StepCount> Function()? _stepStreamProvider;
  final Future<SharedPreferences> Function() _preferencesProvider;
  final DateTime Function() _nowProvider;
  final Future<bool> Function()? _permissionRequester;

  final StreamController<StepUpdate> _stepUpdatesController =
      StreamController<StepUpdate>.broadcast();

  StreamSubscription<StepCount>? _subscription;
  void Function(StepUpdate)? _activeCallback;

  bool _isListening = false;
  bool _isDisposed = false;
  String? _statusMessage;

  // In-memory mirror of persisted state to serialize rapid sensor bursts
  // without race conditions against async SharedPreferences writes.
  String? _cachedDateKey;
  int _cachedBaseline = 0;
  int _cachedLastRaw = 0;
  int _cachedOffset = 0;
  Future<void> _persistQueue = Future<void>.value();

  /// Broadcast stream of normalized daily [StepUpdate] events.
  Stream<StepUpdate> get stepUpdates => _stepUpdatesController.stream;

  /// Whether the service is currently subscribed to hardware step updates.
  bool get isListening => _isListening;

  /// Human-readable sensor/permission status or error message, if any.
  String? get statusMessage => _statusMessage;

  /// Formats [date] as an ISO local date key `'YYYY-MM-DD'`.
  static String formatDateKey(DateTime date) {
    final String y = date.year.toString().padLeft(4, '0');
    final String m = date.month.toString().padLeft(2, '0');
    final String d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Pure deterministic state transition for cumulative hardware step sensors.
  ///
  /// Handles all three counter lifecycle regimes:
  /// 1. First reading ever or new calendar day (midnight rollover): anchors
  ///    `baseline = rawReading`, `offset = 0`, `todaySteps = 0`.
  /// 2. Normal same-day increment (`rawReading >= savedLastRaw`): computes
  ///    `todaySteps = savedOffset + (rawReading - savedBaseline)`.
  /// 3. Mid-day device reboot (`rawReading < savedLastRaw`): banks pre-reboot
  ///    steps into `offset = savedOffset + (savedLastRaw - savedBaseline)`,
  ///    resets `baseline = 0`, and computes `todaySteps = offset + rawReading`.
  static ({int todaySteps, int baseline, int offset}) computeSensorDelta({
    required int rawReading,
    required String currentDateKey,
    required String? savedDateKey,
    required int savedBaseline,
    required int savedLastRaw,
    required int savedOffset,
  }) {
    final int safeRaw = rawReading < 0 ? 0 : rawReading;
    final int safeSavedOffset = savedOffset < 0 ? 0 : savedOffset;
    final int safeSavedBaseline = savedBaseline < 0 ? 0 : savedBaseline;
    final int safeSavedLastRaw = savedLastRaw < 0 ? 0 : savedLastRaw;

    // Case 1: First reading ever or midnight calendar rollover.
    if (savedDateKey == null || savedDateKey != currentDateKey) {
      return (
        todaySteps: 0,
        baseline: safeRaw,
        offset: 0,
      );
    }

    // Case 2: Normal same-day monotonic reading (including duplicate readings).
    if (safeRaw >= safeSavedLastRaw) {
      final bool baselineValid = safeRaw >= safeSavedBaseline;
      final int effectiveBaseline = baselineValid ? safeSavedBaseline : 0;
      final int deltaSinceBaseline =
          baselineValid ? (safeRaw - safeSavedBaseline) : safeRaw;
      return (
        todaySteps: safeSavedOffset + deltaSinceBaseline,
        baseline: effectiveBaseline,
        offset: safeSavedOffset,
      );
    }

    // Case 3: Mid-day reboot — hardware cumulative counter dropped below lastRaw.
    final int preRebootSteps = safeSavedLastRaw >= safeSavedBaseline
        ? (safeSavedLastRaw - safeSavedBaseline)
        : 0;
    final int newOffset = safeSavedOffset + preRebootSteps;
    return (
      todaySteps: newOffset + safeRaw,
      baseline: 0,
      offset: newOffset,
    );
  }

  /// Reads the persisted step count for today without starting the hardware stream.
  ///
  /// Returns `0` if no steps were recorded today or preferences are unavailable.
  Future<int> getCachedTodaySteps() async {
    try {
      final SharedPreferences prefs = await _preferencesProvider();
      final String todayKey = formatDateKey(_nowProvider());
      final String? savedDate = prefs.getString(prefDateKey);
      if (savedDate != todayKey) {
        return 0;
      }
      final int baseline = prefs.getInt(prefBootBaseline) ?? 0;
      final int lastRaw = prefs.getInt(prefLastRaw) ?? 0;
      final int offset = prefs.getInt(prefDayOffset) ?? 0;
      final int delta = lastRaw >= baseline ? (lastRaw - baseline) : 0;
      return (offset < 0 ? 0 : offset) + delta;
    } catch (_) {
      return 0;
    }
  }

  /// Requests activity recognition permission (on Android) and begins listening
  /// to the hardware step counter stream.
  ///
  /// Returns `true` if listening started successfully, or `false` if the
  /// platform lacks sensor support, permission was denied, or the hardware
  /// stream failed to initialize. Never throws in desktop or test environments.
  Future<bool> startListening({
    required void Function(StepUpdate) onStepUpdate,
  }) async {
    if (_isDisposed) {
      _statusMessage = 'Pedometer service has been disposed.';
      return false;
    }

    // Stop any previous subscription cleanly before re-subscribing.
    await stopListening();

    final bool usingInjectedStream = _stepStreamProvider != null;
    if (!usingInjectedStream && !_isMobilePlatform()) {
      _statusMessage =
          'Hardware step counter is unavailable on this platform.';
      return false;
    }

    final bool hasPermission = await _ensureActivityPermission(
      usingInjectedStream: usingInjectedStream,
    );
    if (!hasPermission) {
      return false;
    }

    await _hydrateCachedState();

    Stream<StepCount> rawStream;
    try {
      rawStream = usingInjectedStream
          ? _stepStreamProvider()
          : Pedometer.stepCountStream;
    } catch (_) {
      _statusMessage = 'Hardware step sensor could not be initialized.';
      return false;
    }

    if (_isDisposed) {
      return false;
    }

    _activeCallback = onStepUpdate;
    _isListening = true;
    _statusMessage = 'Hardware step sensor active.';

    try {
      _subscription = rawStream.listen(
        _handleStepCount,
        onError: _handleSensorError,
        onDone: _handleSensorDone,
        cancelOnError: false,
      );
      return true;
    } catch (_) {
      _isListening = false;
      _activeCallback = null;
      _statusMessage = 'Hardware step sensor unavailable on this device.';
      return false;
    }
  }

  /// Stops listening to the hardware step counter stream while keeping the
  /// service instance reusable.
  Future<void> stopListening() async {
    final StreamSubscription<StepCount>? sub = _subscription;
    _subscription = null;
    _activeCallback = null;
    _isListening = false;
    if (sub != null) {
      try {
        await sub.cancel();
      } catch (_) {
        // Ignore platform channel teardown errors in tests or unsupported OSes.
      }
    }
    try {
      await _persistQueue;
    } catch (_) {
      // Persistence errors are already handled inside the write queue.
    }
  }

  /// Permanently releases the sensor subscription and stream controller.
  Future<void> dispose() async {
    if (_isDisposed) return;
    _isDisposed = true;
    await stopListening();
    if (!_stepUpdatesController.isClosed) {
      await _stepUpdatesController.close();
    }
  }

  bool _isMobilePlatform() {
    if (kIsWeb) return false;
    try {
      return Platform.isAndroid || Platform.isIOS;
    } catch (_) {
      return false;
    }
  }

  bool _isAndroidPlatform() {
    if (kIsWeb) return false;
    try {
      return Platform.isAndroid;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _ensureActivityPermission({
    required bool usingInjectedStream,
  }) async {
    if (_permissionRequester != null) {
      try {
        final bool granted = await _permissionRequester();
        if (!granted) {
          _statusMessage = 'Activity recognition permission denied.';
        }
        return granted;
      } catch (_) {
        _statusMessage = 'Unable to verify activity recognition permission.';
        return false;
      }
    }

    // Only Android requires explicit ACTIVITY_RECOGNITION runtime permission.
    if (usingInjectedStream || !_isAndroidPlatform()) {
      return true;
    }

    try {
      PermissionStatus status = await Permission.activityRecognition.status;
      if (!status.isGranted) {
        status = await Permission.activityRecognition.request();
      }
      if (status.isGranted) {
        return true;
      }
      _statusMessage = status.isPermanentlyDenied
          ? 'Activity recognition permission permanently denied. Enable it in system settings.'
          : 'Activity recognition permission denied.';
      return false;
    } catch (_) {
      // Gracefully fail without crashing in widget tests or emulators lacking plugin bindings.
      _statusMessage = 'Activity recognition permission plugin unavailable.';
      return false;
    }
  }

  Future<void> _hydrateCachedState() async {
    try {
      final SharedPreferences prefs = await _preferencesProvider();
      _cachedDateKey = prefs.getString(prefDateKey);
      _cachedBaseline = prefs.getInt(prefBootBaseline) ?? 0;
      _cachedLastRaw = prefs.getInt(prefLastRaw) ?? 0;
      _cachedOffset = prefs.getInt(prefDayOffset) ?? 0;
    } catch (_) {
      _cachedDateKey = null;
      _cachedBaseline = 0;
      _cachedLastRaw = 0;
      _cachedOffset = 0;
    }
  }

  void _handleStepCount(StepCount event) {
    if (_isDisposed) return;

    final int rawReading = event.steps < 0 ? 0 : event.steps;
    final String currentDateKey = formatDateKey(_nowProvider());

    final ({int todaySteps, int baseline, int offset}) computed =
        computeSensorDelta(
      rawReading: rawReading,
      currentDateKey: currentDateKey,
      savedDateKey: _cachedDateKey,
      savedBaseline: _cachedBaseline,
      savedLastRaw: _cachedLastRaw,
      savedOffset: _cachedOffset,
    );

    _cachedDateKey = currentDateKey;
    _cachedBaseline = computed.baseline;
    _cachedLastRaw = rawReading;
    _cachedOffset = computed.offset;

    _enqueuePersist(
      dateKey: currentDateKey,
      baseline: computed.baseline,
      lastRaw: rawReading,
      offset: computed.offset,
    );

    final StepUpdate update = StepUpdate(
      todaySensorSteps: computed.todaySteps,
      rawBootReading: rawReading,
      dateKey: currentDateKey,
    );

    if (!_stepUpdatesController.isClosed) {
      _stepUpdatesController.add(update);
    }
    _activeCallback?.call(update);
  }

  void _enqueuePersist({
    required String dateKey,
    required int baseline,
    required int lastRaw,
    required int offset,
  }) {
    _persistQueue = _persistQueue.then((_) async {
      try {
        final SharedPreferences prefs = await _preferencesProvider();
        await prefs.setString(prefDateKey, dateKey);
        await prefs.setInt(prefBootBaseline, baseline);
        await prefs.setInt(prefLastRaw, lastRaw);
        await prefs.setInt(prefDayOffset, offset);
      } catch (_) {
        // Non-fatal: in-memory state stays authoritative for the active session.
      }
    });
  }

  void _handleSensorError(Object error) {
    _isListening = false;
    _statusMessage = 'Hardware step sensor unavailable: $error';
    final StreamSubscription<StepCount>? sub = _subscription;
    _subscription = null;
    if (sub != null) {
      unawaited(sub.cancel().catchError((_) {}));
    }
  }

  void _handleSensorDone() {
    _isListening = false;
    _subscription = null;
  }
}
