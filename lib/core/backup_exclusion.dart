/// OS-backup exclusions (spec §26.2, PR-04/PR-07).
///
/// Study data (bookmarks, notes, progress, adhkar history, settings)
/// is included in OS backup / device transfer. Recordings,
/// recitation sessions/events, downloaded audio and the recitation
/// model are excluded:
///
/// - Android: `res/xml/backup_rules.xml` (pre-API-31) and
///   `res/xml/data_extraction_rules.xml` (API 31+, cloud-backup and
///   device-transfer) exclude `app_flutter/recitation.db` (+ SQLite
///   side files) and the `audio/`, `recordings/` and `models/`
///   directories under the files dir.
/// - iOS: [ensureBackupExclusions] asks the native side
///   (`AppDelegate.swift`, channel `quran_companion/backup`) to set
///   `isExcludedFromBackup` on the same directories and on
///   `recitation.db` (+ side files), so SQLite side files are
///   covered too. The directories are created first so the flag is
///   set before any file lands in them; the flag on a directory
///   covers its contents.
///
/// On non-iOS platforms this only creates the directories (the
/// Android XML rules do the excluding). A missing native handler
/// never crashes startup; the failure is reported in the return
/// value so tests can assert the wiring.
library;

import 'dart:io';

import 'package:flutter/services.dart';

/// Method channel implemented in `ios/Runner/AppDelegate.swift`.
const backupExclusionChannel = MethodChannel('quran_companion/backup');

/// Support-directory names excluded from backup (§26.2).
const backupExcludedDirNames = ['recordings', 'audio', 'models'];

/// Recitation database file + SQLite side files (§26.2).
const backupExcludedFileNames = [
  'recitation.db',
  'recitation.db-wal',
  'recitation.db-shm',
  'recitation.db-journal',
];

/// Create the excluded directories under [supportDir] and, on iOS,
/// flag them and the recitation database files in [documentsDir]
/// with `isExcludedFromBackup`.
///
/// Returns the list of paths sent to the native side (empty on
/// non-iOS). [isIOS] and [channel] are injectable for tests.
Future<List<String>> ensureBackupExclusions({
  required Directory documentsDir,
  required Directory supportDir,
  bool? isIOS,
  MethodChannel channel = backupExclusionChannel,
}) async {
  final paths = <String>[];
  for (final name in backupExcludedDirNames) {
    final dir = Directory('${supportDir.path}/$name');
    await dir.create(recursive: true);
    paths.add(dir.path);
  }
  for (final name in backupExcludedFileNames) {
    paths.add('${documentsDir.path}/$name');
  }
  if (!(isIOS ?? Platform.isIOS)) return const [];
  try {
    await channel.invokeMethod<bool>('excludeFromBackup', paths);
  } on MissingPluginException {
    // Native handler absent (should not happen on iOS): startup
    // must not crash; PR-04/PR-07 device evidence stays pending.
    return const [];
  } on PlatformException {
    return const [];
  }
  return paths;
}
