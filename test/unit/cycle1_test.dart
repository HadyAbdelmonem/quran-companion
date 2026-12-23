/// Cycle 1 defect-hunt regression tests (23 Dec 2026). Synthetic
/// labelled data only — never Qur'an/hadith/dhikr text.
library;

import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_companion/core/database/app_database.dart';
import 'package:quran_companion/core/localization/arabic_numbers.dart';
import 'package:quran_companion/features/audio/audio_catalog.dart';
import 'package:quran_companion/features/audio/download_manager.dart';
import 'package:quran_companion/features/content/content_repository.dart';
import 'package:quran_companion/features/memorization/memorization.dart';
import 'package:quran_companion/features/reminders/reminder_engine.dart';
import 'package:quran_companion/features/reminders/reminders.dart';
import 'package:quran_companion/features/search/search_logic.dart';
import 'package:quran_companion/features/settings/storage.dart';
import 'package:quran_companion/features/wird/wird_logic.dart';
import 'package:quran_companion/features/wird/wird_repository.dart';

void main() {
  group('[Cycle1] Arabic count grammar 0..1000+', () {
    test('hundreds take genitive singular, remainder rules apply', () {
      expect(daysLabelAr(0), 'لا أيام');
      expect(daysLabelAr(1), 'يوم واحد');
      expect(daysLabelAr(2), 'يومان');
      expect(daysLabelAr(3), '٣ أيام');
      expect(daysLabelAr(10), '١٠ أيام');
      expect(daysLabelAr(11), '١١ يومًا');
      expect(daysLabelAr(99), '٩٩ يومًا');
      expect(daysLabelAr(100), '١٠٠ يومٍ');
      expect(daysLabelAr(101), '١٠١ يومًا');
      expect(daysLabelAr(102), '١٠٢ يومان');
      expect(daysLabelAr(103), '١٠٣ أيام');
      expect(daysLabelAr(110), '١١٠ أيام');
      expect(daysLabelAr(111), '١١١ يومًا');
      expect(daysLabelAr(200), '٢٠٠ يومٍ');
      expect(daysLabelAr(604), '٦٠٤ أيام');
      expect(daysLabelAr(1000), '١٠٠٠ يومٍ');
      expect(daysLabelAr(1002), '١٠٠٢ يومان');
      expect(pagesLabelAr(100), '١٠٠ صفحةٍ');
      expect(pagesLabelAr(604), '٦٠٤ صفحات');
      expect(ayahsCountLabelAr(6236), '٦٢٣٦ آيةً');
      expect(surahsCountLabelAr(114), '١١٤ سورةً');
      expect(resultsLabelAr(100), '١٠٠ نتيجةٍ');
      expect(streakLabelAr(100), '١٠٠ يومٍ متتالٍ');
      expect(streakLabelAr(102), '١٠٢ يومان متتاليان');
      expect(streakLabelAr(103), '١٠٣ أيام متتالية');
      // Defensive: a negative count never renders as a real count.
      expect(daysLabelAr(-5), 'لا أيام');
      expect(streakLabelAr(-1), 'ابدأ أول يوم اليوم');
    });

    test('parseArabicNumber rejects overflow/mixed junk', () {
      expect(parseArabicNumber('١٢٣'), 123);
      expect(parseArabicNumber('۱۲۳'), 123);
      expect(parseArabicNumber(' 42 '), 42);
      expect(parseArabicNumber('4a'), isNull);
      expect(parseArabicNumber('-1'), isNull);
      expect(parseArabicNumber('99999999999999999999999'), isNull);
    });
  });

  group('[Cycle1/MM-01] scheduling boundaries', () {
    test('new target + early good changes nothing (§32)', () {
      final r = scheduleReviewDart(
        boxAtStartOfDay: null,
        scheduledDay: 110,
        today: 100,
        grade: ReviewGrade.good,
      );
      expect(r.unchanged, isTrue);
      expect(r.newBox, isNull);
      expect(r.nextReviewDay, 110);
      final override = scheduleReviewDart(
        boxAtStartOfDay: null,
        scheduledDay: 110,
        today: 100,
        grade: ReviewGrade.good,
        overrideEarly: true,
      );
      expect(override.newBox, 1);
      expect(override.nextReviewDay, 103);
    });

    test('corrupt box values clamp instead of crashing', () {
      for (final box in [-3, 6, 99]) {
        final hes = scheduleReviewDart(
          boxAtStartOfDay: box,
          scheduledDay: 100,
          today: 100,
          grade: ReviewGrade.hesitant,
        );
        expect(hes.newBox, inInclusiveRange(0, 5), reason: 'box $box');
        final good = scheduleReviewDart(
          boxAtStartOfDay: box,
          scheduledDay: 100,
          today: 100,
          grade: ReviewGrade.good,
        );
        expect(good.newBox, inInclusiveRange(0, 5), reason: 'box $box');
      }
    });

    test('leap/month/year rollover in day keys', () {
      expect(addDaysToKey('2028-02-28', 1), '2028-02-29');
      expect(addDaysToKey('2028-02-29', 1), '2028-03-01');
      expect(addDaysToKey('2026-12-31', 1), '2027-01-01');
      expect(daysBetweenKeys('2028-02-28', '2028-03-01'), 2);
      expect(keyOfDayNumber(dayNumberOfKey('2028-02-29')), '2028-02-29');
    });
  });

  group('[Cycle1] khatma pause/validation', () {
    late AppDatabase db;
    late WirdRepository repo;
    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      repo = WirdRepository(db);
    });
    tearDown(() => db.close());

    test(
      'double pause keeps first pausedOn; resume is idempotent-safe',
      () async {
        final plan = await repo.startKhatma(todayKey: '2026-12-01');
        await repo.pauseKhatma(plan.id, '2026-12-06');
        await repo.pauseKhatma(plan.id, '2026-12-10');
        var current = await repo.activeKhatma();
        expect(current!.pausedOn, '2026-12-06');
        await repo.resumeKhatma(current, '2026-12-11');
        current = await repo.activeKhatma();
        expect(current!.pausedDaysTotal, 5);
        // Resuming an active plan must not add paused days again.
        await repo.resumeKhatma(current, '2026-12-20');
        current = await repo.activeKhatma();
        expect(current!.pausedDaysTotal, 5);
        expect(current.status, 'active');
      },
    );

    test('clock moving backwards never reduces paused days', () async {
      final plan = await repo.startKhatma(todayKey: '2026-12-01');
      await repo.pauseKhatma(plan.id, '2026-12-10');
      final paused = await repo.activeKhatma();
      await repo.resumeKhatma(paused!, '2026-12-05');
      final current = await repo.activeKhatma();
      expect(current!.pausedDaysTotal, greaterThanOrEqualTo(0));
    });

    test('invalid plan inputs are rejected, not stored as Infinity', () async {
      await expectLater(
        repo.startKhatma(todayKey: '2026-12-01', targetDays: 0),
        throwsArgumentError,
      );
      await expectLater(
        repo.startKhatma(todayKey: '2026-12-01', targetDays: -5),
        throwsArgumentError,
      );
      await expectLater(
        repo.startKhatma(todayKey: '2026-12-10', targetDateKey: '2026-12-01'),
        throwsArgumentError,
      );
      await expectLater(
        repo.startKhatma(todayKey: '2026-12-01', pagesPerDay: double.nan),
        throwsArgumentError,
      );
      expect(await repo.activeKhatma(), isNull);
    });

    test('credited page outside 1..604 is rejected', () async {
      await expectLater(
        repo.recordCreditedPage(
          page: 0,
          localDate: '2026-12-01',
          unit: WirdUnit.pages,
          target: 1,
          ayahsPerPage: const {},
        ),
        throwsArgumentError,
      );
      await expectLater(
        repo.recordCreditedPage(
          page: 605,
          localDate: '2026-12-01',
          unit: WirdUnit.pages,
          target: 1,
          ayahsPerPage: const {},
        ),
        throwsArgumentError,
      );
    });
  });

  group('[Cycle1] dwell tracker', () {
    test('startNewDay re-anchors: page must dwell again today', () {
      final tracker = DwellTracker();
      final t0 = DateTime(2026, 12, 23, 23, 59, 50);
      tracker.openPage(10, t0);
      expect(tracker.poll(t0.add(const Duration(seconds: 5))), isTrue);
      tracker.startNewDay(now: t0.add(const Duration(seconds: 5)));
      // Same page still open after midnight: not instantly credited.
      expect(tracker.poll(t0.add(const Duration(seconds: 6))), isFalse);
      expect(tracker.poll(t0.add(const Duration(seconds: 5 + 3))), isTrue);
    });

    test('clock moving backwards never subtracts seconds', () {
      final tracker = DwellTracker();
      final t0 = DateTime(2026, 12, 23, 12);
      tracker.openPage(3, t0);
      final left = tracker.close(t0.subtract(const Duration(minutes: 5)));
      expect(left!.dwell, Duration.zero);
      expect(tracker.secondsRead, 0);
      expect(left.credited, isFalse);
    });
  });

  group('[Cycle1] reminders', () {
    test('daysMask outside 1..127 is rejected', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = RemindersRepository(db);
      for (final mask in [0, -1, 128, 255]) {
        await expectLater(
          repo.create(type: 'wird_daily', timeLocal: '07:00', daysMask: mask),
          throwsArgumentError,
          reason: 'mask $mask',
        );
      }
      expect(await repo.all(), isEmpty);
    });

    test('quiet-hours overnight defer wraps Sunday to Monday', () {
      // Sunday=7, quiet 22:00-06:00 defer: 23:00 Sun -> Mon 06:00.
      final firing = effectiveFiring(
        weekday: 7,
        timeLocal: '23:00',
        quietStart: '22:00',
        quietEnd: '06:00',
        quietAction: 'defer',
      );
      expect(firing, (weekday: 1, time: '06:00'));
      // Morning side stays same day; end itself is not quiet.
      expect(
        effectiveFiring(
          weekday: 7,
          timeLocal: '05:30',
          quietStart: '22:00',
          quietEnd: '06:00',
          quietAction: 'defer',
        ),
        (weekday: 7, time: '06:00'),
      );
      expect(
        effectiveFiring(
          weekday: 7,
          timeLocal: '06:00',
          quietStart: '22:00',
          quietEnd: '06:00',
          quietAction: 'defer',
        ),
        (weekday: 7, time: '06:00'),
      );
      // Quiet start == end means no quiet hours.
      expect(
        effectiveFiring(
          weekday: 3,
          timeLocal: '22:00',
          quietStart: '22:00',
          quietEnd: '22:00',
          quietAction: 'skip',
        ),
        (weekday: 3, time: '22:00'),
      );
    });

    test('nextOccurrence is strictly after now across month/year', () {
      const occ = ReminderOccurrence(
        reminderId: 1,
        type: 'wird_daily',
        weekday: 5, // Friday; 2027-01-01 is a Friday
        hour: 7,
        minute: 0,
      );
      expect(
        nextOccurrence(occ, DateTime(2026, 12, 31, 23, 59)),
        DateTime(2027, 1, 1, 7),
      );
      // Exactly at firing time -> next week, never "now".
      expect(
        nextOccurrence(occ, DateTime(2027, 1, 1, 7)),
        DateTime(2027, 1, 8, 7),
      );
    });
  });

  group('[Cycle1] search normalization edges', () {
    test('tatweel, superscript, NBSP/tab collapse, diacritic-only query', () {
      expect(normalizeSearchTextDart('الكتـــاب'), 'الكتاب');
      expect(normalizeSearchTextDart('كتاب\u00A0\u0009مدرسة'), 'كتاب مدرسه');
      expect(searchAllWordsDart('\u064B\u064C', const ['كتاب مدرسة']), isEmpty);
      expect(searchPhraseDart('كتاب كتاب', const ['كتاب مدرسة كتاب']), isEmpty);
      expect(searchPhraseDart('كتاب كتاب', const ['كتاب كتاب مدرسة']), [0]);
    });
  });

  group('[Cycle1/PR-06] clear keeps catalog, clears download state', () {
    test('audio track rows reset (not deleted), reciters stay', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final husary = reciterById(1);
      await seedAudioCatalog(db, catalog: [husary], counts: const [7]);
      await (db.update(
        db.audioTracks,
      )..where((t) => t.surahId.equals(1) & t.ayahNumber.equals(1))).write(
        const AudioTracksCompanion(
          downloadStatus: Value(DownloadStatus.ready),
          localPath: Value('/tmp/x.mp3'),
          fileSize: Value(10),
          bytesDownloaded: Value(10),
          checksum: Value('abc'),
          durationMs: Value(1000),
        ),
      );
      await ContentRepository(db).deleteAllUserData();
      final rows = await db.select(db.audioTracks).get();
      expect(rows, isNotEmpty, reason: 'catalog rows must survive clear');
      expect(
        rows.every(
          (r) =>
              r.downloadStatus == DownloadStatus.notDownloaded &&
              r.localPath == null &&
              r.fileSize == null &&
              r.bytesDownloaded == 0 &&
              r.checksum == null &&
              r.durationMs == null,
        ),
        isTrue,
      );
      expect(await db.select(db.reciters).get(), isNotEmpty);
    });

    test(
      'storage delete-downloads resets rows instead of deleting catalog',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final dir = await Directory.systemTemp.createTemp('qc_cycle1_storage');
        addTearDown(() => dir.delete(recursive: true));
        final husary = reciterById(1);
        await seedAudioCatalog(db, catalog: [husary], counts: const [7]);
        File('${dir.path}/x.mp3').writeAsBytesSync([1, 2, 3]);
        await StorageService(db: db, audioDir: dir).deleteAudioDownloads();
        expect(dir.listSync(), isEmpty);
        final rows = await db.select(db.audioTracks).get();
        expect(rows, isNotEmpty);
        expect(
          rows.every((r) => r.downloadStatus == DownloadStatus.notDownloaded),
          isTrue,
        );
      },
    );
  });

  group('[Cycle1/AU-01] download races and corrupt responses', () {
    late AppDatabase db;
    late Directory storage;
    late HttpServer server;
    final husary = reciterById(1);
    final payload = List<int>.generate(2000, (i) => i % 251);

    Future<AudioDownloadManager> manager() async {
      await seedAudioCatalog(db, catalog: [husary], counts: const [7, 5]);
      return AudioDownloadManager(
        db: db,
        storageDir: storage,
        baseUri: Uri.parse('http://127.0.0.1:${server.port}'),
        durationProbe: (_) async => const Duration(seconds: 5),
      );
    }

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      storage = await Directory.systemTemp.createTemp('qc_cycle1_dl');
    });
    tearDown(() async {
      await server.close(force: true);
      await db.close();
      await storage.delete(recursive: true);
    });

    test(
      'delete during download wins: file does not come back ready',
      () async {
        final gate = Completer<void>();
        server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        server.listen((request) async {
          if (request.uri.path.endsWith('000_checksum.md5')) {
            request.response.statusCode = HttpStatus.notFound;
            await request.response.close();
            return;
          }
          request.response.contentLength = payload.length;
          request.response.add(payload.sublist(0, 500));
          await request.response.flush();
          await gate.future; // hold the rest until the test deletes
          try {
            request.response.add(payload.sublist(500));
            await request.response.close();
          } catch (_) {}
        });
        final m = await manager();
        final download = m.downloadTrack(husary, 1, 1);
        // Let the first chunk land, then delete mid-download.
        await Future<void>.delayed(const Duration(milliseconds: 300));
        final deletion = m.deleteTrack(husary, 1, 1);
        gate.complete();
        await expectLater(download, throwsA(isA<DownloadException>()));
        await deletion;
        final row = await m.trackRow(husary.id, 1, 1);
        expect(row!.downloadStatus, DownloadStatus.notDownloaded);
        expect(await m.fileFor(husary, 1, 1).exists(), isFalse);
      },
    );

    test(
      '206 with wrong Content-Range start does not append corruptly',
      () async {
        var requests = 0;
        server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        server.listen((request) async {
          if (request.uri.path.endsWith('000_checksum.md5')) {
            request.response.statusCode = HttpStatus.notFound;
            await request.response.close();
            return;
          }
          requests++;
          if (requests == 1) {
            // First attempt: cut at 50% leaving a .part of 1000 bytes.
            final socket = await request.response.detachSocket(
              writeHeaders: false,
            );
            socket.write(
              'HTTP/1.1 200 OK\r\nContent-Length: ${payload.length}\r\n\r\n',
            );
            socket.add(payload.sublist(0, 1000));
            await socket.flush();
            await Future<void>.delayed(const Duration(milliseconds: 100));
            socket.destroy();
            return;
          }
          // Resume attempt: lying server returns 206 from byte 0 with the
          // full body. Appending it to the 1000-byte part would corrupt.
          request.response.statusCode = HttpStatus.partialContent;
          request.response.headers.set(
            HttpHeaders.contentRangeHeader,
            'bytes 0-${payload.length - 1}/${payload.length}',
          );
          request.response.contentLength = payload.length;
          request.response.add(payload);
          await request.response.close();
        });
        final m = await manager();
        await expectLater(
          m.downloadTrack(husary, 1, 1),
          throwsA(isA<DownloadException>()),
        );
        final file = await m.downloadTrack(husary, 1, 1);
        expect(await file.readAsBytes(), payload);
      },
    );

    test('mp3 probe finds frame after a large ID3 tag', () async {
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((request) async {
        request.response.statusCode = HttpStatus.notFound;
        await request.response.close();
      });
      // ID3v2 tag of 100000 bytes (> the old 64KiB head read), then a
      // valid MPEG1 Layer III frame header (128 kbps).
      const tagSize = 100000;
      final bytes = <int>[
        0x49,
        0x44,
        0x33,
        0x03,
        0x00,
        0x00,
        (tagSize >> 21) & 0x7f,
        (tagSize >> 14) & 0x7f,
        (tagSize >> 7) & 0x7f,
        tagSize & 0x7f,
        ...List<int>.filled(tagSize, 0),
        0xff,
        0xfb,
        0x90,
        0x00,
        ...List<int>.filled(1000, 0),
      ];
      final file = File('${storage.path}/big-tag.mp3')..writeAsBytesSync(bytes);
      final duration = await mp3DurationProbe(file);
      expect(duration, isNotNull);
      expect(duration!, greaterThan(Duration.zero));
    });

    test('progress fraction never exceeds 1', () {
      const progress = DownloadProgress(
        reciterId: 1,
        surah: 1,
        ayah: 1,
        bytesDownloaded: 1500,
        totalBytes: 1000,
        status: DownloadStatus.downloading,
      );
      expect(progress.fraction, 1.0);
    });
  });
}
