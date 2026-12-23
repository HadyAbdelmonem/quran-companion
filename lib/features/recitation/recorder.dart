/// Local recording + replay for self-check (RC-01/RC-08, PR-05).
///
/// `record` 7.2.0 (BSD-3-Clause, pub.dev verified 23 Dec 2026;
/// Android minSdk 24 in record_android 2.3.0, iOS via record_darwin)
/// records 16 kHz mono WAV — the format the Tilawa engine consumes
/// (§30) and just_audio replays. The microphone permission is
/// requested only when a session starts (PR-05); denial is a usable
/// state, never a crash. Recordings stay in app-private storage and
/// are never uploaded (§8.5).
library;

import 'dart:async';
import 'dart:io';

import 'package:just_audio/just_audio.dart';
import 'package:record/record.dart';

abstract interface class SessionRecorder {
  /// Ask for microphone permission. Called only at session start.
  Future<bool> requestPermission();

  /// Start recording to [path]. Throws on platform failure.
  Future<void> start(String path);

  /// Stop and return the recorded file path (null if none).
  Future<String?> stop();

  Future<void> dispose();
}

class RecordPackageRecorder implements SessionRecorder {
  RecordPackageRecorder([AudioRecorder? recorder])
    : _recorder = recorder ?? AudioRecorder();

  final AudioRecorder _recorder;

  @override
  Future<bool> requestPermission() => _recorder.hasPermission(request: true);

  @override
  Future<void> start(String path) => _recorder.start(
    const RecordConfig(
      encoder: AudioEncoder.wav,
      sampleRate: 16000,
      numChannels: 1,
    ),
    path: path,
  );

  @override
  Future<String?> stop() => _recorder.stop();

  @override
  Future<void> dispose() => _recorder.dispose();
}

/// Replay of the user's own recording on the summary (T-21): whole
/// recording, or one flagged position when timing is available.
abstract interface class ReplayPlayer {
  Future<void> play(File file, {Duration? from, Duration? until});
  Future<void> stop();
  bool get isPlaying;
  Stream<bool> get playingStream;
  Future<void> dispose();
}

class JustAudioReplayPlayer implements ReplayPlayer {
  JustAudioReplayPlayer([AudioPlayer? player])
    : _player = player ?? AudioPlayer() {
    _player.playingStream.listen((p) {
      _playing = p;
      _playingController.add(p);
    });
    _player.positionStream.listen((pos) {
      final until = _until;
      if (until != null && pos >= until) stop();
    });
    _player.processingStateStream.listen((s) {
      if (s == ProcessingState.completed) _until = null;
    });
  }

  final AudioPlayer _player;
  final _playingController = StreamController<bool>.broadcast();
  bool _playing = false;
  Duration? _until;

  @override
  bool get isPlaying => _playing;

  @override
  Stream<bool> get playingStream => _playingController.stream;

  @override
  Future<void> play(File file, {Duration? from, Duration? until}) async {
    await _player.setFilePath(file.path);
    _until = until;
    if (from != null && from > Duration.zero) await _player.seek(from);
    await _player.play();
  }

  @override
  Future<void> stop() async {
    _until = null;
    await _player.stop();
  }

  @override
  Future<void> dispose() async {
    await _player.dispose();
    await _playingController.close();
  }
}
