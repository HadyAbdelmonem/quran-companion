/// Wird/khatma persistence (§37, §39.2): reading_days is the source
/// for streak/wird/khatma math; reading_events is append-only
/// evidence pruned to 400 days; completed_pages and khatma_read_pages
/// are never pruned.
library;

import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';
import 'wird_logic.dart';

class WirdRepository {
  WirdRepository(this.db);
  final AppDatabase db;

  Future<ReadingDay?> day(String localDate) => (db.select(
    db.readingDays,
  )..where((t) => t.localDate.equals(localDate))).getSingleOrNull();

  Future<List<ReadingDay>> allDays() => (db.select(
    db.readingDays,
  )..orderBy([(t) => OrderingTerm.asc(t.localDate)])).get();

  /// Pages already credited on [localDate] (same page once per day).
  Future<Set<int>> creditedPagesOn(String localDate) async {
    final events = await (db.select(
      db.readingEvents,
    )..where((t) => t.localDate.equals(localDate))).get();
    return events.map((e) => e.pageNumber).toSet();
  }

  /// Record a dwell-credited page (§37.1): event + day totals +
  /// completed_pages + active khatma page, deduplicated per day.
  /// Returns true when this page newly counted today.
  Future<bool> recordCreditedPage({
    required int page,
    required String localDate,
    required WirdUnit unit,
    required int target,
    required Map<int, int> ayahsPerPage,
    int? ayahId,
  }) async {
    if (page < 1 || page > 604) {
      throw ArgumentError.value(page, 'page', 'outside 1..604');
    }
    if (target < 1) {
      throw ArgumentError.value(target, 'target', 'must be >= 1');
    }
    if (!isValidDateKey(localDate)) {
      throw ArgumentError.value(localDate, 'localDate', 'expected YYYY-MM-DD');
    }
    // Check-and-insert inside one transaction (Cycle 2): concurrent
    // credits of the same page must produce exactly one event.
    var newlyCredited = false;
    await db.transaction(() async {
      final already = await creditedPagesOn(localDate);
      if (already.contains(page)) return;
      newlyCredited = true;
      final credited = {...already, page};
      final progress = wirdProgress(
        unit: unit,
        target: target,
        creditedPages: credited,
        ayahsPerPage: ayahsPerPage,
      );
      await db
          .into(db.readingEvents)
          .insert(
            ReadingEventsCompanion.insert(
              ayahId: Value(ayahId),
              pageNumber: page,
              localDate: localDate,
              recordedAt: DateTime.now(),
            ),
          );
      final existing = await day(localDate);
      await db
          .into(db.readingDays)
          .insertOnConflictUpdate(
            ReadingDaysCompanion.insert(
              localDate: localDate,
              pagesRead: Value(credited.length),
              ayahsRead: Value(
                credited.fold(0, (s, p) => s + (ayahsPerPage[p] ?? 0)),
              ),
              secondsRead: Value(existing?.secondsRead ?? 0),
              wirdUnit: Value(unit.name),
              wirdTargetValue: Value(target),
              wirdCompleted: Value(progress.completed),
            ),
          );
      await db
          .into(db.completedPages)
          .insert(
            CompletedPagesCompanion.insert(
              pageNumber: Value(page),
              firstReadOn: localDate,
            ),
            mode: InsertMode.insertOrIgnore,
          );
      final plan = await activeKhatma();
      if (plan != null && plan.status == 'active') {
        await db
            .into(db.khatmaReadPages)
            .insert(
              KhatmaReadPagesCompanion.insert(
                khatmaId: plan.id,
                pageNumber: page,
                firstReadOn: localDate,
              ),
              mode: InsertMode.insertOrIgnore,
            );
        await _maybeCompleteKhatma(plan, localDate);
      }
    });
    return newlyCredited;
  }

  /// Honest seconds accumulation even when the page already counted.
  /// Transactional (Cycle 2: concurrent adds lose nothing) and
  /// capped per call at one day.
  Future<void> addSeconds(String localDate, int seconds) async {
    if (seconds <= 0 || !isValidDateKey(localDate)) return;
    final capped = seconds > 86400 ? 86400 : seconds;
    await db.transaction(() async {
      final existing = await day(localDate);
      if (existing == null) {
        await db
            .into(db.readingDays)
            .insert(
              ReadingDaysCompanion.insert(
                localDate: localDate,
                secondsRead: Value(capped),
              ),
            );
      } else {
        await (db.update(
          db.readingDays,
        )..where((t) => t.localDate.equals(localDate))).write(
          ReadingDaysCompanion(
            secondsRead: Value(existing.secondsRead + capped),
          ),
        );
      }
    });
  }

  /// Prune reading_events older than 400 days (§39.2). Safe only
  /// because reading_days/khatma_read_pages/completed_pages persist.
  Future<int> pruneOldEvents(String todayKey) async {
    final cutoff = addDaysToKey(todayKey, -400);
    return (db.delete(
      db.readingEvents,
    )..where((t) => t.localDate.isSmallerThanValue(cutoff))).go();
  }

  Future<({int current, int longest, int totalDays})> streak(
    String todayKey, {
    bool anyReadingCounts = false,
  }) async {
    final days = await allDays();
    final qualifying = days
        .where(
          (d) => anyReadingCounts
              ? (d.pagesRead > 0 || d.ayahsRead > 0)
              : d.wirdCompleted,
        )
        .map((d) => d.localDate);
    return streakMath(qualifying, todayKey);
  }

  Future<int> pagesReadSince(String fromKey) async {
    final days = await (db.select(
      db.readingDays,
    )..where((t) => t.localDate.isBiggerOrEqualValue(fromKey))).get();
    return days.fold<int>(0, (s, d) => s + d.pagesRead);
  }

  // ---- Khatma plans (§37.2) ----

  Future<KhatmaPlan?> activeKhatma() async {
    final rows =
        await (db.select(db.khatmaPlans)
              ..where((t) => t.status.isIn(['active', 'paused']))
              ..orderBy([(t) => OrderingTerm.desc(t.id)])
              ..limit(1))
            .get();
    return rows.isEmpty ? null : rows.first;
  }

  /// Start a plan (30/60/90 days or custom pages/day). Only one
  /// active/paused plan at a time; a previous one must finish first.
  Future<KhatmaPlan> startKhatma({
    required String todayKey,
    int startPage = 1,
    int? targetDays,
    double? pagesPerDay,
    String? targetDateKey,
    int totalPages = 604,
  }) async {
    final existing = await activeKhatma();
    if (existing != null) {
      throw StateError('a khatma plan is already ${existing.status}');
    }
    if (startPage < 1 || startPage > totalPages) {
      throw ArgumentError('startPage $startPage outside 1..$totalPages');
    }
    final planTotal = KhatmaMath.totalForStartPage(
      startPage,
      mushafPages: totalPages,
    );
    if (targetDays != null && targetDays < 1) {
      throw ArgumentError.value(targetDays, 'targetDays', 'must be >= 1');
    }
    if (targetDateKey != null && daysBetweenKeys(todayKey, targetDateKey) < 0) {
      throw ArgumentError.value(targetDateKey, 'targetDateKey', 'before today');
    }
    final ppd =
        pagesPerDay ??
        (targetDateKey != null
            ? KhatmaMath.pagesPerDayForTargetDate(
                todayKey: todayKey,
                targetDateKey: targetDateKey,
                totalPages: planTotal,
              )
            : KhatmaMath.pagesPerDayForDays(
                targetDays ?? 30,
                totalPages: planTotal,
              ));
    // NaN/Infinity must never be stored as a plan rate (Cycle 1).
    if (!ppd.isFinite || ppd <= 0) {
      throw ArgumentError('pagesPerDay must be positive and finite');
    }
    final id = await db
        .into(db.khatmaPlans)
        .insert(
          KhatmaPlansCompanion.insert(
            startedOn: todayKey,
            startPage: startPage,
            targetDays: Value(targetDays),
            pagesPerDay: ppd,
            status: 'active',
          ),
        );
    return (await (db.select(
      db.khatmaPlans,
    )..where((t) => t.id.equals(id))).getSingle());
  }

  /// Pause only an active plan (Cycle 1): pausing twice keeps the
  /// first pausedOn, and a completed plan is never resurrected.
  Future<void> pauseKhatma(int id, String todayKey) async {
    final plan = await (db.select(
      db.khatmaPlans,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (plan == null || plan.status != 'active') return;
    await (db.update(db.khatmaPlans)..where((t) => t.id.equals(id))).write(
      KhatmaPlansCompanion(
        status: const Value('paused'),
        pausedOn: Value(todayKey),
      ),
    );
  }

  /// Resume only a paused plan, from stored state (not a possibly
  /// stale [plan] snapshot); clock-backwards never reduces the
  /// paused total (Cycle 1).
  Future<void> resumeKhatma(KhatmaPlan plan, String todayKey) async {
    final current = await (db.select(
      db.khatmaPlans,
    )..where((t) => t.id.equals(plan.id))).getSingleOrNull();
    if (current == null || current.status != 'paused') return;
    final pausedDays = current.pausedOn == null
        ? current.pausedDaysTotal
        : current.pausedDaysTotal +
              daysBetweenKeys(current.pausedOn!, todayKey).clamp(0, 1 << 30);
    await (db.update(db.khatmaPlans)..where((t) => t.id.equals(plan.id))).write(
      KhatmaPlansCompanion(
        status: const Value('active'),
        pausedOn: const Value(null),
        pausedDaysTotal: Value(pausedDays),
      ),
    );
  }

  Future<int> khatmaReadPageCount(int khatmaId) async {
    final rows = await (db.select(
      db.khatmaReadPages,
    )..where((t) => t.khatmaId.equals(khatmaId))).get();
    return rows.length;
  }

  Future<Set<int>> khatmaReadPages(int khatmaId) async {
    final rows = await (db.select(
      db.khatmaReadPages,
    )..where((t) => t.khatmaId.equals(khatmaId))).get();
    return rows.map((r) => r.pageNumber).toSet();
  }

  /// §37.2 setting, default true: every distinct page advances the
  /// plan; false = only sequential progression from start_page.
  Future<bool> khatmaCountOutOfOrder() async {
    final row =
        await (db.select(db.settings)
              ..where((t) => t.key.equals('khatma_count_out_of_order')))
            .getSingleOrNull();
    return row?.value != 'false';
  }

  /// Plan progress from reading history under the out-of-order
  /// setting. Pages before start_page never advance the plan.
  Future<int> khatmaProgressCount(KhatmaPlan plan) async {
    final pages = (await khatmaReadPages(plan.id))
        .where((page) => page >= plan.startPage)
        .toSet();
    if (await khatmaCountOutOfOrder()) return pages.length;
    return sequentialKhatmaProgress(pages, plan.startPage);
  }

  /// Completed plans, newest first (khatma history, §37.2).
  Future<List<KhatmaPlan>> khatmaHistory() =>
      (db.select(db.khatmaPlans)
            ..where((t) => t.status.equals('completed'))
            ..orderBy([(t) => OrderingTerm.desc(t.id)]))
          .get();

  Future<KhatmaMath?> khatmaMath(
    String todayKey, {
    int totalPages = 604,
  }) async {
    final plan = await activeKhatma();
    if (plan == null) return null;
    return KhatmaMath(
      totalPages: KhatmaMath.totalForStartPage(
        plan.startPage,
        mushafPages: totalPages,
      ),
      startPage: plan.startPage,
      pagesPerDay: plan.pagesPerDay,
      readPages: await khatmaProgressCount(plan),
      activeDaysElapsed: khatmaActiveDays(
        startedOn: plan.startedOn,
        todayKey: todayKey,
        pausedDaysTotal: plan.pausedDaysTotal,
        pausedOn: plan.pausedOn,
      ),
    );
  }

  Future<void> _maybeCompleteKhatma(KhatmaPlan plan, String todayKey) async {
    final read = await khatmaProgressCount(plan);
    // Plan basis is 604 pages from start_page (D-01/§37.2);
    // completion records history and the UI offers a new plan.
    if (read >= KhatmaMath.totalForStartPage(plan.startPage)) {
      await (db.update(
        db.khatmaPlans,
      )..where((t) => t.id.equals(plan.id))).write(
        KhatmaPlansCompanion(
          status: const Value('completed'),
          completedOn: Value(todayKey),
        ),
      );
    }
  }
}
