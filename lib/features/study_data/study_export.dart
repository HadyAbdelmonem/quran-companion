/// App-managed export/import of study data (Phase 9, D-09 v1.1
/// deferred item; scope = OS-backup scope §26.2, EX-01).
///
/// Included: bookmarks/notes, reading progress/days/events,
/// khatma plans + read pages, completed pages, achievements,
/// favorite surahs, memorization progress + reviews, adhkar
/// favorites/counters/history, reminders, allowlisted settings.
/// Excluded always: recordings, recitation sessions/events
/// (`recitation.db` is never read), downloaded audio, models,
/// Qur'an/adhkar/tafsir content, device tables. Memorization
/// reviews lose their `session_id` link on export (it points into
/// the excluded recitation database).
///
/// Format v1 is versioned JSON with a SHA-256 checksum over the
/// canonical encoding of `data`. Import validates the whole file
/// (types, ranges, enums, dates, caps, unknown keys) BEFORE any
/// write, then applies merge or replace in one transaction, so a
/// bad file changes nothing.
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';
import '../reminders/reminders.dart' show isValidClockTime, reminderTypes;

const studyExportFormat = 'quran-companion-study-export';
const studyExportVersion = 1;

/// Hard caps so a hostile/corrupt file cannot exhaust memory or
/// the database (EX-01). Real study data is far below these.
const maxStudyExportBytes = 16 * 1024 * 1024;
const _maxRowsPerTable = 200000;
const _maxTextLength = 20000;

/// Settings keys that may travel (§26.2 settings). Anything else —
/// notably `db_recovery_notice` (device-local state) — is dropped
/// on export and rejected on import.
const exportableSettingKeys = {
  'theme_mode',
  'reader_font_size',
  'wird_unit',
  'wird_target',
  'keep_recordings',
  'language',
  'vibration_enabled',
  'hijri_adjust_days',
  'reminders_quiet_start',
  'reminders_quiet_end',
  'reminders_quiet_action',
  'onboarding_seen',
  'immersive_reader',
  'review_queue_limit',
  'streak_counts_any_reading',
  'khatma_count_out_of_order',
  'ui_text_scale',
};

enum StudyImportMode { merge, replace }

class StudyExportException implements Exception {
  const StudyExportException(this.code, this.message);
  final String code;
  final String message;
  @override
  String toString() => 'StudyExportException($code): $message';
}

class StudyImportSummary {
  const StudyImportSummary(this.counts);
  final Map<String, int> counts;
  int get total => counts.values.fold(0, (a, b) => a + b);
}

/// Canonical JSON: sorted keys, no whitespace. The checksum is
/// over this encoding of the `data` object only.
String canonicalJson(Object? value) {
  if (value is Map) {
    final keys = value.keys.map((k) => '$k').toList()..sort();
    return '{${keys.map((k) => '${jsonEncode(k)}:${canonicalJson(value[k])}').join(',')}}';
  }
  if (value is List) return '[${value.map(canonicalJson).join(',')}]';
  return jsonEncode(value);
}

String studyDataChecksum(Map<String, Object?> data) =>
    sha256.convert(utf8.encode(canonicalJson(data))).toString();

class StudyDataService {
  const StudyDataService(this.db);
  final AppDatabase db;

  Future<Map<String, Object?>> exportData({DateTime? now}) async {
    final bookmarks = await db.select(db.bookmarks).get();
    final progress = await db.select(db.readingProgress).get();
    final days = await db.select(db.readingDays).get();
    final events = await db.select(db.readingEvents).get();
    final plans = await db.select(db.khatmaPlans).get();
    final planPages = await db.select(db.khatmaReadPages).get();
    final completed = await db.select(db.completedPages).get();
    final achievements = await db.select(db.achievements).get();
    final favorites = await db.select(db.favoriteSurahs).get();
    final memo = await db.select(db.memorizationProgress).get();
    final reviews = await db.select(db.memorizationReviews).get();
    final adhkarFav = await db.select(db.adhkarFavorites).get();
    final counters = await db.select(db.adhkarCounters).get();
    final history = await db.select(db.adhkarHistory).get();
    final reminders = await db.select(db.reminders).get();
    final settings = await db.select(db.settings).get();
    String iso(DateTime d) => d.toUtc().toIso8601String();
    final data = <String, Object?>{
      'bookmarks': [
        for (final b in bookmarks)
          {
            'ayah_id': b.ayahId,
            'created_at': iso(b.createdAt),
            'label': b.label,
            'note': b.note,
          },
      ],
      'reading_progress': progress.isEmpty
          ? null
          : {
              'last_ayah_id': progress.first.lastAyahId,
              'last_page_number': progress.first.lastPageNumber,
              'updated_at': iso(progress.first.updatedAt),
            },
      'reading_days': [
        for (final d in days)
          {
            'local_date': d.localDate,
            'pages_read': d.pagesRead,
            'ayahs_read': d.ayahsRead,
            'seconds_read': d.secondsRead,
            'wird_unit': d.wirdUnit,
            'wird_target_value': d.wirdTargetValue,
            'wird_completed': d.wirdCompleted,
          },
      ],
      'reading_events': [
        for (final e in events)
          {
            'ayah_id': e.ayahId,
            'page_number': e.pageNumber,
            'local_date': e.localDate,
            'recorded_at': iso(e.recordedAt),
          },
      ],
      // Plan ids are file-local: read pages reference the index of
      // their plan in this list, never a device database id.
      'khatma_plans': [
        for (final p in plans)
          {
            'started_on': p.startedOn,
            'start_page': p.startPage,
            'target_days': p.targetDays,
            'pages_per_day': p.pagesPerDay,
            'status': p.status,
            'completed_on': p.completedOn,
            'paused_on': p.pausedOn,
            'paused_days_total': p.pausedDaysTotal,
          },
      ],
      'khatma_read_pages': [
        for (final r in planPages)
          {
            'plan_index': plans.indexWhere((p) => p.id == r.khatmaId),
            'page_number': r.pageNumber,
            'first_read_on': r.firstReadOn,
          },
      ],
      'completed_pages': [
        for (final c in completed)
          {'page_number': c.pageNumber, 'first_read_on': c.firstReadOn},
      ],
      'achievements': [
        for (final a in achievements)
          {'id': a.id, 'unlocked_at': iso(a.unlockedAt)},
      ],
      'favorite_surahs': [
        for (final f in favorites)
          {'surah_id': f.surahId, 'created_at': iso(f.createdAt)},
      ],
      'memorization_progress': [
        for (final m in memo)
          {
            'start_ayah_id': m.startAyahId,
            'end_ayah_id': m.endAyahId,
            'status': m.status,
            'last_reviewed_at': m.lastReviewedAt == null
                ? null
                : iso(m.lastReviewedAt!),
            'next_review_at': m.nextReviewAt,
            'review_count': m.reviewCount,
            'notes': m.notes,
            'box': m.box,
            'paused': m.paused,
          },
      ],
      'memorization_reviews': [
        for (final r in reviews)
          {
            'progress_index': memo.indexWhere((m) => m.id == r.progressId),
            'reviewed_at': iso(r.reviewedAt),
            'local_date': r.localDate,
            'grade': r.grade,
            'method': r.method,
            'box_before': r.boxBefore,
            'next_review_before': r.nextReviewBefore,
            // session_id deliberately excluded (§26.2).
          },
      ],
      'adhkar_favorites': [
        for (final f in adhkarFav)
          {'dhikr_id': f.dhikrId, 'created_at': iso(f.createdAt)},
      ],
      'adhkar_counters': [
        for (final c in counters)
          {'dhikr_id': c.dhikrId, 'local_date': c.localDate, 'count': c.count},
      ],
      'adhkar_history': [
        for (final h in history)
          {
            'dhikr_id': h.dhikrId,
            'completed_at': iso(h.completedAt),
            'count': h.count,
          },
      ],
      'reminders': [
        for (final r in reminders)
          {
            'type': r.type,
            'time_local': r.timeLocal,
            'days_mask': r.daysMask,
            'enabled': r.enabled,
          },
      ],
      'settings': {
        for (final s in settings)
          if (exportableSettingKeys.contains(s.key)) s.key: s.value,
      },
    };
    return {
      'format': studyExportFormat,
      'version': studyExportVersion,
      'exported_at': iso(now ?? DateTime.now()),
      'app_schema_version': db.schemaVersion,
      'data': data,
      'checksum_sha256': studyDataChecksum(data),
    };
  }

  Future<String> exportJson({DateTime? now}) async =>
      const JsonEncoder.withIndent('  ').convert(await exportData(now: now));

  /// Validate [text] fully, then import. Throws
  /// [StudyExportException] with nothing written on any problem.
  Future<StudyImportSummary> importJson(
    String text, {
    required StudyImportMode mode,
  }) async {
    final parsed = parseAndValidateStudyExport(text);
    final data = parsed;
    final counts = <String, int>{};
    void count(String k, int n) => counts[k] = n;
    await db.transaction(() async {
      if (mode == StudyImportMode.replace) {
        // Study tables only; content/device tables untouched.
        await db.delete(db.memorizationReviews).go();
        await db.delete(db.khatmaReadPages).go();
        await db.delete(db.bookmarks).go();
        await db.delete(db.readingProgress).go();
        await db.delete(db.readingDays).go();
        await db.delete(db.readingEvents).go();
        await db.delete(db.khatmaPlans).go();
        await db.delete(db.completedPages).go();
        await db.delete(db.achievements).go();
        await db.delete(db.favoriteSurahs).go();
        await db.delete(db.memorizationProgress).go();
        await db.delete(db.adhkarFavorites).go();
        await db.delete(db.adhkarCounters).go();
        await db.delete(db.adhkarHistory).go();
        await db.delete(db.reminders).go();
        await (db.delete(
          db.settings,
        )..where((t) => t.key.isIn(exportableSettingKeys.toList()))).go();
      }
      final merge = mode == StudyImportMode.merge;

      // Bookmarks: dedupe exact tuple on merge.
      final existingBookmarks = merge
          ? (await db.select(db.bookmarks).get())
                .map(
                  (b) =>
                      '${b.ayahId}|${b.createdAt.toUtc().toIso8601String()}|${b.label}|${b.note}',
                )
                .toSet()
          : <String>{};
      var n = 0;
      for (final b in _rows(data, 'bookmarks')) {
        final key =
            '${b['ayah_id']}|${_dt(b['created_at']).toUtc().toIso8601String()}|${b['label']}|${b['note']}';
        if (!existingBookmarks.add(key)) continue;
        await db
            .into(db.bookmarks)
            .insert(
              BookmarksCompanion.insert(
                ayahId: b['ayah_id'] as int,
                createdAt: _dt(b['created_at']),
                label: Value(b['label'] as String?),
                note: Value(b['note'] as String?),
              ),
            );
        n++;
      }
      count('bookmarks', n);

      // Reading progress: newer wins on merge.
      final rp = data['reading_progress'] as Map<String, Object?>?;
      if (rp != null) {
        final current = await db.select(db.readingProgress).get();
        final incomingAt = _dt(rp['updated_at']);
        if (current.isEmpty ||
            !merge ||
            incomingAt.isAfter(current.first.updatedAt)) {
          await db
              .into(db.readingProgress)
              .insertOnConflictUpdate(
                ReadingProgressCompanion.insert(
                  id: const Value(1),
                  lastAyahId: Value(rp['last_ayah_id'] as int?),
                  lastPageNumber: Value(rp['last_page_number'] as int?),
                  updatedAt: incomingAt,
                ),
              );
          count('reading_progress', 1);
        } else {
          count('reading_progress', 0);
        }
      }

      // Reading days: per-day max/OR on merge (never lose credit).
      n = 0;
      for (final d in _rows(data, 'reading_days')) {
        final date = d['local_date'] as String;
        final existing = merge
            ? await (db.select(
                db.readingDays,
              )..where((t) => t.localDate.equals(date))).getSingleOrNull()
            : null;
        int mx(String k, int? old) {
          final v = d[k] as int;
          return old == null || v > old ? v : old;
        }

        await db
            .into(db.readingDays)
            .insertOnConflictUpdate(
              ReadingDaysCompanion.insert(
                localDate: date,
                pagesRead: Value(mx('pages_read', existing?.pagesRead)),
                ayahsRead: Value(mx('ayahs_read', existing?.ayahsRead)),
                secondsRead: Value(mx('seconds_read', existing?.secondsRead)),
                wirdUnit: Value(d['wird_unit'] as String),
                wirdTargetValue: Value(d['wird_target_value'] as int),
                wirdCompleted: Value(
                  (d['wird_completed'] as bool) ||
                      (existing?.wirdCompleted ?? false),
                ),
              ),
            );
        n++;
      }
      count('reading_days', n);

      // Reading events: dedupe exact tuple on merge.
      final existingEvents = merge
          ? (await db.select(db.readingEvents).get())
                .map(
                  (e) =>
                      '${e.ayahId}|${e.pageNumber}|${e.localDate}|${e.recordedAt.toUtc().toIso8601String()}',
                )
                .toSet()
          : <String>{};
      n = 0;
      for (final e in _rows(data, 'reading_events')) {
        final key =
            '${e['ayah_id']}|${e['page_number']}|${e['local_date']}|${_dt(e['recorded_at']).toUtc().toIso8601String()}';
        if (!existingEvents.add(key)) continue;
        await db
            .into(db.readingEvents)
            .insert(
              ReadingEventsCompanion.insert(
                ayahId: Value(e['ayah_id'] as int?),
                pageNumber: e['page_number'] as int,
                localDate: e['local_date'] as String,
                recordedAt: _dt(e['recorded_at']),
              ),
            );
        n++;
      }
      count('reading_events', n);

      // Khatma plans: match identical plan on merge, else insert.
      final planIds = <int>[];
      final existingPlans = merge
          ? await db.select(db.khatmaPlans).get()
          : <KhatmaPlan>[];
      for (final p in _rows(data, 'khatma_plans')) {
        KhatmaPlan? match;
        for (final e in existingPlans) {
          if (e.startedOn == p['started_on'] &&
              e.startPage == p['start_page'] &&
              e.targetDays == p['target_days'] &&
              e.pagesPerDay == (p['pages_per_day'] as num).toDouble() &&
              e.status == p['status']) {
            match = e;
            break;
          }
        }
        if (match != null) {
          planIds.add(match.id);
        } else {
          planIds.add(
            await db
                .into(db.khatmaPlans)
                .insert(
                  KhatmaPlansCompanion.insert(
                    startedOn: p['started_on'] as String,
                    startPage: p['start_page'] as int,
                    targetDays: Value(p['target_days'] as int?),
                    pagesPerDay: (p['pages_per_day'] as num).toDouble(),
                    status: p['status'] as String,
                    completedOn: Value(p['completed_on'] as String?),
                    pausedOn: Value(p['paused_on'] as String?),
                    pausedDaysTotal: Value(p['paused_days_total'] as int),
                  ),
                ),
          );
        }
      }
      count('khatma_plans', planIds.length);
      n = 0;
      for (final r in _rows(data, 'khatma_read_pages')) {
        final planId = planIds[r['plan_index'] as int];
        final page = r['page_number'] as int;
        final existing = merge
            ? await (db.select(db.khatmaReadPages)..where(
                    (t) =>
                        t.khatmaId.equals(planId) & t.pageNumber.equals(page),
                  ))
                  .getSingleOrNull()
            : null;
        final firstRead = existing == null
            ? r['first_read_on'] as String
            : (existing.firstReadOn.compareTo(r['first_read_on'] as String) <= 0
                  ? existing.firstReadOn
                  : r['first_read_on'] as String);
        await db
            .into(db.khatmaReadPages)
            .insertOnConflictUpdate(
              KhatmaReadPagesCompanion.insert(
                khatmaId: planId,
                pageNumber: page,
                firstReadOn: firstRead,
              ),
            );
        n++;
      }
      count('khatma_read_pages', n);

      n = 0;
      for (final c in _rows(data, 'completed_pages')) {
        final page = c['page_number'] as int;
        final existing = merge
            ? await (db.select(
                db.completedPages,
              )..where((t) => t.pageNumber.equals(page))).getSingleOrNull()
            : null;
        final firstRead = existing == null
            ? c['first_read_on'] as String
            : (existing.firstReadOn.compareTo(c['first_read_on'] as String) <= 0
                  ? existing.firstReadOn
                  : c['first_read_on'] as String);
        await db
            .into(db.completedPages)
            .insertOnConflictUpdate(
              CompletedPagesCompanion.insert(
                pageNumber: Value(page),
                firstReadOn: firstRead,
              ),
            );
        n++;
      }
      count('completed_pages', n);

      n = 0;
      for (final a in _rows(data, 'achievements')) {
        final existing = merge
            ? await (db.select(
                db.achievements,
              )..where((t) => t.id.equals(a['id'] as String))).getSingleOrNull()
            : null;
        final at = _dt(a['unlocked_at']);
        await db
            .into(db.achievements)
            .insertOnConflictUpdate(
              AchievementsCompanion.insert(
                id: a['id'] as String,
                unlockedAt: existing != null && existing.unlockedAt.isBefore(at)
                    ? existing.unlockedAt
                    : at,
              ),
            );
        n++;
      }
      count('achievements', n);

      n = 0;
      for (final f in _rows(data, 'favorite_surahs')) {
        await db
            .into(db.favoriteSurahs)
            .insert(
              FavoriteSurahsCompanion.insert(
                surahId: Value(f['surah_id'] as int),
                createdAt: _dt(f['created_at']),
              ),
              mode: InsertMode.insertOrIgnore,
            );
        n++;
      }
      count('favorite_surahs', n);

      // Memorization: match same range on merge (keep local row,
      // reviews still import against it); else insert.
      final memoIds = <int>[];
      final existingMemo = merge
          ? await db.select(db.memorizationProgress).get()
          : <MemorizationProgressData>[];
      for (final m in _rows(data, 'memorization_progress')) {
        MemorizationProgressData? match;
        for (final e in existingMemo) {
          if (e.startAyahId == m['start_ayah_id'] &&
              e.endAyahId == m['end_ayah_id']) {
            match = e;
            break;
          }
        }
        if (match != null) {
          memoIds.add(match.id);
        } else {
          memoIds.add(
            await db
                .into(db.memorizationProgress)
                .insert(
                  MemorizationProgressCompanion.insert(
                    startAyahId: m['start_ayah_id'] as int,
                    endAyahId: m['end_ayah_id'] as int,
                    status: m['status'] as String,
                    lastReviewedAt: Value(
                      m['last_reviewed_at'] == null
                          ? null
                          : _dt(m['last_reviewed_at']),
                    ),
                    nextReviewAt: Value(m['next_review_at'] as String?),
                    reviewCount: Value(m['review_count'] as int),
                    notes: Value(m['notes'] as String?),
                    box: Value(m['box'] as int?),
                    paused: Value(m['paused'] as bool),
                  ),
                ),
          );
        }
      }
      count('memorization_progress', memoIds.length);

      final existingReviews = merge
          ? (await db.select(db.memorizationReviews).get())
                .map(
                  (r) =>
                      '${r.progressId}|${r.reviewedAt.toUtc().toIso8601String()}|${r.grade}|${r.method}',
                )
                .toSet()
          : <String>{};
      n = 0;
      for (final r in _rows(data, 'memorization_reviews')) {
        final progressId = memoIds[r['progress_index'] as int];
        final key =
            '$progressId|${_dt(r['reviewed_at']).toUtc().toIso8601String()}|${r['grade']}|${r['method']}';
        if (!existingReviews.add(key)) continue;
        await db
            .into(db.memorizationReviews)
            .insert(
              MemorizationReviewsCompanion.insert(
                progressId: progressId,
                reviewedAt: _dt(r['reviewed_at']),
                localDate: r['local_date'] as String,
                grade: r['grade'] as String,
                method: r['method'] as String,
                boxBefore: Value(r['box_before'] as int?),
                nextReviewBefore: Value(r['next_review_before'] as String?),
                sessionId: const Value(null),
              ),
            );
        n++;
      }
      count('memorization_reviews', n);

      n = 0;
      for (final f in _rows(data, 'adhkar_favorites')) {
        await db
            .into(db.adhkarFavorites)
            .insert(
              AdhkarFavoritesCompanion.insert(
                dhikrId: Value(f['dhikr_id'] as int),
                createdAt: _dt(f['created_at']),
              ),
              mode: InsertMode.insertOrIgnore,
            );
        n++;
      }
      count('adhkar_favorites', n);

      n = 0;
      for (final c in _rows(data, 'adhkar_counters')) {
        final existing = merge
            ? await (db.select(db.adhkarCounters)..where(
                    (t) =>
                        t.dhikrId.equals(c['dhikr_id'] as int) &
                        t.localDate.equals(c['local_date'] as String),
                  ))
                  .getSingleOrNull()
            : null;
        final incoming = c['count'] as int;
        await db
            .into(db.adhkarCounters)
            .insertOnConflictUpdate(
              AdhkarCountersCompanion.insert(
                dhikrId: c['dhikr_id'] as int,
                localDate: c['local_date'] as String,
                count: Value(
                  existing == null || incoming > existing.count
                      ? incoming
                      : existing.count,
                ),
              ),
            );
        n++;
      }
      count('adhkar_counters', n);

      final existingHistory = merge
          ? (await db.select(db.adhkarHistory).get())
                .map(
                  (h) =>
                      '${h.dhikrId}|${h.completedAt.toUtc().toIso8601String()}|${h.count}',
                )
                .toSet()
          : <String>{};
      n = 0;
      for (final h in _rows(data, 'adhkar_history')) {
        final key =
            '${h['dhikr_id']}|${_dt(h['completed_at']).toUtc().toIso8601String()}|${h['count']}';
        if (!existingHistory.add(key)) continue;
        await db
            .into(db.adhkarHistory)
            .insert(
              AdhkarHistoryCompanion.insert(
                dhikrId: h['dhikr_id'] as int,
                completedAt: _dt(h['completed_at']),
                count: h['count'] as int,
              ),
            );
        n++;
      }
      count('adhkar_history', n);

      final existingReminders = merge
          ? (await db.select(db.reminders).get())
                .map((r) => '${r.type}|${r.timeLocal}|${r.daysMask}')
                .toSet()
          : <String>{};
      n = 0;
      for (final r in _rows(data, 'reminders')) {
        final key = '${r['type']}|${r['time_local']}|${r['days_mask']}';
        if (!existingReminders.add(key)) continue;
        await db
            .into(db.reminders)
            .insert(
              RemindersCompanion.insert(
                type: r['type'] as String,
                timeLocal: r['time_local'] as String,
                daysMask: r['days_mask'] as int,
                enabled: Value(r['enabled'] as bool),
              ),
            );
        n++;
      }
      count('reminders', n);

      final settings = (data['settings'] as Map).cast<String, Object?>();
      for (final e in settings.entries) {
        await db
            .into(db.settings)
            .insertOnConflictUpdate(
              SettingsCompanion.insert(
                key: e.key,
                value: e.value as String,
                updatedAt: DateTime.now(),
              ),
            );
      }
      count('settings', settings.length);
    });
    return StudyImportSummary(counts);
  }
}

List<Map<String, Object?>> _rows(Map<String, Object?> data, String key) =>
    (data[key] as List).cast<Map<String, Object?>>();

DateTime _dt(Object? v) => DateTime.parse(v as String);

Never _bad(String code, String message) =>
    throw StudyExportException(code, message);

/// Full validation of an export file. Returns the `data` map.
/// Unknown keys anywhere are rejected — in particular a file
/// smuggling `recordings`, `audio_tracks` or `model_assets`
/// sections fails instead of being silently half-imported.
Map<String, Object?> parseAndValidateStudyExport(String text) {
  if (utf8.encode(text).length > maxStudyExportBytes) {
    _bad('too_large', 'export file exceeds $maxStudyExportBytes bytes');
  }
  Object? root;
  try {
    root = jsonDecode(text);
  } catch (_) {
    _bad('not_json', 'file is not valid JSON');
  }
  if (root is! Map) _bad('not_object', 'root must be a JSON object');
  final map = root.cast<String, Object?>();
  const rootKeys = {
    'format',
    'version',
    'exported_at',
    'app_schema_version',
    'data',
    'checksum_sha256',
  };
  for (final k in map.keys) {
    if (!rootKeys.contains(k)) _bad('unknown_key', 'unknown root key: $k');
  }
  if (map['format'] != studyExportFormat) {
    _bad('bad_format', 'not a Quran Companion study export');
  }
  if (map['version'] != studyExportVersion) {
    _bad('bad_version', 'unsupported export version: ${map['version']}');
  }
  _checkDateTime(map['exported_at'], 'exported_at');
  final schema = map['app_schema_version'];
  if (schema is! int || schema < 1 || schema > 4) {
    _bad('bad_schema', 'unsupported app schema version: $schema');
  }
  if (map['data'] is! Map) _bad('bad_data', 'data must be an object');
  final data = (map['data'] as Map).cast<String, Object?>();
  final checksum = map['checksum_sha256'];
  if (checksum is! String || checksum != studyDataChecksum(data)) {
    _bad('bad_checksum', 'checksum mismatch — file is damaged or altered');
  }

  const dataKeys = {
    'bookmarks',
    'reading_progress',
    'reading_days',
    'reading_events',
    'khatma_plans',
    'khatma_read_pages',
    'completed_pages',
    'achievements',
    'favorite_surahs',
    'memorization_progress',
    'memorization_reviews',
    'adhkar_favorites',
    'adhkar_counters',
    'adhkar_history',
    'reminders',
    'settings',
  };
  for (final k in data.keys) {
    if (!dataKeys.contains(k)) {
      _bad('unknown_section', 'unknown/excluded section: $k');
    }
  }
  for (final k in dataKeys) {
    if (!data.containsKey(k)) _bad('missing_section', 'missing section: $k');
  }

  for (final b in _list(data, 'bookmarks')) {
    _keys(b, {'ayah_id', 'created_at', 'label', 'note'}, 'bookmarks');
    _ayahId(b['ayah_id']);
    _checkDateTime(b['created_at'], 'bookmarks.created_at');
    _optText(b['label']);
    _optText(b['note']);
  }
  final rp = data['reading_progress'];
  if (rp != null) {
    if (rp is! Map) _bad('bad_row', 'reading_progress must be object/null');
    final r = rp.cast<String, Object?>();
    _keys(r, {
      'last_ayah_id',
      'last_page_number',
      'updated_at',
    }, 'reading_progress');
    if (r['last_ayah_id'] != null) _ayahId(r['last_ayah_id']);
    if (r['last_page_number'] != null) _page(r['last_page_number']);
    _checkDateTime(r['updated_at'], 'reading_progress.updated_at');
    data['reading_progress'] = r;
  }
  for (final d in _list(data, 'reading_days')) {
    _keys(d, {
      'local_date',
      'pages_read',
      'ayahs_read',
      'seconds_read',
      'wird_unit',
      'wird_target_value',
      'wird_completed',
    }, 'reading_days');
    _localDate(d['local_date']);
    _intRange(d['pages_read'], 0, 604);
    _intRange(d['ayahs_read'], 0, 6236);
    _intRange(d['seconds_read'], 0, 86400 * 2);
    if (d['wird_unit'] != 'pages' && d['wird_unit'] != 'ayahs') {
      _bad('bad_enum', 'wird_unit: ${d['wird_unit']}');
    }
    _intRange(d['wird_target_value'], 1, 6236);
    _bool(d['wird_completed']);
  }
  for (final e in _list(data, 'reading_events')) {
    _keys(e, {
      'ayah_id',
      'page_number',
      'local_date',
      'recorded_at',
    }, 'reading_events');
    if (e['ayah_id'] != null) _ayahId(e['ayah_id']);
    _page(e['page_number']);
    _localDate(e['local_date']);
    _checkDateTime(e['recorded_at'], 'reading_events.recorded_at');
  }
  final plans = _list(data, 'khatma_plans');
  for (final p in plans) {
    _keys(p, {
      'started_on',
      'start_page',
      'target_days',
      'pages_per_day',
      'status',
      'completed_on',
      'paused_on',
      'paused_days_total',
    }, 'khatma_plans');
    _localDate(p['started_on']);
    _page(p['start_page']);
    if (p['target_days'] != null) _intRange(p['target_days'], 1, 3650);
    final ppd = p['pages_per_day'];
    if (ppd is! num || !ppd.isFinite || ppd <= 0 || ppd > 604) {
      _bad('bad_value', 'pages_per_day: $ppd');
    }
    if (!{'active', 'paused', 'completed'}.contains(p['status'])) {
      _bad('bad_enum', 'khatma status: ${p['status']}');
    }
    if (p['completed_on'] != null) _localDate(p['completed_on']);
    if (p['paused_on'] != null) _localDate(p['paused_on']);
    _intRange(p['paused_days_total'], 0, 36500);
  }
  for (final r in _list(data, 'khatma_read_pages')) {
    _keys(r, {'plan_index', 'page_number', 'first_read_on'}, 'khatma_pages');
    _intRange(r['plan_index'], 0, plans.isEmpty ? -1 : plans.length - 1);
    _page(r['page_number']);
    _localDate(r['first_read_on']);
  }
  for (final c in _list(data, 'completed_pages')) {
    _keys(c, {'page_number', 'first_read_on'}, 'completed_pages');
    _page(c['page_number']);
    _localDate(c['first_read_on']);
  }
  for (final a in _list(data, 'achievements')) {
    _keys(a, {'id', 'unlocked_at'}, 'achievements');
    final id = a['id'];
    if (id is! String ||
        id.isEmpty ||
        id.length > 64 ||
        !RegExp(r'^[a-z0-9_]+$').hasMatch(id)) {
      _bad('bad_value', 'achievement id: $id');
    }
    _checkDateTime(a['unlocked_at'], 'achievements.unlocked_at');
  }
  for (final f in _list(data, 'favorite_surahs')) {
    _keys(f, {'surah_id', 'created_at'}, 'favorite_surahs');
    _intRange(f['surah_id'], 1, 114);
    _checkDateTime(f['created_at'], 'favorite_surahs.created_at');
  }
  final memo = _list(data, 'memorization_progress');
  for (final m in memo) {
    _keys(m, {
      'start_ayah_id',
      'end_ayah_id',
      'status',
      'last_reviewed_at',
      'next_review_at',
      'review_count',
      'notes',
      'box',
      'paused',
    }, 'memorization_progress');
    _ayahId(m['start_ayah_id']);
    _ayahId(m['end_ayah_id']);
    if ((m['start_ayah_id'] as int) > (m['end_ayah_id'] as int)) {
      _bad('bad_range', 'memorization range inverted');
    }
    if (!{
      'new',
      'in_progress',
      'memorized',
      'needs_revision',
    }.contains(m['status'])) {
      _bad('bad_enum', 'memorization status: ${m['status']}');
    }
    if (m['last_reviewed_at'] != null) {
      _checkDateTime(m['last_reviewed_at'], 'last_reviewed_at');
    }
    if (m['next_review_at'] != null) _localDate(m['next_review_at']);
    _intRange(m['review_count'], 0, 1000000);
    _optText(m['notes']);
    if (m['box'] != null) _intRange(m['box'], 0, 20);
    _bool(m['paused']);
  }
  for (final r in _list(data, 'memorization_reviews')) {
    _keys(r, {
      'progress_index',
      'reviewed_at',
      'local_date',
      'grade',
      'method',
      'box_before',
      'next_review_before',
    }, 'memorization_reviews');
    _intRange(r['progress_index'], 0, memo.isEmpty ? -1 : memo.length - 1);
    _checkDateTime(r['reviewed_at'], 'reviews.reviewed_at');
    _localDate(r['local_date']);
    if (!{'good', 'hesitant', 'forgot'}.contains(r['grade'])) {
      _bad('bad_enum', 'grade: ${r['grade']}');
    }
    if (!{'manual', 'self_check', 'ai_assisted'}.contains(r['method'])) {
      _bad('bad_enum', 'method: ${r['method']}');
    }
    if (r['box_before'] != null) _intRange(r['box_before'], 0, 20);
    if (r['next_review_before'] != null) {
      _localDate(r['next_review_before']);
    }
  }
  for (final f in _list(data, 'adhkar_favorites')) {
    _keys(f, {'dhikr_id', 'created_at'}, 'adhkar_favorites');
    _intRange(f['dhikr_id'], 1, 1000000);
    _checkDateTime(f['created_at'], 'adhkar_favorites.created_at');
  }
  for (final c in _list(data, 'adhkar_counters')) {
    _keys(c, {'dhikr_id', 'local_date', 'count'}, 'adhkar_counters');
    _intRange(c['dhikr_id'], 1, 1000000);
    _localDate(c['local_date']);
    _intRange(c['count'], 0, 1000000);
  }
  for (final h in _list(data, 'adhkar_history')) {
    _keys(h, {'dhikr_id', 'completed_at', 'count'}, 'adhkar_history');
    _intRange(h['dhikr_id'], 1, 1000000);
    _checkDateTime(h['completed_at'], 'adhkar_history.completed_at');
    _intRange(h['count'], 0, 1000000);
  }
  for (final r in _list(data, 'reminders')) {
    _keys(r, {'type', 'time_local', 'days_mask', 'enabled'}, 'reminders');
    if (!reminderTypes.containsKey(r['type'])) {
      _bad('bad_enum', 'reminder type: ${r['type']}');
    }
    if (r['time_local'] is! String ||
        !isValidClockTime(r['time_local'] as String)) {
      _bad('bad_value', 'reminder time: ${r['time_local']}');
    }
    _intRange(r['days_mask'], 1, 127);
    _bool(r['enabled']);
  }
  final settings = data['settings'];
  if (settings is! Map) _bad('bad_row', 'settings must be an object');
  for (final e in settings.entries) {
    if (!exportableSettingKeys.contains(e.key)) {
      _bad('unknown_setting', 'setting not exportable: ${e.key}');
    }
    if (e.value is! String || (e.value as String).length > 200) {
      _bad('bad_value', 'setting value: ${e.key}');
    }
  }
  data['settings'] = settings.cast<String, Object?>();
  return data;
}

List<Map<String, Object?>> _list(Map<String, Object?> data, String key) {
  final v = data[key];
  if (v is! List) _bad('bad_section', '$key must be a list');
  if (v.length > _maxRowsPerTable) _bad('too_many_rows', '$key too large');
  final rows = <Map<String, Object?>>[];
  for (final row in v) {
    if (row is! Map) _bad('bad_row', '$key row must be an object');
    rows.add(row.cast<String, Object?>());
  }
  data[key] = rows;
  return rows;
}

void _keys(Map<String, Object?> row, Set<String> allowed, String where) {
  for (final k in row.keys) {
    if (!allowed.contains(k)) _bad('unknown_key', '$where unknown key: $k');
  }
  for (final k in allowed) {
    if (!row.containsKey(k)) _bad('missing_key', '$where missing key: $k');
  }
}

void _intRange(Object? v, int min, int max) {
  if (v is! int || v < min || v > max) {
    _bad('bad_value', 'expected int in $min..$max, got $v');
  }
}

void _ayahId(Object? v) => _intRange(v, 1, 6236);
void _page(Object? v) => _intRange(v, 1, 604);

void _bool(Object? v) {
  if (v is! bool) _bad('bad_value', 'expected bool, got $v');
}

void _optText(Object? v) {
  if (v != null && (v is! String || v.length > _maxTextLength)) {
    _bad('bad_value', 'text too long or not a string');
  }
}

void _localDate(Object? v) {
  if (v is! String) _bad('bad_date', 'expected YYYY-MM-DD, got $v');
  final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(v);
  if (m == null) _bad('bad_date', 'expected YYYY-MM-DD, got $v');
  final y = int.parse(m.group(1)!);
  final mo = int.parse(m.group(2)!);
  final d = int.parse(m.group(3)!);
  final dt = DateTime.utc(y, mo, d);
  if (dt.year != y || dt.month != mo || dt.day != d || y < 2000 || y > 2100) {
    _bad('bad_date', 'not a real date: $v');
  }
}

void _checkDateTime(Object? v, String where) {
  if (v is! String || DateTime.tryParse(v) == null) {
    _bad('bad_datetime', '$where: $v');
  }
}
