/// DS-01 T-review amendment tests (Phases 2–4 pass): T-02/T-03
/// counter, T-05 grammar, T-06 number parsing, T-08 consistent
/// khatma math, T-10 Hijri, T-25/T-26/T-27 memorization basics,
/// T-30/T-31 settings storage + quiet hours, T-48 wird_daily.
/// Synthetic data only — no Qur'an/hadith/dhikr text.
library;

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_companion/core/database/app_database.dart';
import 'package:quran_companion/core/dates/hijri.dart';
import 'package:quran_companion/core/localization/arabic_numbers.dart';
import 'package:quran_companion/features/adhkar/adhkar.dart';
import 'package:quran_companion/features/content/content_repository.dart';
import 'package:quran_companion/features/memorization/memorization.dart';
import 'package:quran_companion/features/reminders/reminder_engine.dart';
import 'package:quran_companion/features/reminders/reminders.dart';
import 'package:quran_companion/features/search/search_logic.dart';
import 'package:quran_companion/features/wird/wird_logic.dart';

void main() {
  group('[T-05] Arabic number grammar', () {
    test('streak wording is grammatically right at every count', () {
      expect(streakLabelAr(1), 'يوم واحد متتالٍ');
      expect(streakLabelAr(2), 'يومان متتاليان');
      expect(streakLabelAr(5), '٥ أيام متتالية');
      expect(streakLabelAr(12), '١٢ يومًا متتاليًا');
      expect(
        streakLabelAr(100),
        '١٠٠ يومٍ متتالٍ',
      ); // Cycle 1: exact hundreds take genitive
    });

    test('pages/ayahs/bookmarks follow the same rule', () {
      expect(pagesLabelAr(1), 'صفحة واحدة');
      expect(pagesLabelAr(2), 'صفحتان');
      expect(pagesLabelAr(7), '٧ صفحات');
      expect(pagesLabelAr(20), '٢٠ صفحةً');
      expect(ayahsCountLabelAr(11), '١١ آيةً');
      expect(bookmarksLabelAr(3), '٣ علامات');
      expect(resultsLabelAr(0), 'لا نتائج');
    });
  });

  group('[T-06] surah search normalization + number', () {
    test('ة/ه and hamza forms normalize together (§31)', () {
      expect(
        normalizeSearchTextDart('الفاتحة'),
        normalizeSearchTextDart('الفاتحه'),
      );
      expect(normalizeSearchTextDart('إبراهيم'), 'ابراهيم');
    });

    test('Arabic-Indic and Latin surah numbers both parse', () {
      expect(parseArabicNumber('18'), 18);
      expect(parseArabicNumber('١٨'), 18);
      expect(parseArabicNumber(' ٩٥ '), 95);
      expect(parseArabicNumber('الكهف'), isNull);
      expect(parseArabicNumber(''), isNull);
    });
  });

  group('[T-10] Hijri calculated date', () {
    test('tabular conversion lands on known anchors ±1 day', () {
      // 1 Ramadan 1445 was observed 11 Mar 2024; tabular civil may
      // differ by a day — which is why the UI labels it «محسوب»
      // and offers the ±2 adjustment (§45).
      final ramadan = hijriFromGregorian(DateTime(2024, 3, 11));
      expect(ramadan.month, 9);
      expect(ramadan.year, 1445);
      expect(ramadan.day, inInclusiveRange(1, 2));
      final rajab = hijriFromGregorian(DateTime(2026, 12, 23));
      expect(rajab.month, 7);
      expect(rajab.year, 1448);
    });

    test('±2 adjustment shifts the day and clamps', () {
      final base = hijriFromGregorian(DateTime(2026, 12, 23));
      final plus = hijriFromGregorian(DateTime(2026, 12, 23), adjustDays: 2);
      final clamped = hijriFromGregorian(DateTime(2026, 12, 23), adjustDays: 9);
      expect(plus.day, base.day + 2);
      expect(clamped.day, plus.day);
    });

    test('greeting and adhkar shortcut share the morning split', () {
      expect(greetingAr(DateTime(2026, 1, 1, 8)), 'صباح الخير');
      expect(greetingAr(DateTime(2026, 1, 1, 20)), 'مساء الخير');
      expect(isMorningHour(8), isTrue);
      expect(isMorningHour(20), isFalse);
    });
  });

  group('[T-08] example numbers are consistent by construction', () {
    test('khatma remaining/rate/days agree', () {
      final math = KhatmaMath(
        totalPages: 604,
        pagesPerDay: KhatmaMath.pagesPerDayForDays(30),
        readPages: 230,
        activeDaysElapsed: 11,
      );
      expect(math.remainingPages, 374);
      // 374 pages at 604/30 per day ≈ 19 days — never "five months".
      expect(math.daysRemaining, 19);
      expect(
        (math.remainingPages / math.pagesPerDay).ceil(),
        math.daysRemaining,
      );
    });
  });

  group('[T-02/T-03] adhkar counter design layer', () {
    test('counter stops at the target (AD-01)', () {
      final counter = DhikrCounter(target: 3);
      expect(counter.tap(), isFalse);
      expect(counter.tap(), isFalse);
      expect(counter.tap(), isTrue);
      expect(counter.tap(), isFalse);
      expect(counter.count, 3);
      counter.reset();
      expect(counter.count, 0);
    });

    test('counts persist per item and per date (D-12)', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = AdhkarRepository(db);
      final morning = placeholderDhikrId(0, 0);
      final evening = placeholderDhikrId(1, 0);
      await repo.saveCount(morning, '2026-12-23', 36 - 3);
      // Switching category does not carry the count (T-03).
      expect(await repo.countOn(evening, '2026-12-23'), 0);
      expect(await repo.countOn(morning, '2026-12-23'), 33);
      // A new date starts at zero.
      expect(await repo.countOn(morning, '2026-12-24'), 0);
      // Placeholder ids never collide with real seeded ids.
      expect(morning, isNegative);
      // Favorite toggles persist (T-29).
      expect(await repo.toggleFavorite(morning), isTrue);
      expect(await repo.favoriteIds(), contains(morning));
      expect(await repo.toggleFavorite(morning), isFalse);
    });
  });

  group('[T-25/T-26/T-27] memorization basics', () {
    test('target + manual grade reschedules via §32 (MM-02/MM-03)', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = MemorizationRepository(db);
      final id = await repo.addTarget(
        startAyahId: 10,
        endAyahId: 15,
        todayKey: '2026-12-23',
      );
      expect((await repo.dueQueue('2026-12-23')).map((t) => t.id), [id]);
      final graded = await repo.gradeManually(
        progressId: id,
        grade: ReviewGrade.good,
        todayKey: '2026-12-23',
      );
      // New target + good -> box 1, review in 3 days (§32).
      expect(graded.box, 1);
      expect(graded.nextReviewAt, '2026-12-26');
      expect(graded.status, MemorizationStatus.inProgress.id);
      expect(await repo.reviewsFor(id), hasLength(1));
      expect(await repo.dueQueue('2026-12-23'), isEmpty);
    });

    test('worst grade of the day wins from start-of-day box', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = MemorizationRepository(db);
      final id = await repo.addTarget(
        startAyahId: 1,
        endAyahId: 5,
        todayKey: '2026-12-23',
      );
      await repo.gradeManually(
        progressId: id,
        grade: ReviewGrade.good,
        todayKey: '2026-12-23',
      );
      final again = await repo.gradeManually(
        progressId: id,
        grade: ReviewGrade.forgot,
        todayKey: '2026-12-23',
      );
      // good then forgot on one day ends in box 0 (§32 MM-01 case).
      expect(again.box, 0);
      expect(again.nextReviewAt, '2026-12-24');
      expect(again.status, MemorizationStatus.needsRevision.id);
      expect(await repo.reviewsFor(id), hasLength(2));
    });

    test('achievements unlock exactly at thresholds, never twice', () async {
      expect(
        earnedAchievements(
          wirdCompletedDays: 0,
          totalReadingDays: 6,
          firstJuzComplete: false,
          khatmaCompleted: false,
        ),
        isEmpty,
      );
      expect(
        earnedAchievements(
          wirdCompletedDays: 1,
          totalReadingDays: 7,
          firstJuzComplete: false,
          khatmaCompleted: false,
        ),
        {'first_wird', 'reading_days_7'},
      );
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final first = await syncAchievements(
        db,
        wirdCompletedDays: 1,
        totalReadingDays: 30,
        firstJuzComplete: false,
        khatmaCompleted: true,
      );
      final second = await syncAchievements(
        db,
        wirdCompletedDays: 1,
        totalReadingDays: 30,
        firstJuzComplete: false,
        khatmaCompleted: true,
      );
      expect(second, first);
      expect(
        first,
        containsAll(['first_wird', 'reading_days_30', 'first_khatma']),
      );
    });
  });

  group('[T-30/T-31/T-48] reminders + quiet hours storage', () {
    test('clock-time reminders per type incl. wird_daily', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = RemindersRepository(db);
      await repo.create(type: 'wird_daily', timeLocal: '07:30');
      await repo.create(type: 'adhkar_morning', timeLocal: '06:00');
      await repo.create(type: 'adhkar_morning', timeLocal: '06:45');
      final all = await repo.all();
      expect(all, hasLength(3));
      expect(all.map((r) => r.type), contains('wird_daily'));
      await expectLater(
        repo.create(type: 'after_fajr', timeLocal: '05:00'),
        throwsArgumentError,
      );
      await expectLater(
        repo.create(type: 'wird_daily', timeLocal: '25:00'),
        throwsArgumentError,
      );
    });

    test('quiet hours overnight range + skip/defer (§45)', () {
      expect(isQuietTime('22:00', '06:00', '23:30'), isTrue);
      expect(isQuietTime('22:00', '06:00', '05:59'), isTrue);
      expect(isQuietTime('22:00', '06:00', '12:00'), isFalse);
      expect(isQuietTime(null, null, '23:30'), isFalse);
      // Single quiet-hours rule: effectiveFiring (Cycle 1 removed the
      // dead weekday-blind helper). Wed 23:00 defers to Thu 06:00.
      expect(
        effectiveFiring(
          weekday: 3,
          timeLocal: '23:00',
          quietStart: '22:00',
          quietEnd: '06:00',
          quietAction: 'skip',
        ),
        isNull,
      );
      expect(
        effectiveFiring(
          weekday: 3,
          timeLocal: '23:00',
          quietStart: '22:00',
          quietEnd: '06:00',
          quietAction: 'defer',
        ),
        (weekday: 4, time: '06:00'),
      );
    });

    test('settings keys persist (language/vibration/hijri/quiet)', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = ContentRepository(db);
      await repo.setSetting('language', 'en');
      await repo.setSetting('vibration_enabled', 'false');
      await repo.setSetting('hijri_adjust_days', '-2');
      await repo.setSetting('reminders_quiet_start', '22:00');
      await repo.setSetting('reminders_quiet_end', '06:00');
      await repo.setSetting('reminders_quiet_action', 'defer');
      expect(await repo.setting('language'), 'en');
      expect(await repo.setting('hijri_adjust_days'), '-2');
      expect(await repo.setting('reminders_quiet_action'), 'defer');
    });
  });
}
