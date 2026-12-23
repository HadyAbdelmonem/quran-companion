/// Memorization & revision (spec §10/§32/§37.3, Phase 5):
/// targets by surah / ayah range / page (resolved to ayah-id ranges
/// by the caller from content tables), status lifecycle, pause,
/// today's queue, manual + session-summary grading through the Rust
/// §32 scheduler over the bridge, overlap hint, progress overview
/// data, and §37.3 achievements. All progress stays local (§10).
///
/// Scheduling source of truth is Rust (`quran_core::schedule_review`)
/// reached through flutter_rust_bridge, initialized in `main()`
/// before the UI starts. [scheduleReviewDart] is a line-for-line
/// mirror used only when the native bridge is unavailable (unit
/// tests on the host, where no native library is loaded); a Dart
/// test asserts the mirror against the full §32 matrix and Rust
/// tests assert the same matrix, so the two cannot drift silently.
library;

import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';
import '../../rust_bridge/api/simple.dart' as bridge;
import '../wird/wird_logic.dart';

enum MemorizationStatus {
  newTarget('new', 'جديد', 'New'),
  inProgress('in_progress', 'جاري', 'In progress'),
  memorized('memorized', 'محفوظ', 'Memorized'),
  needsRevision('needs_revision', 'يحتاج مراجعة', 'Needs revision');

  const MemorizationStatus(this.id, this.labelAr, this.labelEn);
  final String id;
  final String labelAr;
  final String labelEn;

  String label({required bool english}) => english ? labelEn : labelAr;

  static MemorizationStatus fromId(String id) =>
      values.where((s) => s.id == id).firstOrNull ?? newTarget;
}

enum ReviewGrade {
  good('good', 'جيد', 'Good'),
  hesitant('hesitant', 'متردد', 'Hesitant'),
  forgot('forgot', 'نسيت', 'Forgot');

  const ReviewGrade(this.id, this.labelAr, this.labelEn);
  final String id;
  final String labelAr;
  final String labelEn;

  String label({required bool english}) => english ? labelEn : labelAr;

  /// Worst grade of a day wins (§32): forgot > hesitant > good.
  int get severity => switch (this) {
    good => 0,
    hesitant => 1,
    forgot => 2,
  };

  static ReviewGrade fromId(String id) =>
      values.where((g) => g.id == id).firstOrNull ?? good;
}

ReviewGrade worstGradeOf(Iterable<ReviewGrade> grades) =>
    grades.reduce((a, b) => a.severity >= b.severity ? a : b);

/// Status lifecycle after a graded review (Phase 5, documented):
/// the day's worst grade decides. `forgot` always lands in
/// needs-revision; `hesitant` moves new → in-progress and
/// memorized → needs-revision (it was shaky), otherwise keeps the
/// status; `good` moves new/needs-revision → in-progress and keeps
/// in-progress/memorized. Reaching "memorized" stays a manual mark
/// by the user (§10) — the app never claims it from grades alone.
/// Manual status changes are always allowed (user owns the label).
MemorizationStatus statusAfterGrade(
  MemorizationStatus current,
  ReviewGrade worstOfDay,
) => switch (worstOfDay) {
  ReviewGrade.forgot => MemorizationStatus.needsRevision,
  ReviewGrade.hesitant => switch (current) {
    MemorizationStatus.newTarget => MemorizationStatus.inProgress,
    MemorizationStatus.memorized => MemorizationStatus.needsRevision,
    _ => current,
  },
  ReviewGrade.good => switch (current) {
    MemorizationStatus.newTarget ||
    MemorizationStatus.needsRevision => MemorizationStatus.inProgress,
    _ => current,
  },
};

/// Local day number for §32 scheduling (days since epoch, UTC
/// date-only so DST never shifts a review date).
int dayNumberOfKey(String key) {
  final parts = key.split('-').map(int.parse).toList();
  return DateTime.utc(
    parts[0],
    parts[1],
    parts[2],
  ).difference(DateTime.utc(1970)).inDays;
}

String keyOfDayNumber(int dayNumber) =>
    localDateKey(DateTime.utc(1970).add(Duration(days: dayNumber)));

/// Display a stored local date key as day/month/year with
/// Arabic-Indic digits (owner date convention), e.g. ٢٣/١٢/٢٠٢٦.
String displayDateAr(String key, String Function(Object) digits) {
  final parts = key.split('-');
  if (parts.length != 3) return digits(key);
  return '${digits(parts[2])}/${digits(parts[1])}/${digits(parts[0])}';
}

const reviewIntervalsDays = [1, 3, 7, 14, 30, 60];

typedef ScheduleOutcome = ({int? newBox, int nextReviewDay, bool unchanged});

/// Dart mirror of Rust `schedule_review` (§32); see library doc.
ScheduleOutcome scheduleReviewDart({
  required int? boxAtStartOfDay,
  required int scheduledDay,
  required int today,
  required ReviewGrade grade,
  bool overrideEarly = false,
}) {
  final early = today < scheduledDay;
  if (boxAtStartOfDay == null) {
    // §32: early `good` changes nothing — also for a new target
    // (Cycle 1; Rust mirror identical).
    if (grade == ReviewGrade.good && early && !overrideEarly) {
      return (newBox: null, nextReviewDay: scheduledDay, unchanged: true);
    }
    return grade == ReviewGrade.good
        ? (newBox: 1, nextReviewDay: today + 3, unchanged: false)
        : (newBox: 0, nextReviewDay: today + 1, unchanged: false);
  }
  // A corrupt stored box must never crash scheduling (Cycle 1).
  final b = boxAtStartOfDay.clamp(0, 5);
  return switch (grade) {
    ReviewGrade.forgot => (
      newBox: 0,
      nextReviewDay: today + 1,
      unchanged: false,
    ),
    ReviewGrade.good =>
      early && !overrideEarly
          ? (newBox: b, nextReviewDay: scheduledDay, unchanged: true)
          : (
              newBox: (b + 1).clamp(0, 5),
              nextReviewDay: today + reviewIntervalsDays[(b + 1).clamp(0, 5)],
              unchanged: false,
            ),
    ReviewGrade.hesitant => (
      newBox: b,
      nextReviewDay: early
          ? (scheduledDay < today + reviewIntervalsDays[b]
                ? scheduledDay
                : today + reviewIntervalsDays[b])
          : today + reviewIntervalsDays[b],
      unchanged: false,
    ),
  };
}

/// Schedule via the Rust bridge (§32); mirror only when the bridge
/// is not initialized (host tests). [usedBridge] is reported through
/// [onBridgeUse] in tests that need to prove the path taken.
ScheduleOutcome scheduleReview({
  required int? boxAtStartOfDay,
  required int scheduledDay,
  required int today,
  required ReviewGrade grade,
  bool overrideEarly = false,
}) {
  try {
    final result = bridge.scheduleReview(
      boxAtStartOfDay: boxAtStartOfDay,
      scheduledDay: scheduledDay,
      today: today,
      grade: switch (grade) {
        ReviewGrade.good => bridge.BridgeGrade.good,
        ReviewGrade.hesitant => bridge.BridgeGrade.hesitant,
        ReviewGrade.forgot => bridge.BridgeGrade.forgot,
      },
      overrideEarly: overrideEarly,
    );
    return (
      newBox: result.newBox,
      nextReviewDay: result.nextReviewDay.toInt(),
      unchanged: result.unchanged,
    );
  } catch (_) {
    return scheduleReviewDart(
      boxAtStartOfDay: boxAtStartOfDay,
      scheduledDay: scheduledDay,
      today: today,
      grade: grade,
      overrideEarly: overrideEarly,
    );
  }
}

class MemorizationRepository {
  MemorizationRepository(this.db);
  final AppDatabase db;

  Future<List<MemorizationProgressData>> targets() =>
      (db.select(db.memorizationProgress)..orderBy([
            (t) => OrderingTerm.asc(t.startAyahId),
            (t) => OrderingTerm.asc(t.id),
          ]))
          .get();

  Future<MemorizationProgressData?> targetById(int id) => (db.select(
    db.memorizationProgress,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Exact-range target (MM-04 session linking), oldest first.
  Future<MemorizationProgressData?> targetForRange(
    int startAyahId,
    int endAyahId,
  ) async {
    final rows =
        await (db.select(db.memorizationProgress)
              ..where(
                (t) =>
                    t.startAyahId.equals(startAyahId) &
                    t.endAyahId.equals(endAyahId),
              )
              ..orderBy([(t) => OrderingTerm.asc(t.id)])
              ..limit(1))
            .get();
    return rows.isEmpty ? null : rows.first;
  }

  /// Overlapping targets are independent; the UI shows a
  /// non-blocking hint (§32).
  Future<List<MemorizationProgressData>> overlappingTargets({
    required int startAyahId,
    required int endAyahId,
    int? excludeId,
  }) async {
    final rows = await targets();
    return rows
        .where(
          (t) =>
              t.id != excludeId &&
              t.startAyahId <= endAyahId &&
              startAyahId <= t.endAyahId,
        )
        .toList();
  }

  /// Add a target over an ayah-id range (surah / range / page are
  /// resolved to ayah ids by the caller from content tables).
  /// A new target is due today.
  Future<int> addTarget({
    required int startAyahId,
    required int endAyahId,
    MemorizationStatus status = MemorizationStatus.newTarget,
    required String todayKey,
  }) async {
    if (startAyahId < 1 || endAyahId < startAyahId) {
      throw ArgumentError('invalid ayah range $startAyahId..$endAyahId');
    }
    return db
        .into(db.memorizationProgress)
        .insert(
          MemorizationProgressCompanion.insert(
            startAyahId: startAyahId,
            endAyahId: endAyahId,
            status: status.id,
            nextReviewAt: Value(todayKey),
          ),
        );
  }

  /// Edit a target's range/status (§33 screen 13). Schedule, box
  /// and history are kept; editing never reschedules silently.
  Future<void> editTarget({
    required int id,
    required int startAyahId,
    required int endAyahId,
    MemorizationStatus? status,
  }) async {
    if (startAyahId < 1 || endAyahId < startAyahId) {
      throw ArgumentError('invalid ayah range $startAyahId..$endAyahId');
    }
    await (db.update(
      db.memorizationProgress,
    )..where((t) => t.id.equals(id))).write(
      MemorizationProgressCompanion(
        startAyahId: Value(startAyahId),
        endAyahId: Value(endAyahId),
        status: status == null ? const Value.absent() : Value(status.id),
      ),
    );
  }

  Future<void> setStatus(int id, MemorizationStatus status) =>
      (db.update(db.memorizationProgress)..where((t) => t.id.equals(id))).write(
        MemorizationProgressCompanion(status: Value(status.id)),
      );

  /// Pause: the target leaves the daily queue; schedule/history
  /// are preserved. Resume: if the review date passed while
  /// paused it becomes due today (never a pile of overdue days).
  Future<void> setPaused(
    int id, {
    required bool paused,
    required String todayKey,
  }) async {
    final target = await targetById(id);
    if (target == null) return;
    var next = target.nextReviewAt;
    if (!paused && (next == null || next.compareTo(todayKey) < 0)) {
      next = todayKey;
    }
    await (db.update(
      db.memorizationProgress,
    )..where((t) => t.id.equals(id))).write(
      MemorizationProgressCompanion(
        paused: Value(paused),
        nextReviewAt: Value(next),
      ),
    );
  }

  Future<void> deleteTarget(int id) async {
    await db.transaction(() async {
      await (db.delete(
        db.memorizationReviews,
      )..where((t) => t.progressId.equals(id))).go();
      await (db.delete(
        db.memorizationProgress,
      )..where((t) => t.id.equals(id))).go();
    });
  }

  /// Today's queue (§32): due or overdue, oldest scheduled first,
  /// then Mushaf order, then id — fully deterministic. Paused
  /// targets are excluded. [limit] is the user's review-frequency
  /// setting (§10), default 20.
  Future<List<MemorizationProgressData>> dueQueue(
    String todayKey, {
    int limit = 20,
  }) async {
    final rows = await targets();
    final due =
        rows
            .where(
              (t) =>
                  !t.paused &&
                  (t.nextReviewAt == null ||
                      t.nextReviewAt!.compareTo(todayKey) <= 0),
            )
            .toList()
          ..sort((a, b) {
            final byDate = (a.nextReviewAt ?? '').compareTo(
              b.nextReviewAt ?? '',
            );
            if (byDate != 0) return byDate;
            final byStart = a.startAyahId.compareTo(b.startAyahId);
            return byStart != 0 ? byStart : a.id.compareTo(b.id);
          });
    return due.take(limit < 1 ? 1 : limit).toList();
  }

  /// Count of due (unpaused) targets, ignoring the queue limit —
  /// home/stats show the honest total.
  Future<int> dueCount(String todayKey) async =>
      (await dueQueue(todayKey, limit: 1 << 30)).length;

  /// Grade a review attempt (MM-03 manual, MM-04 session summary).
  /// Every attempt is kept in history; the day's worst grade,
  /// computed from the start-of-day box/schedule, decides the new
  /// schedule (§32). [method] is `manual` or `self_check`;
  /// [sessionId] links a recitation session when present.
  Future<MemorizationProgressData> grade({
    required int progressId,
    required ReviewGrade grade,
    required String todayKey,
    bool overrideEarly = false,
    String method = 'manual',
    int? sessionId,
    DateTime? now,
  }) async {
    final target = await targetById(progressId);
    if (target == null) {
      throw StateError('memorization target $progressId not found');
    }
    if (target.paused) {
      throw StateError('memorization target $progressId is paused');
    }
    final todaysReviews =
        await (db.select(db.memorizationReviews)
              ..where(
                (t) =>
                    t.progressId.equals(progressId) &
                    t.localDate.equals(todayKey),
              )
              ..orderBy([(t) => OrderingTerm.asc(t.id)]))
            .get();
    // Start-of-day state: the first review today recorded it.
    final boxAtStart = todaysReviews.isEmpty
        ? target.box
        : todaysReviews.first.boxBefore;
    final scheduledKey = todaysReviews.isEmpty
        ? (target.nextReviewAt ?? todayKey)
        : (todaysReviews.first.nextReviewBefore ?? todayKey);
    final worst = worstGradeOf([
      grade,
      for (final r in todaysReviews) ReviewGrade.fromId(r.grade),
    ]);
    final result = scheduleReview(
      boxAtStartOfDay: boxAtStart,
      scheduledDay: dayNumberOfKey(scheduledKey),
      today: dayNumberOfKey(todayKey),
      grade: worst,
      overrideEarly: overrideEarly,
    );
    final at = now ?? DateTime.now();
    await db.transaction(() async {
      await db
          .into(db.memorizationReviews)
          .insert(
            MemorizationReviewsCompanion.insert(
              progressId: progressId,
              reviewedAt: at,
              localDate: todayKey,
              grade: grade.id,
              method: method,
              boxBefore: Value(boxAtStart),
              nextReviewBefore: Value(scheduledKey),
              sessionId: Value(sessionId),
            ),
          );
      await (db.update(
        db.memorizationProgress,
      )..where((t) => t.id.equals(progressId))).write(
        MemorizationProgressCompanion(
          box: Value(result.newBox),
          nextReviewAt: Value(keyOfDayNumber(result.nextReviewDay)),
          lastReviewedAt: Value(at),
          reviewCount: Value(target.reviewCount + 1),
          status: Value(
            statusAfterGrade(
              MemorizationStatus.fromId(target.status),
              worst,
            ).id,
          ),
        ),
      );
    });
    return (await targetById(progressId))!;
  }

  /// Manual grade from today's queue (MM-03): no engine needed.
  Future<MemorizationProgressData> gradeManually({
    required int progressId,
    required ReviewGrade grade,
    required String todayKey,
    bool overrideEarly = false,
  }) => this.grade(
    progressId: progressId,
    grade: grade,
    todayKey: todayKey,
    overrideEarly: overrideEarly,
    method: 'manual',
  );

  Future<List<MemorizationReview>> reviewsFor(int progressId) =>
      (db.select(db.memorizationReviews)
            ..where((t) => t.progressId.equals(progressId))
            ..orderBy([(t) => OrderingTerm.asc(t.id)]))
          .get();

  /// Recent attempts across targets, newest first (progress
  /// screen history, §33 screen 15).
  Future<List<MemorizationReview>> recentReviews({int limit = 50}) =>
      (db.select(db.memorizationReviews)
            ..orderBy([(t) => OrderingTerm.desc(t.id)])
            ..limit(limit))
          .get();

  /// Progress overview (§10/§33 screen 15): counts by status,
  /// memorized count, distinct review days, total attempts.
  Future<
    ({
      Map<MemorizationStatus, int> byStatus,
      int memorized,
      int reviewDays,
      int attempts,
    })
  >
  progressOverview() async {
    final rows = await targets();
    final byStatus = <MemorizationStatus, int>{
      for (final s in MemorizationStatus.values) s: 0,
    };
    for (final t in rows) {
      final s = MemorizationStatus.fromId(t.status);
      byStatus[s] = byStatus[s]! + 1;
    }
    final reviews = await db.select(db.memorizationReviews).get();
    return (
      byStatus: byStatus,
      memorized: byStatus[MemorizationStatus.memorized]!,
      reviewDays: reviews.map((r) => r.localDate).toSet().length,
      attempts: reviews.length,
    );
  }
}

/// §37.3 achievements: finite, documented, pure rules over reading
/// history. 100 bookmarks is NOT an achievement.
class AchievementDef {
  const AchievementDef(
    this.id,
    this.titleAr,
    this.ruleAr,
    this.titleEn,
    this.ruleEn,
  );
  final String id;
  final String titleAr;
  final String ruleAr;
  final String titleEn;
  final String ruleEn;

  String title({required bool english}) => english ? titleEn : titleAr;
  String rule({required bool english}) => english ? ruleEn : ruleAr;
}

const achievementDefs = <AchievementDef>[
  AchievementDef(
    'first_wird',
    'أول ورد',
    'أتمم ورد يوم واحد',
    'First wird',
    'Complete one day of wird',
  ),
  AchievementDef(
    'reading_days_7',
    'سبعة أيام قراءة',
    'اقرأ في ٧ أيام مختلفة',
    'Seven reading days',
    'Read on 7 different days',
  ),
  AchievementDef(
    'reading_days_30',
    'ثلاثون يوم قراءة',
    'اقرأ في ٣٠ يومًا مختلفًا',
    'Thirty reading days',
    'Read on 30 different days',
  ),
  AchievementDef(
    'reading_days_100',
    'مئة يوم قراءة',
    'اقرأ في ١٠٠ يوم مختلف',
    'One hundred reading days',
    'Read on 100 different days',
  ),
  AchievementDef(
    'first_juz',
    'أول جزء كامل',
    'أكمل صفحات جزء كامل',
    'First complete juz',
    'Complete every page of one juz',
  ),
  AchievementDef(
    'first_khatma',
    'أول ختمة',
    'أكمل خطة ختمة واحدة',
    'First khatma',
    'Complete one khatma plan',
  ),
];

/// Which achievements the history earns, exactly at thresholds
/// (WI-04). [firstJuzComplete] comes from content page mapping
/// (completed_pages vs a juz's pages); without content it stays
/// false — locked, never guessed.
Set<String> earnedAchievements({
  required int wirdCompletedDays,
  required int totalReadingDays,
  required bool firstJuzComplete,
  required bool khatmaCompleted,
}) => {
  if (wirdCompletedDays >= 1) 'first_wird',
  if (totalReadingDays >= 7) 'reading_days_7',
  if (totalReadingDays >= 30) 'reading_days_30',
  if (totalReadingDays >= 100) 'reading_days_100',
  if (firstJuzComplete) 'first_juz',
  if (khatmaCompleted) 'first_khatma',
};

/// True when every page of at least one juz is in [completedPages].
/// [juzPages] maps juz number → its page set, from content tables.
bool anyJuzComplete(Set<int> completedPages, Map<int, Set<int>> juzPages) =>
    juzPages.values.any(
      (pages) => pages.isNotEmpty && completedPages.containsAll(pages),
    );

/// Persist newly earned achievements exactly once (WI-04):
/// insert-or-ignore keeps the first unlock time forever.
Future<Set<String>> syncAchievements(
  AppDatabase db, {
  required int wirdCompletedDays,
  required int totalReadingDays,
  required bool firstJuzComplete,
  required bool khatmaCompleted,
  DateTime? now,
}) async {
  final earned = earnedAchievements(
    wirdCompletedDays: wirdCompletedDays,
    totalReadingDays: totalReadingDays,
    firstJuzComplete: firstJuzComplete,
    khatmaCompleted: khatmaCompleted,
  );
  for (final id in earned) {
    await db
        .into(db.achievements)
        .insert(
          AchievementsCompanion.insert(
            id: id,
            unlockedAt: now ?? DateTime.now(),
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }
  final rows = await db.select(db.achievements).get();
  return rows.map((r) => r.id).toSet();
}
