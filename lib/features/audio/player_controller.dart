/// Player state machine (§7.2, AU-04) behind an [AudioEngine]
/// interface. The real engine is just_audio + audio_service
/// (just_audio_engine.dart); tests drive a fake engine and assert the
/// exact played sequence. Current-ayah highlight is reliable because
/// each file is exactly one ayah (no word-timing claims, §7.2).
library;

import 'dart:async';
import 'dart:io';

import 'playlist.dart';

abstract interface class AudioEngine {
  Future<void> load(File file, {required String title});
  Future<void> play();
  Future<void> pause();
  Future<void> seek(Duration position);
  Future<void> setSpeed(double speed);
  Stream<Duration> get positionStream;
  Stream<Duration?> get durationStream;

  /// Fires when the loaded file finishes playing.
  Stream<void> get completedStream;
  Future<void> dispose();
}

enum PlayerStatus { idle, loading, playing, paused, error, finished }

class PlayerState {
  const PlayerState({
    this.status = PlayerStatus.idle,
    this.item,
    this.position = Duration.zero,
    this.duration,
    this.speed = 1.0,
    this.errorAr,
    this.errorEn,
    this.reciterName,
  });

  final PlayerStatus status;
  final PlaylistItem? item;
  final Duration position;
  final Duration? duration;
  final double speed;
  final String? errorAr;
  final String? errorEn;
  final String? reciterName;

  bool get isPlaying => status == PlayerStatus.playing;

  PlayerState copyWith({
    PlayerStatus? status,
    PlaylistItem? item,
    Duration? position,
    Duration? duration,
    double? speed,
    String? errorAr,
    String? errorEn,
    String? reciterName,
    bool clearError = false,
    bool clearDuration = false,
  }) => PlayerState(
    status: status ?? this.status,
    item: item ?? this.item,
    position: position ?? this.position,
    duration: clearDuration ? null : (duration ?? this.duration),
    speed: speed ?? this.speed,
    errorAr: clearError ? null : (errorAr ?? this.errorAr),
    errorEn: clearError ? null : (errorEn ?? this.errorEn),
    reciterName: reciterName ?? this.reciterName,
  );
}

/// Resolves a playlist item to a local file, downloading it first when
/// needed (user-initiated play request). Throws with an Arabic message
/// when the file cannot be made ready.
typedef TrackResolver = Future<File> Function(PlaylistItem item);

class PlayerController {
  PlayerController({
    required this.engine,
    required this.resolveTrack,
    Future<void> Function(Duration)? delay,
    bool Function()? englishTitle,
  }) : _delay = delay ?? Future.delayed,
       _englishTitle = englishTitle ?? (() => false) {
    _subs.add(
      engine.positionStream.listen((p) {
        // Late position events after stop must not resurrect state.
        if (_state.status == PlayerStatus.idle) return;
        _set(_state.copyWith(position: p.isNegative ? Duration.zero : p));
      }),
    );
    _subs.add(
      engine.durationStream.listen((d) => _set(_state.copyWith(duration: d))),
    );
    _subs.add(engine.completedStream.listen((_) => _onCompleted()));
  }

  final AudioEngine engine;
  final TrackResolver resolveTrack;
  final Future<void> Function(Duration) _delay;
  final bool Function() _englishTitle;
  final _subs = <StreamSubscription<dynamic>>[];
  final _states = StreamController<PlayerState>.broadcast();

  PlayerState _state = const PlayerState();
  List<PlayStep> _steps = const [];
  List<PlaylistItem> _items = const [];
  int _stepIndex = -1;
  bool _advancing = false;

  /// Supersede token (Cycle 2): stop/next/previous/new playlist bump
  /// it, so a slow resolve/load finishing late can never play over
  /// the user's newer intent.
  int _generation = 0;

  /// User pressed pause while loading or during a pause-between
  /// step: do not start/advance until resume.
  bool _userPaused = false;
  int? _resumeStep;

  /// Audio interruption (call, focus loss): remember whether we
  /// were playing so the end of the interruption can auto-resume —
  /// unless the user paused meanwhile (their intent wins).
  bool _interruptedWasPlaying = false;

  PlayerState get state => _state;
  Stream<PlayerState> get states => _states.stream;
  List<PlaylistItem> get items => _items;

  void _set(PlayerState s) {
    _state = s;
    if (!_states.isClosed) _states.add(s);
  }

  /// Start playing [items] under [repeat]. Missing/corrupt files land
  /// in a graceful error state (never a crash, §7.2).
  Future<void> playItems(
    List<PlaylistItem> items, {
    RepeatSettings repeat = const RepeatSettings(),
    String? reciterName,
    int startAtItem = 0,
  }) async {
    final generation = ++_generation;
    _userPaused = false;
    _resumeStep = null;
    _interruptedWasPlaying = false;
    _items = items;
    _steps = expandRepeat(items, repeat);
    _set(
      _state.copyWith(
        reciterName: reciterName,
        clearError: true,
        status: PlayerStatus.loading,
      ),
    );
    // Skip steps before the requested item (first occurrence).
    var index = 0;
    if (startAtItem > 0 && startAtItem < items.length) {
      final target = items[startAtItem];
      index = _steps.indexWhere((s) => s is PlayItem && s.item == target);
      if (index < 0) index = 0;
    }
    await _playStep(index, generation);
  }

  Future<void> _playStep(int index, int generation) async {
    if (generation != _generation) return;
    if (index >= _steps.length) {
      _stepIndex = _steps.length;
      _set(_state.copyWith(status: PlayerStatus.finished));
      return;
    }
    _stepIndex = index;
    final step = _steps[index];
    if (step is PlayPause) {
      await _delay(step.duration);
      if (generation != _generation) return;
      if (_userPaused) {
        // Held during the pause-between step (Cycle 2): resume()
        // continues from the next step.
        _resumeStep = index + 1;
        _set(_state.copyWith(status: PlayerStatus.paused));
        return;
      }
      await _playStep(index + 1, generation);
      return;
    }
    final item = (step as PlayItem).item;
    _set(
      _state.copyWith(
        status: PlayerStatus.loading,
        item: item,
        position: Duration.zero,
        clearDuration: true,
        clearError: true,
      ),
    );
    try {
      final file = await resolveTrack(item);
      if (generation != _generation) return;
      if (!await file.exists() || await file.length() == 0) {
        throw StateError('missing file');
      }
      if (generation != _generation) return;
      await engine.load(
        file,
        title: _englishTitle() ? item.refLabelEn : item.refLabel,
      );
      if (generation != _generation) return;
      await engine.setSpeed(_state.speed);
      if (generation != _generation) return;
      if (_userPaused) {
        // Pause pressed while this ayah was downloading/loading.
        await engine.pause();
        _set(_state.copyWith(status: PlayerStatus.paused, item: item));
        return;
      }
      await engine.play();
      if (generation != _generation) return;
      _set(_state.copyWith(status: PlayerStatus.playing, item: item));
    } catch (e) {
      if (generation != _generation) return;
      _set(
        _state.copyWith(
          status: PlayerStatus.error,
          item: item,
          errorAr:
              'تعذّر تشغيل هذا المقطع. ممكن يكون الملف ناقصًا أو تالفًا؛ '
              'احذفه ونزّله من جديد من الصوتيات.',
          errorEn: 'This track could not be played. The file may be incomplete or damaged; delete it and download it again from Audio.',
        ),
      );
    }
  }

  Future<void> _onCompleted() async {
    if (_advancing || _state.status != PlayerStatus.playing) return;
    _advancing = true;
    try {
      await _playStep(_stepIndex + 1, _generation);
    } finally {
      _advancing = false;
    }
  }

  Future<void> pause() async {
    if (_state.status == PlayerStatus.idle ||
        _state.status == PlayerStatus.finished) {
      return;
    }
    _userPaused = true;
    // A user pause during an interruption cancels auto-resume.
    _interruptedWasPlaying = false;
    await engine.pause();
    if (_state.status != PlayerStatus.error) {
      _set(_state.copyWith(status: PlayerStatus.paused));
    }
  }

  Future<void> resume() async {
    if (_state.status == PlayerStatus.idle || _steps.isEmpty) return;
    _userPaused = false;
    if (_state.status == PlayerStatus.error ||
        _state.status == PlayerStatus.finished) {
      final index = _stepIndex.clamp(0, _steps.length - 1);
      await _playStep(index, ++_generation);
      return;
    }
    final resumeStep = _resumeStep;
    if (resumeStep != null) {
      _resumeStep = null;
      await _playStep(resumeStep, _generation);
      return;
    }
    await engine.play();
    _set(_state.copyWith(status: PlayerStatus.playing));
  }

  Future<void> toggle() => _state.isPlaying ? pause() : resume();

  /// Audio interruption began (incoming call, focus loss, headphones
  /// unplugged): pause, remembering whether playback was active.
  Future<void> handleInterruptionBegan() async {
    if (_state.status != PlayerStatus.playing &&
        _state.status != PlayerStatus.loading) {
      return;
    }
    _interruptedWasPlaying = true;
    _userPaused = true;
    await engine.pause();
    _set(_state.copyWith(status: PlayerStatus.paused));
  }

  /// Interruption ended: auto-resume only when the system says it
  /// may and the user did not pause in between.
  Future<void> handleInterruptionEnded({required bool shouldResume}) async {
    final wasPlaying = _interruptedWasPlaying;
    _interruptedWasPlaying = false;
    if (!shouldResume || !wasPlaying) return;
    await resume();
  }

  Future<void> seek(Duration position) async {
    if (_state.item == null || _state.status == PlayerStatus.idle) return;
    var target = position.isNegative ? Duration.zero : position;
    final duration = _state.duration;
    if (duration != null && target > duration) target = duration;
    await engine.seek(target);
    _set(_state.copyWith(position: target));
  }

  Future<void> setSpeed(double speed) async {
    // UI offers 0.5..2.0; anything else is clamped, NaN ignored.
    if (speed.isNaN) return;
    final clamped = speed.clamp(0.5, 2.0);
    try {
      await engine.setSpeed(clamped);
    } catch (_) {
      return; // keep the previous speed state on engine refusal
    }
    _set(_state.copyWith(speed: clamped));
  }

  /// Next ayah item (skips pause steps and repeat copies of the
  /// current item). RTL icon direction is a UI concern (v3: previous
  /// points right, next points left).
  Future<void> next() async {
    if (_steps.isEmpty) return;
    _userPaused = false;
    _resumeStep = null;
    final generation = ++_generation;
    final current = _state.item;
    for (var i = _stepIndex + 1; i < _steps.length; i++) {
      final s = _steps[i];
      if (s is PlayItem && s.item != current) {
        return _playStep(i, generation);
      }
    }
    await engine.pause();
    _set(_state.copyWith(status: PlayerStatus.finished));
  }

  Future<void> previous() async {
    final current = _state.item;
    // Restart current ayah if we are well into it (standard behaviour).
    if (_state.position > const Duration(seconds: 3)) {
      await engine.seek(Duration.zero);
      return;
    }
    if (_steps.isEmpty) return;
    _userPaused = false;
    _resumeStep = null;
    final generation = ++_generation;
    for (var i = _stepIndex - 1; i >= 0; i--) {
      final s = _steps[i];
      if (s is PlayItem && s.item != current) {
        return _playStep(i, generation);
      }
    }
    await engine.seek(Duration.zero);
  }

  Future<void> stop() async {
    _generation++;
    _userPaused = false;
    _resumeStep = null;
    _interruptedWasPlaying = false;
    _stepIndex = -1;
    _steps = const [];
    _items = const [];
    await engine.pause();
    _set(const PlayerState());
  }

  Future<void> dispose() async {
    for (final s in _subs) {
      await s.cancel();
    }
    await engine.dispose();
    await _states.close();
  }
}
