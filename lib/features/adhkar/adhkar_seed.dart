/// Qur'anic adhkar seed pipeline (spec D-16, §11, AD-02/AD-03).
///
/// The seed is REFERENCES ONLY: `surah_id`, `start_ayah`,
/// `end_ayah`, `repeat_count`, `category`, `source_reference`.
/// No dhikr/hadith/Qur'an text is ever typed here or in the seed —
/// the displayed text is resolved at runtime from the seeded
/// `ayahs` table (D-05: Qur'anic adhkar only until a licensed,
/// reviewed source is approved). Entries must come from a source
/// the owner supplies or approves; counts/references are never
/// filled from memory.
///
/// Validation is strict and honest: a seed without provenance
/// (source, licence/rights basis, reviewer, version), with a
/// missing source reference, an unknown category, an out-of-range
/// reference, or any embedded text field is refused whole.
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';
import 'adhkar.dart' show adhkarCategories;

const adhkarSeedFormat = 'quran-companion-adhkar-seed/1';

/// Item types (§11). The D-16 seed only carries Qur'anic items;
/// prophetic/general items arrive only with a licensed source
/// (D-05) through a future, separately reviewed pipeline.
const adhkarItemTypes = {'quranic', 'prophetic', 'general'};

class AdhkarSeedEntry {
  const AdhkarSeedEntry({
    required this.surahId,
    required this.startAyah,
    required this.endAyah,
    required this.repeatCount,
    required this.category,
    required this.sourceReference,
  });

  final int surahId;
  final int startAyah;
  final int endAyah;
  final int repeatCount;
  final String category;
  final String sourceReference;

  Map<String, Object?> toJson() => {
    'surah_id': surahId,
    'start_ayah': startAyah,
    'end_ayah': endAyah,
    'repeat_count': repeatCount,
    'category': category,
    'source_reference': sourceReference,
  };
}

class AdhkarSeed {
  const AdhkarSeed({
    required this.version,
    required this.source,
    required this.licence,
    required this.reviewedBy,
    required this.entries,
    required this.syntheticTestOnly,
  });

  final String version;

  /// Provenance: where the reference list came from.
  final String source;

  /// Rights basis for shipping the list (D-05).
  final String licence;

  /// Who reviewed wording/counts/references (AD-03).
  final String reviewedBy;
  final List<AdhkarSeedEntry> entries;

  /// Synthetic labelled fixtures for tests; refused at import
  /// unless the caller explicitly allows them (tests only).
  final bool syntheticTestOnly;

  /// SHA-256 over the canonical entry list, recorded on import so
  /// a changed seed is detectable (provenance, §39.4).
  String get entriesSha256 {
    final canonical = jsonEncode([for (final e in entries) e.toJson()]);
    return sha256.convert(utf8.encode(canonical)).toString();
  }
}

Never _refuse(String reason) =>
    throw FormatException('adhkar seed refused: $reason');

String _requiredString(Map<String, dynamic> doc, String key) {
  final value = doc[key];
  if (value is! String || value.trim().isEmpty || value.length > 1000) {
    _refuse(
      'missing, empty or oversized "$key" (provenance is required, D-16)',
    );
  }
  return value.trim();
}

const _entryFields = {
  'surah_id',
  'start_ayah',
  'end_ayah',
  'repeat_count',
  'category',
  'source_reference',
};

/// Parse + validate a seed document. [ayahCounts] (surah id ->
/// ayah count, from the seeded content) bounds every reference
/// when provided; without it only structural bounds apply and the
/// importer still resolves against `ayahs` before writing.
AdhkarSeed parseAdhkarSeed(String jsonText, {Map<int, int>? ayahCounts}) {
  final Object? decoded;
  try {
    decoded = jsonDecode(jsonText);
  } on FormatException catch (e) {
    _refuse('not valid JSON (${e.message})');
  }
  if (decoded is! Map<String, dynamic>) _refuse('root must be an object');
  final doc = decoded;
  if (doc['format'] != adhkarSeedFormat) {
    _refuse('unknown format: ${doc['format']}');
  }
  final version = _requiredString(doc, 'version');
  final source = _requiredString(doc, 'source');
  final licence = _requiredString(doc, 'licence');
  final reviewedBy = _requiredString(doc, 'reviewed_by');
  final rawEntries = doc['entries'];
  if (rawEntries is! List || rawEntries.isEmpty) {
    _refuse('"entries" must be a non-empty list');
  }
  if (rawEntries.length > 10000) {
    _refuse('"entries" beyond the 10000-entry structural cap');
  }
  final categories = {for (final c in adhkarCategories) c.id};
  final entries = <AdhkarSeedEntry>[];
  final seenEntries = <(int, int, int, String)>{};
  for (var i = 0; i < rawEntries.length; i++) {
    final raw = rawEntries[i];
    if (raw is! Map<String, dynamic>) _refuse('entry $i must be an object');
    // References only (D-16): any embedded text is refused, so a
    // seed can never smuggle unreviewed wording into the app.
    for (final forbidden in const [
      'arabic_text',
      'text',
      'translation',
      'dhikr',
      'hadith',
    ]) {
      if (raw.containsKey(forbidden)) {
        _refuse(
          'entry $i carries "$forbidden"; the seed is references '
          'only (D-16) — text comes from the ayahs table',
        );
      }
    }
    // Unknown fields refused (Cycle 2, matching the Python pipeline):
    // a seed must not smuggle unreviewed payload past the importer.
    final unknown = raw.keys.toSet().difference(_entryFields);
    if (unknown.isNotEmpty) {
      _refuse('entry $i: unknown fields ${unknown.toList()..sort()}');
    }
    int intField(String key) {
      final value = raw[key];
      if (value is! int) _refuse('entry $i: "$key" must be an integer');
      return value;
    }

    final surahId = intField('surah_id');
    final startAyah = intField('start_ayah');
    final endAyah = intField('end_ayah');
    final repeatCount = intField('repeat_count');
    final category = raw['category'];
    final sourceReference = raw['source_reference'];
    if (surahId < 1 || surahId > 114) {
      _refuse('entry $i: surah_id $surahId outside 1..114');
    }
    if (startAyah < 1 || endAyah < startAyah || endAyah > 286) {
      _refuse('entry $i: invalid ayah range $startAyah..$endAyah');
    }
    final maxAyah = ayahCounts?[surahId];
    if (maxAyah != null && endAyah > maxAyah) {
      _refuse(
        'entry $i: end_ayah $endAyah beyond surah $surahId '
        'ayah count $maxAyah',
      );
    }
    if (repeatCount < 1 || repeatCount > 1000) {
      _refuse('entry $i: repeat_count $repeatCount outside 1..1000');
    }
    if (category is! String || !categories.contains(category)) {
      _refuse('entry $i: unknown category "$category"');
    }
    if (sourceReference is! String ||
        sourceReference.trim().isEmpty ||
        sourceReference.length > 1000) {
      _refuse('entry $i: every item needs a source_reference (AD-02)');
    }
    // Exact duplicates refused (Cycle 2): the same item twice in one
    // category would double-count; another category is a distinct
    // item and stays allowed.
    final duplicateKey = (surahId, startAyah, endAyah, category);
    if (!seenEntries.add(duplicateKey)) {
      _refuse('entry $i: duplicate of an earlier entry in $category');
    }
    entries.add(
      AdhkarSeedEntry(
        surahId: surahId,
        startAyah: startAyah,
        endAyah: endAyah,
        repeatCount: repeatCount,
        category: category,
        sourceReference: sourceReference.trim(),
      ),
    );
  }
  return AdhkarSeed(
    version: version,
    source: source,
    licence: licence,
    reviewedBy: reviewedBy,
    entries: entries,
    syntheticTestOnly: doc['synthetic_test_only'] == true,
  );
}

/// Imports a validated seed into the `adhkar` content table,
/// resolving each reference to `ayahs` ids. Refuses (writing
/// nothing) when the Mushaf content is absent or a reference does
/// not resolve — the honest waiting state stays until both the
/// owner-approved seed AND the licensed content exist.
/// Re-importing the same version replaces that version's rows;
/// user counters/favourites/history are never touched (§39.4).
class AdhkarSeedImporter {
  AdhkarSeedImporter(this.db);
  final AppDatabase db;

  Future<int> importSeedJson(
    String jsonText, {
    bool allowSyntheticForTests = false,
  }) async {
    final ayahRows = await db.select(db.ayahs).get();
    if (ayahRows.isEmpty) {
      _refuse(
        'Mushaf content is absent (CT-02 BLOCKED); references '
        'cannot resolve to ayahs yet',
      );
    }
    final ayahIdByRef = <(int, int), int>{
      for (final a in ayahRows) (a.surahId, a.ayahNumber): a.id,
    };
    final ayahCounts = <int, int>{};
    for (final a in ayahRows) {
      final current = ayahCounts[a.surahId] ?? 0;
      if (a.ayahNumber > current) ayahCounts[a.surahId] = a.ayahNumber;
    }
    final seed = parseAdhkarSeed(jsonText, ayahCounts: ayahCounts);
    if (seed.syntheticTestOnly && !allowSyntheticForTests) {
      _refuse('synthetic TEST ONLY seed must never ship as content');
    }
    // Resolve everything before writing anything.
    final resolved = <(AdhkarSeedEntry, int, int)>[];
    for (final entry in seed.entries) {
      final startId = ayahIdByRef[(entry.surahId, entry.startAyah)];
      final endId = ayahIdByRef[(entry.surahId, entry.endAyah)];
      if (startId == null || endId == null) {
        _refuse(
          'reference ${entry.surahId}:${entry.startAyah}-'
          '${entry.endAyah} does not resolve in the seeded ayahs',
        );
      }
      resolved.add((entry, startId, endId));
    }
    final contentVersion = 'adhkar-seed/${seed.version}';
    await db.transaction(() async {
      await (db.delete(
        db.adhkar,
      )..where((t) => t.contentVersion.equals(contentVersion))).go();
      for (var i = 0; i < resolved.length; i++) {
        final (entry, startId, endId) = resolved[i];
        await db
            .into(db.adhkar)
            .insert(
              AdhkarCompanion.insert(
                // Deterministic ids per version+position keep
                // counters/favourites stable across re-imports of
                // the same version. Positive: placeholder slots
                // use negative ids and never collide.
                id: Value(_seedRowId(seed.version, i)),
                category: entry.category,
                arabicText: const Value(null), // Qur'anic item (§34)
                sourceReference: entry.sourceReference,
                contentVersion: contentVersion,
                repeatCount: entry.repeatCount,
                sortOrder: i,
                startAyahId: Value(startId),
                endAyahId: Value(endId),
                itemType: const Value('quranic'),
              ),
            );
      }
      // Provenance record (source/licence/reviewer/hash) for the
      // About screen and audits; not user data, but stored in
      // settings so clear-all-data resets it with everything else
      // while the content rows themselves stay (PR-06).
      final provenance = jsonEncode({
        'version': seed.version,
        'source': seed.source,
        'licence': seed.licence,
        'reviewed_by': seed.reviewedBy,
        'entries': seed.entries.length,
        'entries_sha256': seed.entriesSha256,
      });
      await db
          .into(db.settings)
          .insertOnConflictUpdate(
            SettingsCompanion.insert(
              key: 'adhkar_seed_provenance',
              value: provenance,
              updatedAt: DateTime.now(),
            ),
          );
    });
    return resolved.length;
  }

  int _seedRowId(String version, int index) {
    // Stable within a version string; different versions get
    // different id bands so an upgrade never silently reuses a
    // counter for a different item.
    final band =
        sha256
            .convert(utf8.encode(version))
            .bytes
            .take(3)
            .fold(0, (acc, b) => acc * 256 + b) %
        100000;
    return (band + 1) * 10000 + index + 1;
  }
}
