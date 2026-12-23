/// Real platform gateway: flutter_local_notifications 23.2.0
/// (BSD-3-Clause, pre-vetted in LICENSES.md Phase 0; compileSdk 37
/// requirement noted there — Android build remains BLD-01 in CI /
/// owner Windows, NT-01 is a DEVICE check PENDING_HUMAN).
///
/// - Initialization requests NO permission (Darwin request* flags
///   false); permission is asked only from [requestPermission],
///   which the service calls on first reminder creation (AD-04).
/// - Inexact scheduling (`inexactAllowWhileIdle`): gentle
///   reminders do not need SCHEDULE_EXACT_ALARM / USE_EXACT_ALARM,
///   so those permissions are never requested (§45, PR-01).
/// - Weekly wall-clock recurrence via `dayOfWeekAndTime` in the
///   device IANA zone (flutter_timezone), so DST/time-zone changes
///   keep the local clock time; the service also re-syncs on app
///   start.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'reminder_engine.dart';

class LocalNotificationsGateway implements NotificationsGateway {
  LocalNotificationsGateway({required this.english});

  final bool english;
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  /// Refresh the local zone (Cycle 2): the device may have crossed
  /// a time zone while the app was backgrounded, so this runs on
  /// every schedule, not only first init.
  Future<void> _refreshTimezone() async {
    tz_data.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      // Unknown zone name: fall back to the timezone package
      // default; scheduling still uses wall-clock fields and the
      // next re-sync retries. Never crash for this.
    }
  }

  Future<void> _ensureInitialized() async {
    await _refreshTimezone();
    if (_initialized) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
        macOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    _initialized = true;
  }

  @override
  Future<bool> requestPermission() async {
    await _ensureInitialized();
    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await android?.requestNotificationsPermission() ?? false;
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      return await ios?.requestPermissions(
            alert: true,
            badge: false,
            sound: true,
          ) ??
          false;
    }
    if (defaultTargetPlatform == TargetPlatform.macOS) {
      final macos = _plugin
          .resolvePlatformSpecificImplementation<
            MacOSFlutterLocalNotificationsPlugin
          >();
      return await macos?.requestPermissions(
            alert: true,
            badge: false,
            sound: true,
          ) ??
          false;
    }
    return false;
  }

  @override
  Future<void> scheduleWeekly(List<ReminderOccurrence> occurrences) async {
    await _ensureInitialized();
    await _plugin.cancelAllPendingNotifications();
    final now = DateTime.now();
    for (final occurrence in occurrences) {
      final copy = reminderCopy(occurrence.type, english: english);
      final next = nextOccurrence(occurrence, now);
      // Use nextOccurrence's fields, not the raw occurrence time:
      // they already re-anchor a DST-gap wall time (Cycle 1).
      final scheduled = tz.TZDateTime(
        tz.local,
        next.year,
        next.month,
        next.day,
        next.hour,
        next.minute,
      );
      await _plugin.zonedSchedule(
        id: occurrence.notificationId,
        title: copy.title,
        body: copy.body,
        scheduledDate: scheduled,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'reminders',
            english ? 'Reminders' : 'التذكيرات',
            channelDescription: english
                ? 'Gentle wird, adhkar and revision reminders you chose'
                : 'تذكيرات هادئة بالورد والأذكار والمراجعة اخترتها بنفسك',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
          iOS: const DarwinNotificationDetails(),
          macOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        payload: occurrence.type,
      );
    }
  }

  @override
  Future<void> cancelAll() async {
    await _ensureInitialized();
    await _plugin.cancelAll();
  }
}
