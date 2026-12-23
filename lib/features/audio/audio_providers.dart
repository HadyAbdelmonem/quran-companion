/// Riverpod wiring for audio: catalog seeding, download manager,
/// player controller (Phase 3). Storage lives in app support
/// `audio/` — excluded from OS backup (§26.2).
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/database/providers.dart';
import '../../core/localization/arabic_numbers.dart'
    show ayahsCountLabelAr, surahsCountLabelAr;
import '../../core/theme/app_theme.dart' show arabicDigits;
import 'audio_catalog.dart';
import 'download_manager.dart';
import 'just_audio_engine.dart';
import 'player_controller.dart';
import 'playlist.dart';

/// Human size with Arabic-Indic digits (T-05 grammar-aware labels are
/// built by callers, e.g. «٧٠ سورة» / «آيتان»).
String formatBytesAr(int bytes) {
  if (bytes < 1024) return '${arabicDigits(bytes)} بايت';
  if (bytes < 1024 * 1024) {
    return '${arabicDigits((bytes / 1024).toStringAsFixed(0))} كيلوبايت';
  }
  if (bytes < 1024 * 1024 * 1024) {
    return '${arabicDigits((bytes / (1024 * 1024)).toStringAsFixed(1))} ميجابايت';
  }
  return '${arabicDigits((bytes / (1024 * 1024 * 1024)).toStringAsFixed(2))} جيجابايت';
}

String formatBytesEn(int bytes) {
  if (bytes < 1024) return '$bytes bytes';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
  if (bytes < 1024 * 1024 * 1024) {
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
  return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
}

/// Arabic count grammar (T-05 + Cycle 1 hundreds): single source in
/// `arabic_numbers.dart`; these names stay for existing callers.
String ayahsLabelAr(int n) => ayahsCountLabelAr(n);

String surahsLabelAr(int n) => surahsCountLabelAr(n);

final audioStorageDirProvider = FutureProvider<Directory>((ref) async {
  final support = await getApplicationSupportDirectory();
  final dir = Directory('${support.path}/audio');
  await dir.create(recursive: true);
  return dir;
});

/// Seeds the catalog and reconciles missing files (AU-06) once.
final audioReadyProvider = FutureProvider<AudioDownloadManager>((ref) async {
  final db = ref.watch(appDatabaseProvider);
  final dir = await ref.watch(audioStorageDirProvider.future);
  await seedAudioCatalog(db);
  final manager = AudioDownloadManager(db: db, storageDir: dir);
  await manager.reconcileOnStartup();
  ref.onDispose(manager.dispose);
  return manager;
});

class PlayerNotifier extends Notifier<PlayerState> {
  PlayerController? _controller;
  StreamSubscription<PlayerState>? _sub;
  ReciterEntry _reciter = defaultReciter;

  ReciterEntry get reciter => _reciter;
  PlayerController? get controller => _controller;

  @override
  PlayerState build() {
    ref.onDispose(() {
      _sub?.cancel();
      _controller?.dispose();
    });
    return const PlayerState();
  }

  Future<PlayerController> _ensure() async {
    if (_controller != null) return _controller!;
    final manager = await ref.read(audioReadyProvider.future);
    final engine = JustAudioEngine(
      englishTitle: () => ref.read(settingsProvider).value?.language == 'en',
    );
    final controller = PlayerController(
      engine: engine,
      resolveTrack: (item) =>
          manager.downloadTrack(_reciter, item.surah, item.ayah),
      englishTitle: () => ref.read(settingsProvider).value?.language == 'en',
    );
    engine.onRemotePlay = () => controller.resume();
    engine.onRemotePause = () => controller.pause();
    engine.onRemoteSeek = (p) => controller.seek(p);
    engine.onRemoteNext = () => controller.next();
    engine.onRemotePrevious = () => controller.previous();
    engine.onInterruptionBegan = () => controller.handleInterruptionBegan();
    engine.onInterruptionEnded = (shouldResume) =>
        controller.handleInterruptionEnded(shouldResume: shouldResume);
    _sub = controller.states.listen((s) => state = s);
    _controller = controller;
    return controller;
  }

  /// Play [surah] from [startAyah] to [endAyah] with [reciter],
  /// downloading each ayah on request as it is reached.
  Future<void> playRange({
    required ReciterEntry reciter,
    required int surah,
    required int startAyah,
    required int endAyah,
    RepeatSettings repeat = const RepeatSettings(),
  }) async {
    _reciter = reciter;
    final controller = await _ensure();
    await controller.playItems(
      buildPlaylistFor(reciter, surah, startAyah, endAyah),
      repeat: repeat,
      reciterName: reciter.nameAr,
    );
    ref.read(dataRevisionProvider.notifier).bump();
  }

  /// Play an explicit ayah-ref list (may cross surahs) with repeat —
  /// memorization target repeat-listen (Phase 5). Ayahs not yet
  /// downloaded are fetched on request as they are reached, the
  /// same user-initiated rule as [playRange]; the caller surfaces
  /// that honestly before starting.
  Future<void> playRefs({
    required ReciterEntry reciter,
    required List<({int surah, int ayah})> refs,
    RepeatSettings repeat = const RepeatSettings(),
  }) async {
    _reciter = reciter;
    final controller = await _ensure();
    await controller.playItems(
      buildPlaylistForRefs(reciter: reciter, refs: refs),
      repeat: repeat,
      reciterName: reciter.nameAr,
    );
    ref.read(dataRevisionProvider.notifier).bump();
  }

  Future<void> toggle() async => (await _ensure()).toggle();
  Future<void> pause() async => (await _ensure()).pause();
  Future<void> resume() async => (await _ensure()).resume();
  Future<void> next() async => (await _ensure()).next();
  Future<void> previous() async => (await _ensure()).previous();
  Future<void> seek(Duration p) async => (await _ensure()).seek(p);
  Future<void> setSpeed(double s) async => (await _ensure()).setSpeed(s);
  Future<void> stop() async => (await _ensure()).stop();
}

List<PlaylistItem> buildPlaylistFor(
  ReciterEntry reciter,
  int surah,
  int startAyah,
  int endAyah,
) => buildPlaylist(
  reciter: reciter,
  surah: surah,
  startAyah: startAyah,
  endAyah: endAyah,
);

final playerProvider = NotifierProvider<PlayerNotifier, PlayerState>(
  PlayerNotifier.new,
);
