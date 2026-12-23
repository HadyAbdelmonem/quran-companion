/// Session/event persistence in `recitation.db` (§26.2/§39.3:
/// excluded from backup), retention D-10 and session deletion PR-02.
library;

import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';

import '../../core/database/recitation_database.dart';
import 'recitation_models.dart';

class RecitationRepository {
  RecitationRepository(this.db, {required this.recordingsDir});

  final RecitationDatabase db;

  /// App-private `recordings/` directory (backup-excluded, §26.2).
  final Directory recordingsDir;

  Future<File> newRecordingFile(DateTime now) async {
    await recordingsDir.create(recursive: true);
    return File(
      '${recordingsDir.path}/session-${now.millisecondsSinceEpoch}.wav',
    );
  }

  Future<int> startSession({
    required PracticeRange range,
    required int targetStartAyahId,
    required int targetEndAyahId,
    required DateTime startedAt,
    String mode = 'self_check',
    String? modelVersion,
  }) => db
      .into(db.recitationSessions)
      .insert(
        RecitationSessionsCompanion.insert(
          targetStartAyahId: targetStartAyahId,
          targetEndAyahId: targetEndAyahId,
          startedAt: startedAt,
          surahId: Value(range.surah),
          fromAyah: Value(range.fromAyah),
          toAyah: Value(range.toAyah),
          mode: Value(mode),
          modelVersion: Value(modelVersion),
        ),
      );

  Future<void> completeSession(
    int sessionId, {
    required DateTime completedAt,
    String? audioLocalPath,
  }) => (db.update(db.recitationSessions)..where((t) => t.id.equals(sessionId)))
      .write(
        RecitationSessionsCompanion(
          completedAt: Value(completedAt),
          audioLocalPath: Value(audioLocalPath),
        ),
      );

  Future<RecitationSession?> sessionById(int id) => (db.select(
    db.recitationSessions,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<RecitationSession>> sessions() => (db.select(
    db.recitationSessions,
  )..orderBy([(t) => OrderingTerm.desc(t.startedAt)])).get();

  /// Persist one flag (self-mark or engine observation). The position
  /// is stored in `expected_text` as `surah:ayah:word` — a reference,
  /// never Qur'an text typed by hand.
  Future<int> addFlag(int sessionId, SessionFlag flag) => db
      .into(db.recitationEvents)
      .insert(
        RecitationEventsCompanion.insert(
          sessionId: sessionId,
          eventType: flag.category.id,
          expectedText: Value(
            '${flag.surah}:${flag.ayah}:${flag.wordIndex ?? ''}',
          ),
          confidence: Value(flag.confidence),
          startOffsetMs: Value(flag.startOffsetMs),
          endOffsetMs: Value(flag.endOffsetMs),
          reviewStatus: Value(
            flag.dismissed
                ? 'dismissed'
                : flag.uncertain
                ? 'uncertain'
                : 'active',
          ),
        ),
      );

  Future<List<SessionFlag>> flagsFor(int sessionId) async {
    final rows =
        await (db.select(db.recitationEvents)
              ..where((t) => t.sessionId.equals(sessionId))
              ..orderBy([(t) => OrderingTerm.asc(t.id)]))
            .get();
    return [for (final r in rows) _flagFromRow(r)];
  }

  SessionFlag _flagFromRow(RecitationEvent r) {
    final parts = (r.expectedText ?? '').split(':');
    int part(int i) => parts.length > i ? int.tryParse(parts[i]) ?? 0 : 0;
    return SessionFlag(
      eventId: r.id,
      category: FlagCategory.fromId(r.eventType),
      surah: part(0),
      ayah: part(1),
      wordIndex: parts.length > 2 ? int.tryParse(parts[2]) : null,
      confidence: r.confidence,
      startOffsetMs: r.startOffsetMs,
      endOffsetMs: r.endOffsetMs,
      dismissed: r.reviewStatus == 'dismissed',
      uncertain:
          r.reviewStatus == 'uncertain' ||
          r.eventType == FlagCategory.uncertain.id,
    );
  }

  /// Dismiss a mistaken flag (§8.4: user can correct the engine).
  Future<void> dismissFlag(int eventId) =>
      (db.update(
        db.recitationEvents,
      )..where((t) => t.id.equals(eventId))).write(
        const RecitationEventsCompanion(reviewStatus: Value('dismissed')),
      );

  Future<void> setGrade(int sessionId, SessionGrade grade) async {
    final session = await sessionById(sessionId);
    final summary = <String, Object?>{
      if (session?.summary != null)
        ...(jsonDecode(session!.summary!) as Map).cast<String, Object?>(),
      'grade': grade.id,
    };
    await (db.update(
      db.recitationSessions,
    )..where((t) => t.id.equals(sessionId))).write(
      RecitationSessionsCompanion(
        grade: Value(grade.id),
        summary: Value(jsonEncode(summary)),
      ),
    );
  }

  /// D-10 retention: delete this session's recording file and clear
  /// its path. The session row and flags stay as local history.
  Future<void> deleteRecording(int sessionId) async {
    final session = await sessionById(sessionId);
    final path = session?.audioLocalPath;
    if (path != null) {
      final file = File(path);
      if (await file.exists()) await file.delete();
      await (db.update(
        db.recitationSessions,
      )..where((t) => t.id.equals(sessionId))).write(
        const RecitationSessionsCompanion(audioLocalPath: Value(null)),
      );
    }
  }

  /// Next-start cleanup after a crash/force-close (D-10/RC-08): when
  /// «keep recordings» is off, every leftover recording file goes.
  /// Returns how many files were deleted.
  Future<int> cleanupLeftovers({required bool keepRecordings}) async {
    if (keepRecordings) return 0;
    var deleted = 0;
    final rows = await db.select(db.recitationSessions).get();
    for (final row in rows) {
      if (row.audioLocalPath != null) {
        final file = File(row.audioLocalPath!);
        if (await file.exists()) {
          await file.delete();
          deleted++;
        }
        await (db.update(
          db.recitationSessions,
        )..where((t) => t.id.equals(row.id))).write(
          const RecitationSessionsCompanion(audioLocalPath: Value(null)),
        );
      }
    }
    // Orphan files with no session row (crash mid-recording).
    if (await recordingsDir.exists()) {
      await for (final entity in recordingsDir.list()) {
        if (entity is File) {
          await entity.delete();
          deleted++;
        }
      }
    }
    return deleted;
  }

  /// PR-02: deleting a session removes its rows and its audio file.
  Future<void> deleteSession(int sessionId) async {
    await deleteRecording(sessionId);
    await db.transaction(() async {
      await (db.delete(
        db.recitationEvents,
      )..where((t) => t.sessionId.equals(sessionId))).go();
      await (db.delete(
        db.recitationSessions,
      )..where((t) => t.id.equals(sessionId))).go();
    });
  }
}
