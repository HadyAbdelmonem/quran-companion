/// Phase 9 tests: EX-01 study export/import, TF-01 tafsir
/// validation-only pipeline, WG-01 widget data path, search
/// hardening, UI-03 English completeness (tool/check_strings.py
/// runs in verify.sh; the fixed leaks are asserted here).
library;

import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_companion/core/database/app_database.dart';
import 'package:quran_companion/features/home/home_widget_service.dart';
import 'package:quran_companion/features/reader/share_ayah.dart';
import 'package:quran_companion/features/recitation/model_adapter.dart';
import 'package:quran_companion/features/search/search_logic.dart';
import 'package:quran_companion/features/study_data/study_export.dart';
import 'package:quran_companion/features/tafsir/tafsir_seed.dart';

Future<AppDatabase> seededDb() async {
  final db = AppDatabase(NativeDatabase.memory());
  await db
      .into(db.bookmarks)
      .insert(
        BookmarksCompanion.insert(
          ayahId: 42,
          createdAt: DateTime.utc(2026, 12, 20),
          label: const Value('synthetic label'),
          note: const Value('synthetic note'),
        ),
      );
  await db
      .into(db.readingProgress)
      .insert(
        ReadingProgressCompanion.insert(
          id: const Value(1),
          lastAyahId: const Value(42),
          lastPageNumber: const Value(10),
          updatedAt: DateTime.utc(2026, 12, 21),
        ),
      );
  await db
      .into(db.readingDays)
      .insert(
        ReadingDaysCompanion.insert(
          localDate: '2026-12-21',
          pagesRead: const Value(3),
          wirdCompleted: const Value(true),
        ),
      );
  final planId = await db
      .into(db.khatmaPlans)
      .insert(
        KhatmaPlansCompanion.insert(
          startedOn: '2026-12-01',
          startPage: 1,
          pagesPerDay: 20,
          status: 'active',
        ),
      );
  await db
      .into(db.khatmaReadPages)
      .insert(
        KhatmaReadPagesCompanion.insert(
          khatmaId: planId,
          pageNumber: 5,
          firstReadOn: '2026-12-02',
        ),
      );
  await db
      .into(db.completedPages)
      .insert(
        CompletedPagesCompanion.insert(
          pageNumber: const Value(5),
          firstReadOn: '2026-12-02',
        ),
      );
  await db
      .into(db.achievements)
      .insert(
        AchievementsCompanion.insert(
          id: 'first_page',
          unlockedAt: DateTime.utc(2026, 12, 2),
        ),
      );
  await db
      .into(db.favoriteSurahs)
      .insert(
        FavoriteSurahsCompanion.insert(
          surahId: const Value(36),
          createdAt: DateTime.utc(2026, 12, 3),
        ),
      );
  final memoId = await db
      .into(db.memorizationProgress)
      .insert(
        MemorizationProgressCompanion.insert(
          startAyahId: 1,
          endAyahId: 7,
          status: 'in_progress',
          reviewCount: const Value(2),
          box: const Value(1),
        ),
      );
  await db
      .into(db.memorizationReviews)
      .insert(
        MemorizationReviewsCompanion.insert(
          progressId: memoId,
          reviewedAt: DateTime.utc(2026, 12, 20),
          localDate: '2026-12-20',
          grade: 'good',
          method: 'self_check',
          sessionId: const Value(99), // recitation link: excluded
        ),
      );
  await db
      .into(db.adhkarFavorites)
      .insert(
        AdhkarFavoritesCompanion.insert(
          dhikrId: const Value(3),
          createdAt: DateTime.utc(2026, 12, 4),
        ),
      );
  await db
      .into(db.adhkarCounters)
      .insert(
        AdhkarCountersCompanion.insert(
          dhikrId: 3,
          localDate: '2026-12-21',
          count: const Value(17),
        ),
      );
  await db
      .into(db.adhkarHistory)
      .insert(
        AdhkarHistoryCompanion.insert(
          dhikrId: 3,
          completedAt: DateTime.utc(2026, 12, 20),
          count: 33,
        ),
      );
  await db
      .into(db.reminders)
      .insert(
        RemindersCompanion.insert(
          type: 'wird_daily',
          timeLocal: '07:30',
          daysMask: 127,
        ),
      );
  await db
      .into(db.settings)
      .insert(
        SettingsCompanion.insert(
          key: 'language',
          value: 'en',
          updatedAt: DateTime.utc(2026, 12, 1),
        ),
      );
  await db
      .into(db.settings)
      .insert(
        SettingsCompanion.insert(
          key: 'db_recovery_notice',
          value: 'device-local',
          updatedAt: DateTime.utc(2026, 12, 1),
        ),
      );
  // Device tables that must never travel (§26.2).
  await db
      .into(db.audioTracks)
      .insert(
        AudioTracksCompanion.insert(
          reciterId: 1,
          surahId: 1,
          ayahNumber: 1,
          remoteReference: 'synthetic',
          localPath: const Value('/private/audio.mp3'),
          downloadStatus: 'ready',
        ),
      );
  await db
      .into(db.modelAssets)
      .insert(
        ModelAssetsCompanion.insert(
          modelName: 'synthetic-model',
          modelVersion: '1',
          localPath: '/private/model.bin',
          checksum: 'x',
          licenseReference: 'synthetic',
          installedAt: DateTime.utc(2026, 12, 1),
        ),
      );
  return db;
}

void main() {
  test('[EX-01] export is versioned, checksummed, study-only', () async {
    final db = await seededDb();
    addTearDown(db.close);
    final json = await StudyDataService(db).exportJson();
    final root = jsonDecode(json) as Map<String, Object?>;
    expect(root['format'], studyExportFormat);
    expect(root['version'], 1);
    expect(root['checksum_sha256'], isA<String>());
    // Exclusions: no recordings/downloads/models/session links,
    // no device-local settings, no private paths.
    for (final forbidden in [
      'recordings',
      'audio_tracks',
      'model_assets',
      'recitation',
      'session_id',
      'db_recovery_notice',
      '/private/',
    ]) {
      expect(json.contains(forbidden), isFalse, reason: forbidden);
    }
    final data = parseAndValidateStudyExport(json);
    expect((data['bookmarks'] as List), hasLength(1));
    expect((data['settings'] as Map)['language'], 'en');
  });

  test('[EX-01] round-trip replace into a fresh database', () async {
    final source = await seededDb();
    addTearDown(source.close);
    final json = await StudyDataService(source).exportJson();
    final target = AppDatabase(NativeDatabase.memory());
    addTearDown(target.close);
    final summary = await StudyDataService(target)
        .importJson(json, mode: StudyImportMode.replace);
    expect(summary.total, greaterThan(10));
    expect(await target.select(target.bookmarks).get(), hasLength(1));
    expect((await target.select(target.readingDays).get()).single.pagesRead, 3);
    expect(await target.select(target.khatmaReadPages).get(), hasLength(1));
    final review =
        (await target.select(target.memorizationReviews).get()).single;
    expect(review.sessionId, isNull);
    expect(await target.select(target.reminders).get(), hasLength(1));
    final settings = await target.select(target.settings).get();
    expect(settings.map((s) => s.key), contains('language'));
    // Re-export of the imported data validates and matches counts.
    final again = await StudyDataService(target).exportJson();
    expect(
      (parseAndValidateStudyExport(again)['bookmarks'] as List),
      hasLength(1),
    );
  });

  test('[EX-01] merge is idempotent and never loses credit', () async {
    final db = await seededDb();
    addTearDown(db.close);
    final json = await StudyDataService(db).exportJson();
    final service = StudyDataService(db);
    await service.importJson(json, mode: StudyImportMode.merge);
    await service.importJson(json, mode: StudyImportMode.merge);
    expect(await db.select(db.bookmarks).get(), hasLength(1));
    expect(await db.select(db.readingEvents).get(), isEmpty);
    expect(await db.select(db.memorizationReviews).get(), hasLength(1));
    expect(await db.select(db.reminders).get(), hasLength(1));
    expect(await db.select(db.khatmaPlans).get(), hasLength(1));
    expect((await db.select(db.adhkarCounters).get()).single.count, 17);
  });

  test('[EX-01] tampered/foreign files refused, nothing written', () async {
    final source = await seededDb();
    addTearDown(source.close);
    final good = await StudyDataService(source).exportData();

    Map<String, Object?> mutated(void Function(Map<String, Object?>) edit) {
      final copy = jsonDecode(jsonEncode(good)) as Map<String, Object?>;
      edit(copy);
      // Re-checksum so validation reaches the semantic checks.
      copy['checksum_sha256'] = studyDataChecksum(
        (copy['data'] as Map).cast<String, Object?>(),
      );
      return copy;
    }

    final cases = <String, String>{
      'not json': 'hello',
      'wrong format': jsonEncode({...good, 'format': 'other'}),
      'bad checksum': jsonEncode({...good, 'checksum_sha256': 'deadbeef'}),
      'smuggled recordings': jsonEncode(
        mutated((c) => (c['data'] as Map)['recordings'] = []),
      ),
      'bad reminder type': jsonEncode(
        mutated(
          (c) => ((c['data'] as Map)['reminders'] as List).first['type'] =
              'fajr_prayer',
        ),
      ),
      'page out of range': jsonEncode(
        mutated(
          (c) =>
              ((c['data'] as Map)['completed_pages'] as List)
                      .first['page_number'] =
                  605,
        ),
      ),
      'inverted memorization range': jsonEncode(
        mutated(
          (c) =>
              ((c['data'] as Map)['memorization_progress'] as List)
                      .first['start_ayah_id'] =
                  100,
        ),
      ),
      'unknown setting': jsonEncode(
        mutated(
          (c) => ((c['data'] as Map)['settings'] as Map)['api_key'] = 'x',
        ),
      ),
      'fake date': jsonEncode(
        mutated(
          (c) =>
              ((c['data'] as Map)['reading_days'] as List).first['local_date'] =
                  '2026-02-30',
        ),
      ),
    };
    for (final entry in cases.entries) {
      final target = AppDatabase(NativeDatabase.memory());
      await expectLater(
        StudyDataService(target)
            .importJson(entry.value, mode: StudyImportMode.replace),
        throwsA(isA<StudyExportException>()),
        reason: entry.key,
      );
      expect(
        await target.select(target.bookmarks).get(),
        isEmpty,
        reason: '${entry.key}: nothing written',
      );
      await target.close();
    }
  });

  test('[TF-01] tafsir validator: provenance+checksum, no persistence', () {
    final entries = [
      const TafsirSeedEntry(
        surahId: 1,
        ayahNumber: 1,
        text: 'SYNTHETIC-PLACEHOLDER-1',
      ),
    ];
    Map<String, Object?> seed() => {
      'format': tafsirSeedFormat,
      'source_id': 'synthetic-source',
      'source_title': 'Synthetic placeholder (not a real book)',
      'publisher': 'Synthetic publisher',
      'licence_reference': 'SYNTHETIC-LICENCE-REF',
      'content_version': '0.0.0-test',
      'owner_approval': 'SYNTHETIC-APPROVAL-RECORD',
      'entries': [for (final e in entries) e.toJson()],
      'entries_sha256': tafsirEntriesChecksum(entries),
    };
    final parsed = validateTafsirSeed(jsonEncode(seed()));
    expect(parsed.entries, hasLength(1));
    // Missing licence / approval refused (§38 gates).
    for (final field in ['licence_reference', 'owner_approval']) {
      final bad = seed()..remove(field);
      expect(
        () => validateTafsirSeed(jsonEncode(bad)),
        throwsA(isA<TafsirSeedException>()),
        reason: field,
      );
    }
    // Tampered placeholder fails checksum; ayah bound enforced
    // when dataset counts are known.
    final tampered = seed();
    (tampered['entries'] as List).first['text'] = 'SYNTHETIC-ALTERED';
    expect(
      () => validateTafsirSeed(jsonEncode(tampered)),
      throwsA(isA<TafsirSeedException>()),
    );
    expect(
      () => validateTafsirSeed(jsonEncode(seed()), ayahCounts: {1: 0}),
      throwsA(isA<TafsirSeedException>()),
    );
  });

  test('[WG-01] widget payload is local numbers only, channel-safe', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final calls = <MethodCall>[];
    const channel = MethodChannel('test/widget');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return null;
        });
    const data = HomeWidgetData(
      wirdDone: 2,
      wirdTarget: 5,
      wirdUnit: 'pages',
      wirdCompleted: false,
      lastPage: 42,
      streak: 3,
      english: true,
    );
    await pushHomeWidgetData(data, channel: channel);
    expect(calls.single.method, 'updateWidget');
    final args = (calls.single.arguments as Map).cast<String, Object?>();
    expect(args['lastPage'], 42);
    expect(args.keys, isNot(contains('ayahText')));
    // Missing native host never throws into the home screen.
    await pushHomeWidgetData(data, channel: const MethodChannel('test/absent'));
  });

  test('[SR-08] search hardening: punctuation, digits, bidi controls', () {
    expect(normalizeSearchTextDart('كتاب، قلم؟'), 'كتاب قلم');
    expect(normalizeSearchTextDart('صفحة ٤٢'), 'صفحه 42');
    expect(normalizeSearchTextDart('\u202Eكتاب\uFEFF'), 'كتاب');
    expect(searchPhraseDart('one, two!', ['synthetic one two']), [0]);
  });

  test('[UI-03] fixed English leaks have English counterparts', () {
    expect(kRecitationDisclaimerEn, contains('qualified teacher'));
    expect(
      formatAyahShare(
        canonicalText: 'SYNTHETIC',
        surahName: 'Synthetic',
        ayahNumber: 1,
        attribution: 'Quran Companion',
        english: true,
      ),
      contains('ayah 1'),
    );
  });
}
