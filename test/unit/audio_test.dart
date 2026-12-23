// Phase 3 audio tests: AU-01/AU-02/AU-04/AU-05/AU-06/PR-03.
// Fake HTTP server (dart:io) + fake player engine. Synthetic bytes
// only — no Qur'an text, no real audio.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_companion/core/database/app_database.dart';
import 'package:quran_companion/features/audio/audio_catalog.dart';
import 'package:quran_companion/features/audio/download_manager.dart';
import 'package:quran_companion/features/audio/player_controller.dart';
import 'package:quran_companion/features/audio/playlist.dart';

class FakeServer {
  FakeServer(this.files, {this.manifestMd5, this.cutFirstFileRequest = false});

  /// path (e.g. /Husary_64kbps/002001.mp3) -> bytes
  final Map<String, List<int>> files;
  final Map<String, String>? manifestMd5;
  bool cutFirstFileRequest;
  bool ignoreRange = false;
  final rangeHeadersSeen = <String?>[];
  HttpServer? _server;

  Uri get base => Uri.parse('http://127.0.0.1:${_server!.port}');

  Future<void> start() async {
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server!.listen((request) async {
      final path = request.uri.path;
      if (path.endsWith('000_checksum.md5')) {
        if (manifestMd5 == null) {
          request.response.statusCode = HttpStatus.notFound;
        } else {
          request.response.write(
            manifestMd5!.entries.map((e) => '${e.value}  ${e.key}').join('\n'),
          );
        }
        await request.response.close();
        return;
      }
      final bytes = files[path];
      if (bytes == null) {
        request.response.statusCode = HttpStatus.notFound;
        await request.response.close();
        return;
      }
      rangeHeadersSeen.add(request.headers.value(HttpHeaders.rangeHeader));
      if (cutFirstFileRequest) {
        cutFirstFileRequest = false;
        // Cut at 50%: declare full length, send half, drop the socket.
        final socket = await request.response.detachSocket(writeHeaders: false);
        final half = bytes.length ~/ 2;
        socket.write(
          'HTTP/1.1 200 OK\r\nContent-Length: ${bytes.length}\r\n'
          'Accept-Ranges: bytes\r\n\r\n',
        );
        socket.add(bytes.sublist(0, half));
        await socket.flush();
        await Future<void>.delayed(const Duration(milliseconds: 100));
        socket.destroy();
        return;
      }
      final range = request.headers.value(HttpHeaders.rangeHeader);
      if (range != null && !ignoreRange) {
        final start = int.parse(
          RegExp(r'bytes=(\d+)-').firstMatch(range)!.group(1)!,
        );
        final slice = bytes.sublist(start);
        request.response.statusCode = HttpStatus.partialContent;
        request.response.headers.set(
          HttpHeaders.contentRangeHeader,
          'bytes $start-${bytes.length - 1}/${bytes.length}',
        );
        request.response.contentLength = slice.length;
        request.response.add(slice);
      } else {
        request.response.contentLength = bytes.length;
        request.response.add(bytes);
      }
      await request.response.close();
    });
  }

  Future<void> stop() => _server?.close(force: true) ?? Future.value();
}

class FakeEngine implements AudioEngine {
  final played = <String>[];
  final _completed = StreamController<void>.broadcast();
  bool playing = false;

  @override
  Future<void> load(File file, {required String title}) async {
    played.add(title);
  }

  @override
  Future<void> play() async {
    playing = true;
    // Finish immediately so the controller advances deterministically.
    scheduleMicrotask(() => _completed.add(null));
  }

  @override
  Future<void> pause() async => playing = false;
  @override
  Future<void> seek(Duration position) async {}
  @override
  Future<void> setSpeed(double speed) async {}
  @override
  Stream<Duration> get positionStream => const Stream.empty();
  @override
  Stream<Duration?> get durationStream => const Stream.empty();
  @override
  Stream<void> get completedStream => _completed.stream;
  @override
  Future<void> dispose() => _completed.close();
}

void main() {
  late AppDatabase db;
  late Directory storage;
  late FakeServer server;
  final husary = reciterById(1);
  final minshawi = reciterById(3);
  final payload = List<int>.generate(1000, (i) => i % 251);

  Future<AudioDownloadManager> manager() async {
    await seedAudioCatalog(
      db,
      catalog: [husary, minshawi],
      counts: const [7, 5, 3, 3, 3, 3, 3, 3, 3],
    );
    return AudioDownloadManager(
      db: db,
      storageDir: storage,
      baseUri: server.base,
      durationProbe: (_) async => const Duration(seconds: 5),
    );
  }

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    storage = await Directory.systemTemp.createTemp('qc_audio_test');
  });

  tearDown(() async {
    await server.stop();
    await db.close();
    await storage.delete(recursive: true);
  });

  test('[AU-01] cut at 50% resumes with Range and becomes ready', () async {
    server = FakeServer(
      {'/Husary_64kbps/002001.mp3': payload},
      manifestMd5: {'002001.mp3': md5.convert(payload).toString()},
      cutFirstFileRequest: true,
    );
    await server.start();
    final m = await manager();

    await expectLater(
      m.downloadTrack(husary, 2, 1),
      throwsA(isA<DownloadException>()),
    );
    var row = await m.trackRow(husary.id, 2, 1);
    expect(row!.downloadStatus, DownloadStatus.failed);
    expect(row.bytesDownloaded, payload.length ~/ 2);

    final file = await m.downloadTrack(husary, 2, 1);
    expect(await file.readAsBytes(), payload);
    expect(server.rangeHeadersSeen.last, 'bytes=${payload.length ~/ 2}-');
    row = await m.trackRow(husary.id, 2, 1);
    expect(row!.downloadStatus, DownloadStatus.ready);
    expect(row.fileSize, payload.length);
    expect(row.checksum, sha256.convert(payload).toString());
    expect(row.durationMs, 5000);
  });

  test('[AU-01] server ignoring Range restarts cleanly', () async {
    server = FakeServer({
      '/Husary_64kbps/002001.mp3': payload,
    }, cutFirstFileRequest: true)..ignoreRange = true;
    await server.start();
    final m = await manager();
    await expectLater(
      m.downloadTrack(husary, 2, 1),
      throwsA(isA<DownloadException>()),
    );
    final file = await m.downloadTrack(husary, 2, 1);
    expect(await file.readAsBytes(), payload);
  });

  test(
    '[AU-01] checksum mismatch deletes file and never marks ready',
    () async {
      server = FakeServer(
        {'/Husary_64kbps/002001.mp3': payload},
        manifestMd5: {'002001.mp3': '0' * 32},
      );
      await server.start();
      final m = await manager();
      await expectLater(
        m.downloadTrack(husary, 2, 1),
        throwsA(isA<DownloadException>()),
      );
      expect(await m.fileFor(husary, 2, 1).exists(), isFalse);
      final row = await m.trackRow(husary.id, 2, 1);
      expect(row!.downloadStatus, isNot(DownloadStatus.ready));
    },
  );

  test('[AU-01] duplicate download calls join one transfer', () async {
    server = FakeServer({'/Husary_64kbps/002001.mp3': payload});
    await server.start();
    final m = await manager();
    final a = m.downloadTrack(husary, 2, 1);
    final b = m.downloadTrack(husary, 2, 1);
    expect(identical(a, b), isTrue);
    await a;
    expect(server.rangeHeadersSeen.length, 1);
  });

  test('[AU-02] deleting downloads removes files and updates DB', () async {
    server = FakeServer({
      '/Husary_64kbps/002001.mp3': payload,
      '/Husary_64kbps/002002.mp3': payload,
    });
    await server.start();
    final m = await manager();
    await m.downloadTrack(husary, 2, 1);
    await m.downloadTrack(husary, 2, 2);
    expect((await m.storageByReciter())[husary.id]!.bytes, payload.length * 2);

    await m.deleteSurah(husary, 2);
    expect(await m.fileFor(husary, 2, 1).exists(), isFalse);
    expect(await m.fileFor(husary, 2, 2).exists(), isFalse);
    for (final ayah in [1, 2]) {
      final row = await m.trackRow(husary.id, 2, ayah);
      expect(row!.downloadStatus, DownloadStatus.notDownloaded);
      expect(row.localPath, isNull);
      expect(row.fileSize, isNull);
    }
    expect(await m.storageByReciter(), isEmpty);
  });

  test('[AU-06] missing file resets to not-downloaded at startup', () async {
    server = FakeServer({'/Husary_64kbps/002001.mp3': payload});
    await server.start();
    final m = await manager();
    final file = await m.downloadTrack(husary, 2, 1);
    await file.delete();

    final reset = await m.reconcileOnStartup();
    expect(reset, 1);
    final row = await m.trackRow(husary.id, 2, 1);
    expect(row!.downloadStatus, DownloadStatus.notDownloaded);
    expect(row.localPath, isNull);
  });

  test('[AU-05] basmala playlist rule per reciter, surahs 1/9, mid-surah', () {
    List<String> refs(ReciterEntry r, int surah, int start, int end) =>
        buildPlaylist(
          reciter: r,
          surah: surah,
          startAyah: start,
          endAyah: end,
        ).map((i) => '${i.surah}:${i.ayah}:${i.kind.name}').toList();

    // Husary: basmala inside SSS001 — never prepend, any surah.
    expect(refs(husary, 2, 1, 3), ['2:1:ayah', '2:2:ayah', '2:3:ayah']);
    expect(refs(husary, 9, 1, 2), ['9:1:ayah', '9:2:ayah']);
    expect(refs(husary, 1, 1, 2), ['1:1:ayah', '1:2:ayah']);
    expect(refs(husary, 2, 3, 4), ['2:3:ayah', '2:4:ayah']);

    // Minshawi: prepend SSS000 except surahs 1 and 9; mid-surah none.
    expect(refs(minshawi, 2, 1, 3), [
      '2:0:basmala',
      '2:1:ayah',
      '2:2:ayah',
      '2:3:ayah',
    ]);
    expect(refs(minshawi, 1, 1, 2), ['1:1:ayah', '1:2:ayah']);
    expect(refs(minshawi, 9, 1, 2), ['9:1:ayah', '9:2:ayah']);
    expect(refs(minshawi, 2, 3, 4), ['2:3:ayah', '2:4:ayah']);
  });

  test('[AU-04] repeat ayah/range with pauses plays exact sequence', () async {
    server = FakeServer({});
    await server.start();
    final items = buildPlaylist(
      reciter: minshawi,
      surah: 2,
      startAyah: 1,
      endAyah: 2,
    );

    Future<List<String>> run(RepeatSettings repeat) async {
      final engine = FakeEngine();
      final pauses = <Duration>[];
      final controller = PlayerController(
        engine: engine,
        resolveTrack: (item) async {
          final f = File('${storage.path}/${item.surah}_${item.ayah}.mp3');
          await f.writeAsBytes(payload);
          return f;
        },
        delay: (d) async => pauses.add(d),
      );
      await controller.playItems(items, repeat: repeat);
      // Let the completion chain drain.
      for (
        var i = 0;
        i < 50 && controller.state.status != PlayerStatus.finished;
        i++
      ) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
      expect(controller.state.status, PlayerStatus.finished);
      await controller.dispose();
      return [...engine.played, 'pauses:${pauses.length}'];
    }

    // Ayah repeat x2: basmala once, each ayah twice.
    expect(await run(const RepeatSettings(mode: RepeatMode.ayah, count: 2)), [
      'بسملة',
      '2:1',
      '2:1',
      '2:2',
      '2:2',
      'pauses:0',
    ]);
    // Range repeat x2 with a pause between repetitions.
    expect(
      await run(
        const RepeatSettings(
          mode: RepeatMode.range,
          count: 2,
          pauseBetween: Duration(seconds: 2),
        ),
      ),
      ['بسملة', '2:1', '2:2', 'بسملة', '2:1', '2:2', 'pauses:1'],
    );
    // No repeat: plain sequence.
    expect(await run(const RepeatSettings()), [
      'بسملة',
      '2:1',
      '2:2',
      'pauses:0',
    ]);
  });

  test('[PR-03] network allowlist: everyayah + tilawa model host; '
      'code hosts match', () async {
    server = FakeServer({});
    await server.start();
    final allowlist = jsonDecode(
      await File('docs/security/network_allowlist.json').readAsString(),
    ) as Map<String, dynamic>;
    final destinations = (allowlist['destinations'] as List)
        .cast<Map<String, dynamic>>();
    expect(destinations.map((d) => d['host']), ['everyayah.com', 'tilawa.dev']);
    expect(
      (allowlist['planned_future'] as List).cast<Map<String, dynamic>>().any(
        (d) => d['host'] == 'everyayah.com',
      ),
      isFalse,
    );
    // No other http(s) host literals in production code.
    final hosts = <String>{};
    await for (final entity in Directory('lib').list(recursive: true)) {
      if (entity is File && entity.path.endsWith('.dart')) {
        final text = await entity.readAsString();
        for (final m in RegExp(r'https?://([a-zA-Z0-9.-]+)').allMatches(text)) {
          hosts.add(m.group(1)!);
        }
      }
    }
    expect(hosts, {'everyayah.com'});
  });

  test('catalog seeds reciters and tracks, default is Husary 64', () async {
    server = FakeServer({});
    await server.start();
    await seedAudioCatalog(db);
    final reciters = await db.select(db.reciters).get();
    expect(reciters.length, 3);
    final tracks = await db.select(db.audioTracks).get();
    // 6236 ayahs x3 + 112 separate basmala files (Minshawi, excl. 1,9).
    expect(tracks.length, 6236 * 3 + 112);
    expect(defaultReciter.folder, 'Husary_64kbps');
    expect(ayahCounts.length, 114);
    expect(ayahCounts.fold(0, (a, b) => a + b), 6236);
  });
}
