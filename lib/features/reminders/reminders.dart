/// Reminders storage (spec §45, D-15 + T-48 `wird_daily`, DS-01
/// T-31): clock-time reminders per type — no prayer-time labels,
/// prayer times are deferred (D-09). This pass stores settings and
/// rows honestly; the scheduling engine + notification permission
/// request (only when the first reminder is created, AD-04) land in
/// Phase 6, and the UI says so instead of pretending to fire.
library;

import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';

/// D-15 types plus T-48 `wird_daily`. Several rows per type allowed.
const reminderTypes = <String, String>{
  'wird_daily': 'تذكير الورد اليومي',
  'adhkar_morning': 'أذكار الصباح',
  'adhkar_evening': 'أذكار المساء',
  'adhkar_after_prayer': 'أذكار بعد الصلاة',
  'revision_daily': 'مراجعة الحفظ اليومية',
};

const reminderTypesEn = <String, String>{
  'wird_daily': 'Daily wird reminder',
  'adhkar_morning': 'Morning adhkar',
  'adhkar_evening': 'Evening adhkar',
  'adhkar_after_prayer': 'After-prayer adhkar',
  'revision_daily': 'Daily memorization revision',
};

String reminderTypeLabel(String type, {required bool english}) =>
    (english ? reminderTypesEn : reminderTypes)[type] ?? type;

/// Weekday names for the days selector (bit0=Mon .. bit6=Sun).
const weekdayNamesAr = [
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];
const weekdayNamesEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String daysMaskLabel(int mask, {required bool english}) {
  mask &= 127; // corrupt high bits never render phantom days
  if (mask == 127) return english ? 'Every day' : 'كل يوم';
  final names = english ? weekdayNamesEn : weekdayNamesAr;
  return [
    for (var bit = 0; bit < 7; bit++)
      if (mask & (1 << bit) != 0) names[bit],
  ].join(english ? ', ' : '، ');
}

bool isValidClockTime(String value) {
  final match = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').firstMatch(value);
  return match != null;
}

int _minutes(String hhmm) {
  final parts = hhmm.split(':');
  return int.parse(parts[0]) * 60 + int.parse(parts[1]);
}

/// §45 quiet hours: overnight ranges (22:00–06:00) supported.
/// Returns true when [time] ('HH:MM') falls inside [start, end).
bool isQuietTime(String? start, String? end, String time) {
  // Corrupt stored values (Cycle 2) mean "no quiet hours", never a
  // crash in the scheduling path.
  if (start == null ||
      end == null ||
      start == end ||
      !isValidClockTime(start) ||
      !isValidClockTime(end) ||
      !isValidClockTime(time)) {
    return false;
  }
  final s = _minutes(start);
  final e = _minutes(end);
  final t = _minutes(time);
  return s < e ? (t >= s && t < e) : (t >= s || t < e);
}

// NOTE (Cycle 1): the former `quietHoursDecision` helper was removed —
// it ignored the weekday shift for overnight deferral and no
// production code used it. `effectiveFiring` in reminder_engine.dart
// is the single quiet-hours rule.

class RemindersRepository {
  RemindersRepository(this.db);
  final AppDatabase db;

  Future<List<Reminder>> all() =>
      (db.select(db.reminders)..orderBy([
            (t) => OrderingTerm.asc(t.type),
            (t) => OrderingTerm.asc(t.timeLocal),
          ]))
          .get();

  /// Create a clock-time reminder. Phase 6 will request the
  /// notification permission exactly here, on first creation
  /// (AD-04) — never at app start.
  Future<int> create({
    required String type,
    required String timeLocal,
    int daysMask = 127, // every day (bit0=Mon .. bit6=Sun, D-15)
  }) async {
    if (!reminderTypes.containsKey(type)) {
      throw ArgumentError.value(type, 'type', 'unknown reminder type');
    }
    if (!isValidClockTime(timeLocal)) {
      throw ArgumentError.value(timeLocal, 'timeLocal', 'expected HH:MM');
    }
    if (daysMask < 1 || daysMask > 127) {
      throw ArgumentError.value(
        daysMask,
        'daysMask',
        'expected 1..127 (bit0=Mon .. bit6=Sun); 0 would never fire',
      );
    }
    return db
        .into(db.reminders)
        .insert(
          RemindersCompanion.insert(
            type: type,
            timeLocal: timeLocal,
            daysMask: daysMask,
          ),
        );
  }

  Future<void> setEnabled(int id, bool enabled) =>
      (db.update(db.reminders)..where((t) => t.id.equals(id))).write(
        RemindersCompanion(enabled: Value(enabled)),
      );

  Future<void> delete(int id) =>
      (db.delete(db.reminders)..where((t) => t.id.equals(id))).go();
}
