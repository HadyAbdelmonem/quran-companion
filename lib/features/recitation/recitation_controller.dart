/// Recitation session state machine (screens 10–12): setup →
/// recording → summary. Self-check complete with no model (RC-01);
/// engine analysis only when a model is installed, after recording
/// (D-14). Permission is requested only at session start (PR-05);
/// retention follows D-10 (delete on leaving summary / retry, unless
/// «keep recordings» is on). No network is touched by a session
/// (RC-03): recording, replay, self-marks and analysis are local.
library;

import 'dart:async';
import 'dart:io';

import 'model_adapter.dart';
import 'recitation_models.dart';
import 'recitation_repository.dart';
import 'recorder.dart';

enum RecitationStage { setup, recording, summary }

enum PermissionState { unknown, granted, denied }

class RecitationState {
  const RecitationState({
    this.stage = RecitationStage.setup,
    this.range = const PracticeRange(surah: 1, fromAyah: 1, toAyah: 7),
    this.textHidden = true,
    this.permission = PermissionState.unknown,
    this.elapsed = Duration.zero,
    this.sessionId,
    this.recordingPath,
    this.flags = const [],
    this.grade,
    this.modelState = ModelInstallState.notInstalled,
    this.modelProgress,
    this.analyzing = false,
    this.errorAr,
    this.errorEn,
    this.targetStartAyahId = 0,
    this.targetEndAyahId = 0,
    this.memorizationTargetId,
    this.gradeAppliedToTarget = false,
  });

  final RecitationStage stage;
  final PracticeRange range;

  /// Text hidden by default with reveal (screen 11, T-20).
  final bool textHidden;
  final PermissionState permission;
  final Duration elapsed;
  final int? sessionId;
  final String? recordingPath;
  final List<SessionFlag> flags;
  final SessionGrade? grade;
  final ModelInstallState modelState;
  final double? modelProgress;
  final bool analyzing;
  final String? errorAr;
  final String? errorEn;

  /// Content ayah ids of the session range (0 while content is
  /// absent) and the memorization target with exactly this range,
  /// when one exists (MM-04).
  final int targetStartAyahId;
  final int targetEndAyahId;
  final int? memorizationTargetId;

  /// True once a summary grade has added a review to the target
  /// and rescheduled it (MM-04).
  final bool gradeAppliedToTarget;

  List<SessionFlag> get reviewFlags =>
      flags.where((f) => f.isMistakeClaim).toList();

  List<SessionFlag> get uncertainFlags =>
      flags.where((f) => f.uncertain && !f.dismissed).toList();

  RecitationState copyWith({
    RecitationStage? stage,
    PracticeRange? range,
    bool? textHidden,
    PermissionState? permission,
    Duration? elapsed,
    int? sessionId,
    String? recordingPath,
    bool clearRecording = false,
    List<SessionFlag>? flags,
    SessionGrade? grade,
    bool clearGrade = false,
    ModelInstallState? modelState,
    double? modelProgress,
    bool clearProgress = false,
    bool? analyzing,
    String? errorAr,
    String? errorEn,
    bool clearError = false,
    int? targetStartAyahId,
    int? targetEndAyahId,
    int? memorizationTargetId,
    bool clearMemorizationTarget = false,
    bool? gradeAppliedToTarget,
  }) => RecitationState(
    stage: stage ?? this.stage,
    range: range ?? this.range,
    textHidden: textHidden ?? this.textHidden,
    permission: permission ?? this.permission,
    elapsed: elapsed ?? this.elapsed,
    sessionId: sessionId ?? this.sessionId,
    recordingPath: clearRecording ? null : recordingPath ?? this.recordingPath,
    flags: flags ?? this.flags,
    grade: clearGrade ? null : grade ?? this.grade,
    modelState: modelState ?? this.modelState,
    modelProgress: clearProgress ? null : modelProgress ?? this.modelProgress,
    analyzing: analyzing ?? this.analyzing,
    errorAr: clearError ? null : errorAr ?? this.errorAr,
    errorEn: clearError ? null : errorEn ?? this.errorEn,
    targetStartAyahId: targetStartAyahId ?? this.targetStartAyahId,
    targetEndAyahId: targetEndAyahId ?? this.targetEndAyahId,
    memorizationTargetId: clearMemorizationTarget
        ? null
        : memorizationTargetId ?? this.memorizationTargetId,
    gradeAppliedToTarget: gradeAppliedToTarget ?? this.gradeAppliedToTarget,
  );
}

class RecitationController {
  RecitationController({
    required this.repository,
    required this.recorder,
    required this.player,
    required this.engine,
    required this.keepRecordings,
    required this.resolveAyahIds,
    this.findMemorizationTarget,
    this.onSummaryGrade,
    this.onCreateMemorizationTarget,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final RecitationRepository repository;
  final SessionRecorder recorder;
  final ReplayPlayer player;
  final RecitationEngineAdapter engine;

  /// D-10/T-30 setting, read at construction and on change.
  bool keepRecordings;

  /// Resolve content ayah ids for the range (0,0 while content is
  /// absent — the structural range is stored regardless).
  final Future<(int, int)> Function(PracticeRange range) resolveAyahIds;

  /// MM-04 wiring (Phase 5), injected by providers so the
  /// controller stays storage-agnostic: find the memorization
  /// target with exactly this ayah-id range; apply a summary grade
  /// to it (adds a review + reschedules, returns its id or null
  /// when no target / paused); create a target for the range.
  final Future<int?> Function(int startAyahId, int endAyahId)?
  findMemorizationTarget;
  final Future<int?> Function({
    required int startAyahId,
    required int endAyahId,
    required SessionGrade grade,
    required int? sessionId,
  })?
  onSummaryGrade;
  final Future<int?> Function(int startAyahId, int endAyahId)?
  onCreateMemorizationTarget;

  final DateTime Function() _clock;
  final _states = StreamController<RecitationState>.broadcast();
  RecitationState _state = const RecitationState();
  Timer? _ticker;
  DateTime? _startedAt;
  bool _starting = false;
  bool _stopping = false;

  RecitationState get state => _state;
  Stream<RecitationState> get states => _states.stream;

  void _emit(RecitationState next) {
    _state = next;
    _states.add(next);
  }

  void setRange(PracticeRange range) =>
      _emit(_state.copyWith(range: range, clearError: true));

  void setTextHidden(bool hidden) => _emit(_state.copyWith(textHidden: hidden));

  Future<void> refreshModelState() async {
    _emit(_state.copyWith(modelState: engine.installState));
  }

  /// Explicit user tap only (D-07/T-24).
  Future<void> downloadModel() async {
    if (_state.modelState == ModelInstallState.downloading) return;
    _emit(
      _state.copyWith(
        modelState: ModelInstallState.downloading,
        modelProgress: 0,
        clearError: true,
      ),
    );
    final result = await engine.downloadModel(
      onProgress: (f) => _emit(_state.copyWith(modelProgress: f)),
    );
    _emit(
      _state.copyWith(
        modelState: result,
        clearProgress: true,
        errorAr: result == ModelInstallState.failed
            ? 'تعذّر تنزيل المحرك أو التحقق منه، ولم يُسجَّل شيء. '
                  'التسميع الذاتي يعمل كالمعتاد.'
            : null,
        errorEn: result == ModelInstallState.failed
            ? 'The engine could not be downloaded or verified, and nothing was recorded. Self-check works as usual.'
            : null,
        clearError: result != ModelInstallState.failed,
      ),
    );
  }

  Future<void> removeModel() async {
    await engine.removeModel();
    _emit(_state.copyWith(modelState: engine.installState));
  }

  /// Start a session: permission is requested here and nowhere else
  /// (PR-05). Denial → usable setup state with explanation, no crash.
  Future<void> startSession() async {
    // Single-flight (Cycle 2): a double tap must not create two
    // sessions/recordings or leak a ticker.
    if (_starting || _state.stage == RecitationStage.recording) return;
    _starting = true;
    try {
      await _startSession();
    } finally {
      _starting = false;
    }
  }

  Future<void> _startSession() async {
    final granted = await recorder.requestPermission();
    if (!granted) {
      _emit(
        _state.copyWith(
          permission: PermissionState.denied,
          stage: RecitationStage.setup,
          errorAr:
              'الميكروفون غير مسموح به. التسميع يحتاج إذن الميكروفون '
              'ليسجّل صوتك على جهازك فقط؛ فعّله من إعدادات الهاتف '
              'ثم جرّب مرة أخرى، أو راجع النص من المصحف.',
          errorEn: 'Microphone is not allowed. Recitation needs microphone permission to record your voice on your device only; enable it in phone settings, then try again, or review the text in the Mushaf.',
        ),
      );
      return;
    }
    final (startId, endId) = await resolveAyahIds(_state.range);
    _startedAt = _clock();
    final sessionId = await repository.startSession(
      range: _state.range,
      targetStartAyahId: startId,
      targetEndAyahId: endId,
      startedAt: _startedAt!,
      mode: engine.installState == ModelInstallState.installed
          ? 'engine'
          : 'self_check',
      modelVersion: engine.modelVersion,
    );
    final file = await repository.newRecordingFile(_startedAt!);
    try {
      await recorder.start(file.path);
    } catch (_) {
      _emit(
        _state.copyWith(
          permission: PermissionState.granted,
          stage: RecitationStage.setup,
          errorAr: 'تعذّر بدء التسجيل على هذا الجهاز. جرّب مرة أخرى.',
          errorEn: 'Recording could not start on this device. Try again.',
        ),
      );
      return;
    }
    final memorizationTargetId = (startId > 0 && endId >= startId)
        ? await findMemorizationTarget?.call(startId, endId)
        : null;
    _emit(
      _state.copyWith(
        stage: RecitationStage.recording,
        permission: PermissionState.granted,
        sessionId: sessionId,
        recordingPath: file.path,
        elapsed: Duration.zero,
        flags: const [],
        clearGrade: true,
        clearError: true,
        targetStartAyahId: startId,
        targetEndAyahId: endId,
        memorizationTargetId: memorizationTargetId,
        clearMemorizationTarget: memorizationTargetId == null,
        gradeAppliedToTarget: false,
      ),
    );
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_startedAt != null) {
        // Clock jumps backwards never show negative elapsed.
        final elapsed = _clock().difference(_startedAt!);
        _emit(
          _state.copyWith(
            elapsed: elapsed.isNegative ? Duration.zero : elapsed,
          ),
        );
      }
    });
  }

  /// Stop → summary. Engine analysis (when installed) runs locally
  /// on the finished take (D-14); failure never blocks self-check.
  Future<void> stopSession() async {
    // Single-flight (Cycle 2): double stop must not re-complete the
    // session or duplicate engine flags.
    if (_stopping || _state.stage != RecitationStage.recording) return;
    _stopping = true;
    try {
      await _stopSession();
    } finally {
      _stopping = false;
    }
  }

  Future<void> _stopSession() async {
    _ticker?.cancel();
    final path = await recorder.stop() ?? _state.recordingPath;
    final sessionId = _state.sessionId;
    if (sessionId == null) return;
    await repository.completeSession(
      sessionId,
      completedAt: _clock(),
      audioLocalPath: path,
    );
    _emit(
      _state.copyWith(
        stage: RecitationStage.summary,
        recordingPath: path,
        analyzing: engine.installState == ModelInstallState.installed,
      ),
    );
    if (engine.installState == ModelInstallState.installed && path != null) {
      try {
        final flags = await engine.analyze(File(path), _state.range);
        for (final flag in flags) {
          await repository.addFlag(sessionId, flag);
        }
      } catch (_) {
        // Engine failure → self-check summary, honestly labelled.
        _emit(
          _state.copyWith(
            errorAr:
                'تعذّر تحليل المحرك هذه المرة؛ راجع تسجيلك بنفسك '
                'وعلّم المواضع التي تريد مراجعتها.',
            errorEn: 'The engine could not analyze this time; review your recording yourself and mark the positions you want to revisit.',
          ),
        );
      }
      _emit(
        _state.copyWith(
          flags: await repository.flagsFor(sessionId),
          analyzing: false,
        ),
      );
    }
  }

  /// Replay the whole take, or one flagged position when timing is
  /// available (T-21); otherwise the whole recording.
  Future<void> replay({SessionFlag? flag}) async {
    final path = _state.recordingPath;
    if (path == null) return;
    final file = File(path);
    if (!await file.exists()) return;
    if (player.isPlaying) {
      await player.stop();
      return;
    }
    await player.play(
      file,
      from: flag?.startOffsetMs == null
          ? null
          : Duration(
              milliseconds: (flag!.startOffsetMs! - 1500).clamp(0, 1 << 31),
            ),
      until: flag?.endOffsetMs == null
          ? null
          : Duration(milliseconds: flag!.endOffsetMs! + 1500),
    );
  }

  /// Self-mark a position for review (RC-01): per ayah, optional word.
  Future<void> selfMark({required int ayah, int? wordIndex}) async {
    final sessionId = _state.sessionId;
    if (sessionId == null) return;
    await repository.addFlag(
      sessionId,
      SessionFlag(
        category: FlagCategory.selfMark,
        surah: _state.range.surah,
        ayah: ayah,
        wordIndex: wordIndex,
      ),
    );
    _emit(_state.copyWith(flags: await repository.flagsFor(sessionId)));
  }

  Future<void> dismissFlag(SessionFlag flag) async {
    if (flag.eventId != null) await repository.dismissFlag(flag.eventId!);
    final sessionId = _state.sessionId;
    if (sessionId != null) {
      _emit(_state.copyWith(flags: await repository.flagsFor(sessionId)));
    }
  }

  /// Summary grade (T-21). When the session range is a
  /// memorization target, the grade also adds a review attempt to
  /// that target and reschedules it via §32 (MM-04). Re-tapping
  /// the same grade is ignored (no duplicate attempt); changing
  /// the grade logs a new attempt and the day's worst wins (§32).
  Future<void> setGrade(SessionGrade grade) async {
    if (_state.grade == grade) return;
    final sessionId = _state.sessionId;
    if (sessionId != null) await repository.setGrade(sessionId, grade);
    var applied = _state.gradeAppliedToTarget;
    int? targetId = _state.memorizationTargetId;
    final startId = _state.targetStartAyahId;
    final endId = _state.targetEndAyahId;
    if (startId > 0 && endId >= startId && onSummaryGrade != null) {
      final id = await onSummaryGrade!(
        startAyahId: startId,
        endAyahId: endId,
        grade: grade,
        sessionId: sessionId,
      );
      if (id != null) {
        targetId = id;
        applied = true;
      }
    }
    _emit(
      _state.copyWith(
        grade: grade,
        memorizationTargetId: targetId,
        gradeAppliedToTarget: applied,
      ),
    );
  }

  /// Create a memorization target for the session range from the
  /// summary, then apply the already-chosen grade to it (MM-04).
  Future<void> createMemorizationTarget() async {
    final startId = _state.targetStartAyahId;
    final endId = _state.targetEndAyahId;
    if (startId <= 0 || endId < startId) return;
    final id = await onCreateMemorizationTarget?.call(startId, endId);
    if (id == null) return;
    _emit(_state.copyWith(memorizationTargetId: id));
    final grade = _state.grade;
    if (grade != null && !_state.gradeAppliedToTarget) {
      // Force re-apply: clear then set so the guard above passes.
      _emit(_state.copyWith(clearGrade: true));
      await setGrade(grade);
    }
  }

  /// D-10: leaving the summary deletes the recording unless kept.
  Future<void> leaveSummary() async {
    await player.stop();
    final sessionId = _state.sessionId;
    if (sessionId != null && !keepRecordings) {
      await repository.deleteRecording(sessionId);
    }
    _emit(
      _state.copyWith(
        stage: RecitationStage.setup,
        clearRecording: !keepRecordings,
        elapsed: Duration.zero,
        clearGrade: true,
        clearMemorizationTarget: true,
        gradeAppliedToTarget: false,
      ),
    );
  }

  /// Retry (T-21): same retention rule, back to setup for the range.
  Future<void> retry() => leaveSummary();

  /// PR-02: delete the whole session (rows + file).
  Future<void> deleteSession() async {
    await player.stop();
    final sessionId = _state.sessionId;
    if (sessionId != null) await repository.deleteSession(sessionId);
    _emit(
      _state.copyWith(
        stage: RecitationStage.setup,
        clearRecording: true,
        flags: const [],
        clearGrade: true,
        elapsed: Duration.zero,
      ),
    );
  }

  Future<void> dispose() async {
    _ticker?.cancel();
    await recorder.dispose();
    await player.dispose();
    await _states.close();
  }
}
