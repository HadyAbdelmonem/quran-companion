import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_companion/core/database/app_database.dart';
import 'package:quran_companion/core/database/recitation_database.dart';
import 'package:quran_companion/features/content/content_repository.dart';
import 'package:quran_companion/features/reader/basmala.dart';
import 'package:quran_companion/features/reader/share_ayah.dart';

import '../fixtures/synthetic_content.dart';

void main() {
  group('content pipeline / seeder', () {
    test('[CT-04] tampered seed is refused by hash verification', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await expectLater(
        ContentSeeder(db).importSeedJson(syntheticSeedJson(tamper: true)),
        throwsFormatException,
      );
      expect(await ContentRepository(db).hasContent(), isFalse);
    });

    test(
      '[CT-02] synthetic TEST ONLY seed is refused, never shipped',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        await expectLater(
          ContentSeeder(db)
              .importSeedJson(syntheticSeedJson(syntheticFlag: true)),
          throwsFormatException,
        );
      },
    );

    test(
      '[CT-02] valid seed imports; counts and headers land in Drift',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final hash = await ContentSeeder(db)
            .importSeedJson(syntheticSeedJson());
        expect(hash, hasLength(64));
        final repo = ContentRepository(db);
        expect(await repo.ayahCount(), 11);
        expect((await repo.surahs()).length, 5);
        expect(await repo.pageCount(), 5);
        expect(await repo.basmalaHeader(95), syntheticHeaders[95]);
        expect(await repo.basmalaHeader(1), isNull);
        expect(await repo.basmalaHeader(9), isNull);
      },
    );

    test(
      '[CT-06] basmala display: none for 1/9, no ayah number, 95/97 form',
      () {
        expect(basmalaHeaderForDisplay(1, 'عنوان اختبار'), isNull);
        expect(basmalaHeaderForDisplay(9, 'عنوان اختبار'), isNull);
        expect(basmalaHeaderForDisplay(2, null), isNull);
        // Stored mark (NBSP + Arabic-Indic digits) stripped for display;
        // stored string itself is never modified.
        expect(
          basmalaHeaderForDisplay(2, 'عنوان اختبار\u00A0٢'),
          'عنوان اختبار',
        );
        // 95/97 keep their stored source form incl. shadda.
        expect(
          basmalaHeaderForDisplay(95, syntheticHeaders[95]),
          syntheticHeaders[95],
        );
        expect(syntheticHeaders[95], contains('\u0651'));
        expect(syntheticHeaders[97], contains('\u0651'));
      },
    );
  });

  group('reader navigation / persistence', () {
    test(
      '[RD-02] surah/juz/hizb/page/ayah jumps resolve on synthetic map',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        await insertSyntheticContent(db);
        final repo = ContentRepository(db);
        expect(await repo.pageForSurah(1), 1);
        expect(await repo.pageForSurah(9), 3);
        expect(await repo.pageForSurah(97), 5);
        expect(await repo.pageForJuz(2), 3);
        expect(await repo.pageForHizb(3), 4);
        expect(await repo.pageForAyah(2, 3), 2);
        expect(await repo.pageForAyah(2, 99), isNull);
        expect((await repo.juzIndex()).map((e) => e.number), [1, 2, 3]);
        expect((await repo.hizbIndex()).map((e) => e.number), [1, 2, 3]);
      },
    );

    test(
      '[RD-01] last page/ayah restored after reopening the database',
      () async {
        final dir = await Directory.systemTemp.createTemp('qc_rd01');
        addTearDown(() => dir.delete(recursive: true));
        final file = File('${dir.path}/app.db');
        var db = AppDatabase(NativeDatabase(file));
        await insertSyntheticContent(db);
        await ContentRepository(db).saveLastRead(ayahId: 6, page: 3);
        await db.close();
        // Simulate process kill + restart.
        db = AppDatabase(NativeDatabase(file));
        addTearDown(db.close);
        final last = await ContentRepository(db).lastRead();
        expect(last.page, 3);
        expect(last.ayahId, 6);
      },
    );

    test('[BM-01] bookmarks/notes CRUD survives restart', () async {
      final dir = await Directory.systemTemp.createTemp('qc_bm01');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/app.db');
      var db = AppDatabase(NativeDatabase(file));
      await insertSyntheticContent(db);
      var repo = ContentRepository(db);
      final id = await repo.addBookmark(3, note: 'ملاحظة اختبار أولى');
      await repo.setAyahNote(4, 'ملاحظة اختبار ثانية');
      await repo.updateBookmark(id, note: 'ملاحظة معدّلة');
      await db.close();

      db = AppDatabase(NativeDatabase(file));
      repo = ContentRepository(db);
      var bookmarks = await repo.bookmarks();
      expect(bookmarks, hasLength(2));
      expect(
        bookmarks.map((b) => b.note),
        containsAll(['ملاحظة معدّلة', 'ملاحظة اختبار ثانية']),
      );
      await repo.removeBookmark(id);
      bookmarks = await repo.bookmarks();
      expect(bookmarks, hasLength(1));
      await db.close();
    });

    test('[SH-01] share format keeps canonical text unmodified', () {
      const canonical = 'نص اختبار صفحة ١ آية ١\u00A0١';
      final shared = formatAyahShare(
        canonicalText: canonical,
        surahName: 'سورة اختبار ١',
        ayahNumber: 1,
        attribution: 'رفيق القرآن',
      );
      expect(shared.startsWith(canonical), isTrue);
      expect(shared, contains('سورة اختبار ١، آية 1'));
      expect(shared, contains('رفيق القرآن'));
    });

    test('[PR-06] delete all user data keeps content tables', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final recitation = RecitationDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      addTearDown(recitation.close);
      await insertSyntheticContent(db);
      final repo = ContentRepository(db);
      await repo.addBookmark(1, note: 'ملاحظة');
      await repo.saveLastRead(ayahId: 1, page: 1);
      await repo.setSetting('theme_mode', 'dark');
      await repo.toggleFavoriteSurah(2);
      await db
          .into(db.readingDays)
          .insert(ReadingDaysCompanion.insert(localDate: '2026-12-23'));
      await db
          .into(db.khatmaPlans)
          .insert(
            KhatmaPlansCompanion.insert(
              startedOn: '2026-12-23',
              startPage: 1,
              pagesPerDay: 20,
              status: 'active',
            ),
          );
      final sessionId = await recitation
          .into(recitation.recitationSessions)
          .insert(
            RecitationSessionsCompanion.insert(
              targetStartAyahId: 1,
              targetEndAyahId: 2,
              startedAt: DateTime.utc(2026, 12, 23),
            ),
          );
      expect(sessionId, greaterThan(0));

      await repo.deleteAllUserData(recitationDb: recitation);

      expect(await repo.bookmarks(), isEmpty);
      expect((await repo.lastRead()).page, isNull);
      expect(await repo.setting('theme_mode'), isNull);
      expect(await repo.favoriteSurahIds(), isEmpty);
      expect(await db.select(db.readingDays).get(), isEmpty);
      expect(await db.select(db.khatmaPlans).get(), isEmpty);
      expect(
        await recitation.select(recitation.recitationSessions).get(),
        isEmpty,
      );
      // Content stays.
      expect(await repo.ayahCount(), 11);
      expect((await repo.surahs()).length, 5);
      expect(await repo.basmalaHeader(95), isNotNull);
    });
  });
}
