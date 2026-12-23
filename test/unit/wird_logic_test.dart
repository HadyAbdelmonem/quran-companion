import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_companion/core/database/app_database.dart';
import 'package:quran_companion/features/wird/wird_logic.dart';
import 'package:quran_companion/features/wird/wird_repository.dart';

void main() {
  group('wird dwell counting', () {
    test('[WI-01] quick flipping does not count; 3s dwell does', () {
      final tracker = DwellTracker();
      final t0 = DateTime(2026, 12, 23, 8);
      // Flip through 5 pages, 1s each: nothing credited.
      for (var page = 1; page <= 5; page++) {
        tracker.openPage(page, t0.add(Duration(seconds: page)));
      }
      final left = tracker.close(t0.add(const Duration(seconds: 6)));
      expect(left!.credited, isFalse);
      expect(tracker.creditedPages, isEmpty);

      // Stay 3s on a page: credited once, even if revisited.
      final t2 = DwellTracker();
      t2.openPage(7, t0);
      expect(t2.poll(t0.add(const Duration(seconds: 2))), isFalse);
      expect(t2.poll(t0.add(const Duration(seconds: 3))), isTrue);
      expect(t2.poll(t0.add(const Duration(seconds: 9))), isFalse);
      t2.openPage(8, t0.add(const Duration(seconds: 10)));
      t2.openPage(7, t0.add(const Duration(seconds: 11)));
      expect(t2.poll(t0.add(const Duration(seconds: 30))), isFalse);
      expect(t2.creditedPages, {7});
    });

    test('[WI-01] ayah-unit credit deduplicates per page per day', () {
      final progress = wirdProgress(
        unit: WirdUnit.ayahs,
        target: 10,
        creditedPages: {1, 2},
        ayahsPerPage: {1: 7, 2: 5},
      );
      expect(progress.done, 12);
      expect(progress.completed, isTrue);
      final pages = wirdProgress(
        unit: WirdUnit.pages,
        target: 1,
        creditedPages: {1},
        ayahsPerPage: {1: 7},
      );
      expect(pages.completed, isTrue);
    });

    test(
      '[WI-01] repository records once per day, seconds accumulate',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final repo = WirdRepository(db);
        const today = '2026-12-23';
        expect(
          await repo.recordCreditedPage(
            page: 4,
            localDate: today,
            unit: WirdUnit.pages,
            target: 1,
            ayahsPerPage: {4: 9},
          ),
          isTrue,
        );
        expect(
          await repo.recordCreditedPage(
            page: 4,
            localDate: today,
            unit: WirdUnit.pages,
            target: 1,
            ayahsPerPage: {4: 9},
          ),
          isFalse,
        );
        await repo.addSeconds(today, 30);
        await repo.addSeconds(today, 15);
        final day = await repo.day(today);
        expect(day!.pagesRead, 1);
        expect(day.ayahsRead, 9);
        expect(day.secondsRead, 45);
        expect(day.wirdCompleted, isTrue);
        expect(await db.select(db.completedPages).get(), hasLength(1));
      },
    );
  });

  group('streak math', () {
    test('[WI-02] month and year boundaries', () {
      expect(
        streakMath([
          '2026-01-30',
          '2026-01-31',
          '2026-02-01',
        ], '2026-02-01').current,
        3,
      );
      expect(streakMath(['2025-12-31', '2026-01-01'], '2026-01-01').current, 2);
      // Leap February.
      expect(
        streakMath([
          '2028-02-28',
          '2028-02-29',
          '2028-03-01',
        ], '2028-03-01').current,
        3,
      );
    });

    test('[WI-02] DST transition dates are consecutive calendar days', () {
      // Europe spring-forward 2026-03-29 / fall-back 2026-10-25 and
      // Egypt DST dates: date-key arithmetic must not skip/double.
      expect(daysBetweenKeys('2026-03-28', '2026-03-29'), 1);
      expect(daysBetweenKeys('2026-03-29', '2026-03-30'), 1);
      expect(daysBetweenKeys('2026-10-24', '2026-10-26'), 2);
      expect(
        streakMath([
          '2026-03-28',
          '2026-03-29',
          '2026-03-30',
        ], '2026-03-30').current,
        3,
      );
    });

    test(
      '[WI-02] missed day resets current, longest kept; yesterday counts',
      () {
        final days = ['2026-12-01', '2026-12-02', '2026-12-03', '2026-12-10'];
        final s = streakMath(days, '2026-12-11');
        expect(s.current, 1); // streak ending yesterday still current
        expect(s.longest, 3);
        expect(s.totalDays, 4);
        expect(streakMath(days, '2026-12-12').current, 0);
        expect(streakMath(const [], '2026-12-12').current, 0);
      },
    );
  });

  group('khatma + ayah of the day', () {
    test(
      '[WI-03-basics] 30-day plan math, pause/resume excludes days',
      () async {
        expect(KhatmaMath.pagesPerDayForDays(30), closeTo(20.13, 0.01));
        final math = KhatmaMath(
          totalPages: 604,
          pagesPerDay: KhatmaMath.pagesPerDayForDays(30),
          readPages: 100,
          activeDaysElapsed: 4,
        );
        expect(math.remainingPages, 504);
        expect(math.daysRemaining, 26);
        expect(math.projectedFinishKey('2026-12-23'), '2027-01-18');

        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final repo = WirdRepository(db);
        final plan = await repo.startKhatma(
          todayKey: '2026-12-01',
          targetDays: 30,
        );
        await repo.pauseKhatma(plan.id, '2026-12-06');
        final paused = await repo.activeKhatma();
        await repo.resumeKhatma(paused!, '2026-12-11');
        final resumed = await repo.activeKhatma();
        expect(resumed!.pausedDaysTotal, 5);
        expect(resumed.status, 'active');
        expect(
          khatmaActiveDays(
            startedOn: resumed.startedOn,
            todayKey: '2026-12-11',
            pausedDaysTotal: resumed.pausedDaysTotal,
          ),
          5,
        );
        // Only one active plan at a time.
        await expectLater(
          repo.startKhatma(todayKey: '2026-12-11', targetDays: 60),
          throwsStateError,
        );
      },
    );

    test('[WI-05] ayah of day: stable in day, changes next, empty shipped', () {
      // Shipped seed is empty until the owner approves references.
      expect(ayahOfDaySeed, isEmpty);
      expect(ayahOfDay('2026-12-23'), isNull);
      // Mechanism with a temporary test fixture only (never shipped):
      // synthetic references, text would come from ayahs table.
      const fixture = [
        (surah: 1, ayah: 1),
        (surah: 2, ayah: 1),
        (surah: 9, ayah: 1),
      ];
      final a = ayahOfDay('2026-12-23', seed: fixture);
      final b = ayahOfDay('2026-12-23', seed: fixture);
      final c = ayahOfDay('2026-12-24', seed: fixture);
      expect(a, b);
      expect(a, isNot(c));
    });
  });
}
