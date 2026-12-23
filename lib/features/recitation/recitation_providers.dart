/// Riverpod wiring for recitation (Phase 4). Recordings live in
/// app-support `recordings/`, models in `models/` — both excluded
/// from OS backup (§26.2). Tests override [recitationControllerProvider]
/// dependencies through the individual providers below.
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/database/providers.dart';
import '../memorization/memorization.dart';
import '../wird/wird_logic.dart' show localDateKey;
import 'model_adapter.dart';
import 'recitation_controller.dart';
import 'recitation_repository.dart';
import 'recorder.dart';
import 'tilawa_adapter.dart';

final recordingsDirProvider = FutureProvider<Directory>((ref) async {
  final support = await getApplicationSupportDirectory();
  final dir = Directory('${support.path}/recordings');
  await dir.create(recursive: true);
  return dir;
});

final modelsDirProvider = FutureProvider<Directory>((ref) async {
  final support = await getApplicationSupportDirectory();
  final dir = Directory('${support.path}/models');
  await dir.create(recursive: true);
  return dir;
});

final sessionRecorderProvider = Provider<SessionRecorder>(
  (ref) => RecordPackageRecorder(),
);

final replayPlayerProvider = Provider<ReplayPlayer>(
  (ref) => JustAudioReplayPlayer(),
);

final recitationEngineProvider = FutureProvider<RecitationEngineAdapter>((
  ref,
) async {
  final adapter = TilawaRecitationAdapter(
    registry: ModelRegistry(ref.watch(appDatabaseProvider)),
    modelsDir: await ref.watch(modelsDirProvider.future),
  );
  await adapter.refreshInstallState();
  return adapter;
});

class RecitationNotifier extends Notifier<RecitationState> {
  RecitationController? _controller;
  StreamSubscription<RecitationState>? _sub;

  RecitationController? get controller => _controller;

  @override
  RecitationState build() {
    ref.onDispose(() {
      _sub?.cancel();
      _controller?.dispose();
    });
    _init();
    return const RecitationState();
  }

  Future<void> _init() async {
    final recordingsDir = await ref.read(recordingsDirProvider.future);
    final engine = await ref.read(recitationEngineProvider.future);
    final settings = await ref.read(settingsProvider.future);
    final content = ref.read(contentRepositoryProvider);
    final controller = RecitationController(
      repository: RecitationRepository(
        ref.read(recitationDatabaseProvider),
        recordingsDir: recordingsDir,
      ),
      recorder: ref.read(sessionRecorderProvider),
      player: ref.read(replayPlayerProvider),
      engine: engine,
      keepRecordings: settings.keepRecordings,
      resolveAyahIds: (range) async {
        final start = await content.ayahByRef(range.surah, range.fromAyah);
        final end = await content.ayahByRef(range.surah, range.toAyah);
        return (start?.id ?? 0, end?.id ?? 0);
      },
      // MM-04: summary grade -> memorization review + reschedule.
      findMemorizationTarget: (startId, endId) async {
        final target = await MemorizationRepository(
          ref.read(appDatabaseProvider),
        ).targetForRange(startId, endId);
        return target?.id;
      },
      onSummaryGrade:
          ({
            required startAyahId,
            required endAyahId,
            required grade,
            required sessionId,
          }) async {
            final repo = MemorizationRepository(ref.read(appDatabaseProvider));
            final target = await repo.targetForRange(startAyahId, endAyahId);
            if (target == null || target.paused) return null;
            await repo.grade(
              progressId: target.id,
              grade: ReviewGrade.fromId(grade.id),
              todayKey: localDateKey(DateTime.now()),
              method: 'self_check',
              sessionId: sessionId,
            );
            ref.read(dataRevisionProvider.notifier).bump();
            return target.id;
          },
      onCreateMemorizationTarget: (startId, endId) async {
        final repo = MemorizationRepository(ref.read(appDatabaseProvider));
        final existing = await repo.targetForRange(startId, endId);
        if (existing != null) return existing.id;
        final id = await repo.addTarget(
          startAyahId: startId,
          endAyahId: endId,
          todayKey: localDateKey(DateTime.now()),
        );
        ref.read(dataRevisionProvider.notifier).bump();
        return id;
      },
    );
    _controller = controller;
    _sub = controller.states.listen((s) => state = s);
    await controller.refreshModelState();
  }

  /// Keep the D-10 setting live when changed in Settings (T-30).
  void syncKeepRecordings(bool keep) => _controller?.keepRecordings = keep;
}

final recitationProvider =
    NotifierProvider<RecitationNotifier, RecitationState>(
      RecitationNotifier.new,
    );
