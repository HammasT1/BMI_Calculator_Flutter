import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// The user's weekly weigh-in reminder.
class ReminderSettings {
  final bool enabled;

  /// 1 = Monday ... 7 = Sunday (same as [DateTime.weekday]).
  final int weekday;
  final int hour;
  final int minute;

  const ReminderSettings({
    this.enabled = false,
    this.weekday = DateTime.monday,
    this.hour = 8,
    this.minute = 0,
  });

  ReminderSettings copyWith({
    bool? enabled,
    int? weekday,
    int? hour,
    int? minute,
  }) => ReminderSettings(
    enabled: enabled ?? this.enabled,
    weekday: weekday ?? this.weekday,
    hour: hour ?? this.hour,
    minute: minute ?? this.minute,
  );

  /// The next time this reminder fires after [now].
  DateTime nextAfter(DateTime now) {
    // Build from calendar parts (not Duration) so daylight-saving changes don't shift the hour.
    final days = (weekday - now.weekday) % 7;
    final next = DateTime(now.year, now.month, now.day + days, hour, minute);
    if (next.isAfter(now)) return next;
    return DateTime(now.year, now.month, now.day + days + 7, hour, minute);
  }
}

/// Saves reminder settings on the device.
class ReminderStorage {
  static const _enabled = 'reminder_enabled';
  static const _weekday = 'reminder_weekday';
  static const _hour = 'reminder_hour';
  static const _minute = 'reminder_minute';

  static Future<ReminderSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    const d = ReminderSettings();
    return ReminderSettings(
      enabled: prefs.getBool(_enabled) ?? d.enabled,
      weekday: prefs.getInt(_weekday) ?? d.weekday,
      hour: prefs.getInt(_hour) ?? d.hour,
      minute: prefs.getInt(_minute) ?? d.minute,
    );
  }

  static Future<void> save(ReminderSettings s) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabled, s.enabled);
    await prefs.setInt(_weekday, s.weekday);
    await prefs.setInt(_hour, s.hour);
    await prefs.setInt(_minute, s.minute);
  }
}

/// Schedules the reminder notification. Swappable so tests can use a fake.
abstract class ReminderScheduler {
  /// Whether this platform can schedule reminders.
  bool get isSupported;

  /// Asks for notification permission. Returns true if allowed.
  Future<bool> requestPermission();

  Future<void> schedule(ReminderSettings settings);

  Future<void> cancel();
}

ReminderScheduler reminderScheduler = NotificationReminderScheduler();

class NotificationReminderScheduler implements ReminderScheduler {
  static const _notificationId = 1;

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  @override
  bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  Future<void> _init() async {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    try {
      final local = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(local.identifier));
    } catch (_) {
      // Unknown time zone name: fall back to the library default (UTC).
    }
    const darwin = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: darwin,
        macOS: darwin,
      ),
    );
    _initialized = true;
  }

  @override
  Future<bool> requestPermission() async {
    await _init();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) {
      return await ios.requestPermissions(alert: true, sound: true) ?? false;
    }
    final macos = _plugin
        .resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin
        >();
    if (macos != null) {
      return await macos.requestPermissions(alert: true, sound: true) ?? false;
    }
    return false;
  }

  @override
  Future<void> schedule(ReminderSettings settings) async {
    await _init();
    await _plugin.cancel(id: _notificationId);
    final next = settings.nextAfter(DateTime.now());
    await _plugin.zonedSchedule(
      id: _notificationId,
      title: 'Time to weigh in ⚖️',
      body: 'Check your BMI and keep your goal on track.',
      scheduledDate: tz.TZDateTime(
        tz.local,
        next.year,
        next.month,
        next.day,
        next.hour,
        next.minute,
      ),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'weigh_in_reminder',
          'Weigh-in reminders',
          channelDescription: 'Weekly reminder to check your BMI',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
        macOS: DarwinNotificationDetails(),
      ),
      // Inexact is fine for a weekly reminder and needs no extra permission.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }

  @override
  Future<void> cancel() async {
    await _init();
    await _plugin.cancel(id: _notificationId);
  }
}
