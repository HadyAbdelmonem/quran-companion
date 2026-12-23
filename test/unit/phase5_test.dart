// Phase 5 tests: MM-01..MM-04, WI-03/WI-04, §37.2/§37.3,
// persistence/restart, clear-data, schema v3 migration.
// Synthetic labelled fixtures only — no Qur'an text anywhere.
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_companion/core/database/app_database.dart';
import 'package:quran_companion/core/database/recitation_database.dart';
import 'package:quran_companion/core/localization/arabic_numbers.dart';
import 'package:quran_companion/features/audio/audio_catalog.dart';
import 'package:quran_companion/features/audio/playlist.dart';
import 'package:quran_companion/features/content/content_repository.dart';
import 'package:quran_companion/features/memorization/memorization.dart';
import 'package:quran_companion/features/recitation/model_adapter.dart';
import 'package:quran_companion/features/recitation/recitation_controller.dart';
import 'package:quran_companion/features/recitation/recitation_models.dart';
import 'package:quran_companion/features/recitation/recitation_repository.dart';
import 'package:quran_companion/features/recitation/recorder.dart';
import 'package:quran_companion/features/wird/wird_logic.dart';
import 'package:quran_companion/features/wird/wird_repository.dart';

import '../fixtures/synthetic_content.dart';

class _FakeRecorder implements SessionRecorder {
  String? path;
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<void> start(String p) async {
    path = p;
    await File(p).writeAsBytes([1, 2, 3]);
  }

  @override
  Future<String?> stop() async => path;
  @override
  Future<void> dispose() async {}
}

class _FakePlayer implements ReplayPlayer {
  @override
  bool get isPlaying => false;
  @override
  Stream<bool> get playingStream => const Stream.empty();
  @override
  Future<void> play(File file, {Duration? from, Duration? until}) async {}
  @override
  Future<void> stop() async {}
  @override
  Future<void> dispose() async {}
}

void main() {
  group('[MM-01] §32 scheduling matrix (Dart mirror == Rust table)', () {
    test('all boxes x grades, due/overdue/early/override', () {
      for (var b = 0; b <= 5; b++) {
        final nb = (b + 1).clamp(0, 5);
        final good = scheduleReviewDart(
          boxAtStartOfDay: b,
          scheduledDay: 100,
          today: 100,
          grade: ReviewGrade.good,
        );
        expect(good.newBox, nb);
        expect(good.nextReviewDay, 100 + reviewIntervalsDays[nb]);
        final hes = scheduleReviewDart(
          boxAtStartOfDay: b,
          scheduledDay: 100,
          today: 100,
          grade: ReviewGrade.hesitant,
        );
        expect(
          (hes.newBox, hes.nextReviewDay),
          (b, 100 + reviewIntervalsDays[b]),
        );
        final forgot = scheduleReviewDart(
          boxAtStartOfDay: b,
          scheduledDay: 100,
          today: 100,
          grade: ReviewGrade.forgot,
        );
        expect((forgot.newBox, forgot.nextReviewDay), (0, 101));
        // Overdue: intervals count from today.
        expect(
          scheduleReviewDart(
            boxAtStartOfDay: b,
            scheduledDay: 90,
            today: 100,
            grade: ReviewGrade.good,
          ).nextReviewDay,
          good.nextReviewDay,
        );
        // Early good: unchanged without override, advances with it.
        final earlyGood = scheduleReviewDart(
          boxAtStartOfDay: b,
          scheduledDay: 110,
          today: 100,
          grade: ReviewGrade.good,
        );
        expect(earlyGood.unchanged, isTrue);
        expect((earlyGood.newBox, earlyGood.nextReviewDay), (b, 110));
        expect(
          scheduleReviewDart(
            boxAtStartOfDay: b,
            scheduledDay: 110,
            today: 100,
            grade: ReviewGrade.good,
            overrideEarly: true,
          ).nextReviewDay,
          good.nextReviewDay,
        );
        // Early hesitant never moves the date later.
        expect(
          scheduleReviewDart(
            boxAtStartOfDay: b,
            scheduledDay: 110,
            today: 100,
            grade: ReviewGrade.hesitant,
          ).nextReviewDay,
          110 < 100 + reviewIntervalsDays[b]
              ? 110
              : 100 + reviewIntervalsDays[b],
        );
        // Early forgot always drops to box 0.
        expect(
          scheduleReviewDart(
            boxAtStartOfDay: b,
            scheduledDay: 110,
            today: 100,
            grade: ReviewGrade.forgot,
          ).newBox,
          0,
        );
      }
      // New target.
      expect(
        scheduleReviewDart(
          boxAtStartOfDay: null,
          scheduledDay: 100,
          today: 100,
          grade: ReviewGrade.good,
        ),
        (newBox: 1, nextReviewDay: 103, unchanged: false),
      );
      expect(
        scheduleReviewDart(
          boxAtStartOfDay: null,
          scheduledDay: 100,
          today: 100,
          grade: ReviewGrade.hesitant,
        ).newBox,
        0,
      );
    });
  });

  group('[MM-02] targets by surah/range/page, lifecycle, history', () {
    test('resolve via synthetic content; edit/pause/delete/overlap', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await insertSyntheticContent(db);
      final content = ContentRepository(db);
      final repo = MemorizationRepository(db);
      const today = '2026-12-23';
      // By surah (synthetic surah 2: ayahs 1..3).
      final surahStart = await content.ayahByRef(2, 1);
      final surahEnd = await content.ayahByRef(2, 3);
      final bySurah = await repo.addTarget(
        startAyahId: surahStart!.id,
        endAyahId: surahEnd!.id,
        todayKey: today,
      );
      // By ayah range.
      final byRange = await repo.addTarget(
        startAyahId: (await content.ayahByRef(9, 1))!.id,
        endAyahId: (await content.ayahByRef(9, 2))!.id,
        status: MemorizationStatus.inProgress,
        todayKey: today,
      );
      // By page (synthetic page 4).
      final pageAyahs = await content.ayahsOnPage(4);
      final byPage = await repo.addTarget(
        startAyahId: pageAyahs.first.id,
        endAyahId: pageAyahs.last.id,
        status: MemorizationStatus.memorized,
        todayKey: today,
      );
      expect(await repo.targets(), hasLength(3));
      // Overlap hint: range inside the surah target overlaps it.
      final overlaps = await repo.overlappingTargets(
        startAyahId: surahStart.id,
        endAyahId: surahStart.id,
      );
      expect(overlaps.map((t) => t.id), contains(bySurah));
      // Edit keeps schedule/history.
      await repo.gradeManually(
        progressId: byRange,
        grade: ReviewGrade.good,
        todayKey: today,
      );
      final before = await repo.targetById(byRange);
      await repo.editTarget(
        id: byRange,
        startAyahId: before!.startAyahId,
        endAyahId: before.endAyahId,
        status: MemorizationStatus.needsRevision,
      );
      final edited = await repo.targetById(byRange);
      expect(edited!.status, MemorizationStatus.needsRevision.id);
      expect(edited.nextReviewAt, before.nextReviewAt);
      expect(await repo.reviewsFor(byRange), hasLength(1));
      // Pause leaves the queue; resume when overdue -> due today.
      await repo.setPaused(bySurah, paused: true, todayKey: today);
      expect(
        (await repo.dueQueue(today)).map((t) => t.id),
        isNot(contains(bySurah)),
      );
      await expectLater(
        repo.gradeManually(
          progressId: bySurah,
          grade: ReviewGrade.good,
          todayKey: today,
        ),
        throwsStateError,
      );
      await repo.setPaused(bySurah, paused: false, todayKey: '2026-12-25');
      expect((await repo.targetById(bySurah))!.nextReviewAt, '2026-12-25');
      // Delete removes target + its reviews only.
      await repo.deleteTarget(byRange);
      expect(await repo.targetById(byRange), isNull);
      expect(await repo.reviewsFor(byRange), isEmpty);
      expect(await repo.targets(), hasLength(2));
      expect(byPage, isPositive);
      // Invalid ranges are refused.
      await expectLater(
        repo.addTarget(startAyahId: 5, endAyahId: 4, todayKey: today),
        throwsArgumentError,
      );
    });

    test('status lifecycle transitions after grades', () {
      expect(
        statusAfterGrade(MemorizationStatus.newTarget, ReviewGrade.good),
        MemorizationStatus.inProgress,
      );
      expect(
        statusAfterGrade(MemorizationStatus.newTarget, ReviewGrade.hesitant),
        MemorizationStatus.inProgress,
      );
      expect(
        statusAfterGrade(MemorizationStatus.memorized, ReviewGrade.hesitant),
        MemorizationStatus.needsRevision,
      );
      expect(
        statusAfterGrade(MemorizationStatus.memorized, ReviewGrade.good),
        MemorizationStatus.memorized,
      );
      expect(
        statusAfterGrade(MemorizationStatus.needsRevision, ReviewGrade.good),
        MemorizationStatus.inProgress,
      );
      for (final s in MemorizationStatus.values) {
        expect(
          statusAfterGrade(s, ReviewGrade.forgot),
          MemorizationStatus.needsRevision,
        );
      }
    });
  });

  group('[MM-03] manual review without the engine', () {
    test(
      'queue order deterministic, limit, worst-of-day both orders',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final repo = MemorizationRepository(db);
        // Three targets due on different days.
        final a = await repo.addTarget(
          startAyahId: 30,
          endAyahId: 31,
          todayKey: '2026-12-20',
        );
        final b = await repo.addTarget(
          startAyahId: 10,
          endAyahId: 11,
          todayKey: '2026-12-20',
        );
        final c = await repo.addTarget(
          startAyahId: 20,
          endAyahId: 21,
          todayKey: '2026-12-22',
        );
        // Oldest first, then Mushaf order: b(10), a(30) on 12-20, then c.
        expect((await repo.dueQueue('2026-12-23')).map((t) => t.id), [b, a, c]);
        expect((await repo.dueQueue('2026-12-23', limit: 2)).map((t) => t.id), [
          b,
          a,
        ]);
        expect(await repo.dueCount('2026-12-23'), 3);
        // forgot then good on one day stays box 0 (§32).
        await repo.gradeManually(
          progressId: b,
          grade: ReviewGrade.forgot,
          todayKey: '2026-12-23',
        );
        final after = await repo.gradeManually(
          progressId: b,
          grade: ReviewGrade.good,
          todayKey: '2026-12-23',
        );
        expect(after.box, 0);
        expect(after.nextReviewAt, '2026-12-24');
        expect(after.reviewCount, 2);
        expect(await repo.reviewsFor(b), hasLength(2));
        // Early good changes nothing; override advances.
        final early = await repo.gradeManually(
          progressId: b,
          grade: ReviewGrade.good,
          todayKey: '2026-12-23',
        );
        expect(early.nextReviewAt, '2026-12-24'); // worst today = forgot
        final d = await repo.addTarget(
          startAyahId: 40,
          endAyahId: 41,
          todayKey: '2026-12-23',
        );
        await repo.gradeManually(
          progressId: d,
          grade: ReviewGrade.good,
          todayKey: '2026-12-23',
        ); // box1, due 12-26
        final earlyGood = await repo.gradeManually(
          progressId: d,
          grade: ReviewGrade.good,
          todayKey: '2026-12-24',
        );
        expect((earlyGood.box, earlyGood.nextReviewAt), (1, '2026-12-26'));
        final overridden = await repo.gradeManually(
          progressId: d,
          grade: ReviewGrade.good,
          todayKey: '2026-12-25',
          overrideEarly: true,
        );
        expect((overridden.box, overridden.nextReviewAt), (2, '2027-01-01'));
        // Overview counts.
        final overview = await repo.progressOverview();
        expect(overview.attempts, 6);
        expect(overview.reviewDays, 3);
      },
    );
  });

  group('[MM-04] session summary grade reschedules target', () {
    test(
      'grade adds self_check review; re-tap ignored; create+apply',
      () async {
        final tmp = await Directory.systemTemp.createTemp('phase5_mm04');
        addTearDown(() => tmp.delete(recursive: true));
        final db = AppDatabase(NativeDatabase.memory());
        final recDb = RecitationDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        addTearDown(recDb.close);
        final memo = MemorizationRepository(db);
        final today = localDateKey(DateTime.now());
        final targetId = await memo.addTarget(
          startAyahId: 3,
          endAyahId: 5,
          todayKey: today,
        );
        RecitationController makeController() => RecitationController(
          repository: RecitationRepository(
            recDb,
            recordingsDir: Directory('${tmp.path}/recordings'),
          ),
          recorder: _FakeRecorder(),
          player: _FakePlayer(),
          engine: MockRecitationAdapter(const [], installed: false),
          keepRecordings: false,
          resolveAyahIds: (range) async => (3, 5),
          findMemorizationTarget: (s, e) async =>
              (await memo.targetForRange(s, e))?.id,
          onSummaryGrade:
              ({
                required startAyahId,
                required endAyahId,
                required grade,
                required sessionId,
              }) async {
                final target = await memo.targetForRange(
                  startAyahId,
                  endAyahId,
                );
                if (target == null || target.paused) return null;
                await memo.grade(
                  progressId: target.id,
                  grade: ReviewGrade.fromId(grade.id),
                  todayKey: today,
                  method: 'self_check',
                  sessionId: sessionId,
                );
                return target.id;
              },
          onCreateMemorizationTarget: (s, e) =>
              memo.addTarget(startAyahId: s, endAyahId: e, todayKey: today),
        );
        final c = makeController();
        await c.startSession();
        expect(c.state.memorizationTargetId, targetId);
        await c.stopSession();
        await c.setGrade(SessionGrade.good);
        expect(c.state.gradeAppliedToTarget, isTrue);
        var target = await memo.targetById(targetId);
        expect(target!.box, 1);
        expect(target.nextReviewAt, addDaysToKey(today, 3));
        var reviews = await memo.reviewsFor(targetId);
        expect(reviews, hasLength(1));
        expect(reviews.single.method, 'self_check');
        expect(reviews.single.sessionId, c.state.sessionId);
        // Re-tapping the same grade adds no duplicate attempt.
        await c.setGrade(SessionGrade.good);
        expect(await memo.reviewsFor(targetId), hasLength(1));
        // Changing to forgot logs a new attempt; worst of day wins.
        await c.setGrade(SessionGrade.forgot);
        target = await memo.targetById(targetId);
        expect(target!.box, 0);
        expect(target.nextReviewAt, addDaysToKey(today, 1));
        expect(await memo.reviewsFor(targetId), hasLength(2));
        await c.dispose();
      },
    );
  });

  group('[WI-03] khatma math from reading history', () {
    test('30/60/90/custom, ahead/behind, projected, expected page', () {
      for (final (days, ppd) in [(30, 20.13), (60, 10.07), (90, 6.71)]) {
        expect(
          KhatmaMath.pagesPerDayForDays(days),
          closeTo(ppd, 0.01),
          reason: '$days days',
        );
      }
      final math = KhatmaMath(
        totalPages: 604,
        pagesPerDay: KhatmaMath.pagesPerDayForDays(30),
        readPages: 100,
        activeDaysElapsed: 4,
      );
      expect(math.expectedByToday, closeTo(100.67, 0.01));
      expect(math.aheadBehind, closeTo(-0.67, 0.01));
      expect(math.dueTodayPages, 1);
      expect(math.expectedPageToday, 101);
      expect(math.remainingPages, 504);
      expect(math.daysRemaining, 26);
      expect(math.projectedFinishKey('2026-12-23'), '2027-01-18');
      final ahead = KhatmaMath(
        totalPages: 604,
        pagesPerDay: 10,
        readPages: 55,
        activeDaysElapsed: 4,
      );
      expect(ahead.isAhead, isTrue);
      expect(ahead.dueTodayPages, 0);
      // Custom by target date and by pages/day from a start page.
      expect(
        KhatmaMath.pagesPerDayForTargetDate(
          todayKey: '2026-12-01',
          targetDateKey: '2026-12-30',
        ),
        closeTo(604 / 30, 0.001),
      );
      expect(KhatmaMath.totalForStartPage(101), 504);
    });

    test(
      'repository: pause excludes days, out-of-order setting, completion',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final repo = WirdRepository(db);
        final content = ContentRepository(db);
        // Sequential-only mode.
        await content.setSetting('khatma_count_out_of_order', 'false');
        final plan = await repo.startKhatma(
          todayKey: '2026-12-01',
          targetDays: 30,
        );
        Future<void> read(int page, String day) => repo.recordCreditedPage(
          page: page,
          localDate: day,
          unit: WirdUnit.pages,
          target: 1,
          ayahsPerPage: const {},
        );
        // Out-of-order page counts for wird/streak but not the plan.
        await read(50, '2026-12-01');
        expect((await repo.day('2026-12-01'))!.wirdCompleted, isTrue);
        expect(await repo.khatmaProgressCount(plan), 0);
        await read(1, '2026-12-01');
        await read(2, '2026-12-02');
        await read(4, '2026-12-02');
        expect(await repo.khatmaProgressCount(plan), 2); // gap at 3
        await read(3, '2026-12-03');
        expect(await repo.khatmaProgressCount(plan), 4);
        // Pause: reading still records wird/streak, plan untouched;
        // paused days excluded from expected/projected math.
        await repo.pauseKhatma(plan.id, '2026-12-04');
        await read(5, '2026-12-05');
        expect(await repo.khatmaProgressCount(plan), 4);
        final pausedMath = await repo.khatmaMath('2026-12-09');
        expect(pausedMath!.activeDaysElapsed, 3); // 8 days - 5 paused
        final pausedPlan = await repo.activeKhatma();
        await repo.resumeKhatma(pausedPlan!, '2026-12-09');
        final resumedMath = await repo.khatmaMath('2026-12-09');
        expect(resumedMath!.activeDaysElapsed, 3);
        expect(resumedMath.dueTodayPages, greaterThan(0));
        // Flip setting back: every distinct page advances.
        await content.setSetting('khatma_count_out_of_order', 'true');
        expect(await repo.khatmaProgressCount(plan), 5); // 1,2,3,4,50
        // One active plan only; start page validation.
        await expectLater(
          repo.startKhatma(todayKey: '2026-12-09', targetDays: 60),
          throwsStateError,
        );
      },
    );

    test('completion records history and offers a new plan', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = WirdRepository(db);
      // Start near the end so completion is reachable in-test.
      final plan = await repo.startKhatma(
        todayKey: '2026-12-01',
        startPage: 603,
        pagesPerDay: 1,
      );
      expect(plan.pagesPerDay, 1);
      await repo.recordCreditedPage(
        page: 603,
        localDate: '2026-12-01',
        unit: WirdUnit.pages,
        target: 1,
        ayahsPerPage: const {},
      );
      expect((await repo.activeKhatma())!.status, 'active');
      await repo.recordCreditedPage(
        page: 604,
        localDate: '2026-12-02',
        unit: WirdUnit.pages,
        target: 1,
        ayahsPerPage: const {},
      );
      expect(await repo.activeKhatma(), isNull);
      final history = await repo.khatmaHistory();
      expect(history.single.completedOn, '2026-12-02');
      // A new plan can start after completion.
      final next = await repo.startKhatma(
        todayKey: '2026-12-03',
        targetDateKey: '2027-01-01',
      );
      expect(next.status, 'active');
      expect(next.pagesPerDay, closeTo(604 / 30, 0.01));
    });
  });

  group('[WI-04] achievements exact thresholds, never twice', () {
    test('boundaries 0/1, 6/7, 29/30, 99/100, juz, khatma', () {
      Set<String> earned(int wird, int days, bool juz, bool khatma) =>
          earnedAchievements(
            wirdCompletedDays: wird,
            totalReadingDays: days,
            firstJuzComplete: juz,
            khatmaCompleted: khatma,
          );
      expect(earned(0, 6, false, false), isEmpty);
      expect(earned(1, 7, false, false), {'first_wird', 'reading_days_7'});
      expect(earned(1, 29, false, false), {'first_wird', 'reading_days_7'});
      expect(
        earned(1, 30, false, false),
        containsAll(['reading_days_7', 'reading_days_30']),
      );
      expect(earned(1, 99, false, false), isNot(contains('reading_days_100')));
      expect(earned(1, 100, true, true), hasLength(6));
      // Any juz counts, not only juz 1.
      expect(
        anyJuzComplete(
          {10, 11},
          {
            1: {1, 2},
            2: {10, 11},
          },
        ),
        isTrue,
      );
      expect(
        anyJuzComplete(
          {10},
          {
            2: {10, 11},
          },
        ),
        isFalse,
      );
    });

    test('sync is idempotent and keeps first unlock time', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final first = await syncAchievements(
        db,
        wirdCompletedDays: 1,
        totalReadingDays: 7,
        firstJuzComplete: false,
        khatmaCompleted: false,
        now: DateTime.utc(2026, 12, 1),
      );
      final second = await syncAchievements(
        db,
        wirdCompletedDays: 5,
        totalReadingDays: 30,
        firstJuzComplete: false,
        khatmaCompleted: false,
        now: DateTime.utc(2026, 12, 20),
      );
      expect(first, {'first_wird', 'reading_days_7'});
      expect(second, {'first_wird', 'reading_days_7', 'reading_days_30'});
      final rows = await db.select(db.achievements).get();
      expect(rows, hasLength(3));
      final unlockedAt = rows
          .firstWhere((r) => r.id == 'first_wird')
          .unlockedAt;
      expect(
        (unlockedAt.year, unlockedAt.month, unlockedAt.day),
        (2026, 12, 1),
      );
    });
  });

  group('streak setting + repeat playlist + grammar', () {
    test('[§37.3] streak: wird-met default vs any-reading setting', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = WirdRepository(db);
      // Read 1 page with wird target 5: reading day, wird not met.
      await repo.recordCreditedPage(
        page: 1,
        localDate: '2026-12-22',
        unit: WirdUnit.pages,
        target: 5,
        ayahsPerPage: const {},
      );
      await repo.recordCreditedPage(
        page: 2,
        localDate: '2026-12-23',
        unit: WirdUnit.pages,
        target: 5,
        ayahsPerPage: const {},
      );
      expect((await repo.streak('2026-12-23')).current, 0);
      expect(
        (await repo.streak('2026-12-23', anyReadingCounts: true)).current,
        2,
      );
    });

    test('repeat-listen playlist crosses surahs, basmala once per surah', () {
      final minshawi = audioCatalog.firstWhere(
        (r) => r.basmalaRule == BasmalaRule.separateFile,
      );
      final items = buildPlaylistForRefs(
        reciter: minshawi,
        refs: const [
          (surah: 2, ayah: 286),
          (surah: 3, ayah: 1),
          (surah: 3, ayah: 2),
        ],
      );
      expect(items.map((i) => i.refLabel), ['2:286', 'بسملة', '3:1', '3:2']);
      final steps = expandRepeat(
        items,
        const RepeatSettings(mode: RepeatMode.range, count: 3),
      );
      expect(steps.whereType<PlayItem>(), hasLength(12));
    });

    test('Arabic count grammar for reviews/achievements', () {
      expect(reviewsLabelAr(1), 'مراجعة واحدة');
      expect(reviewsLabelAr(2), 'مراجعتان');
      expect(reviewsLabelAr(5), '٥ مراجعات');
      expect(reviewsLabelAr(12), '١٢ مراجعةً');
      expect(achievementsLabelAr(3), '٣ إنجازات');
      expect(displayDateAr('2026-12-23', (v) => '$v'), '23/12/2026');
    });
  });

  group('persistence, restart, clear-data, migration', () {
    test(
      'targets/reviews/khatma/achievements survive reopen; clear wipes',
      () async {
        final tmp = await Directory.systemTemp.createTemp('phase5_persist');
        addTearDown(() => tmp.delete(recursive: true));
        final file = File('${tmp.path}/app.db');
        var db = AppDatabase(NativeDatabase(file));
        await insertSyntheticContent(db);
        final memo = MemorizationRepository(db);
        final id = await memo.addTarget(
          startAyahId: 1,
          endAyahId: 2,
          todayKey: '2026-12-23',
        );
        await memo.gradeManually(
          progressId: id,
          grade: ReviewGrade.good,
          todayKey: '2026-12-23',
        );
        await WirdRepository(db)
            .startKhatma(todayKey: '2026-12-23', targetDays: 30);
        await syncAchievements(
          db,
          wirdCompletedDays: 1,
          totalReadingDays: 1,
          firstJuzComplete: false,
          khatmaCompleted: false,
        );
        await ContentRepository(db).setSetting('review_queue_limit', '7');
        await db.close();

        db = AppDatabase(NativeDatabase(file));
        addTearDown(db.close);
        final reopened = MemorizationRepository(db);
        expect((await reopened.targetById(id))!.box, 1);
        expect(await reopened.reviewsFor(id), hasLength(1));
        expect(await WirdRepository(db).activeKhatma(), isNotNull);
        expect(await db.select(db.achievements).get(), hasLength(1));
        expect(await ContentRepository(db).setting('review_queue_limit'), '7');
        // Clear-data: user tables wiped, content kept.
        await ContentRepository(db).deleteAllUserData();
        expect(await reopened.targets(), isEmpty);
        expect(await db.select(db.memorizationReviews).get(), isEmpty);
        expect(await db.select(db.khatmaPlans).get(), isEmpty);
        expect(await db.select(db.achievements).get(), isEmpty);
        expect(
          await ContentRepository(db).setting('review_queue_limit'),
          isNull,
        );
        expect(await ContentRepository(db).hasContent(), isTrue);
      },
    );

    test(
      '[DB-01] migration v2 -> v4 adds paused/item_type, keeps targets',
      () async {
        final tmp = await Directory.systemTemp.createTemp('phase5_migrate');
        addTearDown(() => tmp.delete(recursive: true));
        final file = File('${tmp.path}/app.db');
        var db = AppDatabase(NativeDatabase(file));
        final id = await MemorizationRepository(db)
            .addTarget(startAyahId: 1, endAyahId: 2, todayKey: '2026-12-23');
        // Simulate v2: drop the v3/v4 columns, reset user_version.
        await db.customStatement(
          'ALTER TABLE memorization_progress DROP COLUMN paused',
        );
        await db.customStatement('ALTER TABLE adhkar DROP COLUMN item_type');
        await db.customStatement('PRAGMA user_version = 2');
        await db.close();

        db = AppDatabase(NativeDatabase(file));
        addTearDown(db.close);
        expect(db.schemaVersion, 4);
        final target = await MemorizationRepository(db).targetById(id);
        expect(target, isNotNull);
        expect(target!.paused, isFalse);
        // Value import sanity (drift companion in other tests).
        expect(const Value(1).present, isTrue);
      },
    );
  });
}
