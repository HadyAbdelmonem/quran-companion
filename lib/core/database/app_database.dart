import 'package:drift/drift.dart';

part 'app_database.g.dart';

/// Main database — schema source of truth is spec §39 (consolidated).
/// Content tables are seeded read-only at runtime (Phase 2); user study
/// tables are included in OS backup (§26.2); device tables are excluded
/// via platform backup rules (Phase 1 foundation, PR-04).

// ---- Content tables (§39.1) ----
class Surahs extends Table {
  IntColumn get id => integer()();
  TextColumn get nameAr => text()();
  TextColumn get nameTransliteration => text()();
  TextColumn get revelationType => text()();
  IntColumn get ayahCount => integer()();
  TextColumn get sourceVersion => text()();
  @override
  Set<Column> get primaryKey => {id};
}

class Ayahs extends Table {
  IntColumn get id => integer()();
  IntColumn get surahId => integer().references(Surahs, #id)();
  IntColumn get ayahNumber => integer()();
  TextColumn get canonicalText => text()();
  TextColumn get searchText => text()(); // derived imlaei only (§31)
  IntColumn get juzNumber => integer()();
  IntColumn get hizbNumber => integer()();
  IntColumn get pageNumber => integer()();
  IntColumn get lineStart => integer().nullable()();
  IntColumn get lineEnd => integer().nullable()();
  TextColumn get contentHash => text()();
  @override
  Set<Column> get primaryKey => {id};
}

class MushafPages extends Table {
  IntColumn get pageNumber => integer()();
  IntColumn get firstAyahId => integer()();
  IntColumn get lastAyahId => integer()();
  TextColumn get layoutAssetReference => text().nullable()();
  TextColumn get editionId => text()();
  @override
  Set<Column> get primaryKey => {pageNumber};
}

class Adhkar extends Table {
  IntColumn get id => integer()();
  TextColumn get category => text()();
  TextColumn get arabicText => text().nullable()(); // null = Qur'anic item
  TextColumn get translation => text().nullable()();
  TextColumn get sourceReference => text()();
  TextColumn get contentVersion => text()();
  IntColumn get repeatCount => integer()();
  IntColumn get sortOrder => integer()();
  IntColumn get startAyahId => integer().nullable()();
  IntColumn get endAyahId => integer().nullable()();
  // Phase 6 (schema v4, §11): distinguish Qur'anic verses,
  // prophetic supplications and general invocations in the UI.
  // Qur'anic seed items (D-16) are 'quranic'; the other types only
  // arrive with a licensed, reviewed source (D-05/AD-03).
  TextColumn get itemType => text().withDefault(const Constant('quranic'))();
  @override
  Set<Column> get primaryKey => {id};
}

/// Basmala surah headers (§26.1, schema v2): source-form strings from
/// the seed pipeline, one per surah except 1 and 9 (no rows for them).
/// Never copied from ayah 1:1 — surahs 95/97 have their own source form.
class BasmalaHeaders extends Table {
  IntColumn get surahId => integer()();
  TextColumn get headerText => text()();
  TextColumn get sourceVersion => text()();
  TextColumn get contentHash => text()();
  @override
  Set<Column> get primaryKey => {surahId};
}

/// Reserved for v1.1 tafsir (§38); ships empty and unused in v1.
class TafsirEntries extends Table {
  IntColumn get id => integer()();
  IntColumn get ayahId => integer()();
  TextColumn get sourceId => text()();
  TextColumn get body => text().named('text')();
  TextColumn get contentVersion => text()();
  @override
  Set<Column> get primaryKey => {id};
}

// ---- User study tables (§39.2, included in OS backup) ----
class Bookmarks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get ayahId => integer()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get label => text().nullable()();
  TextColumn get note => text().nullable()();
}

class ReadingProgress extends Table {
  IntColumn get id => integer()();
  IntColumn get lastAyahId => integer().nullable()();
  IntColumn get lastPageNumber => integer().nullable()();
  DateTimeColumn get updatedAt => dateTime()();
  @override
  Set<Column> get primaryKey => {id};
}

class ReadingDays extends Table {
  TextColumn get localDate => text()(); // YYYY-MM-DD local
  IntColumn get pagesRead => integer().withDefault(const Constant(0))();
  IntColumn get ayahsRead => integer().withDefault(const Constant(0))();
  IntColumn get secondsRead => integer().withDefault(const Constant(0))();
  TextColumn get wirdUnit => text().withDefault(const Constant('pages'))();
  IntColumn get wirdTargetValue => integer().withDefault(const Constant(1))();
  BoolColumn get wirdCompleted =>
      boolean().withDefault(const Constant(false))();
  @override
  Set<Column> get primaryKey => {localDate};
}

class ReadingEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get ayahId => integer().nullable()(); // page-level reads
  IntColumn get pageNumber => integer()();
  TextColumn get localDate => text()();
  DateTimeColumn get recordedAt => dateTime()();
}

class KhatmaPlans extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get startedOn => text()();
  IntColumn get startPage => integer()();
  IntColumn get targetDays => integer().nullable()();
  RealColumn get pagesPerDay => real()();
  TextColumn get status => text()(); // active/paused/completed
  TextColumn get completedOn => text().nullable()();
  TextColumn get pausedOn => text().nullable()();
  IntColumn get pausedDaysTotal => integer().withDefault(const Constant(0))();
}

class KhatmaReadPages extends Table {
  IntColumn get khatmaId =>
      integer().references(KhatmaPlans, #id, onDelete: KeyAction.cascade)();
  IntColumn get pageNumber => integer()(); // 1..604
  TextColumn get firstReadOn => text()();
  @override
  Set<Column> get primaryKey => {khatmaId, pageNumber};
}

class CompletedPages extends Table {
  IntColumn get pageNumber => integer()(); // 1..604, never pruned
  TextColumn get firstReadOn => text()();
  @override
  Set<Column> get primaryKey => {pageNumber};
}

class Achievements extends Table {
  TextColumn get id => text()(); // stable text ID, definitions in code
  DateTimeColumn get unlockedAt => dateTime()();
  @override
  Set<Column> get primaryKey => {id};
}

class FavoriteSurahs extends Table {
  IntColumn get surahId => integer()();
  DateTimeColumn get createdAt => dateTime()();
  @override
  Set<Column> get primaryKey => {surahId};
}

class MemorizationProgress extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get startAyahId => integer()();
  IntColumn get endAyahId => integer()();
  TextColumn get status => text()();
  DateTimeColumn get lastReviewedAt => dateTime().nullable()();
  TextColumn get nextReviewAt => text().nullable()(); // local date (§32)
  IntColumn get reviewCount => integer().withDefault(const Constant(0))();
  TextColumn get notes => text().nullable()();
  IntColumn get box => integer().nullable()();
  // Phase 5 (schema v3): paused targets leave the daily queue until
  // resumed; history and schedule are kept untouched.
  BoolColumn get paused => boolean().withDefault(const Constant(false))();
}

class MemorizationReviews extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get progressId => integer()();
  DateTimeColumn get reviewedAt => dateTime()();
  TextColumn get localDate => text()();
  TextColumn get grade => text()(); // good/hesitant/forgot
  TextColumn get method => text()(); // manual/self_check/ai_assisted
  IntColumn get boxBefore => integer().nullable()();
  TextColumn get nextReviewBefore => text().nullable()();
  IntColumn get sessionId => integer().nullable()(); // recitation.db, no FK
}

class AdhkarFavorites extends Table {
  IntColumn get dhikrId => integer()();
  DateTimeColumn get createdAt => dateTime()();
  @override
  Set<Column> get primaryKey => {dhikrId};
}

class AdhkarCounters extends Table {
  IntColumn get dhikrId => integer()();
  TextColumn get localDate => text()();
  IntColumn get count => integer().withDefault(const Constant(0))();
  @override
  Set<Column> get primaryKey => {dhikrId, localDate};
}

class AdhkarHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get dhikrId => integer()();
  DateTimeColumn get completedAt => dateTime()();
  IntColumn get count => integer()();
}

class Reminders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get type => text()(); // D-15 types
  TextColumn get timeLocal => text()(); // HH:MM
  IntColumn get daysMask => integer()(); // bit0=Mon .. bit6=Sun
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
}

class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  DateTimeColumn get updatedAt => dateTime()();
  @override
  Set<Column> get primaryKey => {key};
}

// ---- Device tables (§39.3, excluded from backup) ----
class Reciters extends Table {
  IntColumn get id => integer()();
  TextColumn get name => text()();
  TextColumn get source => text()();
  TextColumn get licenseReference => text()();
  TextColumn get metadata => text().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

class AudioTracks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get reciterId => integer()();
  IntColumn get surahId => integer()();
  IntColumn get ayahNumber => integer()();
  TextColumn get remoteReference => text()();
  TextColumn get localPath => text().nullable()();
  TextColumn get downloadStatus => text()();
  IntColumn get fileSize => integer().nullable()();
  IntColumn get bytesDownloaded => integer().withDefault(const Constant(0))();
  TextColumn get checksum => text().nullable()();
  IntColumn get durationMs => integer().nullable()();
  TextColumn get timingMetadataReference => text().nullable()();
  @override
  List<Set<Column>> get uniqueKeys => [
    {reciterId, surahId, ayahNumber},
  ];
}

class ModelAssets extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get modelName => text()();
  TextColumn get modelVersion => text()();
  TextColumn get localPath => text()();
  TextColumn get checksum => text()();
  TextColumn get licenseReference => text()();
  DateTimeColumn get installedAt => dateTime()();
}

@DriftDatabase(
  tables: [
    Surahs,
    Ayahs,
    MushafPages,
    BasmalaHeaders,
    Adhkar,
    TafsirEntries,
    Bookmarks,
    ReadingProgress,
    ReadingDays,
    ReadingEvents,
    KhatmaPlans,
    KhatmaReadPages,
    CompletedPages,
    Achievements,
    FavoriteSurahs,
    MemorizationProgress,
    MemorizationReviews,
    AdhkarFavorites,
    AdhkarCounters,
    AdhkarHistory,
    Reminders,
    Settings,
    Reciters,
    AudioTracks,
    ModelAssets,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      // Idempotent steps (Cycle 2): a crash after a step but before
      // the user_version bump must not wedge every later launch with
      // "duplicate column / table exists".
      Future<bool> tableExists(String name) async {
        final rows = await customSelect(
          "SELECT name FROM sqlite_master WHERE type='table' AND name=?",
          variables: [Variable.withString(name)],
        ).get();
        return rows.isNotEmpty;
      }

      Future<bool> columnExists(String table, String column) async {
        final rows = await customSelect('PRAGMA table_info($table)').get();
        return rows.any((r) => r.read<String>('name') == column);
      }

      // v1 -> v2 (Phase 2): basmala header content table (§26.1).
      // Content tables only; user data is untouched (§39.4).
      if (from < 2 && !await tableExists('basmala_headers')) {
        await m.createTable(basmalaHeaders);
      }
      // v2 -> v3 (Phase 5): memorization target pause flag.
      if (from < 3 && !await columnExists('memorization_progress', 'paused')) {
        await m.addColumn(memorizationProgress, memorizationProgress.paused);
      }
      // v3 -> v4 (Phase 6): adhkar item type (§11).
      if (from < 4 && !await columnExists('adhkar', 'item_type')) {
        await m.addColumn(adhkar, adhkar.itemType);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
