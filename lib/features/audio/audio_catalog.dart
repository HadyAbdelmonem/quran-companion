/// Data-driven reciter catalog (spec D-04, §44; Phase 3).
///
/// Source facts verified 23 Dec 2026 in docs/phase0/AUDIO_SOURCE.md:
/// per-ayah files at https://everyayah.com/data/{folder}/{SSS}{AAA}.mp3,
/// MD5 manifest `000_checksum.md5` per folder, HTTP Range supported.
/// LICENCE: no app-use licence found — BLOCKED for public release.
/// Audio is never bundled or re-hosted; downloads are strictly
/// user-initiated, directly from everyayah.com, and the catalog is
/// replaceable data so a permitted source can swap in without touching
/// player/download logic.
library;

import 'dart:convert';

import 'package:drift/drift.dart' show InsertMode, Value;

import '../../core/database/app_database.dart';

/// How the basmala is stored for a reciter (§26.1, AU-05).
enum BasmalaRule {
  /// Basmala is inside the first-ayah file (Husary): play SSS001 as-is,
  /// never prepend anything (that would double it).
  insideFirstAyah,

  /// Separate SSS000.mp3 basmala file (Minshawi murattal): prepend once
  /// at surah start, except surahs 1 (basmala is 1:1) and 9 (none).
  separateFile,
}

class ReciterEntry {
  const ReciterEntry({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.folder,
    required this.bitrateKbps,
    required this.basmalaRule,
    required this.estimatedTotalBytes,
    this.isDefault = false,
  });

  final int id;
  final String nameAr;
  final String nameEn;
  String name({required bool english}) => english ? nameEn : nameAr;

  /// Source folder under the catalog base URL.
  final String folder;
  final int bitrateKbps;
  final BasmalaRule basmalaRule;

  /// Whole-Qur'an size estimate (server ZIP size, AUDIO_SOURCE §3).
  final int estimatedTotalBytes;
  final bool isDefault;

  String qualityLabel({required bool english}) =>
      english ? '$bitrateKbps kbps' : 'جودة $bitrateKbps';

  /// Average bytes per ayah file — only for pre-download estimates (§44).
  int get estimatedBytesPerAyah => estimatedTotalBytes ~/ totalAyahs;

  int estimateBytesForAyahs(int ayahCount) => estimatedBytesPerAyah * ayahCount;

  Map<String, Object?> toMetadata() => {
    'folder': folder,
    'bitrate_kbps': bitrateKbps,
    'basmala_rule': basmalaRule.name,
    'estimated_total_bytes': estimatedTotalBytes,
    'is_default': isDefault,
    'licence': 'BLOCKED for public release — written permission pending',
  };
}

const totalAyahs = 6236;

/// Ayah counts per surah (structural metadata only, no Qur'an text).
/// Source: everyayah.com/data/recitations.js `ayahCount` array,
/// verified 23 Dec 2026 (114 entries, sum 6236; AUDIO_SOURCE §1).
/// When the licensed content dataset is present its surah table is the
/// display source; these counts only size/structure audio downloads.
const ayahCounts = <int>[
  7, 286, 200, 176, 120, 165, 206, 75, 129, 109, 123, 111, 43, 52, 99, //
  128, 111, 110, 98, 135, 112, 78, 118, 64, 77, 227, 93, 88, 69, 60, //
  34, 30, 73, 54, 45, 83, 182, 88, 75, 85, 54, 53, 89, 59, 37, 35, //
  38, 29, 18, 45, 60, 49, 62, 55, 78, 96, 29, 22, 24, 13, 14, 11, 11, //
  18, 12, 12, 30, 52, 52, 44, 28, 28, 20, 56, 40, 31, 50, 40, 46, 42, //
  29, 19, 36, 25, 22, 17, 19, 26, 30, 20, 15, 21, 11, 8, 8, 19, 5, 8, //
  8, 11, 11, 8, 3, 9, 5, 4, 7, 3, 6, 3, 5, 4, 5, 6,
];

int ayahCountForSurah(int surah) => ayahCounts[surah - 1];

/// The shipped catalog. Husary 64 kbps is the default (smaller
/// downloads) — OWNER DECISION PENDING (64 vs 128), recorded in
/// PROJECT_STATUS; both stay available. Isti'adha playback is OFF by
/// default pending owner decision + listening verification (AU-03).
const audioCatalog = <ReciterEntry>[
  ReciterEntry(
    id: 1,
    nameAr: 'محمود خليل الحصري',
    nameEn: 'Mahmoud Khalil Al-Husary',
    folder: 'Husary_64kbps',
    bitrateKbps: 64,
    basmalaRule: BasmalaRule.insideFirstAyah,
    estimatedTotalBytes: 1230965926,
    isDefault: true,
  ),
  ReciterEntry(
    id: 2,
    nameAr: 'محمود خليل الحصري',
    nameEn: 'Mahmoud Khalil Al-Husary',
    folder: 'Husary_128kbps',
    bitrateKbps: 128,
    basmalaRule: BasmalaRule.insideFirstAyah,
    estimatedTotalBytes: 2473661710,
  ),
  ReciterEntry(
    id: 3,
    nameAr: 'محمد صديق المنشاوي',
    nameEn: 'Muhammad Siddiq Al-Minshawi',
    folder: 'Minshawy_Murattal_128kbps',
    bitrateKbps: 128,
    basmalaRule: BasmalaRule.separateFile,
    estimatedTotalBytes: 1667534510,
  ),
];

ReciterEntry get defaultReciter => audioCatalog.firstWhere((r) => r.isDefault);

ReciterEntry reciterById(int id) => audioCatalog.firstWhere((r) => r.id == id);

/// Only network destination for audio (PR-03 allowlist).
const audioBaseUrl = 'https://everyayah.com/data';

String audioFileName(int surah, int ayah) =>
    '${surah.toString().padLeft(3, '0')}${ayah.toString().padLeft(3, '0')}.mp3';

Uri trackUri(ReciterEntry reciter, int surah, int ayah, {Uri? base}) =>
    (base ?? Uri.parse(audioBaseUrl)).resolve(
      '${reciter.folder}/${audioFileName(surah, ayah)}',
    );

Uri manifestUri(ReciterEntry reciter, {Uri? base}) =>
    (base ?? Uri.parse(audioBaseUrl)).resolve(
      '${reciter.folder}/000_checksum.md5',
    );

/// Download states stored in audio_tracks.download_status.
abstract final class DownloadStatus {
  static const notDownloaded = 'not_downloaded';
  static const downloading = 'downloading';
  static const paused = 'paused';
  static const ready = 'ready';
  static const failed = 'failed';
}

/// Seed reciters + every audio_tracks row from the catalog (idempotent;
/// existing download state is preserved). Runs in one batch so a fresh
/// install gets the full structural catalog without network access.
Future<void> seedAudioCatalog(
  AppDatabase db, {
  List<ReciterEntry> catalog = audioCatalog,
  List<int> counts = ayahCounts,
}) async {
  await db.batch((b) {
    for (final r in catalog) {
      b.insert(
        db.reciters,
        RecitersCompanion.insert(
          id: Value(r.id),
          name: r.nameAr,
          source: 'everyayah.com/${r.folder}',
          licenseReference:
              'BLOCKED for public release — written permission pending '
              '(docs/phase0/AUDIO_SOURCE.md)',
          metadata: Value(jsonEncode(r.toMetadata())),
        ),
        mode: InsertMode.insertOrReplace,
      );
    }
  });
  // Tracks: insert-or-ignore keeps download state on re-seed.
  final existing = await db.select(db.audioTracks).get();
  final have = {
    for (final t in existing) (t.reciterId, t.surahId, t.ayahNumber),
  };
  await db.batch((b) {
    for (final r in catalog) {
      for (var surah = 1; surah <= counts.length; surah++) {
        // Ayah 0 = the separate basmala file where the rule needs one.
        final ayahs = <int>[
          if (r.basmalaRule == BasmalaRule.separateFile &&
              surah != 1 &&
              surah != 9)
            0,
          for (var a = 1; a <= counts[surah - 1]; a++) a,
        ];
        for (final ayah in ayahs) {
          if (have.contains((r.id, surah, ayah))) continue;
          b.insert(
            db.audioTracks,
            AudioTracksCompanion.insert(
              reciterId: r.id,
              surahId: surah,
              ayahNumber: ayah,
              remoteReference: trackUri(r, surah, ayah).toString(),
              downloadStatus: DownloadStatus.notDownloaded,
            ),
          );
        }
      }
    }
  });
}
