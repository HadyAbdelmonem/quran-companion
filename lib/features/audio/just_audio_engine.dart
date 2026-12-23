/// Real audio engine: just_audio 0.10.6 (MIT + Apache-2.0 for
/// ExoPlayer) for playback/speed, audio_service 0.18.19 (MIT) for
/// background playback + lock-screen/media controls, audio_session
/// 0.2.4 (MIT) for interruption handling. Versions pinned in
/// pubspec.yaml and recorded in LICENSES.md (Phase 0 candidates,
/// re-verified on pub.dev 23 Dec 2026).
///
/// Platform wiring: AndroidManifest declares FOREGROUND_SERVICE +
/// FOREGROUND_SERVICE_MEDIA_PLAYBACK + WAKE_LOCK and the audio_service
/// service/receiver; MainActivity extends AudioServiceActivity; iOS
/// Info.plist declares the `audio` background mode. AU-03 (airplane
/// mode, lock screen, call interruption, headphone removal, basmala
/// by ear) is DEVICE/PENDING_HUMAN — not claimed here.
library;

import 'dart:async';
import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';

import 'player_controller.dart';

class _Handler extends BaseAudioHandler with SeekHandler {
  _Handler(this._engine);
  final JustAudioEngine _engine;

  @override
  Future<void> play() async => _engine.onRemotePlay?.call();
  @override
  Future<void> pause() async => _engine.onRemotePause?.call();
  @override
  Future<void> seek(Duration position) async =>
      _engine.onRemoteSeek?.call(position);
  @override
  Future<void> skipToNext() async => _engine.onRemoteNext?.call();
  @override
  Future<void> skipToPrevious() async => _engine.onRemotePrevious?.call();
  @override
  Future<void> stop() async => _engine.onRemotePause?.call();
}

class JustAudioEngine implements AudioEngine {
  JustAudioEngine({bool Function()? englishTitle})
    : _englishTitle = englishTitle ?? (() => false) {
    _player.playerStateStream.listen((s) {
      if (s.processingState == ProcessingState.completed) {
        _completed.add(null);
      }
      _broadcastState(s.playing);
    });
    _player.positionStream.listen((_) => _broadcastState(_player.playing));
  }

  final bool Function() _englishTitle;
  final _player = AudioPlayer();
  final _completed = StreamController<void>.broadcast();
  _Handler? _handler;
  bool _sessionConfigured = false;

  /// Remote (lock-screen/notification) control callbacks, wired by
  /// the provider to the PlayerController.
  void Function()? onRemotePlay;
  void Function()? onRemotePause;
  void Function(Duration)? onRemoteSeek;
  void Function()? onRemoteNext;
  void Function()? onRemotePrevious;

  /// Interruption callbacks (Cycle 2): call/focus-loss begins and
  /// ends, wired by the provider to the PlayerController. Headphone
  /// removal (becoming noisy) pauses with no auto-resume.
  void Function()? onInterruptionBegan;
  void Function(bool shouldResume)? onInterruptionEnded;

  Future<void> _ensureSession() async {
    if (_sessionConfigured) return;
    _sessionConfigured = true;
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.speech());
    session.interruptionEventStream.listen((event) {
      if (event.begin) {
        onInterruptionBegan?.call();
      } else {
        // Pause/duck interruptions may resume; unknown (possibly
        // indefinite) must not auto-resume.
        onInterruptionEnded?.call(event.type != AudioInterruptionType.unknown);
      }
    });
    session.becomingNoisyEventStream.listen((_) {
      onInterruptionBegan?.call();
      onInterruptionEnded?.call(false);
    });
    _handler = await AudioService.init(
      builder: () => _Handler(this),
      config: AudioServiceConfig(
        androidNotificationChannelId:
            'io.github.hadyabdelmonem.quran_companion.audio',
        androidNotificationChannelName: _englishTitle()
            ? 'Recitation'
            : 'التلاوة',
        androidNotificationOngoing: true,
        androidStopForegroundOnPause: true,
      ),
    );
  }

  void _broadcastState(bool playing) {
    final handler = _handler;
    if (handler == null) return;
    handler.playbackState.add(
      PlaybackState(
        controls: [
          MediaControl.skipToPrevious,
          if (playing) MediaControl.pause else MediaControl.play,
          MediaControl.stop,
          MediaControl.skipToNext,
        ],
        systemActions: const {
          MediaAction.seek,
          MediaAction.seekForward,
          MediaAction.seekBackward,
        },
        androidCompactActionIndices: const [0, 1, 3],
        processingState: switch (_player.processingState) {
          ProcessingState.idle => AudioProcessingState.idle,
          ProcessingState.loading => AudioProcessingState.loading,
          ProcessingState.buffering => AudioProcessingState.buffering,
          ProcessingState.ready => AudioProcessingState.ready,
          ProcessingState.completed => AudioProcessingState.completed,
        },
        playing: playing,
        updatePosition: _player.position,
        speed: _player.speed,
      ),
    );
  }

  @override
  Future<void> load(File file, {required String title}) async {
    await _ensureSession();
    final duration = await _player.setFilePath(file.path);
    _handler?.mediaItem.add(
      MediaItem(
        id: file.path,
        title: title,
        album: _englishTitle() ? 'Quran Companion' : 'رفيق القرآن',
        duration: duration,
      ),
    );
  }

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> setSpeed(double speed) => _player.setSpeed(speed);

  @override
  Stream<Duration> get positionStream => _player.positionStream;

  @override
  Stream<Duration?> get durationStream => _player.durationStream;

  @override
  Stream<void> get completedStream => _completed.stream;

  @override
  Future<void> dispose() async {
    await _player.dispose();
    await _completed.close();
  }
}
