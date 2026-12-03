import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Local notification scheduling engine for NutroFactor's exact wake-window
/// hydration reminders and recurring weekly adaptive TDEE check-in alerts.
///
/// All native platform calls are defensively guarded so desktop, web, and
/// headless unit/widget test environments degrade gracefully without throwing.
class NotificationService {
  NotificationService({
    FlutterLocalNotificationsPlugin? plugin,
    DateTime Function()? nowProvider,
  })  : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
        _nowProvider = nowProvider ?? DateTime.now;

  /// Android channel ID for wake-window hydration notifications.
  static const String hydrationChannelId = 'nutrofactor_hydration';

  /// Android channel display name for hydration notifications.
  static const String hydrationChannelName = 'Hydration Reminders';

  /// Android channel ID for recurring weekly adaptive check-in alerts.
  static const String checkInChannelId = 'nutrofactor_checkin';

  /// Android channel display name for weekly check-in alerts.
  static const String checkInChannelName = 'Weekly Check-In';

  /// Inclusive lower bound of notification IDs reserved for hydration slots.
  static const int hydrationIdMin = 1000;

  /// Inclusive upper bound of notification IDs reserved for hydration slots.
  static const int hydrationIdMax = 1099;

  /// Notification ID used by [showInstantHydrationTestNotification].
  static const int hydrationTestId = 1999;

  /// Notification ID reserved for the recurring weekly check-in reminder.
  static const int weeklyCheckInId = 2001;

  static const int _maxHydrationSlots = hydrationIdMax - hydrationIdMin + 1;
  static const int _minutesPerDay = 1440;

  final FlutterLocalNotificationsPlugin _plugin;
  final DateTime Function() _nowProvider;

  bool _initialized = false;
  bool _timeZonesInitialized = false;

  /// Whether [initialize] has completed on this service instance.
  bool get isInitialized => _initialized;

  /// Initializes the embedded timezone database, configures the local timezone
  /// location, initializes [FlutterLocalNotificationsPlugin], and registers
  /// Android notification channels (`nutrofactor_hydration`, `nutrofactor_checkin`).
  Future<void> initialize() async {
    if (_initialized) return;

    _ensureTimeZonesInitialized();

    if (!_isSupportedNotificationPlatform()) {
      _initialized = true;
      return;
    }

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // Request iOS/macOS permissions explicitly via [requestPermissions].
    const DarwinInitializationSettings darwinSettings =
        DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    try {
      await _plugin.initialize(initSettings);
      await _createAndroidChannels();
    } catch (_) {
      // Gracefully ignore MissingPluginException / unsupported test bindings.
    }

    _initialized = true;
  }

  /// Requests OS notification permissions (Android 13+ `POST_NOTIFICATIONS`
  /// and `SCHEDULE_EXACT_ALARM`, plus iOS/macOS alert, badge, and sound).
  ///
  /// Returns `true` if notifications are permitted; returns `false` cleanly on
  /// denied permissions or unsupported/test environments.
  Future<bool> requestPermissions() async {
    await initialize();

    if (!_isSupportedNotificationPlatform()) {
      return false;
    }

    try {
      final AndroidFlutterLocalNotificationsPlugin? androidPlugin =
          _plugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      if (androidPlugin != null) {
        final bool notificationsGranted =
            await androidPlugin.requestNotificationsPermission() ?? false;
        try {
          await androidPlugin.requestExactAlarmsPermission();
        } catch (_) {
          // Exact alarm prompt is optional; scheduling falls back to inexact.
        }
        return notificationsGranted;
      }

      final IOSFlutterLocalNotificationsPlugin? iosPlugin =
          _plugin.resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>();
      if (iosPlugin != null) {
        return await iosPlugin.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            false;
      }

      final MacOSFlutterLocalNotificationsPlugin? macPlugin =
          _plugin.resolvePlatformSpecificImplementation<
              MacOSFlutterLocalNotificationsPlugin>();
      if (macPlugin != null) {
        return await macPlugin.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            false;
      }
    } catch (_) {
      return false;
    }

    return false;
  }

  /// Pure deterministic wake-window reminder slot generator.
  ///
  /// Generates reminder [DateTime] slots starting at [wakeStartMinutes] (minutes
  /// after local midnight, e.g. `420` for `07:00`) and stepping by [intervalMins]
  /// (`45`, `60`, `90`, `120`, or any positive integer) up to [wakeEndMinutes]
  /// (e.g. `1320` for `22:00`).
  ///
  /// Returns only strictly future slots (`slot.isAfter(now)`) for today's active
  /// wake window. When today's wake-window slots are exhausted or [skipToday] is
  /// `true` (e.g. daily hydration goal reached 100%), automatically returns the
  /// next wake window starting tomorrow.
  static List<DateTime> computeWakeWindowSlots({
    required DateTime now,
    required int wakeStartMinutes,
    required int wakeEndMinutes,
    required int intervalMins,
    bool skipToday = false,
  }) {
    if (intervalMins <= 0) {
      return const <DateTime>[];
    }

    final int startMin = wakeStartMinutes.clamp(0, _minutesPerDay - 1);
    final int endMin = wakeEndMinutes.clamp(0, _minutesPerDay - 1);
    final bool wrapsMidnight = endMin < startMin;

    final DateTime todayBase = DateTime(now.year, now.month, now.day);
    final DateTime tomorrowBase = DateTime(now.year, now.month, now.day + 1);

    if (!wrapsMidnight) {
      if (!skipToday) {
        final List<DateTime> todayFuture = _generateWindowSlots(
          baseDay: todayBase,
          startMin: startMin,
          endMin: endMin,
          intervalMins: intervalMins,
        ).where((DateTime slot) => slot.isAfter(now)).toList();

        if (todayFuture.isNotEmpty) {
          return todayFuture;
        }
      }

      return _generateWindowSlots(
        baseDay: tomorrowBase,
        startMin: startMin,
        endMin: endMin,
        intervalMins: intervalMins,
      ).where((DateTime slot) => slot.isAfter(now)).toList();
    }

    // Overnight wake window (e.g. 22:00 -> 06:00).
    final int nowMinutes = now.hour * 60 + now.minute;
    final DateTime yesterdayBase = DateTime(now.year, now.month, now.day - 1);

    if (!skipToday) {
      // Check if we are still inside the overnight window anchored yesterday.
      final List<DateTime> overnightActive = _generateWindowSlots(
        baseDay: yesterdayBase,
        startMin: startMin,
        endMin: endMin + _minutesPerDay,
        intervalMins: intervalMins,
      ).where((DateTime slot) => slot.isAfter(now)).toList();
      if (overnightActive.isNotEmpty) {
        return overnightActive;
      }

      // Otherwise return tonight's wake window starting today.
      final List<DateTime> tonightFuture = _generateWindowSlots(
        baseDay: todayBase,
        startMin: startMin,
        endMin: endMin + _minutesPerDay,
        intervalMins: intervalMins,
      ).where((DateTime slot) => slot.isAfter(now)).toList();
      if (tonightFuture.isNotEmpty) {
        return tonightFuture;
      }
    }

    // Hydration goal met or today's window done: advance to the next cycle.
    final DateTime nextCycleBase =
        nowMinutes <= endMin ? todayBase : tomorrowBase;
    return _generateWindowSlots(
      baseDay: nextCycleBase,
      startMin: startMin,
      endMin: endMin + _minutesPerDay,
      intervalMins: intervalMins,
    ).where((DateTime slot) => slot.isAfter(now)).toList();
  }

  /// Pure deterministic calculator returning the next strictly future local
  /// [DateTime] matching [weekday] (`DateTime.monday`..`DateTime.sunday`),
  /// [hour] (`0..23`), and [minute] (`0..59`).
  static DateTime computeNextWeekdayTime({
    required DateTime now,
    required int weekday,
    required int hour,
    required int minute,
  }) {
    final int safeWeekday = weekday.clamp(DateTime.monday, DateTime.sunday);
    final int safeHour = hour.clamp(0, 23);
    final int safeMinute = minute.clamp(0, 59);

    final int daysUntil = (safeWeekday - now.weekday) % 7;
    DateTime candidate = DateTime(
      now.year,
      now.month,
      now.day + daysUntil,
      safeHour,
      safeMinute,
    );

    if (!candidate.isAfter(now)) {
      candidate = DateTime(
        candidate.year,
        candidate.month,
        candidate.day + 7,
        safeHour,
        safeMinute,
      );
    }

    return candidate;
  }

  /// Cancels any previously scheduled hydration reminders (`1000..1099`) and
  /// schedules exact wake-window reminders according to current hydration progress.
  ///
  /// - If [enabled] is `false`, cancels existing hydration reminders and returns `0`.
  /// - If [currentWaterMl] has reached or exceeded [goalWaterMl], cancels all
  ///   remaining reminders for today and schedules only starting tomorrow's
  ///   wake window.
  /// - Uses [AndroidScheduleMode.exactAllowWhileIdle] when exact alarms are
  ///   permitted, falling back automatically to
  ///   [AndroidScheduleMode.inexactAllowWhileIdle] otherwise.
  ///
  /// Returns the number of notifications scheduled.
  Future<int> scheduleHydrationReminders({
    required bool enabled,
    required int currentWaterMl,
    required int goalWaterMl,
    required int intervalMins,
    required int wakeStartMinutes,
    required int wakeEndMinutes,
  }) async {
    await initialize();
    await _cancelHydrationNotifications();

    if (!enabled || intervalMins <= 0) {
      return 0;
    }

    final DateTime now = _nowProvider();
    final bool goalMetToday = goalWaterMl > 0 && currentWaterMl >= goalWaterMl;

    final List<({DateTime time, bool isTomorrow})> plannedSlots =
        <({DateTime time, bool isTomorrow})>[];

    if (goalMetToday) {
      final List<DateTime> tomorrowSlots = computeWakeWindowSlots(
        now: now,
        wakeStartMinutes: wakeStartMinutes,
        wakeEndMinutes: wakeEndMinutes,
        intervalMins: intervalMins,
        skipToday: true,
      );
      for (final DateTime slot in tomorrowSlots) {
        plannedSlots.add((time: slot, isTomorrow: true));
      }
    } else {
      final List<DateTime> activeSlots = computeWakeWindowSlots(
        now: now,
        wakeStartMinutes: wakeStartMinutes,
        wakeEndMinutes: wakeEndMinutes,
        intervalMins: intervalMins,
        skipToday: false,
      );
      final List<DateTime> nextWindowSlots = computeWakeWindowSlots(
        now: now,
        wakeStartMinutes: wakeStartMinutes,
        wakeEndMinutes: wakeEndMinutes,
        intervalMins: intervalMins,
        skipToday: true,
      );

      final bool activeIsToday = activeSlots.isNotEmpty &&
          (nextWindowSlots.isEmpty ||
              activeSlots.first.isBefore(nextWindowSlots.first));

      if (activeIsToday) {
        for (final DateTime slot in activeSlots) {
          plannedSlots.add((time: slot, isTomorrow: false));
        }
        for (final DateTime slot in nextWindowSlots) {
          plannedSlots.add((time: slot, isTomorrow: true));
        }
      } else {
        for (final DateTime slot in activeSlots) {
          plannedSlots.add((time: slot, isTomorrow: true));
        }
      }
    }

    if (plannedSlots.isEmpty || !_canInvokeSchedulingPlugin()) {
      return 0;
    }

    final AndroidScheduleMode preferredMode =
        await _resolveAndroidScheduleMode();
    final int safeGoalMl = goalWaterMl > 0 ? goalWaterMl : 2500;
    final int remainingMl = (safeGoalMl - currentWaterMl).clamp(0, safeGoalMl);
    final NotificationDetails details = _hydrationNotificationDetails();

    int scheduledCount = 0;
    final int limit = plannedSlots.length < _maxHydrationSlots
        ? plannedSlots.length
        : _maxHydrationSlots;

    for (int i = 0; i < limit; i++) {
      final ({DateTime time, bool isTomorrow}) entry = plannedSlots[i];
      final tz.TZDateTime scheduledTz = tz.TZDateTime.from(entry.time, tz.local);
      if (!scheduledTz.isAfter(tz.TZDateTime.now(tz.local))) {
        continue;
      }

      final String body = entry.isTomorrow
          ? 'Stay ahead of hydration — log a glass toward your $safeGoalMl ml daily goal.'
          : 'Drink a glass of water (~250 ml). $remainingMl ml left toward your $safeGoalMl ml goal.';

      final bool scheduled = await _zonedScheduleWithFallback(
        id: hydrationIdMin + i,
        title: 'Hydration Reminder',
        body: body,
        scheduledDate: scheduledTz,
        notificationDetails: details,
        preferredMode: preferredMode,
        payload: 'hydration_reminder',
      );

      if (!scheduled) {
        // Plugin unavailable or unimplemented on this runtime; abort loop cleanly.
        break;
      }
      scheduledCount++;
    }

    return scheduledCount;
  }

  /// Schedules or cancels the recurring weekly adaptive TDEE check-in reminder
  /// (ID `2001`) using [DateTimeComponents.dayOfWeekAndTime].
  Future<void> scheduleWeeklyCheckInReminder({
    required bool enabled,
    int weekday = DateTime.monday,
    int hour = 8,
    int minute = 0,
  }) async {
    await initialize();
    await _safeCancel(weeklyCheckInId);

    if (!enabled || !_canInvokeSchedulingPlugin()) {
      return;
    }

    final DateTime nextOccurrence = computeNextWeekdayTime(
      now: _nowProvider(),
      weekday: weekday,
      hour: hour,
      minute: minute,
    );
    final tz.TZDateTime scheduledTz =
        tz.TZDateTime.from(nextOccurrence, tz.local);
    final AndroidScheduleMode preferredMode =
        await _resolveAndroidScheduleMode();

    await _zonedScheduleWithFallback(
      id: weeklyCheckInId,
      title: 'Weekly Adaptive Check-In',
      body:
          'Your metabolic expenditure & macro target update is ready to review in NutroFactor.',
      scheduledDate: scheduledTz,
      notificationDetails: _checkInNotificationDetails(),
      preferredMode: preferredMode,
      payload: 'weekly_checkin',
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }

  /// Displays an immediate test notification on the hydration channel so users
  /// can verify notification permissions and sound/vibration from Settings.
  Future<void> showInstantHydrationTestNotification() async {
    await initialize();

    if (!_isSupportedNotificationPlatform()) {
      return;
    }

    try {
      await _plugin.show(
        hydrationTestId,
        'NutroFactor Hydration Test',
        'Hydration reminders are active and will alert you inside your wake window.',
        _hydrationNotificationDetails(),
        payload: 'hydration_test',
      );
    } catch (_) {
      // Ignore missing plugin bindings in desktop/test environments.
    }
  }

  /// Cancels all scheduled and active local notifications created by NutroFactor.
  Future<void> cancelAll() async {
    if (!_isSupportedNotificationPlatform()) {
      return;
    }
    try {
      await _plugin.cancelAll();
    } catch (_) {
      // Ignore missing plugin bindings in desktop/test environments.
    }
  }

  static List<DateTime> _generateWindowSlots({
    required DateTime baseDay,
    required int startMin,
    required int endMin,
    required int intervalMins,
  }) {
    final List<DateTime> slots = <DateTime>[];
    for (int m = startMin; m <= endMin; m += intervalMins) {
      final int dayOffset = m ~/ _minutesPerDay;
      final int minuteOfDay = m % _minutesPerDay;
      slots.add(
        DateTime(
          baseDay.year,
          baseDay.month,
          baseDay.day + dayOffset,
          minuteOfDay ~/ 60,
          minuteOfDay % 60,
        ),
      );
    }
    return slots;
  }

  void _ensureTimeZonesInitialized() {
    if (_timeZonesInitialized) return;
    try {
      tz_data.initializeTimeZones();
      _configureLocalTimeZone();
      _timeZonesInitialized = true;
    } catch (_) {
      // Leave fallback intact if timezone DB initialization ever fails.
    }
  }

  /// Resolves the device's local IANA [tz.Location] from system offset,
  /// seasonal DST offsets, and timezone name without requiring an extra native plugin.
  void _configureLocalTimeZone() {
    final DateTime now = _nowProvider();
    final Map<String, tz.Location> locations = tz.timeZoneDatabase.locations;

    // Direct match when the OS reports an IANA zone ID (e.g. 'America/New_York').
    final tz.Location? directMatch = locations[now.timeZoneName];
    if (directMatch != null) {
      tz.setLocalLocation(directMatch);
      return;
    }

    final int nowMs = now.millisecondsSinceEpoch;
    final int nowOffsetMs = now.timeZoneOffset.inMilliseconds;
    final DateTime jan = DateTime(now.year, 1, 1);
    final DateTime jul = DateTime(now.year, 7, 1);
    final int janMs = jan.millisecondsSinceEpoch;
    final int julMs = jul.millisecondsSinceEpoch;
    final int janOffsetMs = jan.timeZoneOffset.inMilliseconds;
    final int julOffsetMs = jul.timeZoneOffset.inMilliseconds;

    tz.Location? bestLocation;
    int bestScore = -1;

    for (final tz.Location location in locations.values) {
      final tz.TimeZone currentTz = location.timeZone(nowMs);
      if (currentTz.offset != nowOffsetMs) {
        continue;
      }

      int score = 1;
      if (location.timeZone(janMs).offset == janOffsetMs &&
          location.timeZone(julMs).offset == julOffsetMs) {
        score += 4;
      }
      if (currentTz.abbreviation == now.timeZoneName) {
        score += 3;
      }
      if (location.name.contains('/') && !location.name.startsWith('Etc/')) {
        score += 2;
      }

      if (score > bestScore) {
        bestScore = score;
        bestLocation = location;
      }
    }

    if (bestLocation != null) {
      tz.setLocalLocation(bestLocation);
    }
  }

  bool _isSupportedNotificationPlatform() {
    if (kIsWeb) return false;
    try {
      return Platform.isAndroid || Platform.isIOS || Platform.isMacOS;
    } catch (_) {
      return false;
    }
  }

  /// Checks whether the active target platform has a concrete plugin
  /// implementation capable of executing [FlutterLocalNotificationsPlugin.zonedSchedule].
  bool _canInvokeSchedulingPlugin() {
    if (!_isSupportedNotificationPlatform()) {
      return false;
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return _plugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>() !=
          null;
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return _plugin.resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>() !=
          null;
    }
    if (defaultTargetPlatform == TargetPlatform.macOS) {
      return _plugin.resolvePlatformSpecificImplementation<
              MacOSFlutterLocalNotificationsPlugin>() !=
          null;
    }
    return false;
  }

  Future<void> _createAndroidChannels() async {
    final AndroidFlutterLocalNotificationsPlugin? androidPlugin =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin == null) return;

    const AndroidNotificationChannel hydrationChannel =
        AndroidNotificationChannel(
      hydrationChannelId,
      hydrationChannelName,
      description: 'Wake-window hydration reminders scaled to your daily goal.',
      importance: Importance.high,
    );

    const AndroidNotificationChannel checkInChannel =
        AndroidNotificationChannel(
      checkInChannelId,
      checkInChannelName,
      description: 'Weekly adaptive TDEE expenditure and macro check-in alerts.',
      importance: Importance.defaultImportance,
    );

    await androidPlugin.createNotificationChannel(hydrationChannel);
    await androidPlugin.createNotificationChannel(checkInChannel);
  }

  Future<AndroidScheduleMode> _resolveAndroidScheduleMode() async {
    final AndroidFlutterLocalNotificationsPlugin? androidPlugin =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin == null) {
      return AndroidScheduleMode.exactAllowWhileIdle;
    }
    try {
      final bool canExact =
          await androidPlugin.canScheduleExactNotifications() ?? false;
      return canExact
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle;
    } catch (_) {
      return AndroidScheduleMode.inexactAllowWhileIdle;
    }
  }

  Future<bool> _zonedScheduleWithFallback({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails notificationDetails,
    required AndroidScheduleMode preferredMode,
    String? payload,
    DateTimeComponents? matchDateTimeComponents,
  }) async {
    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        scheduledDate,
        notificationDetails,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        androidScheduleMode: preferredMode,
        payload: payload,
        matchDateTimeComponents: matchDateTimeComponents,
      );
      return true;
    } on PlatformException {
      if (preferredMode == AndroidScheduleMode.exactAllowWhileIdle) {
        try {
          await _plugin.zonedSchedule(
            id,
            title,
            body,
            scheduledDate,
            notificationDetails,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            payload: payload,
            matchDateTimeComponents: matchDateTimeComponents,
          );
          return true;
        } catch (_) {
          return false;
        }
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<void> _cancelHydrationNotifications() async {
    if (!_isSupportedNotificationPlatform()) {
      return;
    }
    for (int id = hydrationIdMin; id <= hydrationIdMax; id++) {
      try {
        await _plugin.cancel(id);
      } on MissingPluginException {
        break;
      } on UnimplementedError {
        break;
      } catch (_) {
        break;
      }
    }
  }

  Future<void> _safeCancel(int id) async {
    if (!_isSupportedNotificationPlatform()) {
      return;
    }
    try {
      await _plugin.cancel(id);
    } catch (_) {
      // Ignore missing plugin bindings in desktop/test environments.
    }
  }

  NotificationDetails _hydrationNotificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        hydrationChannelId,
        hydrationChannelName,
        channelDescription:
            'Wake-window hydration reminders scaled to your daily goal.',
        importance: Importance.high,
        priority: Priority.high,
        category: AndroidNotificationCategory.reminder,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentSound: true,
        interruptionLevel: InterruptionLevel.timeSensitive,
      ),
      macOS: DarwinNotificationDetails(
        presentAlert: true,
        presentSound: true,
      ),
    );
  }

  NotificationDetails _checkInNotificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        checkInChannelId,
        checkInChannelName,
        channelDescription:
            'Weekly adaptive TDEE expenditure and macro check-in alerts.',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        category: AndroidNotificationCategory.reminder,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
      macOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
  }
}
