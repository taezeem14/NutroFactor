import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:nutrofactor/features/expenditure/macro_allocator.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Immutable snapshot emitted whenever the hardware step counter or native
/// foreground step engine reports an updated cumulative step reading for the
/// current calendar day.
class StepUpdate {
  const StepUpdate({
    required this.todaySensorSteps,
    required this.rawBootReading,
    required this.dateKey,
    this.source = 'Hardware Step Sensor',
  });

  /// Normalized steps walked during [dateKey], surviving mid-day reboots and
  /// resetting cleanly at midnight rollover.
  final int todaySensorSteps;

  /// Raw cumulative hardware counter reported since the last device boot.
  final int rawBootReading;

  /// Calendar date string in `'YYYY-MM-DD'` format.
  final String dateKey;

  /// Active telemetry source label (`'Always-Active Fusion'`,
  /// `'Hardware Step Sensor'`, `'Accelerometer Cadence'`, etc.).
  final String source;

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
    String? source,
  }) {
    return StepUpdate(
      todaySensorSteps: todaySensorSteps ?? this.todaySensorSteps,
      rawBootReading: rawBootReading ?? this.rawBootReading,
      dateKey: dateKey ?? this.dateKey,
      source: source ?? this.source,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StepUpdate &&
        other.todaySensorSteps == todaySensorSteps &&
        other.rawBootReading == rawBootReading &&
        other.dateKey == dateKey &&
        other.source == source;
  }

  @override
  int get hashCode =>
      Object.hash(todaySensorSteps, rawBootReading, dateKey, source);

  @override
  String toString() =>
      'StepUpdate(todaySensorSteps: $todaySensorSteps, '
      'rawBootReading: $rawBootReading, dateKey: $dateKey, source: $source)';
}

/// Hardware & Always-Active Native Foreground step service.
///
/// On Android, bridges NutroFactor's persistent foreground multi-sensor engine
/// (`org.nutrofactor.app/native` and `org.nutrofactor.app/steps_stream`)
/// combining `TYPE_STEP_COUNTER`, `TYPE_STEP_DETECTOR`, and rhythmic
/// `TYPE_ACCELEROMETER` cadence fallback, and falls back gracefully to
/// [Pedometer.stepCountStream] when the native stream is unavailable or disabled.
///
/// All platform channel calls are defensively guarded so desktop, web,
/// emulator, and unit-test environments never throw.
class PedometerService {
  PedometerService({
    Stream<StepCount> Function()? stepStreamProvider,
    Future<SharedPreferences> Function()? preferencesProvider,
    DateTime Function()? nowProvider,
    Future<bool> Function()? permissionRequester,
    MethodChannel? nativeChannel,
    EventChannel? nativeStepsEventChannel,
  })  : _stepStreamProvider = stepStreamProvider,
        _preferencesProvider =
            preferencesProvider ?? SharedPreferences.getInstance,
        _nowProvider = nowProvider ?? DateTime.now,
        _permissionRequester = permissionRequester,
        _nativeChannel = nativeChannel ?? _defaultNativeChannel,
        _nativeStepsEventChannel =
            nativeStepsEventChannel ?? _defaultNativeStepsEventChannel;

  static const MethodChannel _defaultNativeChannel =
      MethodChannel('org.nutrofactor.app/native');
  static const EventChannel _defaultNativeStepsEventChannel =
      EventChannel('org.nutrofactor.app/steps_stream');

  /// Persisted last tracked calendar date (`'YYYY-MM-DD'`).
  static const String prefDateKey = 'nf_step_date_key';

  /// Persisted cumulative hardware counter value anchored at start of day.
  static const String prefBootBaseline = 'nf_step_boot_baseline';

  /// Persisted most recent raw hardware counter reading.
  static const String prefLastRaw = 'nf_step_last_raw';

  /// Persisted pre-reboot step total accumulated earlier on the same day.
  static const String prefDayOffset = 'nf_step_day_offset';

  /// Persisted toggle for the native always-active foreground step engine.
  static const String prefAlwaysActiveEnabled = 'nf_always_active_enabled';

  /// Persisted sensitivity mode (`'strict'`, `'balanced'`, or `'high'`).
  static const String prefStepSensitivity = 'nf_step_sensitivity';

  /// Persisted Flutter-side mirror of native step total for instant cold-boot reads.
  static const String prefNativeMirrorDate = 'nf_native_mirror_date';
  static const String prefNativeMirrorSteps = 'nf_native_mirror_steps';

  final Stream<StepCount> Function()? _stepStreamProvider;
  final Future<SharedPreferences> Function() _preferencesProvider;
  final DateTime Function() _nowProvider;
  final Future<bool> Function()? _permissionRequester;
  final MethodChannel _nativeChannel;
  final EventChannel _nativeStepsEventChannel;

  final StreamController<StepUpdate> _stepUpdatesController =
      StreamController<StepUpdate>.broadcast();

  StreamSubscription<StepCount>? _subscription;
  StreamSubscription<dynamic>? _nativeSubscription;
  void Function(StepUpdate)? _activeCallback;

  bool _isListening = false;
  bool _alwaysActiveRunning = false;
  bool _isDisposed = false;
  String? _statusMessage;

  // In-memory mirror of persisted state to serialize rapid sensor bursts
  // without race conditions against async SharedPreferences writes.
  String? _cachedDateKey;
  int _cachedBaseline = 0;
  int _cachedLastRaw = 0;
  int _cachedOffset = 0;
  int _lastEmittedNativeSteps = -1;
  String? _lastEmittedNativeDate;
  Future<void> _persistQueue = Future<void>.value();

  /// Broadcast stream of normalized daily [StepUpdate] events.
  Stream<StepUpdate> get stepUpdates => _stepUpdatesController.stream;

  /// Whether the service is currently subscribed to hardware or native step updates.
  bool get isListening => _isListening;

  /// Whether the Android always-active foreground step engine is running.
  bool get alwaysActiveRunning => _alwaysActiveRunning;

  /// Active telemetry mode (`'Always-Active Fusion'`, `'Hardware Step Sensor'`,
  /// or `'Manual Mode'`).
  String get sensorSource {
    if (_alwaysActiveRunning) return 'Always-Active Fusion';
    if (_isListening) return 'Hardware Step Sensor';
    return 'Manual Mode';
  }

  /// Human-readable sensor/permission status or error message, if any.
  String? get statusMessage => _statusMessage;

  /// Formats [date] as an ISO local date key `'YYYY-MM-DD'`.
  static String formatDateKey(DateTime date) {
    final String y = date.year.toString().padLeft(4, '0');
    final String m = date.month.toString().padLeft(2, '0');
    final String d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Opens an external HTTP/HTTPS/mailto URI via Android's native `ACTION_VIEW`
  /// intent bridge. Returns `false` cleanly on unsupported platforms or tests.
  static Future<bool> openExternalUrl(String url) async {
    final String trimmed = url.trim();
    if (trimmed.isEmpty || kIsWeb) return false;
    final Uri? parsed = Uri.tryParse(trimmed);
    if (parsed == null || !parsed.hasScheme) return false;

    try {
      final bool? launched = await _defaultNativeChannel.invokeMethod<bool>(
        'openExternalUrl',
        <String, dynamic>{'url': trimmed},
      );
      return launched ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    } catch (_) {
      return false;
    }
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
    int flutterCached = 0;
    int nativeMirror = 0;
    final String todayKey = formatDateKey(_nowProvider());

    try {
      final SharedPreferences prefs = await _preferencesProvider();
      final String? savedDate = prefs.getString(prefDateKey);
      if (savedDate == todayKey) {
        final int baseline = prefs.getInt(prefBootBaseline) ?? 0;
        final int lastRaw = prefs.getInt(prefLastRaw) ?? 0;
        final int offset = prefs.getInt(prefDayOffset) ?? 0;
        final int delta = lastRaw >= baseline ? (lastRaw - baseline) : 0;
        flutterCached = (offset < 0 ? 0 : offset) + delta;
      }

      final String? mirrorDate = prefs.getString(prefNativeMirrorDate);
      if (mirrorDate == todayKey) {
        nativeMirror = math.max(0, prefs.getInt(prefNativeMirrorSteps) ?? 0);
      }
    } catch (_) {
      // Ignore SharedPreferences read failures in restricted environments.
    }

    int nativeDirect = 0;
    if (_isAndroidPlatform()) {
      final StepUpdate? nativeSnap = await _fetchNativeTodayStepsOnly();
      if (nativeSnap != null && nativeSnap.dateKey == todayKey) {
        nativeDirect = nativeSnap.todaySensorSteps;
      }
    }

    return math.max(flutterCached, math.max(nativeMirror, nativeDirect));
  }

  /// Requests activity recognition permission (on Android) and begins listening
  /// to the Always-Active Native Foreground step stream (when enabled/available)
  /// or falls back to [Pedometer.stepCountStream].
  ///
  /// Returns `true` if listening started successfully, or `false` if the
  /// platform lacks sensor support, permission was denied, or initialization failed.
  Future<bool> startListening({
    required void Function(StepUpdate) onStepUpdate,
  }) async {
    if (_isDisposed) {
      _statusMessage = 'Pedometer service has been disposed.';
      return false;
    }

    // Stop any previous Dart stream subscription cleanly before re-subscribing
    // without shutting down the always-active Android foreground service.
    await stopListening();

    final bool usingInjectedStream = _stepStreamProvider != null;
    if (!usingInjectedStream && !_isMobilePlatform()) {
      _alwaysActiveRunning = false;
      _statusMessage =
          'Hardware step counter is unavailable on this platform.';
      return false;
    }

    final bool hasPermission = await _ensureActivityPermission(
      usingInjectedStream: usingInjectedStream,
    );
    if (!hasPermission) {
      _alwaysActiveRunning = false;
      return false;
    }

    await _hydrateCachedState();

    if (_isDisposed) {
      return false;
    }

    // Prefer the native Android multi-sensor foreground fusion engine unless
    // an injected test stream is supplied or the user disabled always-active mode.
    if (!usingInjectedStream && _isAndroidPlatform()) {
      final ({bool enabled, String sensitivity}) config =
          await _readAlwaysActiveConfig();
      if (config.enabled) {
        final bool attachedNative = await _startAndAttachNativeEngine(
          sensitivity: config.sensitivity,
          onStepUpdate: onStepUpdate,
        );
        if (attachedNative) {
          return true;
        }
      }
    }

    return _startPedometerFallback(
      onStepUpdate: onStepUpdate,
      usingInjectedStream: usingInjectedStream,
    );
  }

  /// Enables or disables the native Android Always-Active Foreground step engine.
  ///
  /// When enabled, starts `StepTrackerForegroundService` with [sensitivity]
  /// (`'strict'`, `'balanced'`, or `'high'`), attaches the live native
  /// `EventChannel`, and immediately syncs today's accumulated steps.
  Future<bool> setAlwaysActiveEnabled(
    bool enabled, {
    String sensitivity = 'balanced',
  }) async {
    if (_isDisposed) return false;
    final String normalized = _normalizeSensitivity(sensitivity);

    await _persistAlwaysActiveConfig(
      enabled: enabled,
      sensitivity: normalized,
    );

    if (kIsWeb) {
      _alwaysActiveRunning = false;
      return false;
    }

    if (enabled) {
      bool started = false;
      try {
        started = await _nativeChannel.invokeMethod<bool>(
              'startAlwaysActiveSteps',
              <String, dynamic>{'sensitivity': normalized},
            ) ??
            false;
      } on MissingPluginException {
        _alwaysActiveRunning = false;
        _statusMessage =
            'Always-Active native step channel is unavailable on this platform.';
        return false;
      } on PlatformException catch (e) {
        _alwaysActiveRunning = false;
        _statusMessage =
            e.message ?? 'Unable to start Always-Active step engine.';
        return false;
      } catch (_) {
        _alwaysActiveRunning = false;
        return false;
      }

      if (!started || _isDisposed) {
        _alwaysActiveRunning = false;
        if (!started) {
          _statusMessage = 'Activity recognition permission required.';
        }
        return false;
      }

      // Tear down legacy pedometer plugin stream if active and bridge native stream.
      await _cancelLegacySubscription();
      final bool streamAttached = _attachNativeEventStream();
      _alwaysActiveRunning = true;
      _isListening = streamAttached || _isListening;
      _statusMessage = 'Always-Active Fusion engine active.';
      await syncNativeTodaySteps();
      return true;
    }

    // Disabling Always-Active stops the Android foreground service while keeping
    // the fallback hardware stream available if an active listener exists.
    try {
      await _nativeChannel.invokeMethod<dynamic>('stopAlwaysActiveSteps');
    } on MissingPluginException {
      // Ignore on unsupported platforms/tests.
    } on PlatformException {
      // Ignore teardown errors.
    } catch (_) {
      // Ignore binding errors in plain unit tests.
    }

    _alwaysActiveRunning = false;
    await _cancelNativeSubscription();

    final void Function(StepUpdate)? callback = _activeCallback;
    if (callback != null && _isMobilePlatform() && !_isDisposed) {
      await _startPedometerFallback(
        onStepUpdate: callback,
        usingInjectedStream: _stepStreamProvider != null,
      );
    } else {
      _isListening = false;
      _statusMessage = 'Always-Active step service stopped.';
    }
    return true;
  }

  /// Updates the step sensitivity profile (`'strict'`, `'balanced'`, `'high'`)
  /// for accelerometer cadence augmentation and fallback gating.
  Future<void> setSensitivity(String sensitivity) async {
    final String normalized = _normalizeSensitivity(sensitivity);
    await _persistSensitivityOnly(normalized);
    if (_isDisposed || kIsWeb) return;

    try {
      await _nativeChannel.invokeMethod<dynamic>(
        'setStepSensitivity',
        <String, dynamic>{'sensitivity': normalized},
      );
    } on MissingPluginException {
      // Native channel unavailable in desktop/unit tests.
    } on PlatformException {
      // Non-fatal: sensitivity remains persisted in SharedPreferences.
    } catch (_) {
      // Ignore binding errors in plain unit tests.
    }
  }

  /// Queries Android's native step engine for today's authoritative step total
  /// and broadcasts a [StepUpdate] if new steps were recorded in the background.
  Future<StepUpdate?> syncNativeTodaySteps() async {
    if (_isDisposed || kIsWeb) return null;
    final StepUpdate? update = await _fetchNativeTodayStepsOnly();
    if (update == null || _isDisposed) return null;

    _emitNativeUpdate(update, forceEmitIfChanged: true);
    return update;
  }

  /// Stops listening to step streams in the Dart isolate while keeping the
  /// service instance reusable (and leaving the background foreground engine
  /// untouched when Always-Active mode is enabled).
  Future<void> stopListening() async {
    _activeCallback = null;
    _isListening = false;
    await _cancelLegacySubscription();
    await _cancelNativeSubscription();
    try {
      await _persistQueue;
    } catch (_) {
      // Persistence errors are already handled inside the write queue.
    }
  }

  /// Permanently releases sensor subscriptions and closes the broadcast stream.
  Future<void> dispose() async {
    if (_isDisposed) return;
    _isDisposed = true;
    await stopListening();
    if (!_stepUpdatesController.isClosed) {
      await _stepUpdatesController.close();
    }
  }

  Future<bool> _startAndAttachNativeEngine({
    required String sensitivity,
    required void Function(StepUpdate) onStepUpdate,
  }) async {
    bool started = false;
    try {
      started = await _nativeChannel.invokeMethod<bool>(
            'startAlwaysActiveSteps',
            <String, dynamic>{'sensitivity': sensitivity},
          ) ??
          false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    } catch (_) {
      return false;
    }

    if (!started || _isDisposed) {
      return false;
    }

    _activeCallback = onStepUpdate;
    final bool attached = _attachNativeEventStream();
    if (!attached) {
      _activeCallback = null;
      return false;
    }

    _alwaysActiveRunning = true;
    _isListening = true;
    _statusMessage = 'Always-Active Fusion engine active.';
    await syncNativeTodaySteps();
    return true;
  }

  bool _attachNativeEventStream() {
    if (_nativeSubscription != null) return true;
    try {
      _nativeSubscription =
          _nativeStepsEventChannel.receiveBroadcastStream().listen(
        _handleNativeStepEvent,
        onError: _handleNativeStreamError,
        onDone: _handleNativeStreamDone,
        cancelOnError: false,
      );
      return true;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _startPedometerFallback({
    required void Function(StepUpdate) onStepUpdate,
    required bool usingInjectedStream,
  }) async {
    Stream<StepCount> rawStream;
    try {
      rawStream = usingInjectedStream
          ? _stepStreamProvider!()
          : Pedometer.stepCountStream;
    } catch (_) {
      _alwaysActiveRunning = false;
      _statusMessage = 'Hardware step sensor could not be initialized.';
      return false;
    }

    if (_isDisposed) {
      return false;
    }

    _activeCallback = onStepUpdate;
    _alwaysActiveRunning = false;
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

  Future<StepUpdate?> _fetchNativeTodayStepsOnly() async {
    try {
      final Map<Object?, Object?>? data = await _nativeChannel
          .invokeMapMethod<Object?, Object?>('getNativeTodaySteps');
      if (data == null) return null;

      final int steps = math.max(0, (data['steps'] as num?)?.toInt() ?? 0);
      final int rawBoot = math.max(0, (data['rawBoot'] as num?)?.toInt() ?? 0);
      final String dateKey =
          (data['dateKey'] as String?) ?? formatDateKey(_nowProvider());
      final String source =
          (data['source'] as String?) ?? 'Always-Active Fusion';
      final bool running = (data['running'] as bool?) ?? false;

      _alwaysActiveRunning = running;
      return StepUpdate(
        todaySensorSteps: steps,
        rawBootReading: rawBoot,
        dateKey: dateKey,
        source: source,
      );
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    } catch (_) {
      return null;
    }
  }

  void _handleNativeStepEvent(dynamic event) {
    if (_isDisposed || event is! Map) return;

    final int steps = math.max(0, (event['steps'] as num?)?.toInt() ?? 0);
    final int rawBoot = math.max(0, (event['rawBoot'] as num?)?.toInt() ?? 0);
    final String dateKey =
        (event['dateKey'] as String?) ?? formatDateKey(_nowProvider());
    final String source =
        (event['source'] as String?) ?? 'Always-Active Fusion';

    _alwaysActiveRunning = true;
    _isListening = true;

    final StepUpdate update = StepUpdate(
      todaySensorSteps: steps,
      rawBootReading: rawBoot,
      dateKey: dateKey,
      source: source,
    );
    _emitNativeUpdate(update, forceEmitIfChanged: false);
  }

  void _emitNativeUpdate(
    StepUpdate update, {
    required bool forceEmitIfChanged,
  }) {
    if (forceEmitIfChanged &&
        update.todaySensorSteps == _lastEmittedNativeSteps &&
        update.dateKey == _lastEmittedNativeDate) {
      return;
    }

    _lastEmittedNativeSteps = update.todaySensorSteps;
    _lastEmittedNativeDate = update.dateKey;
    _enqueueNativeMirrorPersist(
      dateKey: update.dateKey,
      steps: update.todaySensorSteps,
    );

    if (!_stepUpdatesController.isClosed) {
      _stepUpdatesController.add(update);
    }
    _activeCallback?.call(update);
  }

  void _handleNativeStreamError(Object error) {
    _alwaysActiveRunning = false;
    final void Function(StepUpdate)? callback = _activeCallback;
    unawaited(_cancelNativeSubscription());

    if (callback != null && !_isDisposed && _isMobilePlatform()) {
      unawaited(
        _startPedometerFallback(
          onStepUpdate: callback,
          usingInjectedStream: _stepStreamProvider != null,
        ),
      );
    } else {
      _isListening = false;
      _statusMessage = 'Native step stream unavailable: $error';
    }
  }

  void _handleNativeStreamDone() {
    _nativeSubscription = null;
    _alwaysActiveRunning = false;
    if (_subscription == null) {
      _isListening = false;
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

  Future<({bool enabled, String sensitivity})> _readAlwaysActiveConfig() async {
    try {
      final SharedPreferences prefs = await _preferencesProvider();
      final bool enabled = prefs.getBool(prefAlwaysActiveEnabled) ?? true;
      final String sensitivity =
          _normalizeSensitivity(prefs.getString(prefStepSensitivity));
      return (enabled: enabled, sensitivity: sensitivity);
    } catch (_) {
      return (enabled: true, sensitivity: 'balanced');
    }
  }

  Future<void> _persistAlwaysActiveConfig({
    required bool enabled,
    required String sensitivity,
  }) async {
    try {
      final SharedPreferences prefs = await _preferencesProvider();
      await prefs.setBool(prefAlwaysActiveEnabled, enabled);
      await prefs.setString(prefStepSensitivity, sensitivity);
    } catch (_) {
      // Non-fatal in test environments without SharedPreferences bindings.
    }
  }

  Future<void> _persistSensitivityOnly(String sensitivity) async {
    try {
      final SharedPreferences prefs = await _preferencesProvider();
      await prefs.setString(prefStepSensitivity, sensitivity);
    } catch (_) {
      // Non-fatal in test environments without SharedPreferences bindings.
    }
  }

  static String _normalizeSensitivity(String? raw) {
    switch (raw?.trim().toLowerCase()) {
      case 'strict':
        return 'strict';
      case 'high':
        return 'high';
      case 'balanced':
      default:
        return 'balanced';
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
      source: 'Hardware Step Sensor',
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

  void _enqueueNativeMirrorPersist({
    required String dateKey,
    required int steps,
  }) {
    _persistQueue = _persistQueue.then((_) async {
      try {
        final SharedPreferences prefs = await _preferencesProvider();
        await prefs.setString(prefNativeMirrorDate, dateKey);
        await prefs.setInt(prefNativeMirrorSteps, steps);
      } catch (_) {
        // Non-fatal.
      }
    });
  }

  Future<void> _cancelLegacySubscription() async {
    final StreamSubscription<StepCount>? sub = _subscription;
    _subscription = null;
    if (sub != null) {
      try {
        await sub.cancel();
      } catch (_) {
        // Ignore platform channel teardown errors in tests or unsupported OSes.
      }
    }
  }

  Future<void> _cancelNativeSubscription() async {
    final StreamSubscription<dynamic>? sub = _nativeSubscription;
    _nativeSubscription = null;
    if (sub != null) {
      try {
        await sub.cancel();
      } catch (_) {
        // Ignore platform channel teardown errors in tests or unsupported OSes.
      }
    }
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
