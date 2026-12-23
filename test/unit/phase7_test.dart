/// Phase 7 hardening tests: backup exclusions (PR-04/PR-07
/// automated part), migration matrix completion (DB-01 v3->v4),
/// backup/restore simulation (§26.2), and VM-measurable
/// performance proxies (PF-01; device targets stay PENDING_HUMAN).
///
/// All data here is synthetic and labelled; no Qur'an/hadith/dhikr
/// text is typed (§27).
library;

import 'dart:io';

import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_companion/core/backup_exclusion.dart';
import 'package:quran_companion/core/database/app_database.dart';
import 'package:quran_companion/core/database/recitation_database.dart';
import 'package:quran_companion/features/search/search_logic.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('[PR-04] backup exclusions', () {
    test('iOS: dirs created, all §26.2 paths sent to native channel', () async {
      final tmp = await Directory.systemTemp.createTemp('qc_p7_backup');
      addTearDown(() => tmp.delete(recursive: true));
      final docs = Directory('${tmp.path}/Documents')..createSync();
      final support = Directory('${tmp.path}/Support')..createSync();
      List<Object?>? sent;
      const channel = MethodChannel('test/backup');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            expect(call.method, 'excludeFromBackup');
            sent = (call.arguments as List).cast<Object?>();
            return true;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null),
      );

      final paths = await ensureBackupExclusions(
        documentsDir: docs,
        supportDir: support,
        isIOS: true,
        channel: channel,
      );

      for (final name in backupExcludedDirNames) {
        expect(Directory('${support.path}/$name').existsSync(), isTrue);
        expect(paths, contains('${support.path}/$name'));
      }
      for (final name in backupExcludedFileNames) {
        expect(paths, contains('${docs.path}/$name'));
      }
      expect(sent, paths);
      // Study database must NOT be excluded (§26.2 include list).
      expect(paths.any((p) => p.endsWith('quran_companion.db')), isFalse);
    });

    test('non-iOS: dirs created, native channel untouched', () async {
      final tmp = await Directory.systemTemp.createTemp('qc_p7_backup2');
      addTearDown(() => tmp.delete(recursive: true));
      final paths = await ensureBackupExclusions(
        documentsDir: Directory('${tmp.path}/Documents'),
        supportDir: Directory('${tmp.path}/Support'),
        isIOS: false,
        channel: const MethodChannel('test/backup-unused'),
      );
      expect(paths, isEmpty);
      expect(Directory('${tmp.path}/Support/recordings').existsSync(), isTrue);
    });

    test('missing native handler never crashes startup', () async {
      final tmp = await Directory.systemTemp.createTemp('qc_p7_backup3');
      addTearDown(() => tmp.delete(recursive: true));
      final paths = await ensureBackupExclusions(
        documentsDir: Directory('${tmp.path}/Documents'),
        supportDir: Directory('${tmp.path}/Support'),
        isIOS: true,
        channel: const MethodChannel('test/backup-missing'),
      );
      expect(paths, isEmpty);
    });
  });

  test(
    '[DB-01] migration v3 -> v4 adds adhkar item_type, keeps data',
    () async {
      final tmp = await Directory.systemTemp.createTemp('qc_p7_mig');
      addTearDown(() => tmp.delete(recursive: true));
      final file = File('${tmp.path}/app.db');
      var db = AppDatabase(NativeDatabase(file));
      await db
          .into(db.bookmarks)
          .insert(
            BookmarksCompanion.insert(
              ayahId: 1,
              createdAt: DateTime.utc(2026, 12, 23),
              note: const Value('ملاحظة اختبار قبل الترحيل'),
            ),
          );
      await db
          .into(db.settings)
          .insert(
            SettingsCompanion.insert(
              key: 'language',
              value: 'ar',
              updatedAt: DateTime.utc(2026, 12, 23),
            ),
          );
      // Simulate v3: drop the v4 column, reset user_version.
      await db.customStatement('ALTER TABLE adhkar DROP COLUMN item_type');
      await db.customStatement('PRAGMA user_version = 3');
      await db.close();

      db = AppDatabase(NativeDatabase(file));
      addTearDown(db.close);
      expect(db.schemaVersion, 4);
      expect(
        (await db.select(db.bookmarks).get()).single.note,
        'ملاحظة اختبار قبل الترحيل',
      );
      expect((await db.select(db.settings).get()).single.value, 'ar');
      await db
          .into(db.adhkar)
          .insert(
            AdhkarCompanion.insert(
              id: const Value(1),
              category: 'morning',
              sourceReference: 'مرجع اختبار — TEST ONLY',
              contentVersion: 'test',
              repeatCount: 1,
              sortOrder: 0,
            ),
          );
      expect((await db.select(db.adhkar).get()).single.itemType, 'quranic');
    },
  );

  test('[PR-07] restore simulation: study DB copy restores data; '
      'excluded stores are separate files/dirs', () async {
    final tmp = await Directory.systemTemp.createTemp('qc_p7_restore');
    addTearDown(() => tmp.delete(recursive: true));
    final docs = Directory('${tmp.path}/old/Documents')
      ..createSync(recursive: true);
    final support = Directory('${tmp.path}/old/Support')
      ..createSync(recursive: true);
    await ensureBackupExclusions(
      documentsDir: docs,
      supportDir: support,
      isIOS: false,
    );
    final studyFile = File('${docs.path}/quran_companion.db');
    var db = AppDatabase(NativeDatabase(studyFile));
    await db
        .into(db.bookmarks)
        .insert(
          BookmarksCompanion.insert(
            ayahId: 42,
            createdAt: DateTime.utc(2026, 12, 23),
          ),
        );
    await db.close();
    final recDb = RecitationDatabase(
      NativeDatabase(File('${docs.path}/recitation.db')),
    );
    await recDb
        .into(recDb.recitationSessions)
        .insert(
          RecitationSessionsCompanion.insert(
            targetStartAyahId: 1,
            targetEndAyahId: 7,
            startedAt: DateTime.utc(2026, 12, 23),
          ),
        );
    await recDb.close();
    File('${support.path}/recordings/test.wav').writeAsStringSync('x');
    File('${support.path}/audio/test.mp3').writeAsStringSync('x');
    File('${support.path}/models/test.bin').writeAsStringSync('x');

    // Simulate OS restore honouring §26.2: only the study database
    // (and settings inside it) comes back; recitation.db and the
    // excluded directories do not.
    final newDocs = Directory('${tmp.path}/new/Documents')
      ..createSync(recursive: true);
    await studyFile.copy('${newDocs.path}/quran_companion.db');
    db = AppDatabase(
      NativeDatabase(File('${newDocs.path}/quran_companion.db')),
    );
    addTearDown(db.close);
    expect((await db.select(db.bookmarks).get()).single.ayahId, 42);
    expect(File('${newDocs.path}/recitation.db').existsSync(), isFalse);
  });

  group('[PF-01] VM performance proxies (synthetic, labelled)', () {
    // 6,236 synthetic labelled "ayahs" of synthetic Arabic-like
    // tokens — NOT Qur'an text (§27). Measures the Dart search
    // fallback; production uses the Rust bridge (same rules).
    final texts = List.generate(6236, (i) {
      final words = List.generate(12, (j) => 'كلمة${(i * 7 + j * 13) % 500}');
      return words.join(' ');
    });

    test('search over 6236 synthetic texts: median < 300 ms (§29)', () {
      // Warm-up, then median of 21 phrase + all-words searches.
      searchPhraseDart('كلمة0 كلمة13', texts);
      final samples = <int>[];
      for (var n = 0; n < 21; n++) {
        final sw = Stopwatch()..start();
        final hits = n.isEven
            ? searchPhraseDart('كلمة0 كلمة13', texts)
            : searchAllWordsDart('كلمة0 كلمة26', texts);
        sw.stop();
        expect(hits, isNotEmpty);
        samples.add(sw.elapsedMicroseconds);
      }
      samples.sort();
      final medianMs = samples[samples.length ~/ 2] / 1000;
      // ignore: avoid_print
      print(
        '[PF-01] synthetic search median: '
        '${medianMs.toStringAsFixed(2)} ms '
        '(min ${(samples.first / 1000).toStringAsFixed(2)}, '
        'max ${(samples.last / 1000).toStringAsFixed(2)})',
      );
      expect(medianMs, lessThan(300));
    });

    test('DB open + page query on 6236 synthetic rows', () async {
      final tmp = await Directory.systemTemp.createTemp('qc_p7_perf');
      addTearDown(() => tmp.delete(recursive: true));
      final file = File('${tmp.path}/perf.db');
      var db = AppDatabase(NativeDatabase(file));
      await db
          .into(db.surahs)
          .insert(
            SurahsCompanion.insert(
              id: const Value(1),
              nameAr: 'سورة اختبار',
              nameTransliteration: 'test',
              revelationType: 'test',
              ayahCount: 6236,
              sourceVersion: 'synthetic-test-only',
            ),
          );
      await db.batch((b) {
        b.insertAll(db.ayahs, [
          for (var i = 1; i <= 6236; i++)
            AyahsCompanion.insert(
              id: Value(i),
              surahId: 1,
              ayahNumber: i,
              canonicalText: 'نص اصطناعي للاختبار $i',
              searchText: 'نص اصطناعي للاختبار $i',
              juzNumber: 1,
              hizbNumber: 1,
              pageNumber: (i % 604) + 1,
              contentHash: 'synthetic-$i',
            ),
        ]);
      });
      await db.close();

      final sw = Stopwatch()..start();
      db = AppDatabase(NativeDatabase(file));
      final page =
          await (db.select(db.ayahs)
                ..where((t) => t.pageNumber.equals(42))
                ..orderBy([(t) => OrderingTerm.asc(t.id)]))
              .get();
      sw.stop();
      addTearDown(db.close);
      expect(page, isNotEmpty);
      // ignore: avoid_print
      print(
        '[PF-01] DB open + page query: ${sw.elapsedMilliseconds} ms '
        '(${page.length} rows, file ${await file.length()} bytes)',
      );
      expect(sw.elapsedMilliseconds, lessThan(2500));
    });
  });
}
