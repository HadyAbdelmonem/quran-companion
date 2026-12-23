/// Cycle 2 defect hunt: lifecycle/time honesty, download stalls and
/// cancel semantics, player races, corrupt settings/reminders/seeds,
/// DB partial-migration + corruption recovery, search/scheduling/
/// khatma fuzz. Synthetic labelled data only — no Qur'an/hadith/
/// dhikr text anywhere in this file.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_companion/core/database/app_database.dart';
import 'package:quran_companion/core/database/providers.dart';
import 'package:quran_companion/core/database/recitation_database.dart';
import 'package:quran_companion/features/adhkar/adhkar.dart';
import 'package:quran_companion/features/adhkar/adhkar_seed.dart';
import 'package:quran_companion/features/audio/audio_catalog.dart';
import 'package:quran_companion/features/audio/download_manager.dart';
import 'package:quran_companion/features/audio/player_controller.dart';
import 'package:quran_companion/features/audio/playlist.dart';
import 'package:quran_companion/features/content/content_repository.dart';
import 'package:quran_companion/features/memorization/memorization.dart';
import 'package:quran_companion/features/recitation/model_adapter.dart';
import 'package:quran_companion/features/recitation/recitation_controller.dart';
import 'package:quran_companion/features/recitation/recitation_repository.dart';
import 'package:quran_companion/features/recitation/recorder.dart';
import 'package:quran_companion/features/reminders/reminder_engine.dart';
import 'package:quran_companion/features/reminders/reminders.dart';
import 'package:quran_companion/features/search/search_logic.dart';
import 'package:quran_companion/features/settings/storage.dart';
import 'package:quran_companion/features/wird/wird_logic.dart';
import 'package:quran_companion/features/wird/wird_repository.dart';

import '../fixtures/synthetic_content.dart';

// ---------------------------------------------------------------- fakes

class _Engine implements AudioEngine {
  final loaded = <String>[];
  final seeks = <Duration>[];
  final speeds = <double>[];
  bool playing = false;
  bool autoComplete = false;
  final _completed = StreamController<void>.broadcast();
  final _positions = StreamController<Duration>.broadcast();
  final _durations = StreamController<Duration?>.broadcast();

  void emitCompleted() {
    if (!_completed.isClosed) _completed.add(null);
  }

  void emitPosition(Duration p) => _positions.add(p);
  void emitDuration(Duration? d) => _durations.add(d);

  @override
  Future<void> load(File file, {required String title}) async =>
      loaded.add(title);
  @override
  Future<void> play() async {
    playing = true;
    if (autoComplete) scheduleMicrotask(emitCompleted);
  }

  @override
  Future<void> pause() async => playing = false;
  @override
  Future<void> seek(Duration position) async => seeks.add(position);
  @override
  Future<void> setSpeed(double speed) async => speeds.add(speed);
  @override
  Stream<Duration> get positionStream => _positions.stream;
  @override
  Stream<Duration?> get durationStream => _durations.stream;
  @override
  Stream<void> get completedStream => _completed.stream;
  @override
  Future<void> dispose() async {
    await _completed.close();
    await _positions.close();
    await _durations.close();
  }
}

PlaylistItem _item(int ayah) =>
    PlaylistItem(surah: 2, ayah: ayah, kind: PlaylistItemKind.ayah);

class _Gateway implements NotificationsGateway {
  int scheduleCalls = 0;
  int concurrent = 0;
  int maxConcurrent = 0;
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<void> scheduleWeekly(List<ReminderOccurrence> occurrences) async {
    scheduleCalls++;
    concurrent++;
    if (concurrent > maxConcurrent) maxConcurrent = concurrent;
    await Future<void>.delayed(const Duration(milliseconds: 30));
    concurrent--;
  }

  @override
  Future<void> cancelAll() async {}
}

class _Recorder implements SessionRecorder {
  int starts = 0;
  int stops = 0;
  String? path;
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<void> start(String p) async {
    starts++;
    path = p;
    await File(p).writeAsBytes([1, 2, 3]);
  }

  @override
  Future<String?> stop() async {
    stops++;
    return path;
  }

  @override
  Future<void> dispose() async {}
}

class _Replay implements ReplayPlayer {
  @override
  bool get isPlaying => false;
  @override
  Stream<bool> get playingStream => const Stream.empty();
  @override
  Future<void> play(File file, {Duration? from, Duration? until}) async {}
  @override
  Future<void> stop() async {}
  @override
  Future<void> dispose() async {}
}

/// HTTP server with stall / redirect / oversize behaviours.
class _Server {
  HttpServer? _server;
  int fileRequests = 0;
  String mode = 'ok'; // ok | stall | redirect | huge | range416bad
  final payload = List<int>.generate(1000, (i) => i % 251);

  Uri get base => Uri.parse('http://127.0.0.1:${_server!.port}');

  Future<void> start() async {
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server!.listen((request) async {
      final path = request.uri.path;
      if (path.endsWith('000_checksum.md5')) {
        request.response.statusCode = HttpStatus.notFound;
        await request.response.close();
        return;
      }
      fileRequests++;
      switch (mode) {
        case 'stall':
          // Headers + a few bytes, then silence forever.
          request.response.bufferOutput = false;
          request.response.contentLength = payload.length;
          request.response.add(payload.sublist(0, 100));
          await request.response.flush();
        // Never close: the client must bound this itself.
        case 'redirect':
          request.response.statusCode = HttpStatus.found;
          request.response.headers.set(
            HttpHeaders.locationHeader,
            'https://example.invalid/evil.mp3',
          );
          await request.response.close();
        case 'huge':
          final socket = await request.response.detachSocket(
            writeHeaders: false,
          );
          socket.write(
            'HTTP/1.1 200 OK\r\nContent-Length: ${10 * 1024 * 1024}\r\n\r\n',
          );
          socket.add(payload);
          await socket.flush();
          socket.destroy();
        case 'range416bad':
          request.response.statusCode = HttpStatus.requestedRangeNotSatisfiable;
          request.response.headers.set(
            HttpHeaders.contentRangeHeader,
            'bytes */500',
          );
          await request.response.close();
        default:
          final range = request.headers.value(HttpHeaders.rangeHeader);
          if (range != null) {
            final start = int.parse(
              RegExp(r'bytes=(\d+)-').firstMatch(range)!.group(1)!,
            );
            final slice = payload.sublist(start);
            request.response.statusCode = HttpStatus.partialContent;
            request.response.headers.set(
              HttpHeaders.contentRangeHeader,
              'bytes $start-${payload.length - 1}/${payload.length}',
            );
            request.response.contentLength = slice.length;
            request.response.add(slice);
          } else {
            request.response.contentLength = payload.length;
            request.response.add(payload);
          }
          await request.response.close();
      }
    });
  }

  Future<void> stop() => _server?.close(force: true) ?? Future.value();
}

void main() {
  group('[Cycle2] dwell lifecycle/time honesty', () {
    final t0 = DateTime(2026, 12, 23, 22);

    test('suspend overnight: seconds stop at suspend, resume re-dwells', () {
      final d = DwellTracker();
      d.openPage(5, t0);
      expect(d.poll(t0.add(const Duration(seconds: 4))), isTrue);
      final left = d.suspend(t0.add(const Duration(seconds: 10)));
      expect(left!.dwell, const Duration(seconds: 10));
      expect(left.credited, isFalse, reason: 'already credited by poll');
      // 8 hours suspended: close must not invent seconds.
      expect(d.close(t0.add(const Duration(hours: 8))), isNull);
      expect(d.secondsRead, 10);
    });

    test('resume after suspend: page must dwell again if uncredited', () {
      final d = DwellTracker();
      d.openPage(5, t0);
      d.suspend(t0.add(const Duration(seconds: 1)));
      d.resume(t0.add(const Duration(hours: 8)));
      expect(d.poll(t0.add(const Duration(hours: 8, seconds: 2))), isFalse);
      expect(d.poll(t0.add(const Duration(hours: 8, seconds: 3))), isTrue);
      final left = d.close(t0.add(const Duration(hours: 8, seconds: 5)));
      expect(left!.dwell, const Duration(seconds: 5));
    });

    test('single segment dwell is capped (missed lifecycle backstop)', () {
      final d = DwellTracker();
      d.openPage(5, t0);
      final left = d.close(t0.add(const Duration(hours: 9)));
      expect(left!.dwell, lessThanOrEqualTo(const Duration(hours: 1)));
      expect(d.secondsRead, lessThanOrEqualTo(3600));
    });

    test('poll gap (timer frozen while suspended) banks only to last poll', () {
      final d = DwellTracker();
      d.openPage(5, t0);
      expect(d.poll(t0.add(const Duration(seconds: 4))), isTrue);
      // Timer frozen 8h (app suspended without lifecycle delivery).
      final after = t0.add(const Duration(hours: 8));
      expect(d.poll(after), isFalse);
      final banked = d.takePendingSegment();
      expect(banked, isNotNull);
      expect(banked!.page, 5);
      expect(banked.dwell, const Duration(seconds: 4));
      expect(d.takePendingSegment(), isNull, reason: 'drained once');
      // Already credited today: no re-credit, seconds restart from now.
      final left = d.close(after.add(const Duration(seconds: 6)));
      expect(left!.dwell, const Duration(seconds: 6));
    });
  });

  group('[Cycle2] player races', () {
    late Directory tmp;
    late File file;
    setUp(() async {
      tmp = await Directory.systemTemp.createTemp('qc_c2_player');
      file = File('${tmp.path}/a.mp3')..writeAsBytesSync([1, 2, 3]);
    });
    tearDown(() => tmp.delete(recursive: true));

    test('stop during next-ayah download: nothing plays afterwards', () async {
      final engine = _Engine();
      final gate = Completer<File>();
      final c = PlayerController(
        engine: engine,
        resolveTrack: (_) => gate.future,
      );
      final playing = c.playItems([_item(1), _item(2)]);
      await Future<void>.delayed(Duration.zero);
      await c.stop();
      gate.complete(file);
      await playing;
      expect(engine.loaded, isEmpty);
      expect(engine.playing, isFalse);
      expect(c.state.status, PlayerStatus.idle);
      await c.dispose();
    });

    test('next during download supersedes the slow resolve', () async {
      final engine = _Engine();
      final gates = <int, Completer<File>>{};
      final c = PlayerController(
        engine: engine,
        resolveTrack: (item) => (gates[item.ayah] ??= Completer<File>()).future,
      );
      final first = c.playItems([_item(1), _item(2)]);
      await Future<void>.delayed(Duration.zero);
      final second = c.next();
      await Future<void>.delayed(Duration.zero);
      gates[2]!.complete(file);
      await second;
      expect(engine.loaded, ['2:2']);
      gates[1]!.complete(file); // stale resolve finishes late
      await first;
      expect(engine.loaded, ['2:2'], reason: 'stale ayah never loads');
      expect(c.state.item, _item(2));
      expect(c.state.status, PlayerStatus.playing);
      await c.dispose();
    });

    test('pause during load wins; resume plays the loaded ayah', () async {
      final engine = _Engine();
      final gate = Completer<File>();
      final c = PlayerController(
        engine: engine,
        resolveTrack: (_) => gate.future,
      );
      final playing = c.playItems([_item(1)]);
      await Future<void>.delayed(Duration.zero);
      await c.pause();
      gate.complete(file);
      await playing;
      expect(engine.playing, isFalse);
      expect(c.state.status, PlayerStatus.paused);
      await c.resume();
      expect(engine.playing, isTrue);
      expect(c.state.status, PlayerStatus.playing);
      await c.dispose();
    });

    test('pause during pause-between holds advance until resume', () async {
      final engine = _Engine()..autoComplete = true;
      final c = PlayerController(
        engine: engine,
        resolveTrack: (_) async => file,
      );
      final playing = c.playItems(
        [_item(1), _item(2)],
        repeat: const RepeatSettings(
          mode: RepeatMode.range,
          count: 1,
          pauseBetween: Duration(milliseconds: 50),
        ),
      );
      // range count 1 has no pause step; use ayah repeat instead below.
      await playing;
      await c.dispose();

      final engine2 = _Engine()..autoComplete = true;
      final c2 = PlayerController(
        engine: engine2,
        resolveTrack: (_) async => file,
      );
      final playing2 = c2.playItems(
        [_item(1)],
        repeat: const RepeatSettings(
          mode: RepeatMode.ayah,
          count: 2,
          pauseBetween: Duration(milliseconds: 80),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await c2.pause(); // during the pause-between step
      await playing2;
      await Future<void>.delayed(const Duration(milliseconds: 120));
      expect(engine2.loaded, ['2:1'], reason: 'held while paused');
      await c2.resume();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(engine2.loaded, ['2:1', '2:1']);
      await c2.dispose();
    });

    test('seek/speed clamped; idle controls are safe no-ops', () async {
      final engine = _Engine();
      final c = PlayerController(
        engine: engine,
        resolveTrack: (_) async => file,
      );
      await c.resume(); // idle: must not throw or play
      await c.pause();
      await c.next();
      await c.previous();
      expect(c.state.status, PlayerStatus.idle);
      expect(engine.playing, isFalse);

      await c.playItems([_item(1)]);
      engine.emitDuration(const Duration(seconds: 10));
      await Future<void>.delayed(Duration.zero);
      await c.seek(const Duration(seconds: 999));
      await c.seek(const Duration(seconds: -5));
      expect(engine.seeks, [const Duration(seconds: 10), Duration.zero]);
      await c.setSpeed(99);
      expect(c.state.speed, lessThanOrEqualTo(2.0));
      await c.setSpeed(double.nan);
      expect(c.state.speed.isFinite, isTrue);
      await c.setSpeed(0);
      expect(c.state.speed, greaterThan(0));
      await c.dispose();
    });

    test('interruption: auto-resume only if it was playing and not '
        'user-paused meanwhile', () async {
      final engine = _Engine();
      final c = PlayerController(
        engine: engine,
        resolveTrack: (_) async => file,
      );
      await c.playItems([_item(1)]);
      await c.handleInterruptionBegan();
      expect(engine.playing, isFalse);
      expect(c.state.status, PlayerStatus.paused);
      await c.handleInterruptionEnded(shouldResume: true);
      expect(engine.playing, isTrue);

      await c.handleInterruptionBegan();
      await c.pause(); // user takes over during the interruption
      await c.handleInterruptionEnded(shouldResume: true);
      expect(engine.playing, isFalse, reason: 'user pause wins');

      await c.resume();
      await c.handleInterruptionBegan();
      await c.handleInterruptionEnded(shouldResume: false);
      expect(engine.playing, isFalse);
      await c.dispose();
    });

    test('repeat expansion is bounded; previous at repeat boundary', () async {
      final steps = expandRepeat([
        _item(1),
        _item(2),
      ], const RepeatSettings(mode: RepeatMode.range, count: 1000000000));
      expect(steps.length, lessThanOrEqualTo(1000));
      final steps2 = expandRepeat(
        [_item(1)],
        const RepeatSettings(
          mode: RepeatMode.ayah,
          count: 3,
          pauseBetween: Duration(days: 365),
        ),
      );
      for (final s in steps2.whereType<PlayPause>()) {
        expect(s.duration, lessThanOrEqualTo(const Duration(seconds: 60)));
      }
    });
  });

  group('[Cycle2] downloads: stall/cancel/bounds', () {
    late AppDatabase db;
    late Directory storage;
    late _Server server;
    final husary = reciterById(1);

    Future<AudioDownloadManager> manager({
      Duration idleTimeout = const Duration(seconds: 5),
      int maxTrackBytes = 64 * 1024 * 1024,
      DurationProbe? probe,
    }) async {
      await seedAudioCatalog(
        db,
        catalog: [husary],
        counts: const [7, 5, 3, 3, 3, 3, 3, 3, 3],
      );
      return AudioDownloadManager(
        db: db,
        storageDir: storage,
        baseUri: server.base,
        durationProbe: probe ?? (_) async => const Duration(seconds: 5),
        idleTimeout: idleTimeout,
        maxTrackBytes: maxTrackBytes,
      );
    }

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      storage = await Directory.systemTemp.createTemp('qc_c2_dl');
      server = _Server();
      await server.start();
    });
    tearDown(() async {
      await server.stop();
      await db.close();
      await storage.delete(recursive: true);
    });

    test('pause during a stalled chunk returns promptly, .part kept', () async {
      server.mode = 'stall';
      final m = await manager(idleTimeout: const Duration(seconds: 30));
      final download = m.downloadTrack(husary, 2, 1);
      final expectation = expectLater(
        download,
        throwsA(isA<DownloadException>()),
      );
      // Wait until the first bytes really landed in the .part.
      final partFile = File('${m.fileFor(husary, 2, 1).path}.part');
      for (var i = 0; i < 50; i++) {
        if (await partFile.exists() && await partFile.length() >= 100) break;
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
      expect(await partFile.length(), 100);
      final sw = Stopwatch()..start();
      m.pauseTrack(husary.id, 2, 1);
      await expectation.timeout(const Duration(seconds: 3));
      expect(sw.elapsed, lessThan(const Duration(seconds: 3)));
      final row = await m.trackRow(husary.id, 2, 1);
      expect(row!.downloadStatus, DownloadStatus.paused);
      expect(row.bytesDownloaded, 100);
      // Resume completes from the .part.
      server.mode = 'ok';
      final f = await m.downloadTrack(husary, 2, 1);
      expect(await f.length(), 1000);
      await m.dispose();
    });

    test(
      'delete during a stalled chunk returns promptly, files gone',
      () async {
        server.mode = 'stall';
        final m = await manager(idleTimeout: const Duration(seconds: 30));
        final download = m.downloadTrack(husary, 2, 1);
        final expectation = expectLater(
          download,
          throwsA(isA<DownloadException>()),
        );
        await Future<void>.delayed(const Duration(milliseconds: 200));
        await m.deleteTrack(husary, 2, 1).timeout(const Duration(seconds: 3));
        await expectation;
        final row = await m.trackRow(husary.id, 2, 1);
        expect(row!.downloadStatus, DownloadStatus.notDownloaded);
        expect(await m.fileFor(husary, 2, 1).exists(), isFalse);
        expect(
          await File('${m.fileFor(husary, 2, 1).path}.part').exists(),
          isFalse,
        );
        await m.dispose();
      },
    );

    test(
      'idle/stall timeout fails bounded and keeps .part for resume',
      () async {
        server.mode = 'stall';
        final m = await manager(idleTimeout: const Duration(seconds: 2));
        final sw = Stopwatch()..start();
        await expectLater(
          m.downloadTrack(husary, 2, 1),
          throwsA(isA<DownloadException>()),
        );
        expect(sw.elapsed, lessThan(const Duration(seconds: 8)));
        final row = await m.trackRow(husary.id, 2, 1);
        expect(row!.downloadStatus, DownloadStatus.failed);
        expect(
          await File('${m.fileFor(husary, 2, 1).path}.part').length(),
          100,
        );
        await m.dispose();
      },
    );

    test('redirect to another host is refused (PR-03 allowlist)', () async {
      server.mode = 'redirect';
      final m = await manager();
      await expectLater(
        m.downloadTrack(husary, 2, 1),
        throwsA(isA<DownloadException>()),
      );
      final row = await m.trackRow(husary.id, 2, 1);
      expect(row!.downloadStatus, DownloadStatus.failed);
      await m.dispose();
    });

    test('declared size beyond the per-track cap is refused early', () async {
      server.mode = 'huge';
      final m = await manager(maxTrackBytes: 1024 * 1024);
      await expectLater(
        m.downloadTrack(husary, 2, 1),
        throwsA(isA<DownloadException>()),
      );
      final part = File('${m.fileFor(husary, 2, 1).path}.part');
      expect(await part.exists() ? await part.length() : 0, lessThan(10000));
      await m.dispose();
    });

    test('416 with a mismatched total does not bless a stale .part', () async {
      server.mode = 'range416bad';
      final m = await manager();
      final part = File('${m.fileFor(husary, 2, 1).path}.part');
      await part.parent.create(recursive: true);
      await part.writeAsBytes(List<int>.filled(900, 7)); // total says 500
      await expectLater(
        m.downloadTrack(husary, 2, 1),
        throwsA(isA<DownloadException>()),
      );
      final row = await m.trackRow(husary.id, 2, 1);
      expect(row!.downloadStatus, isNot(DownloadStatus.ready));
      await m.dispose();
    });

    test('concurrent downloadSurah joins one loop', () async {
      final m = await manager();
      await Future.wait([
        m.downloadSurah(husary, 1),
        m.downloadSurah(husary, 1),
        m.downloadSurah(husary, 1),
      ]);
      expect(server.fileRequests, 7, reason: 'surah 1 has 7 ayahs, once');
      await m.dispose();
    });

    test('probe/write failure never leaves status stuck downloading', () async {
      final m = await manager(
        probe: (_) async => throw const FileSystemException('disk full'),
      );
      await expectLater(
        m.downloadTrack(husary, 2, 1),
        throwsA(isA<DownloadException>()),
      );
      final row = await m.trackRow(husary.id, 2, 1);
      expect(row!.downloadStatus, DownloadStatus.failed);
      await m.dispose();
    });

    test(
      'cancelAllDownloads stops in-flight tracks (clear-data path)',
      () async {
        server.mode = 'stall';
        final m = await manager(idleTimeout: const Duration(seconds: 30));
        final download = m.downloadTrack(husary, 2, 1);
        final expectation = expectLater(
          download,
          throwsA(isA<DownloadException>()),
        );
        await Future<void>.delayed(const Duration(milliseconds: 200));
        await m.cancelAllDownloads().timeout(const Duration(seconds: 3));
        await expectation;
        expect(m.isDownloading(husary.id, 2, 1), isFalse);
        await m.dispose();
      },
    );
  });

  group('[Cycle2] corrupt settings / reminders', () {
    test('all numeric/enum settings clamped on load and on set', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = ContentRepository(db);
      await repo.setSetting('reader_font_size', 'NaN');
      await repo.setSetting('wird_target', '-50');
      await repo.setSetting('ui_text_scale', 'NaN');
      await repo.setSetting('reminders_quiet_start', '99:99');
      await repo.setSetting('reminders_quiet_end', 'garbage');
      await repo.setSetting('language', 'fr');
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          recitationDatabaseProvider.overrideWithValue(
            RecitationDatabase(NativeDatabase.memory()),
          ),
        ],
      );
      addTearDown(container.dispose);
      final settings = await container.read(settingsProvider.future);
      expect(settings.readerFontSize, inInclusiveRange(20, 44));
      expect(settings.wirdTarget, greaterThanOrEqualTo(1));
      expect(settings.uiTextScale, inInclusiveRange(0.85, 1.5));
      expect(settings.quietStart, isNull);
      expect(settings.quietEnd, isNull);
      expect(settings.language, 'ar');

      final notifier = container.read(settingsProvider.notifier);
      await notifier.setReaderFontSize(10000);
      expect(
        container.read(settingsProvider).value!.readerFontSize,
        lessThanOrEqualTo(44),
      );
      await notifier.setWird(target: 0);
      expect(
        container.read(settingsProvider).value!.wirdTarget,
        greaterThanOrEqualTo(1),
      );
      await notifier.setLanguage('xx');
      expect(container.read(settingsProvider).value!.language, 'ar');
      await notifier.setQuietHours(start: '25:61', action: 'explode');
      final after = container.read(settingsProvider).value!;
      expect(after.quietStart, isNull);
      expect(after.quietAction, 'skip');
    });

    test('corrupt reminder rows are skipped, never crash scheduling', () {
      final occurrences = weeklyOccurrences(
        reminders: const [
          Reminder(
            id: 1,
            type: 'wird_daily',
            timeLocal: '99:99',
            daysMask: 127,
            enabled: true,
          ),
          Reminder(
            id: 2,
            type: 'wird_daily',
            timeLocal: 'garbage',
            daysMask: 127,
            enabled: true,
          ),
          Reminder(
            id: 3,
            type: 'wird_daily',
            timeLocal: '07:00',
            daysMask: 0,
            enabled: true,
          ),
          Reminder(
            id: 4,
            type: 'wird_daily',
            timeLocal: '07:30',
            daysMask: 999,
            enabled: true,
          ),
          Reminder(
            id: 5,
            type: 'wird_daily',
            timeLocal: '08:00',
            daysMask: 127,
            enabled: true,
          ),
        ],
        quietStart: 'bogus',
        quietEnd: 'also-bogus',
        quietAction: 'defer',
      );
      // Only the valid row (and the mask-clamped row's valid bits) fire;
      // crucially: no throw, no hour 99.
      expect(occurrences.every((o) => o.hour >= 0 && o.hour <= 23), isTrue);
      expect(occurrences.where((o) => o.reminderId == 5), hasLength(7));
      expect(isQuietTime('bogus', '06:00', '23:00'), isFalse);
    });

    test(
      'concurrent syncSchedule coalesces (resume + settings race)',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final gateway = _Gateway();
        final service = ReminderService(
          db: db,
          gateway: gateway,
          readSetting: (_) async => null,
          writeSetting: (_, _) async {},
          quietHours: () => (start: null, end: null, action: 'skip'),
        );
        await service.createReminder(type: 'wird_daily', timeLocal: '07:00');
        gateway.scheduleCalls = 0;
        await Future.wait([
          service.syncSchedule(),
          service.syncSchedule(),
          service.syncSchedule(),
        ]);
        expect(gateway.maxConcurrent, 1);
        expect(gateway.scheduleCalls, lessThanOrEqualTo(2));
      },
    );
  });

  group('[Cycle2] seed import fuzz (Dart)', () {
    test('content seeder refuses malformed/empty/count-lying seeds', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final seeder = ContentSeeder(db);
      for (final bad in [
        'not json',
        '[]',
        '{"format":"quran-companion-seed/1"}',
        '{"format":"quran-companion-seed/1","ayahs":[],"surahs":[],'
            '"mushaf_pages":[],"basmala_headers":[],'
            '"dataset_sha256":"${ContentSeeder.sha256Hex('')}",'
            '"counts":{"surahs":0,"ayahs":0,"juz":0,"hizb":0,"pages":0}}',
      ]) {
        await expectLater(
          seeder.importSeedJson(bad),
          throwsA(isA<FormatException>()),
          reason: bad,
        );
      }
      // Counts lie about the payload.
      final doc = jsonDecode(syntheticSeedJson()) as Map<String, dynamic>;
      (doc['counts'] as Map<String, dynamic>)['ayahs'] = 6236;
      await expectLater(
        seeder.importSeedJson(jsonEncode(doc)),
        throwsA(isA<FormatException>()),
      );
      // Duplicate ayah ref with otherwise-valid hashes.
      final doc2 = jsonDecode(syntheticSeedJson()) as Map<String, dynamic>;
      final ayahs = doc2['ayahs'] as List;
      (ayahs[1] as Map<String, dynamic>)['ayah_number'] = 1;
      await expectLater(
        seeder.importSeedJson(jsonEncode(doc2)),
        throwsA(isA<FormatException>()),
      );
      // The honest fixture still imports.
      await seeder.importSeedJson(syntheticSeedJson());
      expect(await ContentRepository(db).ayahCount(), 11);
    });

    test('adhkar seed refuses duplicates/unknown fields/huge refs', () {
      Map<String, dynamic> doc(List<Map<String, Object?>> entries) => {
        'format': adhkarSeedFormat,
        'version': 'test-1',
        'source': 'synthetic test source',
        'licence': 'test only',
        'reviewed_by': 'test',
        'entries': entries,
      };
      Map<String, Object?> entry({
        int surah = 1,
        int start = 1,
        int end = 2,
        String category = 'morning',
      }) => {
        'surah_id': surah,
        'start_ayah': start,
        'end_ayah': end,
        'repeat_count': 3,
        'category': category,
        'source_reference': 'synthetic reference — TEST ONLY',
      };
      expect(
        () => parseAdhkarSeed(jsonEncode(doc([entry(), entry()]))),
        throwsA(isA<FormatException>()),
        reason: 'exact duplicate',
      );
      expect(
        () => parseAdhkarSeed(
          jsonEncode(
            doc([
              {...entry(), 'surprise': 1},
            ]),
          ),
        ),
        throwsA(isA<FormatException>()),
        reason: 'unknown field',
      );
      expect(
        () => parseAdhkarSeed(jsonEncode(doc([entry(end: 1000000000)]))),
        throwsA(isA<FormatException>()),
        reason: 'end beyond any surah',
      );
      expect(
        () => parseAdhkarSeed(
          jsonEncode(doc(List.generate(10001, (i) => entry(start: 1, end: 1)))),
        ),
        throwsA(isA<FormatException>()),
        reason: 'entry count cap',
      );
      // Same ref in a different category is a different item: allowed.
      final ok = parseAdhkarSeed(
        jsonEncode(doc([entry(), entry(category: 'evening')])),
      );
      expect(ok.entries, hasLength(2));
    });
  });

  group('[Cycle2] DB integrity', () {
    test(
      'partial migration (column added, version not bumped) recovers',
      () async {
        final tmp = await Directory.systemTemp.createTemp('qc_c2_mig');
        addTearDown(() => tmp.delete(recursive: true));
        final file = File('${tmp.path}/app.db');
        var db = AppDatabase(NativeDatabase(file));
        await db
            .into(db.bookmarks)
            .insert(
              BookmarksCompanion.insert(
                ayahId: 1,
                createdAt: DateTime.utc(2026),
              ),
            );
        // Simulate a crash after addColumn but before user_version bump:
        // item_type already exists while user_version says 3.
        await db.customStatement('PRAGMA user_version = 3');
        await db.close();
        db = AppDatabase(NativeDatabase(file));
        addTearDown(db.close);
        expect((await db.select(db.bookmarks).get()), hasLength(1));
        expect(db.schemaVersion, 4);
      },
    );

    test('partial recitation migration recovers the same way', () async {
      final tmp = await Directory.systemTemp.createTemp('qc_c2_mig2');
      addTearDown(() => tmp.delete(recursive: true));
      final file = File('${tmp.path}/rec.db');
      var db = RecitationDatabase(NativeDatabase(file));
      await db
          .into(db.recitationSessions)
          .insert(
            RecitationSessionsCompanion.insert(
              targetStartAyahId: 1,
              targetEndAyahId: 7,
              startedAt: DateTime.utc(2026),
            ),
          );
      await db.customStatement('PRAGMA user_version = 1');
      await db.close();
      db = RecitationDatabase(NativeDatabase(file));
      addTearDown(db.close);
      expect((await db.select(db.recitationSessions).get()), hasLength(1));
    });

    test(
      'corrupt DB file is quarantined, fresh DB opens, notice recorded',
      () async {
        final tmp = await Directory.systemTemp.createTemp('qc_c2_corrupt');
        addTearDown(() => tmp.delete(recursive: true));
        final file = File('${tmp.path}/quran_companion.db');
        await file.writeAsBytes(List<int>.generate(4096, (i) => i % 256));
        final db = await openAppDatabaseFile(file);
        addTearDown(db.close);
        // Fresh DB is usable and empty; corrupt bytes preserved aside.
        expect(await db.select(db.bookmarks).get(), isEmpty);
        final quarantined = tmp
            .listSync()
            .where((e) => e.path.contains('.corrupt-'))
            .toList();
        expect(quarantined, hasLength(1));
        expect(await File(quarantined.single.path).length(), 4096);
        final notice = await ContentRepository(db)
            .setting('db_recovery_notice');
        expect(notice, isNotNull);
      },
    );

    test('storage sizing tolerates missing dirs and broken symlinks', () async {
      final tmp = await Directory.systemTemp.createTemp('qc_c2_storage');
      addTearDown(() => tmp.delete(recursive: true));
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final audio = Directory('${tmp.path}/audio')..createSync();
      File('${audio.path}/a.mp3').writeAsBytesSync([1, 2, 3]);
      Link('${audio.path}/broken.mp3').createSync('${tmp.path}/gone.mp3');
      final service = StorageService(
        db: db,
        audioDir: audio,
        modelsDir: Directory('${tmp.path}/missing'),
        recordingsDir: null,
      );
      final breakdown = await service.breakdown();
      expect(breakdown.audioBytes, 3);
      expect(breakdown.modelBytes, 0);
      await service.deleteAudioDownloads();
      expect(audio.listSync(), isEmpty);
    });
  });

  group('[Cycle2] search/scheduling/khatma fuzz', () {
    test('normalization is idempotent; diacritic-only query matches none', () {
      final samples = [
        'كِتَابٌ مُدَرَّسَةٌ',
        '  أ إ آ ٱ ى ة ؤ ئ  ',
        'كلمة\u0640\u0640 أخرى',
        '\u064B\u064C\u0651',
        'a  b\tc\nd',
        '',
        '   ',
        'ٱلْكِتَٰب',
      ];
      for (final s in samples) {
        final once = normalizeSearchTextDart(s);
        expect(normalizeSearchTextDart(once), once, reason: s);
      }
      expect(normalizeSearchTextDart('\u064B\u064C\u0651'), '');
      expect(searchPhraseDart('\u064B\u064C', ['كتاب مدرسة']), isEmpty);
      expect(searchAllWordsDart('   ', ['كتاب']), isEmpty);
      expect(searchPhraseDart('', ['كتاب']), isEmpty);
    });

    test('scheduling property: box bounds + due monotonic in grade', () {
      for (var box = -2; box <= 9; box++) {
        for (final grade in ReviewGrade.values) {
          for (final early in [true, false]) {
            final r = scheduleReviewDart(
              boxAtStartOfDay: box,
              scheduledDay: 100,
              today: early ? 90 : 110,
              grade: grade,
            );
            if (r.newBox != null) {
              expect(r.newBox, inInclusiveRange(0, 5));
            }
            expect(r.nextReviewDay, greaterThanOrEqualTo(90));
          }
        }
      }
      // Worse grade never schedules later than a better grade (due day).
      for (var box = 0; box <= 5; box++) {
        final good = scheduleReviewDart(
          boxAtStartOfDay: box,
          scheduledDay: 100,
          today: 100,
          grade: ReviewGrade.good,
        );
        final hesitant = scheduleReviewDart(
          boxAtStartOfDay: box,
          scheduledDay: 100,
          today: 100,
          grade: ReviewGrade.hesitant,
        );
        final forgot = scheduleReviewDart(
          boxAtStartOfDay: box,
          scheduledDay: 100,
          today: 100,
          grade: ReviewGrade.forgot,
        );
        expect(forgot.nextReviewDay, lessThanOrEqualTo(hesitant.nextReviewDay));
        expect(hesitant.nextReviewDay, lessThanOrEqualTo(good.nextReviewDay));
      }
    });

    test('khatma math survives corrupt stored rate/pages', () {
      for (final ppd in [0.0, -3.0, double.nan, double.infinity]) {
        final math = KhatmaMath(
          totalPages: 604,
          pagesPerDay: ppd,
          readPages: 10,
          activeDaysElapsed: 5,
        );
        expect(math.daysRemaining, greaterThan(0));
        expect(math.projectedFinishKey('2026-12-23'), isNotEmpty);
        expect(math.dueTodayPages, greaterThanOrEqualTo(0));
      }
      final over = KhatmaMath(
        totalPages: 604,
        pagesPerDay: 10,
        readPages: 99999,
        activeDaysElapsed: -5,
        startPage: 9999,
      );
      expect(over.remainingPages, 0);
      expect(over.expectedPageToday, inInclusiveRange(1, 604));
    });

    test('date boundaries: leap, month/year ends, corrupt keys', () {
      expect(addDaysToKey('2028-02-28', 1), '2028-02-29');
      expect(addDaysToKey('2028-02-29', 1), '2028-03-01');
      expect(addDaysToKey('2026-12-31', 1), '2027-01-01');
      expect(addDaysToKey('2026-01-31', 1), '2026-02-01');
      expect(daysBetweenKeys('2028-02-28', '2028-03-01'), 2);
      expect(isValidDateKey('2028-02-29'), isTrue);
      expect(isValidDateKey('2026-02-29'), isFalse);
      expect(isValidDateKey('2026-13-01'), isFalse);
      expect(isValidDateKey('garbage'), isFalse);
      // Corrupt stored days never crash streak math.
      final streak = streakMath([
        '2026-12-22',
        'garbage',
        '2026-02-30',
        '2026-12-23',
      ], '2026-12-23');
      expect(streak.current, 2);
      expect(streak.totalDays, 2);
    });

    test('wird repo: concurrent credit/seconds lose nothing', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = WirdRepository(db);
      final results = await Future.wait([
        repo.recordCreditedPage(
          page: 5,
          localDate: '2026-12-23',
          unit: WirdUnit.pages,
          target: 5,
          ayahsPerPage: const {5: 10},
        ),
        repo.recordCreditedPage(
          page: 5,
          localDate: '2026-12-23',
          unit: WirdUnit.pages,
          target: 5,
          ayahsPerPage: const {5: 10},
        ),
      ]);
      expect(results.where((r) => r), hasLength(1));
      expect(await db.select(db.readingEvents).get(), hasLength(1));
      await Future.wait([
        repo.addSeconds('2026-12-23', 30),
        repo.addSeconds('2026-12-23', 45),
      ]);
      expect((await repo.day('2026-12-23'))!.secondsRead, 75);
      await repo.addSeconds('2026-12-23', 1000000000);
      expect(
        (await repo.day('2026-12-23'))!.secondsRead,
        lessThanOrEqualTo(75 + 86400),
      );
    });

    test('adhkar counter target is clamped sane', () {
      expect(DhikrCounter(target: 0).target, greaterThanOrEqualTo(1));
      expect(DhikrCounter(target: -5).tap(), isTrue);
    });
  });

  group('[Cycle2] recitation session races/timer', () {
    test(
      'double start/stop are single-flight; elapsed never negative',
      () async {
        final tmp = await Directory.systemTemp.createTemp('qc_c2_rec');
        addTearDown(() => tmp.delete(recursive: true));
        final recDb = RecitationDatabase(NativeDatabase.memory());
        addTearDown(recDb.close);
        final recorder = _Recorder();
        var now = DateTime(2026, 12, 23, 10);
        final c = RecitationController(
          repository: RecitationRepository(
            recDb,
            recordingsDir: Directory('${tmp.path}/recordings'),
          ),
          recorder: recorder,
          player: _Replay(),
          engine: MockRecitationAdapter(const [], installed: false),
          keepRecordings: false,
          resolveAyahIds: (_) async => (0, 0),
          clock: () => now,
        );
        await Future.wait([c.startSession(), c.startSession()]);
        expect(recorder.starts, 1);
        expect(c.state.stage, RecitationStage.recording);
        now = now.subtract(const Duration(hours: 2)); // clock jumps back
        await Future<void>.delayed(const Duration(milliseconds: 1100));
        expect(c.state.elapsed.isNegative, isFalse);
        await Future.wait([c.stopSession(), c.stopSession()]);
        expect(recorder.stops, 1);
        expect(c.state.stage, RecitationStage.summary);
        await c.dispose();
      },
    );
  });
}
