import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_companion/core/database/app_database.dart';
import 'package:quran_companion/core/database/recitation_database.dart';

void main() {
  test('[DB-01] main database creates §39 schema and persists rows', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await db
        .into(db.readingDays)
        .insert(
          ReadingDaysCompanion.insert(
            localDate: '2026-12-23',
            pagesRead: const Value(3),
            wirdUnit: const Value('pages'),
            wirdTargetValue: const Value(1),
            wirdCompleted: const Value(true),
          ),
        );
    await db
        .into(db.bookmarks)
        .insert(
          BookmarksCompanion.insert(
            ayahId: 1,
            createdAt: DateTime.utc(2026, 12, 23),
          ),
        );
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

    final days = await db.select(db.readingDays).get();
    expect(days.single.pagesRead, 3);
    expect(days.single.wirdCompleted, isTrue);
    expect(await db.select(db.bookmarks).get(), hasLength(1));
    expect(await db.select(db.khatmaPlans).get(), hasLength(1));
    expect(db.schemaVersion, 4);
  });

  test('[DB-01] recitation database is separate and cascades events', () async {
    final db = RecitationDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final sessionId = await db
        .into(db.recitationSessions)
        .insert(
          RecitationSessionsCompanion.insert(
            targetStartAyahId: 1,
            targetEndAyahId: 7,
            startedAt: DateTime.utc(2026, 12, 23),
          ),
        );
    await db
        .into(db.recitationEvents)
        .insert(
          RecitationEventsCompanion.insert(
            sessionId: sessionId,
            eventType: 'uncertain',
          ),
        );
    expect(await db.select(db.recitationEvents).get(), hasLength(1));

    await (db.delete(
      db.recitationSessions,
    )..where((t) => t.id.equals(sessionId))).go();
    expect(await db.select(db.recitationEvents).get(), isEmpty);
  });

  test('[DB-01] migration v1 -> v4 adds basmala_headers + paused + adhkar item_type, keeps data', () async {
    final dir = await Directory.systemTemp.createTemp('qc_db01');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/app.db');
    var db = AppDatabase(NativeDatabase(file));
    await db
        .into(db.bookmarks)
        .insert(
          BookmarksCompanion.insert(
            ayahId: 1,
            createdAt: DateTime.utc(2026, 12, 23),
            note: const Value('ملاحظة قبل الترحيل'),
          ),
        );
    // Simulate a v1 database: drop the v2 table and the v3
    // column, reset user_version.
    await db.customStatement('DROP TABLE basmala_headers');
    await db.customStatement(
      'ALTER TABLE memorization_progress DROP COLUMN paused',
    );
    await db.customStatement('ALTER TABLE adhkar DROP COLUMN item_type');
    await db.customStatement('PRAGMA user_version = 1');
    await db.close();

    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    expect(db.schemaVersion, 4);
    expect(await db.select(db.basmalaHeaders).get(), isEmpty);
    // v4 column exists with its default for new rows.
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
    final bookmarks = await db.select(db.bookmarks).get();
    expect(bookmarks.single.note, 'ملاحظة قبل الترحيل');
  });
}
