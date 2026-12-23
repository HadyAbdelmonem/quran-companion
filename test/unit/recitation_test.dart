// Phase 4 recitation tests: RC-01/RC-02/RC-03/RC-06/RC-07/RC-08/
// PR-02/PR-05. Fake recorder/player/engine, synthetic bytes only —
// no Qur'an text, no real recordings, no network.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show MigrationStrategy;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_companion/core/database/app_database.dart';
import 'package:quran_companion/core/database/recitation_database.dart';
import 'package:quran_companion/features/recitation/model_adapter.dart';
import 'package:quran_companion/features/recitation/recitation_controller.dart';
import 'package:quran_companion/features/recitation/recitation_models.dart';
import 'package:quran_companion/features/recitation/recitation_repository.dart';
import 'package:quran_companion/features/recitation/recorder.dart';
import 'package:quran_companion/features/recitation/tilawa_adapter.dart';

class FakeRecorder implements SessionRecorder {
  FakeRecorder({this.granted = true, this.writeFile = true});
  bool granted;

  /// Widget tests run in a fake-async zone where real file IO stalls;
  /// they disable the write (retention paths are unit-tested).
  bool writeFile;
  int permissionRequests = 0;
  String? startedPath;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return granted;
  }

  @override
  Future<void> start(String path) async {
    startedPath = path;
    if (writeFile) await File(path).writeAsBytes([1, 2, 3, 4]);
  }

  @override
  Future<String?> stop() async => startedPath;

  @override
  Future<void> dispose() async {}
}

class FakePlayer implements ReplayPlayer {
  final played = <(String, Duration?, Duration?)>[];
  bool _playing = false;

  @override
  bool get isPlaying => _playing;

  @override
  Stream<bool> get playingStream => const Stream.empty();

  @override
  Future<void> play(File file, {Duration? from, Duration? until}) async {
    played.add((file.path, from, until));
    _playing = true;
  }

  @override
  Future<void> stop() async => _playing = false;

  @override
  Future<void> dispose() async {}
}

void main() {
  late Directory tmp;
  late RecitationDatabase recDb;
  late AppDatabase appDb;
  late RecitationRepository repo;
  late FakeRecorder recorder;
  late FakePlayer player;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('recitation_test');
    recDb = RecitationDatabase(NativeDatabase.memory());
    appDb = AppDatabase(NativeDatabase.memory());
    repo = RecitationRepository(
      recDb,
      recordingsDir: Directory('${tmp.path}/recordings'),
    );
    recorder = FakeRecorder();
    player = FakePlayer();
  });

  tearDown(() async {
    await recDb.close();
    await appDb.close();
    await tmp.delete(recursive: true);
  });

  RecitationController controller({
    RecitationEngineAdapter? engine,
    bool keep = false,
  }) => RecitationController(
    repository: repo,
    recorder: recorder,
    player: player,
    engine: engine ?? MockRecitationAdapter(const [], installed: false),
    keepRecordings: keep,
    resolveAyahIds: (range) async => (0, 0),
  );

  test('[RC-01] self-check with no model: record, replay, self-mark, '
      'grade', () async {
    final c = controller();
    c.setRange(const PracticeRange(surah: 2, fromAyah: 1, toAyah: 3));
    expect(c.state.textHidden, isTrue, reason: 'hidden by default');
    await c.startSession();
    expect(c.state.stage, RecitationStage.recording);
    await c.stopSession();
    expect(c.state.stage, RecitationStage.summary);
    final path = c.state.recordingPath!;
    expect(await File(path).exists(), isTrue);

    await c.replay();
    expect(player.played.single.$1, path);

    await c.selfMark(ayah: 2, wordIndex: 4);
    expect(c.state.reviewFlags.single.category, FlagCategory.selfMark);
    expect(c.state.reviewFlags.single.ayah, 2);
    expect(c.state.reviewFlags.single.wordIndex, 4);

    await c.setGrade(SessionGrade.hesitant);
    final session = await repo.sessionById(c.state.sessionId!);
    expect(session!.grade, 'hesitant');
    expect(session.surahId, 2);
    expect(session.mode, 'self_check');
    await c.dispose();
  });

  test('[RC-08] default retention: plays on summary, deleted on '
      'leaving and on retry; keep-setting preserves', () async {
    final c = controller();
    await c.startSession();
    await c.stopSession();
    final path = c.state.recordingPath!;
    await c.replay();
    expect(player.played, isNotEmpty);
    await c.leaveSummary();
    expect(await File(path).exists(), isFalse);
    expect(
      (await repo.sessionById(c.state.sessionId!))!.audioLocalPath,
      isNull,
    );

    await c.startSession();
    await c.stopSession();
    final path2 = c.state.recordingPath!;
    await c.retry();
    expect(await File(path2).exists(), isFalse);
    await c.dispose();

    final keeping = controller(keep: true);
    await keeping.startSession();
    await keeping.stopSession();
    final keptPath = keeping.state.recordingPath!;
    await keeping.leaveSummary();
    expect(await File(keptPath).exists(), isTrue);
    await keeping.dispose();
  });

  test('[RC-08] next-start cleanup deletes leftovers after a crash', () async {
    final c = controller();
    await c.startSession();
    await c.stopSession();
    final path = c.state.recordingPath!;
    // Simulate crash: no leaveSummary; orphan file too.
    final orphan = File('${tmp.path}/recordings/orphan.wav');
    await orphan.writeAsBytes([9]);
    final deleted = await repo.cleanupLeftovers(keepRecordings: false);
    expect(deleted, 2);
    expect(await File(path).exists(), isFalse);
    expect(await orphan.exists(), isFalse);
    await c.dispose();
  });

  test('[PR-05] permission requested only at session start; denial '
      'is a usable state', () async {
    recorder.granted = false;
    final c = controller();
    expect(recorder.permissionRequests, 0);
    c.setRange(const PracticeRange(surah: 1, fromAyah: 1, toAyah: 2));
    expect(recorder.permissionRequests, 0, reason: 'setup never asks');
    await c.startSession();
    expect(recorder.permissionRequests, 1);
    expect(c.state.stage, RecitationStage.setup);
    expect(c.state.permission, PermissionState.denied);
    expect(c.state.errorAr, contains('الميكروفون'));
    // Usable: range still editable, retry possible.
    recorder.granted = true;
    await c.startSession();
    expect(c.state.stage, RecitationStage.recording);
    await c.dispose();
  });

  test('[RC-02] mock classification: categories correct, low '
      'confidence and uncertain/resolved never mistakes', () async {
    final engine = MockRecitationAdapter([
      ('omitted_word', 'confirmed', 0.95, 1, 3, 1000),
      ('wrong_word', 'confirmed', 0.9, 2, 1, 3000),
      ('added_word', 'confirmed', 0.88, 2, 5, 4000),
      ('skipped_passage', 'confirmed', 0.92, 3, 1, 6000),
      ('omitted_word', 'confirmed', 0.4, 4, 2, 8000), // low confidence
      ('wrong_word', 'uncertain', 0.99, 5, 1, 9000),
      ('wrong_word', 'resolved', 0.99, 6, 1, 10000),
      ('some_future_class', 'confirmed', 0.99, 7, 1, 11000),
    ]);
    final flags = await engine.analyze(
      File('${tmp.path}/x.wav'),
      const PracticeRange(surah: 1, fromAyah: 1, toAyah: 7),
    );
    expect(flags.take(4).map((f) => f.category), [
      FlagCategory.omission,
      FlagCategory.substitution,
      FlagCategory.addition,
      FlagCategory.skippedPassage,
    ]);
    expect(flags.take(4).every((f) => f.isMistakeClaim), isTrue);
    for (final f in flags.skip(4)) {
      expect(f.uncertain, isTrue);
      expect(f.isMistakeClaim, isFalse);
      expect(f.category, FlagCategory.uncertain);
      expect(f.category.labelAr, 'غير مؤكد');
    }
    // Wording is cautious, never a confirmed error (§8.4).
    for (final f in flags.take(4)) {
      expect(f.category.labelAr, contains('قد تكون'));
    }
  });

  test('[RC-03] a session makes no Dart-layer network requests', () async {
    final requests = <Uri>[];
    await HttpOverrides.runZoned(() async {
      final c = controller(
        engine: MockRecitationAdapter([
          ('omitted_word', 'confirmed', 0.9, 1, 1, 0),
        ]),
      );
      await c.startSession();
      await c.stopSession();
      await c.replay();
      await c.selfMark(ayah: 1);
      await c.leaveSummary();
      await c.dispose();
    }, createHttpClient: (context) => _RecordingHttpClient(requests));
    expect(requests, isEmpty);

    // Code scan: recitation layer has no HTTP client usage at all.
    await for (final entity in Directory(
      'lib/features/recitation',
    ).list(recursive: true)) {
      if (entity is File && entity.path.endsWith('.dart')) {
        final text = await entity.readAsString();
        expect(text, isNot(contains('HttpClient')), reason: entity.path);
        expect(text, isNot(contains('http.get')), reason: entity.path);
        expect(text, isNot(contains('http.post')), reason: entity.path);
      }
    }
  });

  test('[RC-06] wrong SHA-256 or interrupted model download is '
      'deleted and never registered; removal returns to self-check', () async {
    final bytes = List<int>.filled(1024, 7);
    final goodSha = sha256.convert(bytes).toString();

    final wrongHash = File('${tmp.path}/model-wrong.onnx');
    await wrongHash.writeAsBytes(bytes);
    expect(
      await verifyModelFile(
        wrongHash,
        expectedBytes: bytes.length,
        expectedSha256: '0' * 64,
      ),
      isFalse,
    );
    expect(await wrongHash.exists(), isFalse);

    final interrupted = File('${tmp.path}/model-part.onnx');
    await interrupted.writeAsBytes(bytes.sublist(0, 500));
    expect(
      await verifyModelFile(
        interrupted,
        expectedBytes: bytes.length,
        expectedSha256: goodSha,
      ),
      isFalse,
    );
    expect(await interrupted.exists(), isFalse);

    final good = File('${tmp.path}/model-good.onnx');
    await good.writeAsBytes(bytes);
    expect(
      await verifyModelFile(
        good,
        expectedBytes: bytes.length,
        expectedSha256: goodSha,
      ),
      isTrue,
    );

    final registry = ModelRegistry(appDb);
    expect(await registry.installed(), isNull);
    await registry.register(localPath: good.path, checksum: goodSha);
    expect((await registry.installed())!.checksum, goodSha);
    final modelsDir = Directory('${tmp.path}/models');
    await modelsDir.create();
    final modelFile = File('${modelsDir.path}/model.onnx');
    await modelFile.writeAsBytes(bytes);
    await registry.remove(modelsDir: modelsDir);
    expect(await registry.installed(), isNull);
    expect(await modelFile.exists(), isFalse);

    final engine = MockRecitationAdapter(const []);
    expect(engine.installState, ModelInstallState.installed);
    await engine.removeModel();
    expect(engine.installState, ModelInstallState.notInstalled);
  });

  test('[RC-07] pronunciation flag off, disclaimer shown, telemetry '
      'off, report APIs never wired', () async {
    expect(kPronunciationEnabled, isFalse);
    expect(kRecitationDisclaimerAr, contains('لا تغني'));
    expect(kRecitationDisclaimerAr, contains('معلم مؤهل'));

    // Code lines only: comments document the prohibitions themselves.
    final adapter = (await File(
      'lib/features/recitation/tilawa_adapter.dart',
    ).readAsLines()).where((l) => !l.trimLeft().startsWith('//')).join('\n');
    expect(adapter, contains('telemetry: false'));
    expect(adapter, isNot(contains('sendReport(')));
    expect(adapter, isNot(contains('startRecording(')));
    expect(adapter, isNot(contains('Pronunciation')));
    expect(adapter, isNot(contains('pronunciation:')));
    // Pinned manifest (D-07).
    expect(kModelManifest.sdkVersion, '2.5.1');
    expect(kModelManifest.modelSha256.length, 64);
    expect(kModelManifest.totalDownloadBytes, 24869045 + 8517268);
  });

  test('[PR-02] deleting a session removes rows and audio file', () async {
    final c = controller(
      engine: MockRecitationAdapter([
        ('omitted_word', 'confirmed', 0.9, 1, 2, 100),
      ]),
    );
    await c.startSession();
    await c.stopSession();
    final sessionId = c.state.sessionId!;
    final path = c.state.recordingPath!;
    expect(c.state.flags, isNotEmpty);
    await c.deleteSession();
    expect(await repo.sessionById(sessionId), isNull);
    expect(await repo.flagsFor(sessionId), isEmpty);
    expect(await File(path).exists(), isFalse);
    await c.dispose();
  });

  test('[RC-01] WAV decode for engine analysis (16k mono PCM16)', () async {
    final wav = _makeWav([0, 16384, -16384, 32767], 16000);
    final decoded = decodeWavPcm16(wav);
    expect(decoded.sampleRate, 16000);
    expect(decoded.samples.length, 4);
    expect(decoded.samples[1], closeTo(0.5, 0.001));
    expect(decoded.samples[2], closeTo(-0.5, 0.001));
    expect(() => decodeWavPcm16(Uint8List(10)), throwsFormatException);
  });

  test('[DB-01] recitation.db v1 -> v2 migration keeps sessions', () async {
    final file = File('${tmp.path}/recitation_v1.db');
    // Create a v1-shaped database by hand, then open with Drift v2.
    final raw = NativeDatabase(file);
    final db1 = _V1RecitationDatabase(raw);
    await db1.customStatement(
      "INSERT INTO recitation_sessions (target_start_ayah_id, "
      "target_end_ayah_id, started_at) VALUES (1, 7, 1766534400)",
    );
    await db1.close();
    final db2 = RecitationDatabase(NativeDatabase(file));
    final rows = await db2.select(db2.recitationSessions).get();
    expect(rows.single.surahId, 0);
    expect(rows.single.mode, 'self_check');
    expect(rows.single.grade, isNull);
    await db2.close();
  });

  test('[PR-03] network allowlist: everyayah + tilawa model host '
      'only; code hosts match', () async {
    final allowlist = jsonDecode(
      await File('docs/security/network_allowlist.json').readAsString(),
    ) as Map<String, dynamic>;
    final destinations = (allowlist['destinations'] as List)
        .cast<Map<String, dynamic>>();
    expect(destinations.map((d) => d['host']), ['everyayah.com', 'tilawa.dev']);
    final hosts = <String>{};
    await for (final entity in Directory('lib').list(recursive: true)) {
      if (entity is File && entity.path.endsWith('.dart')) {
        final text = await entity.readAsString();
        for (final m in RegExp(r'https?://([a-zA-Z0-9.-]+)').allMatches(text)) {
          hosts.add(m.group(1)!);
        }
      }
    }
    // tilawa.dev is reached only inside the SDK (its default
    // assetBase); no other host literal exists in our code.
    expect(hosts, {'everyayah.com'});

    final permissions = jsonDecode(
      await File('docs/security/permissions_allowlist.json').readAsString(),
    ) as Map<String, dynamic>;
    final android = (permissions['android'] as List)
        .cast<Map<String, dynamic>>()
        .map((p) => p['permission']);
    expect(android, contains('android.permission.RECORD_AUDIO'));
    final manifest = await File('android/app/src/main/AndroidManifest.xml')
        .readAsString();
    for (final permission in android) {
      expect(manifest, contains(permission as String));
    }
    final plist = await File('ios/Runner/Info.plist').readAsString();
    expect(plist, contains('NSMicrophoneUsageDescription'));
  });
}

Uint8List _makeWav(List<int> samples, int sampleRate) {
  final data = ByteData(44 + samples.length * 2);
  void tag(int offset, String s) {
    for (var i = 0; i < 4; i++) {
      data.setUint8(offset + i, s.codeUnitAt(i));
    }
  }

  tag(0, 'RIFF');
  data.setUint32(4, 36 + samples.length * 2, Endian.little);
  tag(8, 'WAVE');
  tag(12, 'fmt ');
  data.setUint32(16, 16, Endian.little);
  data.setUint16(20, 1, Endian.little);
  data.setUint16(22, 1, Endian.little);
  data.setUint32(24, sampleRate, Endian.little);
  data.setUint32(28, sampleRate * 2, Endian.little);
  data.setUint16(32, 2, Endian.little);
  data.setUint16(34, 16, Endian.little);
  tag(36, 'data');
  data.setUint32(40, samples.length * 2, Endian.little);
  for (var i = 0; i < samples.length; i++) {
    data.setInt16(44 + i * 2, samples[i], Endian.little);
  }
  return data.buffer.asUint8List();
}

/// Minimal v1 schema holder to prove the v1->v2 migration (DB-01).
class _V1RecitationDatabase extends RecitationDatabase {
  _V1RecitationDatabase(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await customStatement(
        'CREATE TABLE recitation_sessions (id INTEGER PRIMARY KEY '
        'AUTOINCREMENT, target_start_ayah_id INTEGER NOT NULL, '
        'target_end_ayah_id INTEGER NOT NULL, started_at INTEGER NOT '
        'NULL, completed_at INTEGER, model_version TEXT, summary TEXT, '
        'audio_local_path TEXT)',
      );
      await customStatement(
        'CREATE TABLE recitation_events (id INTEGER PRIMARY KEY '
        'AUTOINCREMENT, session_id INTEGER NOT NULL REFERENCES '
        'recitation_sessions(id) ON DELETE CASCADE, event_type TEXT '
        'NOT NULL, expected_text TEXT, recognized_text TEXT, '
        'confidence REAL, start_offset_ms INTEGER, end_offset_ms '
        'INTEGER, review_status TEXT)',
      );
    },
  );
}

class _RecordingHttpClient implements HttpClient {
  _RecordingHttpClient(this.requests);
  final List<Uri> requests;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async {
    requests.add(url);
    throw const SocketException('network forbidden in session test');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}
