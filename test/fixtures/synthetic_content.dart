/// TEST ONLY synthetic fixture.
///
/// Every string here is a generated placeholder («نص اختبار…»,
/// «سورة اختبار…»), never Qur'an/hadith/dhikr text, and this file
/// lives under test/ only — it is never bundled or shipped as
/// content. It exists so reader/search/wird logic can be exercised
/// while the licensed dataset is BLOCKED (CT-02).
library;

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:quran_companion/core/database/app_database.dart';
import 'package:quran_companion/features/content/content_repository.dart';

/// (surah, ayahCount, page, juz, hizb) — mirrors the Python fixture.
const syntheticPlan = <(int, int, int, int, int)>[
  (1, 2, 1, 1, 1),
  (2, 3, 2, 1, 1),
  (9, 2, 3, 2, 2),
  (95, 2, 4, 3, 3),
  (97, 2, 5, 3, 3),
];

const _arDigits = '٠١٢٣٤٥٦٧٨٩';

String syntheticAyahText(int page, int ayah) =>
    'نص اختبار صفحة $page آية $ayah\u00A0${_arDigits[ayah]}';

/// Placeholder headers; 95/97 carry a shadda (U+0651) to exercise
/// the CT-06 source-form rule. No headers for surahs 1 and 9.
const syntheticHeaders = <int, String>{
  2: 'عنوان اختبار سورة اثنين',
  95: 'عنوانّ اختبار سورة خمسة وتسعين',
  97: 'عنوانّ اختبار سورة سبعة وتسعين',
};

/// Insert synthetic content directly (bypasses the seeder, which
/// rightly refuses synthetic seeds).
Future<void> insertSyntheticContent(AppDatabase db) async {
  var id = 1;
  for (final (surah, count, page, juz, hizb) in syntheticPlan) {
    await db
        .into(db.surahs)
        .insert(
          SurahsCompanion.insert(
            id: Value(surah),
            nameAr: 'سورة اختبار $surah',
            nameTransliteration: 'Test Surah $surah',
            revelationType: '',
            ayahCount: count,
            sourceVersion: 'synthetic-test-0',
          ),
        );
    for (var ayah = 1; ayah <= count; ayah++) {
      final text = syntheticAyahText(page, ayah);
      await db
          .into(db.ayahs)
          .insert(
            AyahsCompanion.insert(
              id: Value(id),
              surahId: surah,
              ayahNumber: ayah,
              canonicalText: text,
              searchText: 'نص اختبار صفحة $page اية $ayah كتاب مدرسة',
              juzNumber: juz,
              hizbNumber: hizb,
              pageNumber: page,
              lineStart: const Value(1),
              lineEnd: const Value(2),
              contentHash: ContentSeeder.sha256Hex(text),
            ),
          );
      id++;
    }
    await db
        .into(db.mushafPages)
        .insert(
          MushafPagesCompanion.insert(
            pageNumber: Value(page),
            firstAyahId: id - count,
            lastAyahId: id - 1,
            editionId: 'synthetic-test-0',
          ),
        );
  }
  for (final entry in syntheticHeaders.entries) {
    await db
        .into(db.basmalaHeaders)
        .insert(
          BasmalaHeadersCompanion.insert(
            surahId: Value(entry.key),
            headerText: entry.value,
            sourceVersion: 'synthetic-test-0',
            contentHash: ContentSeeder.sha256Hex(entry.value),
          ),
        );
  }
}

/// A seed-JSON document built from the synthetic strings, for testing
/// the importer's hash verification. Test-only; never written to
/// assets/. [syntheticFlag] stamps it as the pipeline would.
String syntheticSeedJson({bool syntheticFlag = false, bool tamper = false}) {
  final ayahs = <Map<String, dynamic>>[];
  final surahs = <Map<String, dynamic>>[];
  final pages = <Map<String, dynamic>>[];
  var id = 1;
  for (final (surah, count, page, juz, hizb) in syntheticPlan) {
    surahs.add({
      'id': surah,
      'name_ar': 'سورة اختبار $surah',
      'name_transliteration': 'Test Surah $surah',
      'revelation_type': '',
      'ayah_count': count,
      'source_version': 'synthetic-test-0',
    });
    for (var ayah = 1; ayah <= count; ayah++) {
      var text = syntheticAyahText(page, ayah);
      final hash = ContentSeeder.sha256Hex(text);
      if (tamper && id == 1) text = 'X${text.substring(1)}';
      ayahs.add({
        'id': id,
        'surah_id': surah,
        'ayah_number': ayah,
        'canonical_text': text,
        'search_text': 'نص اختبار صفحة $page اية $ayah',
        'juz_number': juz,
        'hizb_number': hizb,
        'page_number': page,
        'line_start': 1,
        'line_end': 2,
        'content_hash': hash,
      });
      id++;
    }
    pages.add({
      'page_number': page,
      'first_ayah_id': id - count,
      'last_ayah_id': id - 1,
      'layout_asset_reference': null,
      'edition_id': 'synthetic-test-0',
    });
  }
  final headers = [
    for (final e in syntheticHeaders.entries)
      {
        'surah_id': e.key,
        'header_text': e.value,
        'source_version': 'synthetic-test-0',
        'content_hash': ContentSeeder.sha256Hex(e.value),
      },
  ];
  // Dataset hash exactly as tool/content_pipeline.py computes it.
  final buffer = StringBuffer();
  for (final a in ayahs) {
    buffer
      ..write(
        ContentSeeder.sha256Hex(
          // Hash of the ORIGINAL text even when tampered, matching a
          // seed whose stored hashes no longer match its text.
          syntheticAyahText(
            syntheticPlan.firstWhere((p) => p.$1 == a['surah_id']).$3,
            a['ayah_number'] as int,
          ),
        ),
      )
      ..write('\n');
  }
  for (final h in headers) {
    buffer
      ..write('header:${h['surah_id']}:')
      ..write(h['content_hash'])
      ..write('\n');
  }
  return jsonEncode({
    'format': 'quran-companion-seed/1',
    'synthetic_test_only': syntheticFlag,
    'source_version': 'synthetic-test-0',
    'dataset_sha256': ContentSeeder.sha256Hex(buffer.toString()),
    'counts': {'surahs': 5, 'ayahs': 11, 'juz': 3, 'hizb': 3, 'pages': 5},
    'surahs': surahs,
    'ayahs': ayahs,
    'mushaf_pages': pages,
    'basmala_headers': headers,
  });
}
