/// Storage management (spec §33 screen 19, ST-01) and the full
/// clear-all-local-data service (PR-06).
///
/// Sizes are measured from the actual files on disk (audio
/// downloads, recitation model, session recordings); content
/// (Mushaf/adhkar seed) is reported from the database and is
/// never deleted here. Every delete is explicit and scoped.
library;

import 'dart:io';

import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';
import '../../core/database/recitation_database.dart';
import '../../features/content/content_repository.dart';
import '../reminders/reminder_engine.dart';

class StorageBreakdown {
  const StorageBreakdown({
    required this.audioBytes,
    required this.audioFiles,
    required this.modelBytes,
    required this.modelFiles,
    required this.recordingBytes,
    required this.recordingFiles,
    required this.contentAyahs,
    required this.adhkarItems,
  });

  final int audioBytes;
  final int audioFiles;
  final int modelBytes;
  final int modelFiles;
  final int recordingBytes;
  final int recordingFiles;

  /// Seeded content counts (stays on clear-data, PR-06).
  final int contentAyahs;
  final int adhkarItems;

  int get totalUserBytes => audioBytes + modelBytes + recordingBytes;
}

Future<({int bytes, int files})> _dirSize(Directory? dir) async {
  if (dir == null || !await dir.exists()) return (bytes: 0, files: 0);
  var bytes = 0;
  var files = 0;
  try {
    await for (final entity in dir.list(recursive: true)) {
      if (entity is File) {
        try {
          bytes += await entity.length();
          files++;
        } on FileSystemException {
          // Vanished mid-scan / broken link (backup restore with
          // missing files, Cycle 2): count what is actually there.
        }
      }
    }
  } on FileSystemException {
    // Directory vanished mid-scan: report what was measured.
  }
  return (bytes: bytes, files: files);
}

/// Best-effort delete (Cycle 2): one undeletable entry must not
/// abort deleting the rest. Returns how many entries failed.
Future<int> _deleteDirContents(Directory? dir) async {
  if (dir == null || !await dir.exists()) return 0;
  var failures = 0;
  final entries = <FileSystemEntity>[];
  try {
    await for (final entity in dir.list()) {
      entries.add(entity);
    }
  } on FileSystemException {
    return 1;
  }
  for (final entity in entries) {
    try {
      await entity.delete(recursive: true);
    } on FileSystemException {
      failures++;
    }
  }
  return failures;
}

class StorageService {
  StorageService({
    required this.db,
    this.audioDir,
    this.modelsDir,
    this.recordingsDir,
    this.cancelDownloads,
  });

  final AppDatabase db;
  final Directory? audioDir;
  final Directory? modelsDir;
  final Directory? recordingsDir;

  /// Stops in-flight downloads before their files are deleted
  /// (Cycle 2), wired to the download manager by the provider.
  final Future<void> Function()? cancelDownloads;

  Future<int> _count(Expression<int> count, TableInfo table) async {
    final row = await (db.selectOnly(table)..addColumns([count])).getSingle();
    return row.read(count) ?? 0;
  }

  Future<StorageBreakdown> breakdown() async {
    final audio = await _dirSize(audioDir);
    final model = await _dirSize(modelsDir);
    final recordings = await _dirSize(recordingsDir);
    return StorageBreakdown(
      audioBytes: audio.bytes,
      audioFiles: audio.files,
      modelBytes: model.bytes,
      modelFiles: model.files,
      recordingBytes: recordings.bytes,
      recordingFiles: recordings.files,
      contentAyahs: await _count(db.ayahs.id.count(), db.ayahs),
      adhkarItems: await _count(db.adhkar.id.count(), db.adhkar),
    );
  }

  /// Delete downloaded audio files and reset track download state.
  /// Catalog rows stay (Cycle 1): deleting them broke re-download
  /// until restart; the checksum pin stays, as with deleteTrack (§44).
  Future<void> deleteAudioDownloads() async {
    await cancelDownloads?.call();
    await _deleteDirContents(audioDir);
    await db
        .update(db.audioTracks)
        .write(
          const AudioTracksCompanion(
            downloadStatus: Value('not_downloaded'),
            localPath: Value(null),
            fileSize: Value(null),
            bytesDownloaded: Value(0),
            durationMs: Value(null),
          ),
        );
  }

  /// Delete the recitation model files + registry rows.
  Future<void> deleteModel() async {
    await _deleteDirContents(modelsDir);
    await db.delete(db.modelAssets).go();
  }

  /// Delete recording files. Session rows keep their history with
  /// the audio path cleared by the caller when needed; here files
  /// only, matching the storage screen's scope label.
  Future<void> deleteRecordings() => _deleteDirContents(recordingsDir);
}

/// PR-06 full clear: every user table in both databases (incl.
/// v4/v4.1 tables, adhkar counters/favourites/history, reminders
/// and settings), download/model/recording FILES, and scheduled
/// notifications. Qur'an text and adhkar content rows stay.
class ClearAllDataService {
  ClearAllDataService({
    required this.db,
    this.recitationDb,
    this.storage,
    this.notifications,
    this.removeModel,
  });

  final AppDatabase db;
  final RecitationDatabase? recitationDb;
  final StorageService? storage;
  final NotificationsGateway? notifications;

  /// Engine-level model removal (adapter state) when available;
  /// file/row deletion happens via [storage] regardless.
  final Future<void> Function()? removeModel;

  Future<void> clearAll() async {
    // Every step is attempted even if an earlier one fails (Cycle
    // 2): a notification-cancel error must not leave all user data
    // in place, and a file error must not skip the tables. The
    // first failure is rethrown at the end so the UI never claims
    // a clean wipe that did not happen.
    Object? firstFailure;
    Future<void> attempt(Future<void> Function() step) async {
      try {
        await step();
      } catch (e) {
        firstFailure ??= e;
      }
    }

    // Notifications first: even if a later step fails, no reminder
    // fires for data the user asked to erase.
    await attempt(() async => notifications?.cancelAll());
    await attempt(
      () => ContentRepository(db).deleteAllUserData(recitationDb: recitationDb),
    );
    if (storage != null) {
      await attempt(storage!.deleteAudioDownloads);
      await attempt(storage!.deleteModel);
      await attempt(storage!.deleteRecordings);
    }
    if (removeModel != null) await attempt(removeModel!);
    if (firstFailure != null) throw firstFailure!;
  }
}
