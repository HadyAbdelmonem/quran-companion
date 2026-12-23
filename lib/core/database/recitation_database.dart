import 'package:drift/drift.dart';

part 'recitation_database.g.dart';

/// Separate recitation database (§26.2/§39.3): sessions and events live
/// in an excluded-from-backup directory. Recordings never leave the
/// device (§8.5); retention follows D-10.
///
/// Schema v2 (Phase 4): the structural practice range (surah/from/to,
/// T-23) is stored directly so a session is meaningful even while the
/// licensed content dataset is absent (CT-02) and target ayah ids
/// cannot be resolved; `mode` distinguishes self-check from engine
/// analysis; `grade` holds the user's own جيد/متردد/نسيت (screen 12).
class RecitationSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get targetStartAyahId => integer()();
  IntColumn get targetEndAyahId => integer()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  TextColumn get modelVersion => text().nullable()();
  TextColumn get summary => text().nullable()();
  TextColumn get audioLocalPath => text().nullable()();
  // v2 columns (defaults keep v1 rows valid).
  IntColumn get surahId => integer().withDefault(const Constant(0))();
  IntColumn get fromAyah => integer().withDefault(const Constant(0))();
  IntColumn get toAyah => integer().withDefault(const Constant(0))();
  TextColumn get mode => text().withDefault(const Constant('self_check'))();
  TextColumn get grade => text().nullable()();
}

class RecitationEvents extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sessionId => integer().references(
    RecitationSessions,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get eventType => text()(); // §8.4 taxonomy
  TextColumn get expectedText => text().nullable()();
  TextColumn get recognizedText => text().nullable()();
  RealColumn get confidence => real().nullable()();
  IntColumn get startOffsetMs => integer().nullable()();
  IntColumn get endOffsetMs => integer().nullable()();
  TextColumn get reviewStatus => text().nullable()();
}

@DriftDatabase(tables: [RecitationSessions, RecitationEvents])
class RecitationDatabase extends _$RecitationDatabase {
  RecitationDatabase(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      // Idempotent (Cycle 2): a crash mid-migration (some columns
      // added, user_version not bumped) must recover, not wedge.
      if (from < 2) {
        final rows = await customSelect(
          'PRAGMA table_info(recitation_sessions)',
        ).get();
        final existing = {for (final r in rows) r.read<String>('name')};
        final columns = <String, GeneratedColumn<Object>>{
          'surah_id': recitationSessions.surahId,
          'from_ayah': recitationSessions.fromAyah,
          'to_ayah': recitationSessions.toAyah,
          'mode': recitationSessions.mode,
          'grade': recitationSessions.grade,
        };
        for (final entry in columns.entries) {
          if (!existing.contains(entry.key)) {
            await m.addColumn(recitationSessions, entry.value);
          }
        }
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
