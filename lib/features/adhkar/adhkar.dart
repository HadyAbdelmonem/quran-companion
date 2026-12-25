/// Adhkar DESIGN layer (DS-01 T-02/T-03/T-28/T-29) ahead of
/// Phase 6. Content is licensing-gated (D-05/D-16): NO dhikr text,
/// counts or references are typed from memory anywhere here. The
/// screens show clearly-labelled placeholder slots so the design
/// (categories, counter stopping at its target AD-01, per-item
/// per-date counters D-12, position, favorite, type/source fields)
/// can be judged; real items replace the slots once a licensed,
/// reviewed source lands (AD-02/AD-03 PENDING).
///
/// Placeholder slots use NEGATIVE dhikr ids in the user tables so
/// they can never collide with real seeded adhkar ids later, and
/// delete-all-data clears them like everything else (PR-06).
library;

import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';

class AdhkarCategory {
  const AdhkarCategory(this.id, this.titleAr, this.titleEn);
  final String id;
  final String titleAr;
  final String titleEn;
  String title({required bool english}) => english ? titleEn : titleAr;
}

/// T-28 categories (النوم included as the review suggested).
///
/// `after_fajr_maghrib` exists only because the count differs: the
/// three Quls are recited three times after Fajr and Maghrib and
/// once after the other prayers (owner decision, 25 Dec 2026). The
/// seed format has no per-item label field, so the split is a
/// category — no other screen or behaviour depends on it.
const adhkarCategories = <AdhkarCategory>[
  AdhkarCategory('morning', 'أذكار الصباح', 'Morning adhkar'),
  AdhkarCategory('evening', 'أذكار المساء', 'Evening adhkar'),
  AdhkarCategory('after_prayer', 'أذكار بعد الصلاة', 'After-prayer adhkar'),
  AdhkarCategory(
    'after_fajr_maghrib',
    'بعد الفجر والمغرب',
    'After Fajr and Maghrib',
  ),
  AdhkarCategory('general', 'أذكار عامة', 'General adhkar'),
  AdhkarCategory('sleep', 'أذكار النوم', 'Sleep adhkar'),
];

/// §11 item-type labels (Qur'anic / prophetic / general).
String adhkarTypeLabel(String itemType, {required bool english}) =>
    switch ((itemType, english)) {
      ('quranic', false) => 'آية قرآنية',
      ('quranic', true) => "Qur'anic verse",
      ('prophetic', false) => 'دعاء نبوي',
      ('prophetic', true) => 'Prophetic supplication',
      ('general', false) => 'ذكر عام',
      _ => 'General invocation',
    };

/// Design placeholder shape only: how many slots the mockup shows
/// («الذكر ٣ من ١٥», T-29) and a placeholder counter target so the
/// stop-at-target behaviour (AD-01) is demonstrable. These are NOT
/// content: no text, no claimed repeat count, no source.
const adhkarPlaceholderSlots = 15;
const adhkarPlaceholderTarget = 33;

int placeholderDhikrId(int categoryIndex, int slotIndex) =>
    -((categoryIndex + 1) * 1000 + slotIndex + 1);

/// Counter state machine (AD-01): counting stops AT the target;
/// extra taps change nothing. Reset is explicit (D-12).
class DhikrCounter {
  // Corrupt target (0/negative from a damaged row) clamps to 1
  // instead of throwing in clamp (Cycle 2).
  DhikrCounter({required int target, int initial = 0})
    : target = target < 1 ? 1 : target,
      count = initial.clamp(0, target < 1 ? 1 : target);

  final int target;
  int count;

  bool get isComplete => count >= target;

  /// Returns true when this tap newly completed the target.
  bool tap() {
    if (count >= target) return false;
    count++;
    return count >= target;
  }

  void reset() => count = 0;
}

class AdhkarRepository {
  AdhkarRepository(this.db);
  final AppDatabase db;

  /// Per-item, per-date persisted count (D-12/T-03): switching
  /// category never carries a count over; a new date starts at 0.
  Future<int> countOn(int dhikrId, String localDate) async {
    final row =
        await (db.select(db.adhkarCounters)..where(
              (t) => t.dhikrId.equals(dhikrId) & t.localDate.equals(localDate),
            ))
            .getSingleOrNull();
    return row?.count ?? 0;
  }

  Future<void> saveCount(int dhikrId, String localDate, int count) => db
      .into(db.adhkarCounters)
      .insertOnConflictUpdate(
        AdhkarCountersCompanion.insert(
          dhikrId: dhikrId,
          localDate: localDate,
          count: Value(count.clamp(0, 100000)),
        ),
      );

  Future<void> recordCompletion(int dhikrId, int count) => db
      .into(db.adhkarHistory)
      .insert(
        AdhkarHistoryCompanion.insert(
          dhikrId: dhikrId,
          completedAt: DateTime.now(),
          count: count.clamp(0, 100000),
        ),
      );

  Future<Set<int>> favoriteIds() async {
    final rows = await db.select(db.adhkarFavorites).get();
    return rows.map((r) => r.dhikrId).toSet();
  }

  Future<bool> toggleFavorite(int dhikrId) async {
    final existing = await (db.select(
      db.adhkarFavorites,
    )..where((t) => t.dhikrId.equals(dhikrId))).getSingleOrNull();
    if (existing != null) {
      await (db.delete(
        db.adhkarFavorites,
      )..where((t) => t.dhikrId.equals(dhikrId))).go();
      return false;
    }
    await db
        .into(db.adhkarFavorites)
        .insert(
          AdhkarFavoritesCompanion.insert(
            dhikrId: Value(dhikrId),
            createdAt: DateTime.now(),
          ),
        );
    return true;
  }

  /// Real seeded items for a category (empty while content is
  /// BLOCKED — the screen then shows the honest placeholder).
  Future<List<AdhkarData>> itemsInCategory(String category) =>
      (db.select(db.adhkar)
            ..where((t) => t.category.equals(category))
            ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
          .get();

  Future<int> seededItemCount() async =>
      (await db.select(db.adhkar).get()).length;

  /// Favourite seeded items, in seed order.
  Future<List<AdhkarData>> favoriteItems() async {
    final ids = await favoriteIds();
    if (ids.isEmpty) return const [];
    final rows =
        await (db.select(db.adhkar)
              ..where((t) => t.id.isIn(ids))
              ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
            .get();
    return rows;
  }

  /// Completion history, newest first (D-12).
  Future<List<AdhkarHistoryData>> history({int limit = 50}) =>
      (db.select(db.adhkarHistory)
            ..orderBy([(t) => OrderingTerm.desc(t.completedAt)])
            ..limit(limit.clamp(1, 500)))
          .get();

  /// Manual reset (D-12): returns the previous count so the UI
  /// can offer undo. History rows are kept — resetting today's
  /// counter never rewrites past completions.
  Future<int> resetCount(int dhikrId, String localDate) async {
    final previous = await countOn(dhikrId, localDate);
    await saveCount(dhikrId, localDate, 0);
    return previous;
  }

  /// Undo of [resetCount]: restore the exact previous count.
  Future<void> restoreCount(int dhikrId, String localDate, int count) =>
      saveCount(dhikrId, localDate, count);

  /// Display text for a Qur'anic item, resolved from the seeded
  /// ayahs (never typed here). Null when content is absent.
  Future<String?> quranicText(AdhkarData item) async {
    if (item.arabicText != null) return item.arabicText;
    final start = item.startAyahId;
    final end = item.endAyahId;
    if (start == null || end == null) return null;
    final rows =
        await (db.select(db.ayahs)
              ..where((t) => t.id.isBetweenValues(start, end))
              ..orderBy([(t) => OrderingTerm.asc(t.id)]))
            .get();
    if (rows.isEmpty) return null;
    return rows.map((a) => a.canonicalText).join(' ');
  }

  /// Reference label data for a Qur'anic item (surah:start-end).
  Future<(int, int, int)?> referenceOf(AdhkarData item) async {
    final start = item.startAyahId;
    final end = item.endAyahId;
    if (start == null || end == null) return null;
    final first = await (db.select(
      db.ayahs,
    )..where((t) => t.id.equals(start))).getSingleOrNull();
    final last = await (db.select(
      db.ayahs,
    )..where((t) => t.id.equals(end))).getSingleOrNull();
    if (first == null || last == null) return null;
    return (first.surahId, first.ayahNumber, last.ayahNumber);
  }
}
