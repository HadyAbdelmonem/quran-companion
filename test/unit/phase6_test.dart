/// Phase 6 unit tests: adhkar counter/seed (AD-01/AD-02 logic,
/// content BLOCKED), reminders engine (AD-04/NT-01 logic, device
/// PENDING_HUMAN), settings persistence (ST-01), storage and full
/// clear-all-data (PR-06), Hijri ±2, English completeness.
/// Synthetic labelled references only — never real dhikr text,
/// counts or references.
library;

import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_companion/core/database/app_database.dart';
import 'package:quran_companion/core/database/providers.dart';
import 'package:quran_companion/core/database/recitation_database.dart';
import 'package:quran_companion/core/dates/hijri.dart';
import 'package:quran_companion/core/localization/strings.dart';
import 'package:quran_companion/features/adhkar/adhkar.dart';
import 'package:quran_companion/features/adhkar/adhkar_seed.dart';
import 'package:quran_companion/features/content/content_repository.dart';
import 'package:quran_companion/features/reminders/reminder_engine.dart';
import 'package:quran_companion/features/reminders/reminders.dart';
import 'package:quran_companion/features/settings/storage.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../fixtures/synthetic_content.dart';

class FakeGateway implements NotificationsGateway {
  int permissionRequests = 0;
  int cancelAllCalls = 0;
  List<ReminderOccurrence> scheduled = [];
  bool grant = true;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return grant;
  }

  @override
  Future<void> scheduleWeekly(List<ReminderOccurrence> occurrences) async {
    scheduled = occurrences;
  }

  @override
  Future<void> cancelAll() async {
    cancelAllCalls++;
    scheduled = [];
  }
}

String syntheticAdhkarSeed({bool syntheticFlag = true}) => jsonEncode({
  'format': adhkarSeedFormat,
  'version': 'test-1',
  'source': 'مصدر اختبار اصطناعي — TEST ONLY',
  'licence': 'ترخيص اختبار — TEST ONLY',
  'reviewed_by': 'مراجع اختبار — TEST ONLY',
  'synthetic_test_only': syntheticFlag,
  'entries': [
    {
      'surah_id': 1,
      'start_ayah': 1,
      'end_ayah': 2,
      'repeat_count': 3,
      'category': 'morning',
      'source_reference': 'مرجع اختبار ١ — TEST ONLY',
    },
    {
      'surah_id': 2,
      'start_ayah': 1,
      'end_ayah': 1,
      'repeat_count': 1,
      'category': 'sleep',
      'source_reference': 'مرجع اختبار ٢ — TEST ONLY',
    },
  ],
});

void main() {
  group('[AD-01] adhkar counter', () {
    test(
      'stops at target, persists per item+date, reset+undo, history',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final repo = AdhkarRepository(db);
        final counter = DhikrCounter(target: 3);
        expect(counter.tap(), isFalse);
        expect(counter.tap(), isFalse);
        expect(counter.tap(), isTrue); // newly complete
        expect(counter.tap(), isFalse); // stops at target
        expect(counter.count, 3);

        await repo.saveCount(-1001, '2026-12-23', counter.count);
        await repo.recordCompletion(-1001, counter.count);
        // Survives "restart" (same DB read) and is per item + date.
        expect(await repo.countOn(-1001, '2026-12-23'), 3);
        expect(await repo.countOn(-1002, '2026-12-23'), 0);
        // Date rollover: a new local date starts at zero (D-12).
        expect(await repo.countOn(-1001, '2026-12-24'), 0);
        expect(await repo.history(), hasLength(1));

        // Manual reset returns previous count for undo; history kept.
        final previous = await repo.resetCount(-1001, '2026-12-23');
        expect(previous, 3);
        expect(await repo.countOn(-1001, '2026-12-23'), 0);
        await repo.restoreCount(-1001, '2026-12-23', previous);
        expect(await repo.countOn(-1001, '2026-12-23'), 3);
        expect(await repo.history(), hasLength(1));
      },
    );

    test('favourites toggle and persist', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = AdhkarRepository(db);
      expect(await repo.toggleFavorite(-1001), isTrue);
      expect(await repo.favoriteIds(), {-1001});
      expect(await repo.toggleFavorite(-1001), isFalse);
      expect(await repo.favoriteIds(), isEmpty);
    });
  });

  group('[AD-02] Qur\'anic adhkar seed pipeline (D-16)', () {
    test('validation refuses missing provenance/text/source/range', () {
      final base = jsonDecode(syntheticAdhkarSeed()) as Map<String, dynamic>;
      for (final key in ['version', 'source', 'licence', 'reviewed_by']) {
        final doc = Map<String, dynamic>.from(base)..remove(key);
        expect(
          () => parseAdhkarSeed(jsonEncode(doc)),
          throwsFormatException,
          reason: key,
        );
      }
      final withText =
          jsonDecode(syntheticAdhkarSeed()) as Map<String, dynamic>;
      (withText['entries'] as List).first['arabic_text'] = 'نص اختبار';
      expect(
        () => parseAdhkarSeed(jsonEncode(withText)),
        throwsFormatException,
      );
      final noSource =
          jsonDecode(syntheticAdhkarSeed()) as Map<String, dynamic>;
      (noSource['entries'] as List).first['source_reference'] = ' ';
      expect(
        () => parseAdhkarSeed(jsonEncode(noSource)),
        throwsFormatException,
      );
      final badRange =
          jsonDecode(syntheticAdhkarSeed()) as Map<String, dynamic>;
      (badRange['entries'] as List).first['end_ayah'] = 99;
      expect(
        () => parseAdhkarSeed(jsonEncode(badRange), ayahCounts: {1: 7}),
        throwsFormatException,
      );
    });

    test(
      'synthetic references import, resolve text, type/source kept',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        await insertSyntheticContent(db);
        final importer = AdhkarSeedImporter(db);
        // Synthetic seed refused without the explicit test flag.
        await expectLater(
          importer.importSeedJson(syntheticAdhkarSeed()),
          throwsFormatException,
        );
        final count = await importer.importSeedJson(
          syntheticAdhkarSeed(),
          allowSyntheticForTests: true,
        );
        expect(count, 2);
        final repo = AdhkarRepository(db);
        final morning = await repo.itemsInCategory('morning');
        expect(morning, hasLength(1));
        expect(morning.single.itemType, 'quranic');
        expect(morning.single.arabicText, isNull);
        expect(morning.single.sourceReference, contains('TEST ONLY'));
        expect(morning.single.repeatCount, 3);
        // Text resolves from ayahs (synthetic placeholder text).
        expect(await repo.quranicText(morning.single), contains('نص اختبار'));
        expect(await repo.referenceOf(morning.single), (1, 1, 2));
        // Re-import same version: no duplicates, counters stable.
        await repo.saveCount(morning.single.id, '2026-12-23', 2);
        await importer.importSeedJson(
          syntheticAdhkarSeed(),
          allowSyntheticForTests: true,
        );
        expect(await repo.seededItemCount(), 2);
        expect(await repo.countOn(morning.single.id, '2026-12-23'), 2);
        // Provenance recorded.
        final provenance = await ContentRepository(db)
            .setting('adhkar_seed_provenance');
        expect(provenance, contains('entries_sha256'));
      },
    );

    test('import refused while Mushaf content absent (honest wait)', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await expectLater(
        AdhkarSeedImporter(db)
            .importSeedJson(syntheticAdhkarSeed(syntheticFlag: false)),
        throwsFormatException,
      );
      expect(await AdhkarRepository(db).seededItemCount(), 0);
    });
  });

  group('[AD-04/NT-01] reminders engine logic', () {
    late AppDatabase db;
    late FakeGateway gateway;
    late Map<String, String> settings;
    late ReminderService service;
    ({String? start, String? end, String action}) quiet = (
      start: null,
      end: null,
      action: 'skip',
    );

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      gateway = FakeGateway();
      settings = {};
      quiet = (start: null, end: null, action: 'skip');
      service = ReminderService(
        db: db,
        gateway: gateway,
        readSetting: (k) async => settings[k],
        writeSetting: (k, v) async => settings[k] = v,
        quietHours: () => quiet,
      );
    });
    tearDown(() => db.close());

    test('permission requested only on first creation', () async {
      expect(gateway.permissionRequests, 0);
      await service.syncSchedule(); // app start: never asks
      expect(gateway.permissionRequests, 0);
      final granted = await service.createReminder(
        type: 'wird_daily',
        timeLocal: '07:00',
      );
      expect(granted, isTrue);
      expect(gateway.permissionRequests, 1);
      // Second creation (another type/time): no re-ask.
      await service.createReminder(type: 'adhkar_morning', timeLocal: '07:30');
      await service.createReminder(type: 'wird_daily', timeLocal: '21:00');
      expect(gateway.permissionRequests, 1);
      // Several rows per type allowed (D-15); all scheduled weekly.
      expect(gateway.scheduled.length, 21); // 3 reminders × 7 days
      // Delete/disable re-sync without asking.
      final rows = await RemindersRepository(db).all();
      await service.setEnabled(rows.first.id, false);
      await service.deleteReminder(rows.last.id);
      expect(gateway.permissionRequests, 1);
    });

    test('denied permission still saves, never re-asks', () async {
      gateway.grant = false;
      final granted = await service.createReminder(
        type: 'revision_daily',
        timeLocal: '20:00',
      );
      expect(granted, isFalse);
      expect(await RemindersRepository(db).all(), hasLength(1));
      await service.createReminder(type: 'adhkar_evening', timeLocal: '19:00');
      expect(gateway.permissionRequests, 1);
    });

    test('days_mask selects weekdays (bit0=Mon..bit6=Sun)', () async {
      await service.createReminder(
        type: 'adhkar_after_prayer',
        timeLocal: '13:00',
        daysMask: (1 << 0) | (1 << 4), // Mon + Fri
      );
      expect(gateway.scheduled.map((o) => o.weekday).toSet(), {1, 5});
    });

    test('quiet hours skip incl overnight', () async {
      quiet = (start: '22:00', end: '06:00', action: 'skip');
      await service.createReminder(type: 'wird_daily', timeLocal: '23:30');
      expect(gateway.scheduled, isEmpty);
      await service.createReminder(type: 'adhkar_morning', timeLocal: '05:30');
      expect(gateway.scheduled, isEmpty);
      await service.createReminder(type: 'revision_daily', timeLocal: '12:00');
      expect(gateway.scheduled, hasLength(7));
    });

    test('quiet hours defer: evening to next morning, morning same day', () {
      // 23:30 inside 22:00–06:00 defers to NEXT day 06:00.
      expect(
        effectiveFiring(
          weekday: 5, // Friday
          timeLocal: '23:30',
          quietStart: '22:00',
          quietEnd: '06:00',
          quietAction: 'defer',
        ),
        (weekday: 6, time: '06:00'),
      );
      // Sunday evening wraps to Monday.
      expect(
        effectiveFiring(
          weekday: 7,
          timeLocal: '22:00',
          quietStart: '22:00',
          quietEnd: '06:00',
          quietAction: 'defer',
        ),
        (weekday: 1, time: '06:00'),
      );
      // 05:30 is the morning side: same day 06:00.
      expect(
        effectiveFiring(
          weekday: 5,
          timeLocal: '05:30',
          quietStart: '22:00',
          quietEnd: '06:00',
          quietAction: 'defer',
        ),
        (weekday: 5, time: '06:00'),
      );
      // Same-day quiet range defers within the day.
      expect(
        effectiveFiring(
          weekday: 2,
          timeLocal: '13:00',
          quietStart: '12:00',
          quietEnd: '14:00',
          quietAction: 'defer',
        ),
        (weekday: 2, time: '14:00'),
      );
      // Outside quiet hours: unchanged. Skip: null.
      expect(
        effectiveFiring(
          weekday: 2,
          timeLocal: '07:00',
          quietStart: '22:00',
          quietEnd: '06:00',
          quietAction: 'defer',
        ),
        (weekday: 2, time: '07:00'),
      );
      expect(
        effectiveFiring(
          weekday: 2,
          timeLocal: '23:00',
          quietStart: '22:00',
          quietEnd: '06:00',
          quietAction: 'skip',
        ),
        isNull,
      );
    });

    test('next occurrence is wall-clock exact across weeks/DST dates', () {
      const occ = ReminderOccurrence(
        reminderId: 1,
        type: 'wird_daily',
        weekday: DateTime.monday,
        hour: 7,
        minute: 30,
      );
      // 2026-12-23 is a Wednesday; next Monday 07:30 local fields.
      final next = nextOccurrence(occ, DateTime(2026, 12, 23, 12));
      expect(next.weekday, DateTime.monday);
      expect((next.hour, next.minute), (7, 30));
      expect(next.isAfter(DateTime(2026, 12, 23, 12)), isTrue);
      // Same-day earlier time rolls to next week.
      final sameDay = nextOccurrence(
        const ReminderOccurrence(
          reminderId: 1,
          type: 'wird_daily',
          weekday: DateTime.wednesday,
          hour: 7,
          minute: 0,
        ),
        DateTime(2026, 12, 23, 12),
      );
      expect(sameDay.day, 30);
    });

    test('TZDateTime keeps wall time across DST transitions', () {
      tz_data.initializeTimeZones();
      final newYork = tz.getLocation('America/New_York');
      // Spring forward 2026-03-08: 07:00 wall stays 07:00, offset -4.
      final spring = tz.TZDateTime(newYork, 2026, 3, 8, 7);
      expect(spring.hour, 7);
      expect(spring.timeZoneOffset, const Duration(hours: -4));
      // Fall back 2026-11-01: 07:00 wall stays 07:00, offset -5.
      final fall = tz.TZDateTime(newYork, 2026, 11, 1, 7);
      expect(fall.hour, 7);
      expect(fall.timeZoneOffset, const Duration(hours: -5));
      // Cairo (owner zone) has DST since 2023: last Fri Apr–Oct.
      final cairo = tz.getLocation('Africa/Cairo');
      expect(
        tz.TZDateTime(cairo, 2026, 1, 15, 7).timeZoneOffset,
        const Duration(hours: 2),
      );
      expect(
        tz.TZDateTime(cairo, 2026, 7, 15, 7).timeZoneOffset,
        const Duration(hours: 3),
      );
    });

    test('gentle copy exists for every type in both languages', () {
      for (final type in reminderTypes.keys) {
        for (final english in [false, true]) {
          final copy = reminderCopy(type, english: english);
          expect(copy.title, isNotEmpty);
          expect(copy.body, isNotEmpty);
        }
      }
    });
  });

  group('[ST-01] settings survive restart', () {
    test('language/theme/text scale/retention/hijri/quiet/vibration', () async {
      final dir = await Directory.systemTemp.createTemp('qc_st01');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/app.db');
      var db = AppDatabase(NativeDatabase(file));
      final repo = ContentRepository(db);
      await repo.setSetting('language', 'en');
      await repo.setSetting('theme_mode', 'dark');
      await repo.setSetting('ui_text_scale', '1.25');
      await repo.setSetting('reader_font_size', '34');
      await repo.setSetting('keep_recordings', 'true');
      await repo.setSetting('hijri_adjust_days', '2');
      await repo.setSetting('reminders_quiet_start', '22:00');
      await repo.setSetting('reminders_quiet_end', '06:00');
      await repo.setSetting('reminders_quiet_action', 'defer');
      await repo.setSetting('vibration_enabled', 'false');
      await db.close();

      db = AppDatabase(NativeDatabase(file));
      addTearDown(db.close);
      final container = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
      );
      addTearDown(container.dispose);
      final settings = await container.read(settingsProvider.future);
      expect(settings.language, 'en');
      expect(settings.themeMode.name, 'dark');
      expect(settings.uiTextScale, 1.25);
      expect(settings.readerFontSize, 34);
      expect(settings.keepRecordings, isTrue);
      expect(settings.hijriAdjustDays, 2);
      expect(settings.quietStart, '22:00');
      expect(settings.quietEnd, '06:00');
      expect(settings.quietAction, 'defer');
      expect(settings.vibrationEnabled, isFalse);
    });
  });

  group('[PR-06/ST-01] storage + full clear-all-data', () {
    test('sizes, scoped deletes, clear keeps content only', () async {
      final dir = await Directory.systemTemp.createTemp('qc_pr06');
      addTearDown(() => dir.delete(recursive: true));
      final audioDir = Directory('${dir.path}/audio')..createSync();
      final modelsDir = Directory('${dir.path}/models')..createSync();
      final recordingsDir = Directory('${dir.path}/recordings')..createSync();
      File('${audioDir.path}/001001.mp3').writeAsBytesSync(List.filled(100, 1));
      File('${modelsDir.path}/model.bin').writeAsBytesSync(List.filled(200, 2));
      File('${recordingsDir.path}/s1.wav')
          .writeAsBytesSync(List.filled(300, 3));

      final db = AppDatabase(NativeDatabase.memory());
      final recitationDb = RecitationDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      addTearDown(recitationDb.close);
      await insertSyntheticContent(db);
      await AdhkarSeedImporter(db)
          .importSeedJson(syntheticAdhkarSeed(), allowSyntheticForTests: true);
      final repo = ContentRepository(db);
      await repo.addBookmark(1);
      await repo.setSetting('language', 'en');
      final adhkar = AdhkarRepository(db);
      await adhkar.saveCount(-1001, '2026-12-23', 5);
      await adhkar.toggleFavorite(-1001);
      await adhkar.recordCompletion(-1001, 5);
      await RemindersRepository(db)
          .create(type: 'wird_daily', timeLocal: '07:00');
      await db
          .into(db.audioTracks)
          .insert(
            AudioTracksCompanion.insert(
              reciterId: 1,
              surahId: 1,
              ayahNumber: 1,
              remoteReference: 'test',
              downloadStatus: 'ready',
            ),
          );
      await db
          .into(db.modelAssets)
          .insert(
            ModelAssetsCompanion.insert(
              modelName: 'test',
              modelVersion: '0',
              localPath: '${modelsDir.path}/model.bin',
              checksum: 'x',
              licenseReference: 'test',
              installedAt: DateTime.utc(2026),
            ),
          );
      await recitationDb
          .into(recitationDb.recitationSessions)
          .insert(
            RecitationSessionsCompanion.insert(
              targetStartAyahId: 1,
              targetEndAyahId: 2,
              startedAt: DateTime.utc(2026),
            ),
          );

      final storage = StorageService(
        db: db,
        audioDir: audioDir,
        modelsDir: modelsDir,
        recordingsDir: recordingsDir,
      );
      final breakdown = await storage.breakdown();
      expect(breakdown.audioBytes, 100);
      expect(breakdown.modelBytes, 200);
      expect(breakdown.recordingBytes, 300);
      expect(breakdown.contentAyahs, greaterThan(0));
      expect(breakdown.adhkarItems, 2);

      final gateway = FakeGateway();
      await ClearAllDataService(
        db: db,
        recitationDb: recitationDb,
        storage: storage,
        notifications: gateway,
      ).clearAll();

      expect(gateway.cancelAllCalls, 1);
      expect(await repo.bookmarks(), isEmpty);
      expect(await repo.setting('language'), isNull);
      expect(await adhkar.countOn(-1001, '2026-12-23'), 0);
      expect(await adhkar.favoriteIds(), isEmpty);
      expect(await adhkar.history(), isEmpty);
      expect(await RemindersRepository(db).all(), isEmpty);
      // Cycle 1: catalog track rows stay with download state reset
      // (deleting them broke re-download until restart); the file
      // and every user-state field are gone.
      final tracks = await db.select(db.audioTracks).get();
      expect(tracks, isNotEmpty);
      expect(
        tracks.every(
          (t) =>
              t.downloadStatus == 'not_downloaded' &&
              t.localPath == null &&
              t.checksum == null,
        ),
        isTrue,
      );
      expect(await db.select(db.modelAssets).get(), isEmpty);
      expect(
        await recitationDb.select(recitationDb.recitationSessions).get(),
        isEmpty,
      );
      expect(audioDir.listSync(), isEmpty);
      expect(modelsDir.listSync(), isEmpty);
      expect(recordingsDir.listSync(), isEmpty);
      // Content stays: Mushaf ayahs + adhkar items (PR-06).
      expect(await db.select(db.ayahs).get(), isNotEmpty);
      expect(await adhkar.seededItemCount(), 2);
    });
  });

  group('Hijri ±2 + dates', () {
    test('adjustment moves the calculated date, clamped to ±2', () {
      final date = DateTime(2026, 12, 23);
      final base = hijriFromGregorian(date);
      final plus = hijriFromGregorian(date, adjustDays: 2);
      final minus = hijriFromGregorian(date, adjustDays: -2);
      final clamped = hijriFromGregorian(date, adjustDays: 99);
      expect(clamped.day, plus.day);
      expect(plus.day == base.day && plus.month == base.month, isFalse);
      expect(minus.day == base.day && minus.month == base.month, isFalse);
      expect(base.formatEn(), contains('AH'));
      expect(base.formatAr(), contains('هـ'));
    });

    test('numeric dates are day/month/year in both languages', () {
      final date = DateTime(2026, 1, 5);
      expect(numericDate(date, english: true), '5/1/2026');
      expect(numericDate(date, english: false), '٥/١/٢٠٢٦');
    });
  });

  group('[UI-01] English completeness (strings)', () {
    test('key English strings carry no Arabic; Arabic stays Arabic', () {
      final arabic = RegExp(r'[\u0600-\u06FF]');
      for (final value in [
        S.en.onboardingTitle,
        S.en.onboardingBody,
        S.en.menuSettings,
        S.en.remindersNote,
        S.en.adhkarPendingBody,
        S.en.deleteAllConfirmBody,
        S.en.privacyBody,
        S.en.storageBody,
        S.en.languageNote,
      ]) {
        expect(arabic.hasMatch(value), isFalse, reason: value);
        expect(value.trim(), isNotEmpty);
      }
      expect(arabic.hasMatch(S.ar.onboardingTitle), isTrue);
      // Language names stay in their own language by design.
      expect(S.en.languageArabic, 'العربية');
      expect(S.ar.languageEnglish, 'English');
    });
  });
}
