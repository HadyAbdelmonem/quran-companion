/// Tafsir pipeline — RESERVED, validation only (Phase 9, §38,
/// TF-01). Mirrors `tool/tafsir_pipeline.py`.
///
/// v1 ships without tafsir and without a dead tafsir button. This
/// validator exists so a future licensed, owner-approved book can
/// be checked before any import code is written: provenance
/// (named source, publisher, written licence reference, content
/// version, owner-approval record), per-ayah references with
/// duplicates rejected, and a SHA-256 manifest over the canonical
/// entries encoding. It NEVER writes to `tafsir_entries` — the
/// table stays empty until the §38 gates pass — and no tafsir
/// text is typed, paraphrased or generated here.
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../study_data/study_export.dart' show canonicalJson;

const tafsirSeedFormat = 'quran-companion-tafsir-seed/1';

class TafsirSeedEntry {
  const TafsirSeedEntry({
    required this.surahId,
    required this.ayahNumber,
    required this.text,
  });
  final int surahId;
  final int ayahNumber;
  final String text;

  Map<String, Object?> toJson() => {
    'surah_id': surahId,
    'ayah_number': ayahNumber,
    'text': text,
  };
}

class TafsirSeed {
  const TafsirSeed({
    required this.sourceId,
    required this.sourceTitle,
    required this.publisher,
    required this.licenceReference,
    required this.contentVersion,
    required this.ownerApproval,
    required this.entries,
  });
  final String sourceId;
  final String sourceTitle;
  final String publisher;
  final String licenceReference;
  final String contentVersion;
  final String ownerApproval;
  final List<TafsirSeedEntry> entries;
}

class TafsirSeedException implements Exception {
  const TafsirSeedException(this.reasons);
  final List<String> reasons;
  @override
  String toString() => 'TafsirSeedException: ${reasons.join('; ')}';
}

/// Checksum over entries sorted by (surah, ayah), canonical JSON —
/// identical construction to the Python pipeline.
String tafsirEntriesChecksum(List<TafsirSeedEntry> entries) {
  final sorted = [...entries]
    ..sort(
      (a, b) => a.surahId != b.surahId
          ? a.surahId.compareTo(b.surahId)
          : a.ayahNumber.compareTo(b.ayahNumber),
    );
  return sha256
      .convert(utf8.encode(canonicalJson([for (final e in sorted) e.toJson()])))
      .toString();
}

/// Validate a tafsir seed document. [ayahCounts] (surah -> ayah
/// count from the seeded dataset) additionally bounds ayah
/// numbers when content exists; while CT-02 is BLOCKED callers
/// pass null and only structural bounds apply. Throws
/// [TafsirSeedException] listing every refusal reason.
TafsirSeed validateTafsirSeed(String text, {Map<int, int>? ayahCounts}) {
  final errors = <String>[];
  Object? root;
  try {
    root = jsonDecode(text);
  } catch (_) {
    throw const TafsirSeedException(['not valid JSON']);
  }
  if (root is! Map) {
    throw const TafsirSeedException(['root must be a JSON object']);
  }
  final map = root.cast<String, Object?>();
  const rootKeys = {
    'format',
    'source_id',
    'source_title',
    'publisher',
    'licence_reference',
    'content_version',
    'owner_approval',
    'entries',
    'entries_sha256',
  };
  for (final k in map.keys) {
    if (!rootKeys.contains(k)) errors.add('unknown root key: $k');
  }
  if (map['format'] != tafsirSeedFormat) {
    errors.add('format must be $tafsirSeedFormat');
  }
  String provenance(String field) {
    final v = map[field];
    if (v is! String || v.trim().isEmpty) {
      errors.add('$field is required (provenance, §38)');
      return '';
    }
    if (v.length > 500) errors.add('$field too long');
    return v;
  }

  final sourceId = provenance('source_id');
  final sourceTitle = provenance('source_title');
  final publisher = provenance('publisher');
  final licence = provenance('licence_reference');
  final version = provenance('content_version');
  final approval = provenance('owner_approval');

  final rawEntries = map['entries'];
  final entries = <TafsirSeedEntry>[];
  if (rawEntries is! List || rawEntries.isEmpty) {
    errors.add('entries must be a non-empty list');
  } else {
    if (rawEntries.length > 6236) errors.add('too many entries');
    final seen = <String>{};
    for (var i = 0; i < rawEntries.length; i++) {
      final raw = rawEntries[i];
      if (raw is! Map) {
        errors.add('entries[$i] must be an object');
        continue;
      }
      final e = raw.cast<String, Object?>();
      for (final k in e.keys) {
        if (!{'surah_id', 'ayah_number', 'text'}.contains(k)) {
          errors.add('entries[$i] unknown key: $k');
        }
      }
      final surah = e['surah_id'];
      final ayah = e['ayah_number'];
      final body = e['text'];
      if (surah is! int || surah < 1 || surah > 114) {
        errors.add('entries[$i].surah_id out of range: $surah');
        continue;
      }
      if (ayah is! int || ayah < 1) {
        errors.add('entries[$i].ayah_number out of range: $ayah');
        continue;
      }
      final bound = ayahCounts?[surah];
      if (bound != null && ayah > bound) {
        errors.add('entries[$i] ayah $ayah beyond surah $surah count $bound');
        continue;
      }
      if (!seen.add('$surah:$ayah')) {
        errors.add('duplicate entry for $surah:$ayah');
        continue;
      }
      if (body is! String || body.trim().isEmpty) {
        errors.add('entries[$i].text must be non-empty');
        continue;
      }
      if (body.length > 20000) {
        errors.add('entries[$i].text too long');
        continue;
      }
      entries.add(
        TafsirSeedEntry(surahId: surah, ayahNumber: ayah, text: body),
      );
    }
  }
  if (entries.isNotEmpty &&
      map['entries_sha256'] != tafsirEntriesChecksum(entries)) {
    errors.add('entries_sha256 mismatch (damaged or altered seed)');
  }
  if (errors.isNotEmpty) throw TafsirSeedException(errors);
  return TafsirSeed(
    sourceId: sourceId,
    sourceTitle: sourceTitle,
    publisher: publisher,
    licenceReference: licence,
    contentVersion: version,
    ownerApproval: approval,
    entries: entries,
  );
}
