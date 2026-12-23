/// Tilawa engine adapter (Phase 4 integration attempt, §30).
///
/// tilawa_sdk 2.5.1 (MIT, pub.dev verified 23 Dec 2026; experimental
/// per its own README; Android API 24, iOS 15.4 — see
/// docs/phase0/TILAWA_FEASIBILITY.md). Hard rules wired here:
/// - `telemetry: false` always (SDK default is ON — §15 forbids it).
/// - The problem-report recorder is never created and `sendReport`
///   is never called: no audio can leave the device (§8.5).
/// - Pronunciation Mode is never enabled (D-13/RC-07): the session
///   policy leaves it unset, which the SDK documents as off.
/// - Model download happens only from [downloadModel], which the UI
///   calls only on an explicit user tap (D-07). The SDK verifies
///   length + SHA-256 against its registry and raises
///   ModelIntegrityError without caching on mismatch; we additionally
///   check the reported model id/SHA-256 against the pinned manifest
///   before registering anything (RC-06).
/// - Analysis is after recording (D-14): the WAV take is decoded
///   locally and pushed to a declared-passage session.
///
/// DEVICE validation (RC-04/RC-09) and teacher review (RC-05) are
/// still PENDING_HUMAN: no accuracy is claimed anywhere in the UI.
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:tilawa_sdk/tilawa_sdk.dart';

import 'model_adapter.dart';
import 'recitation_models.dart';

/// Decode a 16-bit PCM WAV (the recorder's format) to mono float
/// samples in -1..1 at the file's sample rate. Pure and unit-tested;
/// throws [FormatException] on anything else.
({Float32List samples, int sampleRate}) decodeWavPcm16(Uint8List bytes) {
  final data = ByteData.sublistView(bytes);
  String tag(int offset) =>
      String.fromCharCodes(bytes.sublist(offset, offset + 4));
  if (bytes.length < 44 || tag(0) != 'RIFF' || tag(8) != 'WAVE') {
    throw const FormatException('not a WAV file');
  }
  var offset = 12;
  int? sampleRate;
  int? channels;
  int? bitsPerSample;
  int? dataStart;
  int? dataLength;
  while (offset + 8 <= bytes.length) {
    final chunk = tag(offset);
    final size = data.getUint32(offset + 4, Endian.little);
    final body = offset + 8;
    if (chunk == 'fmt ') {
      sampleRate = data.getUint32(body + 4, Endian.little);
      channels = data.getUint16(body + 2, Endian.little);
      bitsPerSample = data.getUint16(body + 14, Endian.little);
    } else if (chunk == 'data') {
      dataStart = body;
      dataLength = size;
      break;
    }
    offset = body + size + (size.isOdd ? 1 : 0);
  }
  if (sampleRate == null ||
      channels == null ||
      bitsPerSample != 16 ||
      dataStart == null ||
      dataLength == null) {
    throw const FormatException('unsupported WAV layout');
  }
  final frames = dataLength ~/ (2 * channels);
  final samples = Float32List(frames);
  for (var i = 0; i < frames; i++) {
    var sum = 0;
    for (var c = 0; c < channels; c++) {
      sum += data.getInt16(dataStart + (i * channels + c) * 2, Endian.little);
    }
    samples[i] = (sum / channels) / 32768.0;
  }
  return (samples: samples, sampleRate: sampleRate);
}

class TilawaRecitationAdapter implements RecitationEngineAdapter {
  TilawaRecitationAdapter({required this.registry, this.modelsDir});

  final ModelRegistry registry;
  final Directory? modelsDir;

  Tilawa? _engine;
  ModelInstallState _state = ModelInstallState.notInstalled;

  @override
  ModelInstallState get installState => _state;

  @override
  String? get modelVersion =>
      _engine == null ? null : '${_engine!.model.id}@${_engine!.model.version}';

  /// Reflect a previously registered model without downloading:
  /// registration exists → installed (engine loads lazily on analyze
  /// from the SDK cache; if the cache is gone the SDK re-downloads,
  /// which only ever happens inside a user-started session).
  Future<void> refreshInstallState() async {
    if (_state == ModelInstallState.downloading) return;
    _state = await registry.installed() != null
        ? ModelInstallState.installed
        : ModelInstallState.notInstalled;
  }

  Future<Tilawa> _createEngine({
    void Function(double fraction)? onProgress,
  }) async {
    final engine = await Tilawa.create(
      TilawaOptions(
        tier: TilawaTier.lite,
        models: 'v3',
        // Telemetry is ON by default in the SDK; §15 forbids it.
        telemetry: false,
        onProgress: onProgress == null ? null : (p) => onProgress(p.fraction),
      ),
    );
    // Pin check (D-07/RC-06): refuse anything but the pinned model.
    final info = engine.model;
    if (info.id != kModelManifest.modelId ||
        (info.sha256 != null && info.sha256 != kModelManifest.modelSha256)) {
      await engine.dispose();
      throw const TilawaException(
        'ModelIntegrityError',
        'downloaded model does not match the pinned manifest',
      );
    }
    return engine;
  }

  @override
  Future<ModelInstallState> downloadModel({
    void Function(double fraction)? onProgress,
  }) async {
    _state = ModelInstallState.downloading;
    try {
      _engine = await _createEngine(onProgress: onProgress);
      await registry.register(
        localPath: 'tilawa-sdk-cache',
        checksum: _engine!.model.sha256 ?? kModelManifest.modelSha256,
      );
      _state = ModelInstallState.installed;
    } on TilawaException {
      // Integrity/download failure: nothing registered (RC-06).
      _engine = null;
      _state = ModelInstallState.failed;
    }
    return _state;
  }

  @override
  Future<void> removeModel() async {
    await _engine?.dispose();
    _engine = null;
    // The SDK exposes no cache-delete API (verified in the 2.5.1 Dart
    // surface); removing our registration + model files returns the
    // app to self-check and the engine is never created again until
    // the user re-downloads. Native cache location/deletion is a
    // device-spike question (TILAWA_FEASIBILITY §9).
    await registry.remove(modelsDir: modelsDir);
    _state = ModelInstallState.notInstalled;
  }

  @override
  Future<List<SessionFlag>> analyze(File recording, PracticeRange range) async {
    if (_state != ModelInstallState.installed) return const [];
    final engine = _engine ??= await _createEngine();
    final wav = decodeWavPcm16(await recording.readAsBytes());
    final session = await engine.startMemorization(
      Passage(
        surah: range.surah,
        fromAyah: range.fromAyah,
        toAyah: range.toAyah,
      ),
      // Pronunciation left unset = off (D-13). minConfidence matches
      // our RC-02 floor so low-confidence ends uncertain upstream too.
      policy: const SessionPolicy(minConfidence: kMinFlagConfidence),
    );
    try {
      const chunk = 16000; // 1s of 16 kHz audio per push
      for (var i = 0; i < wav.samples.length; i += chunk) {
        final end = i + chunk > wav.samples.length
            ? wav.samples.length
            : i + chunk;
        await session.pushAudio(
          Float32List.sublistView(wav.samples, i, end),
          sampleRate: wav.sampleRate,
        );
      }
      final drained = await session.end();
      final mistakes = await session.mistakes();
      // Final state per checker id wins; confirmed mistakes plus any
      // uncertain observations from the drain are classified (RC-02).
      final byId = <String, CheckerEvent>{};
      for (final e in drained.whereType<CheckerEvent>()) {
        byId[e.id] = e;
      }
      for (final e in mistakes) {
        byId[e.id] = e;
      }
      final flags = [
        for (final e in byId.values)
          if (e.state != 'resolved')
            classifyEngineEvent(
              errorClass: e.errorClass,
              state: e.state,
              confidence: e.confidence,
              surah: e.location.surah,
              ayah: e.location.ayah,
              wordIndex: e.location.word,
              startOffsetMs: e.timeMs.round(),
            ),
      ]..sort((a, b) => (a.startOffsetMs ?? 0).compareTo(b.startOffsetMs ?? 0));
      return flags;
    } finally {
      await session.dispose();
    }
  }
}
