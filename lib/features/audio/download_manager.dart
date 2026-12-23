/// Download manager (spec §7.1, §44; AU-01/AU-02/AU-06).
///
/// - Strictly user-initiated downloads from the catalog host only
///   (everyayah.com; PR-03). Never bundled, never re-hosted.
/// - HTTP Range resume from a `.part` file; a server ignoring Range
///   (200 instead of 206) restarts that file cleanly.
/// - A file is ready only if size > 0, matches Content-Length when
///   given, MD5 matches the source manifest when available, SHA-256
///   matches the first verified copy (§44), and the duration probe
///   decodes a valid duration. Any mismatch deletes the file and
///   reports — it is never played.
/// - App-managed storage under `<support>/audio/` (excluded from OS
///   backup, §26.2). Duplicate downloads are prevented.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';
import 'audio_catalog.dart';

/// Probes a downloaded file's duration; null = does not decode.
/// Faked in tests; the default is a dependency-free MP3 frame scan.
typedef DurationProbe = Future<Duration?> Function(File file);

/// Default probe: estimate duration from the first valid MP3 frame's
/// bitrate and the file size. Returns null when no frame header is
/// found (corrupt/unsupported file). The real engine (just_audio)
/// re-validates on play; this gate only stops junk being marked ready.
Future<Duration?> mp3DurationProbe(File file) async {
  final raf = await file.open();
  try {
    final head = await raf.read(65536);
    var i = 0;
    // Skip an ID3v2 tag if present. A tag can exceed the 64KiB head
    // read (embedded artwork); seek past it and read a fresh window
    // instead of rejecting a valid file (Cycle 1).
    var window = head;
    if (head.length > 10 &&
        head[0] == 0x49 &&
        head[1] == 0x44 &&
        head[2] == 0x33) {
      final size =
          ((head[6] & 0x7f) << 21) |
          ((head[7] & 0x7f) << 14) |
          ((head[8] & 0x7f) << 7) |
          (head[9] & 0x7f);
      final tagEnd = 10 + size;
      if (tagEnd >= head.length) {
        await raf.setPosition(tagEnd);
        window = await raf.read(65536);
        i = 0;
      } else {
        i = tagEnd;
      }
    }
    const bitratesV1L3 = [
      0,
      32,
      40,
      48,
      56,
      64,
      80,
      96,
      112,
      128,
      160,
      192,
      224,
      256,
      320,
      0,
    ];
    for (; i + 4 <= window.length; i++) {
      if (window[i] != 0xff || (window[i + 1] & 0xe0) != 0xe0) continue;
      final version = (window[i + 1] >> 3) & 0x3;
      final layer = (window[i + 1] >> 1) & 0x3;
      final brIndex = (window[i + 2] >> 4) & 0xf;
      if (version != 3 || layer != 1 || brIndex == 0 || brIndex == 15) {
        continue;
      }
      final kbps = bitratesV1L3[brIndex];
      final size = await file.length();
      if (kbps <= 0 || size <= 0) return null;
      return Duration(milliseconds: (size * 8) ~/ kbps);
    }
    return null;
  } finally {
    await raf.close();
  }
}

class DownloadProgress {
  const DownloadProgress({
    required this.reciterId,
    required this.surah,
    required this.ayah,
    required this.bytesDownloaded,
    required this.totalBytes,
    required this.status,
  });
  final int reciterId;
  final int surah;
  final int ayah;
  final int bytesDownloaded;
  final int? totalBytes;
  final String status;

  double? get fraction => (totalBytes == null || totalBytes == 0)
      ? null
      : (bytesDownloaded / totalBytes!).clamp(0.0, 1.0);
}

class DownloadException implements Exception {
  DownloadException(this.messageAr, [this.cause, this.messageEn]);
  final String messageAr;
  final Object? cause;
  final String? messageEn;
  String message({required bool english}) =>
      english ? (messageEn ?? messageAr) : messageAr;
  @override
  String toString() => 'DownloadException: $messageAr ($cause)';
}

class _PausedSignal implements Exception {
  const _PausedSignal();
}

class AudioDownloadManager {
  AudioDownloadManager({
    required this.db,
    required this.storageDir,
    this.baseUri,
    DurationProbe? durationProbe,
    HttpClient Function()? clientFactory,
    this.idleTimeout = const Duration(seconds: 30),
    this.maxTrackBytes = 64 * 1024 * 1024,
  }) : durationProbe = durationProbe ?? mp3DurationProbe,
       _clientFactory = clientFactory ?? HttpClient.new;

  /// Idle/stall bound (Cycle 2): no bytes (or no response) for this
  /// long fails the download with the `.part` kept for resume, so a
  /// stalled chunk can never hang pause/delete forever. Pause and
  /// delete additionally close the active client immediately.
  final Duration idleTimeout;

  /// Per-ayah size cap (Cycle 2): a declared or streamed size beyond
  /// this is refused before it can fill the disk. The longest ayah
  /// file at catalog bitrates is a few MB; 64 MiB is generous.
  final int maxTrackBytes;

  final AppDatabase db;

  /// App-managed audio directory (excluded from backup, §26.2).
  final Directory storageDir;

  /// Test override (fake server); production uses [audioBaseUrl].
  final Uri? baseUri;
  final DurationProbe durationProbe;
  final HttpClient Function() _clientFactory;

  final _inFlight = <(int, int, int), Future<File>>{};
  final _pauseRequested = <(int, int, int)>{};
  // Delete-during-download races (Cycle 1): a delete marks the track
  // (and any running surah loop) cancelled and waits for the transfer
  // to stop, so a deleted file never comes back as ready.
  final _cancelRequested = <(int, int, int)>{};
  final _surahLoops = <(int, int)>{};
  final _surahInFlight = <(int, int), Future<void>>{};
  final _activeClients = <(int, int, int), HttpClient>{};
  final _surahCancelRequested = <(int, int)>{};
  final _manifestCache = <int, Map<String, String>?>{};
  final _progress = StreamController<DownloadProgress>.broadcast();

  Stream<DownloadProgress> get progress => _progress.stream;

  File fileFor(ReciterEntry reciter, int surah, int ayah) => File(
    '${storageDir.path}/${reciter.folder}/${audioFileName(surah, ayah)}',
  );

  File _partFor(ReciterEntry reciter, int surah, int ayah) =>
      File('${fileFor(reciter, surah, ayah).path}.part');

  Future<AudioTrack?> trackRow(int reciterId, int surah, int ayah) =>
      (db.select(db.audioTracks)..where(
            (t) =>
                t.reciterId.equals(reciterId) &
                t.surahId.equals(surah) &
                t.ayahNumber.equals(ayah),
          ))
          .getSingleOrNull();

  Future<void> _update(
    int reciterId,
    int surah,
    int ayah,
    AudioTracksCompanion values,
  ) async {
    await (db.update(db.audioTracks)..where(
          (t) =>
              t.reciterId.equals(reciterId) &
              t.surahId.equals(surah) &
              t.ayahNumber.equals(ayah),
        ))
        .write(values);
  }

  void _emit(
    ReciterEntry r,
    int surah,
    int ayah,
    int bytes,
    int? total,
    String status,
  ) {
    if (!_progress.isClosed) {
      _progress.add(
        DownloadProgress(
          reciterId: r.id,
          surah: surah,
          ayah: ayah,
          bytesDownloaded: bytes,
          totalBytes: total,
          status: status,
        ),
      );
    }
  }

  /// Download one ayah file (or basmala ayah 0). Duplicate calls for
  /// the same track join the in-flight download instead of starting
  /// a second one. Already-ready files return immediately.
  Future<File> downloadTrack(ReciterEntry reciter, int surah, int ayah) {
    final key = (reciter.id, surah, ayah);
    final existing = _inFlight[key];
    if (existing != null) return existing;
    final future = _download(reciter, surah, ayah).whenComplete(() {
      _inFlight.remove(key);
      _pauseRequested.remove(key);
      _cancelRequested.remove(key);
    });
    _inFlight[key] = future;
    return future;
  }

  /// Pause an in-flight download; the `.part` file stays for resume.
  /// The active client is closed at once (Cycle 2) so a stalled
  /// chunk does not delay the pause until the idle timeout.
  void pauseTrack(int reciterId, int surah, int ayah) {
    final key = (reciterId, surah, ayah);
    _pauseRequested.add(key);
    _activeClients[key]?.close(force: true);
  }

  /// Pause every in-flight track of a surah (downloads queue, T-17).
  void pauseSurah(int reciterId, int surah) {
    for (final key in _inFlight.keys.toList()) {
      if (key.$1 == reciterId && key.$2 == surah) {
        pauseTrack(key.$1, key.$2, key.$3);
      }
    }
  }

  /// Cancel every in-flight download and wait for them to stop
  /// (Cycle 2: clear-data / delete-downloads must not delete files
  /// out from under a running transfer).
  Future<void> cancelAllDownloads() async {
    for (final key in _inFlight.keys.toList()) {
      _cancelRequested.add(key);
      _activeClients[key]?.close(force: true);
    }
    for (final loopKey in _surahLoops.toList()) {
      _surahCancelRequested.add(loopKey);
    }
    for (final future in _inFlight.values.toList()) {
      try {
        await future;
      } catch (_) {}
    }
  }

  bool isDownloading(int reciterId, int surah, int ayah) =>
      _inFlight.containsKey((reciterId, surah, ayah));

  Future<File> _download(ReciterEntry reciter, int surah, int ayah) async {
    final key = (reciter.id, surah, ayah);
    final target = fileFor(reciter, surah, ayah);
    final row = await trackRow(reciter.id, surah, ayah);
    if (row?.downloadStatus == DownloadStatus.ready &&
        await target.exists() &&
        await target.length() > 0) {
      return target;
    }
    final part = _partFor(reciter, surah, ayah);
    var have = 0;
    try {
      await target.parent.create(recursive: true);
      have = await part.exists() ? await part.length() : 0;
    } on FileSystemException catch (e) {
      await _fail(reciter, surah, ayah, 0);
      throw DownloadException(
        'تعذّر الكتابة على مساحة التخزين، تأكد إن فيه مكان فاضي',
        e,
        'Could not write to storage; check that there is free space',
      );
    }
    if (have > maxTrackBytes) {
      // A stale oversized .part can never become a valid ayah file.
      await _deleteQuietly(part);
      have = 0;
    }

    await _update(
      reciter.id,
      surah,
      ayah,
      AudioTracksCompanion(
        downloadStatus: const Value(DownloadStatus.downloading),
        bytesDownloaded: Value(have),
      ),
    );
    _emit(reciter, surah, ayah, have, null, DownloadStatus.downloading);

    final client = _clientFactory();
    _activeClients[key] = client;
    try {
      final uri = trackUri(reciter, surah, ayah, base: baseUri);
      final request = await client.getUrl(uri).timeout(idleTimeout);
      // PR-03 (Cycle 2): never follow a redirect off the catalog
      // host — a 3xx is a failure, not a detour to another origin.
      request.followRedirects = false;
      if (have > 0) {
        request.headers.set(HttpHeaders.rangeHeader, 'bytes=$have-');
      }
      final response = await request.close().timeout(idleTimeout);
      if (response.statusCode == HttpStatus.requestedRangeNotSatisfiable &&
          have > 0) {
        // 416 only blesses the .part when the server's total equals
        // what we hold (Cycle 2); a stale/oversized part is dropped.
        final range = response.headers.value(HttpHeaders.contentRangeHeader);
        final total = range == null
            ? null
            : int.tryParse(
                RegExp(r'bytes \*/(\d+)').firstMatch(range)?.group(1) ?? '',
              );
        if (total != have) {
          await _deleteQuietly(part);
          await _fail(reciter, surah, ayah, 0);
          throw DownloadException(
            'الملف الجزئي لا يطابق المصدر، تم حذفه وجرّب التنزيل من جديد',
            null,
            'The partial file does not match the source; it was deleted, download again',
          );
        }
        // Part is already complete: verify it as-is below.
      } else if (response.statusCode == HttpStatus.ok ||
          response.statusCode == HttpStatus.partialContent) {
        final resumed = response.statusCode == HttpStatus.partialContent;
        if (!resumed) have = 0; // server ignored Range: restart cleanly
        if (resumed) {
          // Validate Content-Range start (Cycle 1): a 206 from the
          // wrong offset appended to .part would corrupt the file.
          final range = response.headers.value(HttpHeaders.contentRangeHeader);
          final start = range == null
              ? null
              : int.tryParse(
                  RegExp(r'bytes (\d+)-').firstMatch(range)?.group(1) ?? '',
                );
          if (start == null || start > have) {
            await _fail(reciter, surah, ayah, have);
            throw DownloadException(
              'استجابة الاستكمال من المصدر غير صالحة، جرّب مرة أخرى',
              null,
              'Invalid resume response from the source; try again',
            );
          }
          have = start;
        }
        final declared = response.contentLength; // -1 when unknown
        final total = declared < 0 ? null : have + declared;
        if (total != null && total > maxTrackBytes) {
          await _fail(reciter, surah, ayah, have);
          throw DownloadException(
            'حجم الملف من المصدر أكبر من المتوقع، تم إيقاف التنزيل',
            null,
            'The file from the source is larger than expected; download stopped',
          );
        }
        // Synchronous writes: bytes that arrived survive a cut
        // connection, so the .part file is a true resume point.
        final raf = await part.open(
          mode: resumed ? FileMode.append : FileMode.write,
        );
        if (resumed && await part.length() != have) {
          await raf.truncate(have);
          await raf.setPosition(have);
        }
        var received = have;
        try {
          // Idle timeout per chunk (Cycle 2): a stalled stream
          // fails bounded instead of hanging pause/delete.
          await for (final chunk in response.timeout(idleTimeout)) {
            if (_cancelRequested.contains(key)) {
              throw DownloadException(
                'تم حذف التنزيل',
                null,
                'Download deleted',
              );
            }
            if (_pauseRequested.contains(key)) {
              throw const _PausedSignal();
            }
            received += chunk.length;
            if (received > maxTrackBytes ||
                (total != null && received > total)) {
              throw DownloadException(
                'حجم الملف من المصدر أكبر من المتوقع، تم إيقاف التنزيل',
                null,
                'The file from the source is larger than expected; download stopped',
              );
            }
            raf.writeFromSync(chunk);
            _emit(
              reciter,
              surah,
              ayah,
              received,
              total,
              DownloadStatus.downloading,
            );
          }
        } on _PausedSignal {
          await raf.close();
          await _markPaused(reciter, surah, ayah, received, total);
          throw DownloadException(
            'تم إيقاف التنزيل مؤقتًا',
            null,
            'Download paused',
          );
        } catch (e) {
          try {
            await raf.close();
          } catch (_) {}
          // Pause/delete close the client (Cycle 2): the resulting
          // stream error is their signal, not a network failure.
          if (_cancelRequested.contains(key)) {
            throw DownloadException('تم حذف التنزيل', null, 'Download deleted');
          }
          if (_pauseRequested.contains(key)) {
            final bytes = await part.exists() ? await part.length() : received;
            await _markPaused(reciter, surah, ayah, bytes, total);
            throw DownloadException(
              'تم إيقاف التنزيل مؤقتًا',
              null,
              'Download paused',
            );
          }
          rethrow;
        }
        await raf.close();
        if (total != null && received != total) {
          await _fail(reciter, surah, ayah, received);
          throw DownloadException(
            'الملف وصل ناقصًا، جرّب التنزيل مرة أخرى للاستكمال',
            null,
            'The file arrived incomplete; download again to resume',
          );
        }
      } else {
        await _fail(reciter, surah, ayah, have);
        throw DownloadException(
          'تعذّر التنزيل من المصدر (رمز ${response.statusCode})',
          null,
          'Download from the source failed (code ${response.statusCode})',
        );
      }
    } on DownloadException {
      rethrow;
    } on TimeoutException catch (e) {
      if (_cancelRequested.contains(key)) {
        throw DownloadException('تم حذف التنزيل', null, 'Download deleted');
      }
      if (_pauseRequested.contains(key)) {
        final bytes = await part.exists() ? await part.length() : have;
        await _markPaused(reciter, surah, ayah, bytes, null);
        throw DownloadException(
          'تم إيقاف التنزيل مؤقتًا',
          null,
          'Download paused',
        );
      }
      final bytes = await part.exists() ? await part.length() : have;
      await _fail(reciter, surah, ayah, bytes);
      throw DownloadException(
        'توقف التنزيل لعدم وصول بيانات، والاستكمال ممكن من مكان ما وقف',
        e,
        'Download stalled with no data arriving; resume is possible from where it stopped',
      );
    } on FileSystemException catch (e) {
      // Disk full / write error (Cycle 2): say so honestly instead
      // of blaming the connection; .part stays for resume.
      final bytes = await part.exists() ? await part.length() : have;
      await _fail(reciter, surah, ayah, bytes);
      throw DownloadException(
        'تعذّر الكتابة على مساحة التخزين، تأكد إن فيه مكان فاضي ثم استكمل',
        e,
        'Could not write to storage; check free space, then resume',
      );
    } catch (e) {
      if (_cancelRequested.contains(key)) {
        throw DownloadException('تم حذف التنزيل', null, 'Download deleted');
      }
      if (_pauseRequested.contains(key)) {
        final bytes = await part.exists() ? await part.length() : have;
        await _markPaused(reciter, surah, ayah, bytes, null);
        throw DownloadException(
          'تم إيقاف التنزيل مؤقتًا',
          null,
          'Download paused',
        );
      }
      // Network cut etc.: keep .part so retry resumes (AU-01).
      final bytes = await part.exists() ? await part.length() : have;
      await _fail(reciter, surah, ayah, bytes);
      throw DownloadException(
        'انقطع الاتصال أثناء التنزيل، والاستكمال ممكن من مكان ما وقف',
        e,
        'Connection dropped during download; resume is possible from where it stopped',
      );
    } finally {
      _activeClients.remove(key);
      client.close(force: true);
    }

    // Pause/delete requested after the last chunk still wins over
    // marking ready (Cycle 1). Pause keeps .part for resume.
    await _throwIfPauseOrCancel(reciter, surah, ayah, part);

    // ---- Verification gate (§44): never mark ready / never play junk.
    // Any failure here (probe, rename, read) must land in `failed`,
    // never leave the row stuck at `downloading` (Cycle 2).
    try {
      final size = await part.exists() ? await part.length() : 0;
      if (size <= 0) {
        await _deleteQuietly(part);
        await _fail(reciter, surah, ayah, 0);
        throw DownloadException(
          'الملف المنزّل فارغ، تم حذفه',
          null,
          'The downloaded file is empty and was deleted',
        );
      }
      final bytes = await part.readAsBytes();
      final sha = sha256.convert(bytes).toString();
      final manifest = await _manifest(reciter);
      final expectedMd5 = manifest?[audioFileName(surah, ayah)];
      if (expectedMd5 != null &&
          md5.convert(bytes).toString() != expectedMd5.toLowerCase()) {
        await _deleteQuietly(part);
        await _fail(reciter, surah, ayah, 0);
        throw DownloadException(
          'بصمة الملف لا تطابق مصدره، تم حذفه ولم يُشغَّل',
          null,
          'File fingerprint does not match its source; deleted and not played',
        );
      }
      final knownSha = row?.checksum;
      if (knownSha != null && knownSha.isNotEmpty && knownSha != sha) {
        await _deleteQuietly(part);
        await _fail(reciter, surah, ayah, 0);
        throw DownloadException(
          'الملف مختلف عن النسخة الموثقة قبل كده، تم حذفه ولم يُشغَّل',
          null,
          'The file differs from the previously verified copy; deleted and not played',
        );
      }
      final duration = await durationProbe(part);
      if (duration == null || duration <= Duration.zero) {
        await _deleteQuietly(part);
        await _fail(reciter, surah, ayah, 0);
        throw DownloadException(
          'الملف لا يُقرأ كصوت صالح، تم حذفه',
          null,
          'The file does not read as valid audio and was deleted',
        );
      }
      // Pause/delete during verification still wins (Cycle 2).
      await _throwIfPauseOrCancel(reciter, surah, ayah, part);
      // A stale target must not block the rename (Windows refuses
      // rename-over-existing).
      await _deleteQuietly(target);
      await part.rename(target.path);
      await _update(
        reciter.id,
        surah,
        ayah,
        AudioTracksCompanion(
          downloadStatus: const Value(DownloadStatus.ready),
          localPath: Value(target.path),
          fileSize: Value(size),
          bytesDownloaded: Value(size),
          checksum: Value(sha),
          durationMs: Value(duration.inMilliseconds),
        ),
      );
      _emit(reciter, surah, ayah, size, size, DownloadStatus.ready);
      return target;
    } on DownloadException {
      rethrow;
    } catch (e) {
      final bytes = await part.exists() ? await part.length() : 0;
      await _fail(reciter, surah, ayah, bytes);
      throw DownloadException(
        'تعذّر إكمال التنزيل على الجهاز، جرّب مرة أخرى للاستكمال',
        e,
        'Could not finish the download on this device; try again to resume',
      );
    }
  }

  Future<void> _markPaused(
    ReciterEntry reciter,
    int surah,
    int ayah,
    int bytes,
    int? total,
  ) async {
    await _update(
      reciter.id,
      surah,
      ayah,
      AudioTracksCompanion(
        downloadStatus: const Value(DownloadStatus.paused),
        bytesDownloaded: Value(bytes),
      ),
    );
    _emit(reciter, surah, ayah, bytes, total, DownloadStatus.paused);
  }

  Future<void> _throwIfPauseOrCancel(
    ReciterEntry reciter,
    int surah,
    int ayah,
    File part,
  ) async {
    final key = (reciter.id, surah, ayah);
    if (_cancelRequested.contains(key)) {
      throw DownloadException('تم حذف التنزيل', null, 'Download deleted');
    }
    if (_pauseRequested.contains(key)) {
      final bytes = await part.exists() ? await part.length() : 0;
      await _markPaused(reciter, surah, ayah, bytes, bytes);
      throw DownloadException(
        'تم إيقاف التنزيل مؤقتًا',
        null,
        'Download paused',
      );
    }
  }

  Future<void> _fail(
    ReciterEntry reciter,
    int surah,
    int ayah,
    int bytes,
  ) async {
    await _update(
      reciter.id,
      surah,
      ayah,
      AudioTracksCompanion(
        downloadStatus: const Value(DownloadStatus.failed),
        bytesDownloaded: Value(bytes),
      ),
    );
    _emit(reciter, surah, ayah, bytes, null, DownloadStatus.failed);
  }

  Future<void> _deleteQuietly(File f) async {
    try {
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }

  /// MD5 manifest for the reciter folder, cached per session. Null
  /// when unavailable (then SHA-256 pinning still applies, §44).
  Future<Map<String, String>?> _manifest(ReciterEntry reciter) async {
    if (_manifestCache.containsKey(reciter.id)) {
      return _manifestCache[reciter.id];
    }
    Map<String, String>? parsed;
    final client = _clientFactory();
    try {
      final request = await client
          .getUrl(manifestUri(reciter, base: baseUri))
          .timeout(idleTimeout);
      request.followRedirects = false;
      final response = await request.close().timeout(idleTimeout);
      if (response.statusCode == HttpStatus.ok) {
        // Bounded manifest read (Cycle 2): ~6k lines expected.
        final buffer = StringBuffer();
        await for (final chunk
            in response.transform(utf8.decoder).timeout(idleTimeout)) {
          buffer.write(chunk);
          if (buffer.length > 2 * 1024 * 1024) {
            throw const FormatException('manifest too large');
          }
        }
        final text = buffer.toString();
        parsed = {};
        for (final line in text.split('\n')) {
          final parts = line.trim().split(RegExp(r'\s+'));
          if (parts.length >= 2 && parts[0].length == 32) {
            parsed[parts[1].replaceFirst('*', '')] = parts[0].toLowerCase();
          }
        }
        if (parsed.isEmpty) parsed = null;
      } else {}
    } catch (_) {
      parsed = null;
    } finally {
      client.close(force: true);
    }
    // Cache only a successful manifest (Cycle 1): a transient failure
    // must not disable MD5 verification for the whole session.
    if (parsed != null) _manifestCache[reciter.id] = parsed;
    return parsed;
  }

  /// Download a whole surah sequentially (polite concurrency, §44),
  /// including the separate basmala file where the rule needs one.
  /// Stops at the first failure; already-ready ayahs are skipped, so
  /// retry resumes the surah where it stopped.
  Future<void> downloadSurah(ReciterEntry reciter, int surah) {
    final loopKey = (reciter.id, surah);
    // Concurrent same-surah requests join one loop (Cycle 2).
    final existing = _surahInFlight[loopKey];
    if (existing != null) return existing;
    final future = _downloadSurah(reciter, surah).whenComplete(() {
      _surahInFlight.remove(loopKey);
    });
    _surahInFlight[loopKey] = future;
    return future;
  }

  Future<void> _downloadSurah(ReciterEntry reciter, int surah) async {
    final loopKey = (reciter.id, surah);
    _surahLoops.add(loopKey);
    try {
      final ayahs = <int>[
        if (reciter.basmalaRule == BasmalaRule.separateFile &&
            surah != 1 &&
            surah != 9)
          0,
        for (var a = 1; a <= ayahCountForSurah(surah); a++) a,
      ];
      for (final ayah in ayahs) {
        // A delete during the loop stops the whole surah (Cycle 1),
        // not just the current ayah.
        if (_surahCancelRequested.contains(loopKey)) {
          throw DownloadException('تم حذف التنزيل', null, 'Download deleted');
        }
        await downloadTrack(reciter, surah, ayah);
      }
    } finally {
      _surahLoops.remove(loopKey);
      _surahCancelRequested.remove(loopKey);
    }
  }

  /// Delete one track's files and reset its DB row (AU-02). The
  /// verified SHA-256 is kept so a re-download must match it (§44).
  Future<void> deleteTrack(ReciterEntry reciter, int surah, int ayah) async {
    final key = (reciter.id, surah, ayah);
    final inFlight = _inFlight[key];
    if (inFlight != null) {
      _cancelRequested.add(key);
      _activeClients[key]?.close(force: true);
      try {
        await inFlight;
      } catch (_) {
        // Expected: the transfer stops with DownloadException.
      }
    }
    await _deleteQuietly(fileFor(reciter, surah, ayah));
    await _deleteQuietly(_partFor(reciter, surah, ayah));
    await _update(
      reciter.id,
      surah,
      ayah,
      const AudioTracksCompanion(
        downloadStatus: Value(DownloadStatus.notDownloaded),
        localPath: Value(null),
        fileSize: Value(null),
        bytesDownloaded: Value(0),
        durationMs: Value(null),
      ),
    );
    _emit(reciter, surah, ayah, 0, null, DownloadStatus.notDownloaded);
  }

  Future<void> deleteSurah(ReciterEntry reciter, int surah) async {
    if (_surahLoops.contains((reciter.id, surah))) {
      _surahCancelRequested.add((reciter.id, surah));
    }
    final rows =
        await (db.select(db.audioTracks)..where(
              (t) => t.reciterId.equals(reciter.id) & t.surahId.equals(surah),
            ))
            .get();
    for (final row in rows) {
      await deleteTrack(reciter, surah, row.ayahNumber);
    }
  }

  Future<void> deleteReciter(ReciterEntry reciter) async {
    for (final loopKey in _surahLoops) {
      if (loopKey.$1 == reciter.id) _surahCancelRequested.add(loopKey);
    }
    final pending = [
      for (final entry in _inFlight.entries)
        if (entry.key.$1 == reciter.id) entry,
    ];
    for (final entry in pending) {
      _cancelRequested.add(entry.key);
      _activeClients[entry.key]?.close(force: true);
    }
    for (final entry in pending) {
      try {
        await entry.value;
      } catch (_) {}
    }
    final dir = Directory('${storageDir.path}/${reciter.folder}');
    try {
      if (await dir.exists()) await dir.delete(recursive: true);
    } catch (_) {}
    await (db.update(
      db.audioTracks,
    )..where((t) => t.reciterId.equals(reciter.id))).write(
      const AudioTracksCompanion(
        downloadStatus: Value(DownloadStatus.notDownloaded),
        localPath: Value(null),
        fileSize: Value(null),
        bytesDownloaded: Value(0),
        durationMs: Value(null),
      ),
    );
  }

  /// Startup reconciliation (AU-06): rows marked ready whose file is
  /// missing or empty reset to not-downloaded; interrupted downloads
  /// become paused (resumable), never stuck "downloading".
  Future<int> reconcileOnStartup() async {
    var reset = 0;
    final rows = await db.select(db.audioTracks).get();
    for (final row in rows) {
      if (row.downloadStatus == DownloadStatus.ready) {
        final path = row.localPath;
        final ok =
            path != null &&
            await File(path).exists() &&
            await File(path).length() > 0;
        if (!ok) {
          await _update(
            row.reciterId,
            row.surahId,
            row.ayahNumber,
            const AudioTracksCompanion(
              downloadStatus: Value(DownloadStatus.notDownloaded),
              localPath: Value(null),
              fileSize: Value(null),
              bytesDownloaded: Value(0),
              durationMs: Value(null),
            ),
          );
          reset++;
        }
      } else if (row.downloadStatus == DownloadStatus.downloading) {
        await _update(
          row.reciterId,
          row.surahId,
          row.ayahNumber,
          const AudioTracksCompanion(
            downloadStatus: Value(DownloadStatus.paused),
          ),
        );
      }
    }
    return reset;
  }

  /// Storage accounting from DB rows (ready files only).
  Future<Map<int, ({int bytes, int tracks})>> storageByReciter() async {
    final rows = await (db.select(
      db.audioTracks,
    )..where((t) => t.downloadStatus.equals(DownloadStatus.ready))).get();
    final out = <int, ({int bytes, int tracks})>{};
    for (final row in rows) {
      final cur = out[row.reciterId] ?? (bytes: 0, tracks: 0);
      out[row.reciterId] = (
        bytes: cur.bytes + (row.fileSize ?? 0),
        tracks: cur.tracks + 1,
      );
    }
    return out;
  }

  Future<void> dispose() => _progress.close();
}
