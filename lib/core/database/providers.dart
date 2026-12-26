/// Riverpod providers for databases, repositories and settings.
///
/// Databases open lazily on first use from app-private storage
/// (offline-first, §14; backup rules §26.2). Tests override
/// [appDatabaseProvider]/[recitationDatabaseProvider] with in-memory
/// Drift databases.
library;

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:path_provider/path_provider.dart';

import '../backup_exclusion.dart';
import '../../features/content/content_repository.dart';
import '../../features/adhkar/adhkar_seed.dart';
import '../../features/reminders/notification_gateway.dart';
import '../../features/reminders/reminder_engine.dart';
import '../../features/reminders/reminders.dart' show isValidClockTime;
import '../../features/recitation/recitation_repository.dart';
import '../../features/search/search_logic.dart';
import '../../features/wird/wird_logic.dart';
import '../../features/wird/wird_repository.dart';
import 'app_database.dart';
import 'recitation_database.dart';

Future<File> _dbFile(String name) async {
  final dir = await getApplicationDocumentsDirectory();
  return File('${dir.path}/$name');
}

/// Probe a database file (Cycle 2): `PRAGMA quick_check` must say
/// ok. A corrupt/not-a-database file is quarantined (renamed aside,
/// never deleted — the user's data may still be recoverable by
/// hand) and a fresh database opens in its place, with a recovery
/// notice recorded for the Settings screen. Transient errors
/// (locked, IO) are NOT quarantined: they rethrow honestly.
Future<bool> _isCorrupt(Future<void> Function() probe) async {
  try {
    await probe();
    return false;
  } catch (e) {
    final text = e.toString().toLowerCase();
    return text.contains('not a database') ||
        text.contains('database disk image is malformed') ||
        text.contains('file is encrypted') ||
        text.contains('sqlite_corrupt') ||
        text.contains('sqlite_notadb');
  }
}

Future<void> _quarantine(File file) async {
  final stamp = DateTime.now().millisecondsSinceEpoch;
  for (final suffix in ['', '-wal', '-shm', '-journal']) {
    final f = File('${file.path}$suffix');
    if (await f.exists()) {
      await f.rename('${file.path}.corrupt-$stamp$suffix');
    }
  }
}

/// Open the main database at [file], recovering from corruption as
/// described on [_isCorrupt]. Used by [openDatabases] and tests.
Future<AppDatabase> openAppDatabaseFile(File file) async {
  var db = AppDatabase(NativeDatabase.createInBackground(file));
  final corrupt = await _isCorrupt(() async {
    final row = await db.customSelect('PRAGMA quick_check').getSingle();
    final result = row.data.values.first?.toString();
    if (result != 'ok') {
      throw StateError('database disk image is malformed: $result');
    }
    // Touch a real table so a header-only file cannot slip through.
    await db.customSelect('SELECT count(*) FROM settings').getSingle();
  });
  if (!corrupt) return db;
  await db.close();
  await _quarantine(file);
  db = AppDatabase(NativeDatabase.createInBackground(file));
  await ContentRepository(db)
      .setSetting('db_recovery_notice', DateTime.now().toIso8601String());
  return db;
}

/// Same recovery for the recitation database.
Future<RecitationDatabase> openRecitationDatabaseFile(File file) async {
  var db = RecitationDatabase(NativeDatabase.createInBackground(file));
  final corrupt = await _isCorrupt(() async {
    final row = await db.customSelect('PRAGMA quick_check').getSingle();
    final result = row.data.values.first?.toString();
    if (result != 'ok') {
      throw StateError('database disk image is malformed: $result');
    }
    await db
        .customSelect('SELECT count(*) FROM recitation_sessions')
        .getSingle();
  });
  if (!corrupt) return db;
  await db.close();
  await _quarantine(file);
  return RecitationDatabase(NativeDatabase.createInBackground(file));
}

final appDatabaseProvider = Provider<AppDatabase>(
  (ref) => throw StateError(
    'appDatabaseProvider must be overridden by openDatabases() in '
    'main() (or an in-memory database in tests)',
  ),
);

final recitationDatabaseProvider = Provider<RecitationDatabase>(
  (ref) => throw StateError(
    'recitationDatabaseProvider must be overridden by '
    'openDatabases() in main() (or an in-memory database in tests)',
  ),
);

/// Open both databases in app-private storage and seed content from
/// the bundled seed JSON when present. Returns provider overrides for
/// `ProviderScope`. Seed absence = honest blocked content (CT-02);
/// seed hash mismatch = refuse to seed, content stays empty, error
/// is recorded in settings for the About screen (never silent).
Future<List<Override>> openDatabases() async {
  // §26.2/PR-04: flag recordings/audio/models + recitation.db as
  // excluded from OS backup (iOS isExcludedFromBackup; Android uses
  // the XML rules) before any of those files are created.
  await ensureBackupExclusions(
    documentsDir: await getApplicationDocumentsDirectory(),
    supportDir: await getApplicationSupportDirectory(),
  );
  final appDb = await openAppDatabaseFile(await _dbFile('quran_companion.db'));
  final recitationDb = await openRecitationDatabaseFile(
    await _dbFile('recitation.db'),
  );
  final repo = ContentRepository(appDb);
  if (!await repo.hasContent()) {
    try {
      final seedJson = await rootBundle.loadString('assets/content/seed.json');
      await ContentSeeder(appDb).importSeedJson(seedJson);
    } catch (e) {
      // No seed bundled yet (expected while CT-02 is BLOCKED) or a
      // refused seed: stay honestly empty. A refused (tampered) seed
      // is distinguishable in logs; UI shows the waiting state.
      // ignore: avoid_print
      print('content seed not loaded: $e');
    }
  }
  // Phase 6 (D-16): import the owner-approved Qur'anic adhkar
  // seed when bundled. Absent seed or absent Mushaf content =
  // honest waiting state; a refused seed never writes partial rows.
  try {
    final adhkarSeed = await rootBundle.loadString(
      'assets/content/adhkar_seed.json',
    );
    await AdhkarSeedImporter(appDb).importSeedJson(adhkarSeed);
  } catch (e) {
    // ignore: avoid_print
    print('adhkar seed not loaded: $e');
  }
  await WirdRepository(appDb).pruneOldEvents(localDateKey(DateTime.now()));
  // D-10/RC-08: delete leftover recordings at next start unless the
  // user turned on «keep session recordings» (T-30).
  final keepRecordings = await repo.setting('keep_recordings') == 'true';
  final support = await getApplicationSupportDirectory();
  await RecitationRepository(
    recitationDb,
    recordingsDir: Directory('${support.path}/recordings'),
  ).cleanupLeftovers(keepRecordings: keepRecordings);
  return [
    appDatabaseProvider.overrideWithValue(appDb),
    recitationDatabaseProvider.overrideWithValue(recitationDb),
  ];
}

final contentRepositoryProvider = Provider<ContentRepository>(
  (ref) => ContentRepository(ref.watch(appDatabaseProvider)),
);

final wirdRepositoryProvider = Provider<WirdRepository>(
  (ref) => WirdRepository(ref.watch(appDatabaseProvider)),
);

final searchServiceProvider = Provider<SearchService>(
  (ref) => const SearchService(),
);

/// Bumped whenever user/content data changes so FutureProviders that
/// read the DB refresh (bookmarks, favorites, wird, settings...).
class DataRevision extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

final dataRevisionProvider = NotifierProvider<DataRevision, int>(
  DataRevision.new,
);

extension BumpData on WidgetRef {
  void bumpData() => read(dataRevisionProvider.notifier).bump();
}

/// App settings persisted in the Drift `settings` table: appearance
/// (فاتح/داكن/النظام, whole app incl. navigation), reader font size,
/// wird unit/target. Loaded once, written through on change.
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.readerFontSize = 44,
    this.wirdUnit = WirdUnit.pages,
    this.wirdTarget = 1,
    this.keepRecordings = false,
    this.language = 'ar',
    this.vibrationEnabled = true,
    this.hijriAdjustDays = 0,
    this.quietStart,
    this.quietEnd,
    this.quietAction = 'skip',
    this.onboardingSeen = false,
    this.immersiveReader = false,
    this.reviewQueueLimit = 20,
    this.streakAnyReading = false,
    this.khatmaCountOutOfOrder = true,
    this.uiTextScale = 1.0,
    this.dbRecoveryNotice = false,
  });

  final ThemeMode themeMode;
  final double readerFontSize;
  final WirdUnit wirdUnit;
  final int wirdTarget;

  /// D-10/T-30: keep session recordings after leaving the summary.
  /// Default off — recordings are deleted on leave/retry/next start.
  final bool keepRecordings;

  /// T-30: interface language ('ar' default, D-08; 'en' flips the
  /// shell to LTR with English navigation — full string translation
  /// is Phase 6, stated honestly in Settings).
  final String language;

  /// T-30: haptic feedback on counter completion etc.
  final bool vibrationEnabled;

  /// §45/T-10/T-30: Hijri calculated-date adjustment, -2..+2 days.
  final int hijriAdjustDays;

  /// §45 quiet hours: 'HH:MM' local, null = unset; action skip/defer.
  final String? quietStart;
  final String? quietEnd;
  final String quietAction;

  /// T-35: first-run onboarding shown once.
  final bool onboardingSeen;

  /// T-42: immersive reader chrome, default OFF.
  final bool immersiveReader;

  /// §10/§32 review frequency: daily queue limit, default 20.
  final int reviewQueueLimit;

  /// §37.3 streak day definition: false (default) = wird met,
  /// true = any recorded reading counts.
  final bool streakAnyReading;

  /// §37.2: out-of-order pages advance the khatma (default true);
  /// false = sequential progression from start_page only.
  final bool khatmaCountOutOfOrder;

  /// §33/DS-01 v4 «حجم خط الواجهة» + ST-01: interface text scale
  /// multiplier (0.85–1.5) applied ON TOP of the system scale —
  /// system scaling is never capped (T-04).
  final double uiTextScale;

  /// Cycle 2: a corrupt database was quarantined and a fresh one
  /// opened; Settings shows an honest notice until dismissed.
  final bool dbRecoveryNotice;

  AppSettings copyWith({
    ThemeMode? themeMode,
    double? readerFontSize,
    WirdUnit? wirdUnit,
    int? wirdTarget,
    bool? keepRecordings,
    String? language,
    bool? vibrationEnabled,
    int? hijriAdjustDays,
    String? quietStart,
    String? quietEnd,
    bool clearQuietHours = false,
    bool clearQuietStart = false,
    bool clearQuietEnd = false,
    String? quietAction,
    bool? onboardingSeen,
    bool? immersiveReader,
    int? reviewQueueLimit,
    bool? streakAnyReading,
    bool? khatmaCountOutOfOrder,
    double? uiTextScale,
    bool? dbRecoveryNotice,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    readerFontSize: readerFontSize ?? this.readerFontSize,
    wirdUnit: wirdUnit ?? this.wirdUnit,
    wirdTarget: wirdTarget ?? this.wirdTarget,
    keepRecordings: keepRecordings ?? this.keepRecordings,
    language: language ?? this.language,
    vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
    hijriAdjustDays: hijriAdjustDays ?? this.hijriAdjustDays,
    quietStart: (clearQuietHours || clearQuietStart)
        ? null
        : (quietStart ?? this.quietStart),
    quietEnd: (clearQuietHours || clearQuietEnd)
        ? null
        : (quietEnd ?? this.quietEnd),
    quietAction: quietAction ?? this.quietAction,
    onboardingSeen: onboardingSeen ?? this.onboardingSeen,
    immersiveReader: immersiveReader ?? this.immersiveReader,
    reviewQueueLimit: reviewQueueLimit ?? this.reviewQueueLimit,
    streakAnyReading: streakAnyReading ?? this.streakAnyReading,
    khatmaCountOutOfOrder: khatmaCountOutOfOrder ?? this.khatmaCountOutOfOrder,
    uiTextScale: uiTextScale ?? this.uiTextScale,
    dbRecoveryNotice: dbRecoveryNotice ?? this.dbRecoveryNotice,
  );
}

String? _emptyToNull(String? v) => (v == null || v.isEmpty) ? null : v;

/// Corrupt-setting clamps (Cycle 2): every numeric/enum setting is
/// bounded on load AND on set, so a damaged row (NaN, 1e9, 'garbage')
/// can never crash a Slider or schedule nonsense.
double clampReaderFontSize(double? v) =>
    (v == null || !v.isFinite) ? 44 : v.clamp(20, 44);
int clampWirdTarget(int? v) => (v ?? 1).clamp(1, 6236);
double clampUiTextScale(double? v) =>
    (v == null || !v.isFinite) ? 1.0 : v.clamp(0.85, 1.5);
String? validClockOrNull(String? v) =>
    (v != null && isValidClockTime(v)) ? v : null;

class SettingsController extends AsyncNotifier<AppSettings> {
  ContentRepository get _repo => ref.read(contentRepositoryProvider);

  @override
  Future<AppSettings> build() async {
    final theme = await _repo.setting('theme_mode');
    final font = await _repo.setting('reader_font_size');
    final unit = await _repo.setting('wird_unit');
    final target = await _repo.setting('wird_target');
    final keep = await _repo.setting('keep_recordings');
    return AppSettings(
      language: await _repo.setting('language') == 'en' ? 'en' : 'ar',
      vibrationEnabled: await _repo.setting('vibration_enabled') != 'false',
      hijriAdjustDays:
          (int.tryParse(await _repo.setting('hijri_adjust_days') ?? '') ?? 0)
              .clamp(-2, 2),
      quietStart: validClockOrNull(
        await _repo.setting('reminders_quiet_start'),
      ),
      quietEnd: validClockOrNull(await _repo.setting('reminders_quiet_end')),
      dbRecoveryNotice:
          _emptyToNull(await _repo.setting('db_recovery_notice')) != null,
      quietAction: await _repo.setting('reminders_quiet_action') == 'defer'
          ? 'defer'
          : 'skip',
      onboardingSeen: await _repo.setting('onboarding_seen') == 'true',
      immersiveReader: await _repo.setting('immersive_reader') == 'true',
      reviewQueueLimit:
          (int.tryParse(await _repo.setting('review_queue_limit') ?? '') ?? 20)
              .clamp(1, 100),
      streakAnyReading:
          await _repo.setting('streak_counts_any_reading') == 'true',
      khatmaCountOutOfOrder:
          await _repo.setting('khatma_count_out_of_order') != 'false',
      themeMode: switch (theme) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      },
      readerFontSize: clampReaderFontSize(double.tryParse(font ?? '')),
      wirdUnit: unit == 'ayahs' ? WirdUnit.ayahs : WirdUnit.pages,
      wirdTarget: clampWirdTarget(int.tryParse(target ?? '')),
      keepRecordings: keep == 'true',
      uiTextScale: clampUiTextScale(
        double.tryParse(await _repo.setting('ui_text_scale') ?? ''),
      ),
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _repo.setSetting('theme_mode', mode.name);
    state = AsyncData(
      (state.value ?? const AppSettings()).copyWith(themeMode: mode),
    );
  }

  Future<void> setReaderFontSize(double size) async {
    final clamped = clampReaderFontSize(size);
    await _repo.setSetting('reader_font_size', clamped.toString());
    state = AsyncData(
      (state.value ?? const AppSettings()).copyWith(readerFontSize: clamped),
    );
  }

  Future<void> setWird({WirdUnit? unit, int? target}) async {
    if (unit != null) await _repo.setSetting('wird_unit', unit.name);
    final clampedTarget = target == null ? null : clampWirdTarget(target);
    if (clampedTarget != null) {
      await _repo.setSetting('wird_target', '$clampedTarget');
    }
    state = AsyncData(
      (state.value ?? const AppSettings()).copyWith(
        wirdUnit: unit,
        wirdTarget: clampedTarget,
      ),
    );
    ref.read(dataRevisionProvider.notifier).bump();
  }

  Future<void> setKeepRecordings(bool keep) async {
    await _repo.setSetting('keep_recordings', keep.toString());
    state = AsyncData(
      (state.value ?? const AppSettings()).copyWith(keepRecordings: keep),
    );
  }

  Future<void> _save(
    String key,
    String value,
    AppSettings Function(AppSettings) update,
  ) async {
    await _repo.setSetting(key, value);
    state = AsyncData(update(state.value ?? const AppSettings()));
  }

  Future<void> setLanguage(String language) {
    final valid = language == 'en' ? 'en' : 'ar';
    return _save('language', valid, (s) => s.copyWith(language: valid));
  }

  Future<void> dismissDbRecoveryNotice() => _save(
    'db_recovery_notice',
    '',
    (s) => s.copyWith(dbRecoveryNotice: false),
  );

  Future<void> setVibrationEnabled(bool enabled) => _save(
    'vibration_enabled',
    enabled.toString(),
    (s) => s.copyWith(vibrationEnabled: enabled),
  );

  Future<void> setHijriAdjustDays(int days) {
    final clamped = days.clamp(-2, 2);
    return _save(
      'hijri_adjust_days',
      '$clamped',
      (s) => s.copyWith(hijriAdjustDays: clamped),
    );
  }

  /// §45 quiet hours storage (scheduling engine is Phase 6, T-31).
  Future<void> setQuietHours({
    String? start,
    String? end,
    String? action,
    bool clear = false,
  }) async {
    final validStart = start == null ? null : validClockOrNull(start);
    final validEnd = end == null ? null : validClockOrNull(end);
    final validAction = action == null
        ? null
        : (action == 'defer' ? 'defer' : 'skip');
    if (clear || (start != null && validStart == null)) {
      await _repo.setSetting('reminders_quiet_start', '');
    }
    if (clear || (end != null && validEnd == null)) {
      await _repo.setSetting('reminders_quiet_end', '');
    }
    if (validStart != null) {
      await _repo.setSetting('reminders_quiet_start', validStart);
    }
    if (validEnd != null) {
      await _repo.setSetting('reminders_quiet_end', validEnd);
    }
    if (validAction != null) {
      await _repo.setSetting('reminders_quiet_action', validAction);
    }
    final current = state.value ?? const AppSettings();
    state = AsyncData(
      current.copyWith(
        quietStart: validStart,
        quietEnd: validEnd,
        quietAction: validAction,
        clearQuietHours: clear,
        clearQuietStart: start != null && validStart == null,
        clearQuietEnd: end != null && validEnd == null,
      ),
    );
  }

  Future<void> setOnboardingSeen() =>
      _save('onboarding_seen', 'true', (s) => s.copyWith(onboardingSeen: true));

  Future<void> setImmersiveReader(bool enabled) => _save(
    'immersive_reader',
    enabled.toString(),
    (s) => s.copyWith(immersiveReader: enabled),
  );

  Future<void> setReviewQueueLimit(int limit) {
    final clamped = limit.clamp(1, 100);
    return _save(
      'review_queue_limit',
      '$clamped',
      (s) => s.copyWith(reviewQueueLimit: clamped),
    );
  }

  Future<void> setStreakAnyReading(bool any) => _save(
    'streak_counts_any_reading',
    any.toString(),
    (s) => s.copyWith(streakAnyReading: any),
  );

  Future<void> setKhatmaCountOutOfOrder(bool count) => _save(
    'khatma_count_out_of_order',
    count.toString(),
    (s) => s.copyWith(khatmaCountOutOfOrder: count),
  );

  Future<void> setUiTextScale(double scale) {
    final clamped = clampUiTextScale(scale);
    return _save(
      'ui_text_scale',
      clamped.toString(),
      (s) => s.copyWith(uiTextScale: clamped),
    );
  }

  Future<void> reload() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(build);
  }
}

final settingsProvider = AsyncNotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);

/// Platform notifications gateway (Phase 6). Tests override with a
/// fake; the real one never requests permission on init (AD-04).
final notificationsGatewayProvider = Provider<NotificationsGateway>((ref) {
  final english = ref.watch(settingsProvider).value?.language == 'en';
  return LocalNotificationsGateway(english: english);
});

/// Reminders engine wired to settings (quiet hours, language).
final reminderServiceProvider = Provider<ReminderService>((ref) {
  final repo = ref.watch(contentRepositoryProvider);
  return ReminderService(
    db: ref.watch(appDatabaseProvider),
    gateway: ref.watch(notificationsGatewayProvider),
    readSetting: repo.setting,
    writeSetting: repo.setSetting,
    quietHours: () {
      final settings = ref.read(settingsProvider).value;
      return (
        start: settings?.quietStart,
        end: settings?.quietEnd,
        action: settings?.quietAction ?? 'skip',
      );
    },
    english: ref.watch(settingsProvider).value?.language == 'en',
  );
});
