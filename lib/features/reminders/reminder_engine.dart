/// Reminders engine (spec §45, D-15 + T-48, AD-04, NT-01).
///
/// Pure scheduling logic (unit-tested with a fake clock and a fake
/// gateway) + a platform gateway abstraction. The real gateway
/// (flutter_local_notifications) lives in
/// `notification_gateway.dart`; tests never touch the platform.
///
/// Rules:
/// - Opt-in only: nothing is scheduled until the user creates a
///   reminder; notification permission is requested only when the
///   FIRST reminder is created (AD-04), never at app start.
/// - Clock times only — no prayer-time labels (D-09/T-31).
/// - Several rows per type; `days_mask` bit0=Mon .. bit6=Sun.
/// - Quiet hours (§45): skip, or defer to the quiet-hours end,
///   including overnight ranges (22:00–06:00) where a late-evening
///   reminder defers to the NEXT morning.
/// - Wall-clock scheduling: occurrences are built from local
///   calendar fields, so a time-zone change or DST transition
///   keeps the reminder at the same local clock time (NT-01
///   device check remains PENDING_HUMAN).
library;

import '../../core/database/app_database.dart';
import 'reminders.dart';

/// One concrete firing: a local wall-clock date-time.
class ReminderOccurrence {
  const ReminderOccurrence({
    required this.reminderId,
    required this.type,
    required this.weekday,
    required this.hour,
    required this.minute,
  });

  final int reminderId;
  final String type;

  /// Dart weekday of the (possibly deferred) firing: Mon=1..Sun=7.
  final int weekday;
  final int hour;
  final int minute;

  String get timeLocal =>
      '${hour.toString().padLeft(2, '0')}:'
      '${minute.toString().padLeft(2, '0')}';

  /// Stable platform notification id: one per reminder+weekday.
  int get notificationId => reminderId * 10 + weekday;

  @override
  bool operator ==(Object other) =>
      other is ReminderOccurrence &&
      other.reminderId == reminderId &&
      other.type == type &&
      other.weekday == weekday &&
      other.hour == hour &&
      other.minute == minute;

  @override
  int get hashCode => Object.hash(reminderId, type, weekday, hour, minute);

  @override
  String toString() =>
      'ReminderOccurrence($type #$reminderId weekday=$weekday $timeLocal)';
}

/// Effective firing for one reminder on one weekday, after quiet
/// hours. Returns null when the reminder is skipped that day.
({int weekday, String time})? effectiveFiring({
  required int weekday, // Mon=1..Sun=7, the reminder's own day
  required String timeLocal,
  required String? quietStart,
  required String? quietEnd,
  required String quietAction,
}) {
  if (!isQuietTime(quietStart, quietEnd, timeLocal)) {
    return (weekday: weekday, time: timeLocal);
  }
  if (quietAction != 'defer' ||
      quietEnd == null ||
      quietStart == null ||
      !isValidClockTime(quietStart) ||
      !isValidClockTime(quietEnd) ||
      !isValidClockTime(timeLocal)) {
    return null; // skip (default, §45)
  }
  // Defer to the quiet-hours end. Overnight range (start > end):
  // a time at/after the start belongs to the evening side and
  // defers to the NEXT day's end; a time before the end is on the
  // morning side and defers to the same day's end. A same-day
  // range always defers within the same day.
  final overnight = _minutesOf(quietStart) > _minutesOf(quietEnd);
  final eveningSide =
      overnight && _minutesOf(timeLocal) >= _minutesOf(quietStart);
  return (weekday: eveningSide ? weekday % 7 + 1 : weekday, time: quietEnd);
}

int _minutesOf(String hhmm) {
  final parts = hhmm.split(':');
  return int.parse(parts[0]) * 60 + int.parse(parts[1]);
}

/// All weekly firings for the enabled reminders, quiet-hours
/// applied, de-duplicated (a deferred firing can land on the same
/// weekday/time as another row of the same reminder).
List<ReminderOccurrence> weeklyOccurrences({
  required List<Reminder> reminders,
  required String? quietStart,
  required String? quietEnd,
  required String quietAction,
}) {
  final out = <ReminderOccurrence>{};
  for (final reminder in reminders) {
    if (!reminder.enabled) continue;
    // Corrupt rows (Cycle 2) are skipped, never crash scheduling
    // and never fire at a nonsense time.
    if (!isValidClockTime(reminder.timeLocal)) continue;
    if (reminder.daysMask & 127 == 0) continue;
    for (var bit = 0; bit < 7; bit++) {
      if (reminder.daysMask & (1 << bit) == 0) continue;
      final weekday = bit + 1; // bit0=Mon .. bit6=Sun (D-15)
      final firing = effectiveFiring(
        weekday: weekday,
        timeLocal: reminder.timeLocal,
        quietStart: quietStart,
        quietEnd: quietEnd,
        quietAction: quietAction,
      );
      if (firing == null) continue;
      final parts = firing.time.split(':');
      out.add(
        ReminderOccurrence(
          reminderId: reminder.id,
          type: reminder.type,
          weekday: firing.weekday,
          hour: int.parse(parts[0]),
          minute: int.parse(parts[1]),
        ),
      );
    }
  }
  return out.toList()..sort((a, b) {
    final byDay = a.weekday.compareTo(b.weekday);
    if (byDay != 0) return byDay;
    final byTime = a.timeLocal.compareTo(b.timeLocal);
    if (byTime != 0) return byTime;
    return a.reminderId.compareTo(b.reminderId);
  });
}

/// Next local date-time strictly after [now] at which [occurrence]
/// fires. Built from calendar fields (wall clock), so DST and
/// time-zone changes keep the same local time. A wall time inside
/// a DST spring-forward gap resolves to the first valid instant
/// after the gap (the platform DateTime constructor shifts it);
/// we then re-anchor to the requested minute when possible.
DateTime nextOccurrence(ReminderOccurrence occurrence, DateTime now) {
  for (var addDays = 0; addDays < 8; addDays++) {
    final day = DateTime(now.year, now.month, now.day + addDays);
    if (day.weekday != occurrence.weekday) continue;
    var candidate = DateTime(
      day.year,
      day.month,
      day.day,
      occurrence.hour,
      occurrence.minute,
    );
    // DST spring-forward gap (Cycle 1): the constructor shifts a
    // nonexistent wall time forward past the gap (02:30 -> 03:30).
    // Re-anchor to the first valid instant (03:00) by walking back
    // minute by minute while the wall time stays >= requested.
    if (candidate.hour != occurrence.hour ||
        candidate.minute != occurrence.minute) {
      final requested = occurrence.hour * 60 + occurrence.minute;
      for (var i = 0; i < 180; i++) {
        final prev = candidate.subtract(const Duration(minutes: 1));
        if (prev.day != candidate.day ||
            prev.hour * 60 + prev.minute < requested) {
          break;
        }
        candidate = prev;
      }
    }
    if (candidate.isAfter(now)) return candidate;
  }
  // Unreachable: a weekday repeats within 7 days.
  throw StateError('no occurrence within 8 days for $occurrence');
}

/// Platform notifications behind an interface so scheduling logic
/// is testable without a device (NT-01 stays a DEVICE check).
abstract interface class NotificationsGateway {
  /// Ask the OS for notification permission. Called ONLY when the
  /// first reminder is created (AD-04).
  Future<bool> requestPermission();

  /// Replace all scheduled reminder notifications with [occurrences]
  /// (weekly, wall-clock). Implementations must not request
  /// permission here.
  Future<void> scheduleWeekly(List<ReminderOccurrence> occurrences);

  /// Cancel every scheduled reminder notification (clear-data,
  /// PR-06; also when the last reminder is deleted/disabled the
  /// service re-syncs to an empty schedule).
  Future<void> cancelAll();
}

/// Gentle, never guilt-based reminder copy (§45), both languages.
({String title, String body}) reminderCopy(
  String type, {
  required bool english,
}) {
  if (english) {
    return switch (type) {
      'adhkar_morning' => (
        title: 'Morning adhkar',
        body: 'A calm moment for your morning adhkar, at your pace.',
      ),
      'adhkar_evening' => (
        title: 'Evening adhkar',
        body: 'A calm moment for your evening adhkar, at your pace.',
      ),
      'adhkar_after_prayer' => (
        title: 'After-prayer adhkar',
        body: 'Your after-prayer adhkar are ready when you are.',
      ),
      'revision_daily' => (
        title: "Today's revision",
        body: 'Short reviews at the right time keep what you memorized.',
      ),
      _ => (
        title: "Today's wird",
        body: 'One page brings you closer, at your pace, no pressure.',
      ),
    };
  }
  return switch (type) {
    'adhkar_morning' => (
      title: 'أذكار الصباح',
      body: 'لحظة هادئة لأذكار الصباح، على وتيرتك.',
    ),
    'adhkar_evening' => (
      title: 'أذكار المساء',
      body: 'لحظة هادئة لأذكار المساء، على وتيرتك.',
    ),
    'adhkar_after_prayer' => (
      title: 'أذكار بعد الصلاة',
      body: 'أذكارك بعد الصلاة جاهزة وقت ما تحب.',
    ),
    'revision_daily' => (
      title: 'مراجعة الحفظ اليومية',
      body: 'مراجعات قصيرة في وقتها تثبّت ما حفظت.',
    ),
    _ => (
      title: 'ورد اليوم',
      body: 'صفحة واحدة تقرّبك، على وتيرتك ومن غير ضغط.',
    ),
  };
}

/// Coordinates repository + gateway. Permission is requested
/// exactly once in the app's life: when the first reminder is
/// created and permission has never been requested before
/// (tracked in settings so a denied permission is not re-asked on
/// every creation; the user can still enable it in OS settings).
class ReminderService {
  ReminderService({
    required this.db,
    required this.gateway,
    required this.readSetting,
    required this.writeSetting,
    required this.quietHours,
    this.english = false,
  });

  final AppDatabase db;
  final NotificationsGateway gateway;
  final Future<String?> Function(String key) readSetting;
  final Future<void> Function(String key, String value) writeSetting;

  /// Current quiet-hours settings (start, end, action).
  final ({String? start, String? end, String action}) Function() quietHours;
  final bool english;

  RemindersRepository get _repo => RemindersRepository(db);

  Future<List<ReminderOccurrence>>? _syncInFlight;
  bool _syncAgain = false;

  static const permissionRequestedKey = 'notification_permission_requested';

  /// Create a reminder; on the FIRST creation ever, request the
  /// OS notification permission (AD-04). Returns whether
  /// permission was granted when it was requested, else null.
  Future<bool?> createReminder({
    required String type,
    required String timeLocal,
    int daysMask = 127,
  }) async {
    final existing = await _repo.all();
    final alreadyRequested =
        await readSetting(permissionRequestedKey) == 'true';
    await _repo.create(type: type, timeLocal: timeLocal, daysMask: daysMask);
    bool? granted;
    if (existing.isEmpty && !alreadyRequested) {
      granted = await gateway.requestPermission();
      await writeSetting(permissionRequestedKey, 'true');
    }
    await syncSchedule();
    return granted;
  }

  Future<void> setEnabled(int id, bool enabled) async {
    await _repo.setEnabled(id, enabled);
    await syncSchedule();
  }

  Future<void> deleteReminder(int id) async {
    await _repo.delete(id);
    await syncSchedule();
  }

  /// Rebuild the platform schedule from current rows + quiet
  /// hours. Called after every change and on app start (so a
  /// time-zone change is picked up at the next launch, NT-01);
  /// never requests permission.
  Future<List<ReminderOccurrence>> syncSchedule() {
    // Coalesce concurrent syncs (Cycle 2): resume-resync racing a
    // settings change must not interleave cancel/schedule on the
    // platform gateway. A change during a sync re-runs it once.
    final inFlight = _syncInFlight;
    if (inFlight != null) {
      _syncAgain = true;
      return inFlight;
    }
    final future = _syncLoop();
    _syncInFlight = future;
    return future.whenComplete(() => _syncInFlight = null);
  }

  Future<List<ReminderOccurrence>> _syncLoop() async {
    var occurrences = await _syncOnce();
    while (_syncAgain) {
      _syncAgain = false;
      occurrences = await _syncOnce();
    }
    return occurrences;
  }

  Future<List<ReminderOccurrence>> _syncOnce() async {
    final reminders = await _repo.all();
    final quiet = quietHours();
    final occurrences = weeklyOccurrences(
      reminders: reminders,
      quietStart: quiet.start,
      quietEnd: quiet.end,
      quietAction: quiet.action,
    );
    if (occurrences.isEmpty) {
      await gateway.cancelAll();
    } else {
      await gateway.scheduleWeekly(occurrences);
    }
    return occurrences;
  }

  /// Clear-data (PR-06): cancel notifications; rows/settings are
  /// cleared by the clear-data service.
  Future<void> cancelAllNotifications() => gateway.cancelAll();
}
