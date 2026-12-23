/// Audio library + downloads management (DS-01 v3 screen 7, T-17):
/// reciter → surah, size shown before download (§44), progress,
/// pause/retry/delete, storage accounting. Honest empty/offline/
/// licence states (T-36); works by surah:ayah reference while the
/// content dataset is absent.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/providers.dart';
import '../../core/localization/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/design.dart';
import 'audio_catalog.dart';
import 'audio_providers.dart';
import 'download_manager.dart';

class _SurahState {
  const _SurahState({required this.ready, required this.total, this.status});
  final int ready;
  final int total;
  final String? status;
}

final _audioDataProvider =
    FutureProvider.autoDispose<
      (
        Map<int, String>,
        Map<(int, int), _SurahState>,
        Map<int, ({int bytes, int tracks})>,
      )
    >((ref) async {
      ref.watch(dataRevisionProvider);
      final manager = await ref.watch(audioReadyProvider.future);
      final db = ref.watch(appDatabaseProvider);
      final surahs = await ref.watch(contentRepositoryProvider).surahs();
      final rows = await db.select(db.audioTracks).get();
      final states = <(int, int), _SurahState>{};
      for (final row in rows) {
        final key = (row.reciterId, row.surahId);
        final cur = states[key] ?? const _SurahState(ready: 0, total: 0);
        states[key] = _SurahState(
          ready:
              cur.ready + (row.downloadStatus == DownloadStatus.ready ? 1 : 0),
          total: cur.total + 1,
          status:
              row.downloadStatus == DownloadStatus.downloading ||
                  row.downloadStatus == DownloadStatus.paused ||
                  row.downloadStatus == DownloadStatus.failed
              ? row.downloadStatus
              : cur.status,
        );
      }
      return (
        {for (final s in surahs) s.id: s.nameAr},
        states,
        await manager.storageByReciter(),
      );
    });

class AudioScreen extends ConsumerStatefulWidget {
  const AudioScreen({super.key});
  @override
  ConsumerState<AudioScreen> createState() => _AudioScreenState();
}

class _AudioScreenState extends ConsumerState<AudioScreen> {
  ReciterEntry _reciter = defaultReciter;
  int _surah = 1;
  int _ayah = 1;
  StreamSubscription<DownloadProgress>? _progressSub;
  String? _busyLabel;

  @override
  void initState() {
    super.initState();
    ref.read(audioReadyProvider.future).then((manager) {
      _progressSub = manager.progress.listen((_) {
        if (mounted) ref.read(dataRevisionProvider.notifier).bump();
      });
    });
  }

  @override
  void dispose() {
    _progressSub?.cancel();
    super.dispose();
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on DownloadException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message(english: context.isEnglish))),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(context.s.audioFailed)));
      }
    } finally {
      if (mounted) {
        setState(() => _busyLabel = null);
        ref.read(dataRevisionProvider.notifier).bump();
      }
    }
  }

  Future<bool> _confirmDownload(int estimatedBytes, String what) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${context.s.audioDownloadSurah}: $what'),
        content: SingleChildScrollView(
          child: Text(
            '${context.s.audioEstimatedSize}: ${(context.isEnglish ? formatBytesEn(estimatedBytes) : formatBytesAr(estimatedBytes))}\n\n'
            '${context.s.audioMeteredWarning}\n\n'
            '${context.s.audioLicenceNotice}',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.s.audioDownloadSurah),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final data = ref.watch(_audioDataProvider);
    return Scaffold(
      body: SafeArea(
        child: data.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => _message(
            context,
            context.s.audioFailed,
            context.s.audioOfflineNote,
          ),
          data: (d) {
            final (names, states, storage) = d;
            final totalStorage = storage.values.fold(
              0,
              (sum, v) => sum + v.bytes,
            );
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                ScreenHeading(
                  title: context.s.navAudio,
                  subtitle: context.s.audioSubtitle,
                ),
                WellCard(
                  child: Text(
                    context.s.audioLicenceNotice,
                    style: TextStyle(color: p.text2),
                  ),
                ),
                if (names.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      context.s.audioContentAbsentNote,
                      style: TextStyle(color: p.muted),
                    ),
                  ),
                for (final reciter in audioCatalog)
                  _reciterCard(context, reciter, states, storage),
                const SizedBox(height: 8),
                Text(
                  context.s.audioChooseSurah,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                _referencePicker(context, names),
                const SizedBox(height: 16),
                Text(
                  context.s.audioDownloadsTitle,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                if (totalStorage == 0)
                  Text(
                    context.s.audioStorageEmpty,
                    style: TextStyle(color: p.muted),
                  )
                else
                  for (final reciter in audioCatalog)
                    if ((storage[reciter.id]?.bytes ?? 0) > 0)
                      Card(
                        child: ListTile(
                          title: Text(
                            context.isEnglish
                                ? '${reciter.nameEn} — ${reciter.bitrateKbps}'
                                : '${reciter.nameAr} — ${arabicDigits(reciter.bitrateKbps)}',
                          ),
                          subtitle: Text(
                            '${(context.isEnglish ? formatBytesEn(storage[reciter.id]!.bytes) : formatBytesAr(storage[reciter.id]!.bytes))} · '
                            '${ayahsLabelAr(storage[reciter.id]!.tracks)}',
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            tooltip: context.s.audioDelete,
                            onPressed: () => _guard(() async {
                              final manager = await ref.read(
                                audioReadyProvider.future,
                              );
                              await manager.deleteReciter(reciter);
                            }),
                          ),
                        ),
                      ),
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    context.s.audioOfflineNote,
                    style: TextStyle(color: p.muted),
                  ),
                ),
                if (_busyLabel != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Row(
                      children: [
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        const SizedBox(width: 12),
                        Flexible(child: Text(_busyLabel!)),
                        TextButton.icon(
                          onPressed: () async {
                            final manager = await ref.read(
                              audioReadyProvider.future,
                            );
                            manager.pauseSurah(_reciter.id, _surah);
                          },
                          icon: const Icon(Icons.pause),
                          label: Text(context.s.audioPause),
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _message(BuildContext context, String title, String body) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      ScreenHeading(title: context.s.navAudio, subtitle: title),
      Text(body),
    ],
  );

  Widget _reciterCard(
    BuildContext context,
    ReciterEntry reciter,
    Map<(int, int), _SurahState> states,
    Map<int, ({int bytes, int tracks})> storage,
  ) {
    final p = context.palette;
    final selected = reciter.id == _reciter.id;
    final readySurahs = states.entries
        .where(
          (e) =>
              e.key.$1 == reciter.id &&
              e.value.ready == e.value.total &&
              e.value.total > 0,
        )
        .length;
    final downloaded = storage[reciter.id]?.bytes ?? 0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  reciter.name(english: context.isEnglish),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  context.isEnglish
                      ? '${reciter.bitrateKbps} kbps'
                      : 'جودة ${arabicDigits(reciter.bitrateKbps)}',
                  style: TextStyle(color: p.muted),
                ),
                if (reciter.isDefault)
                  Chip(
                    label: Text(context.tr('الافتراضي', 'Default')),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              downloaded == 0
                  ? context.s.audioNotDownloaded
                  : context.isEnglish
                  ? 'Downloaded $readySurahs surahs · '
                  : 'تم تنزيل ${surahsLabelAr(readySurahs)} · '
                        '${(context.isEnglish ? formatBytesEn(downloaded) : formatBytesAr(downloaded))}',
              style: TextStyle(color: p.text2),
            ),
            Text(
              '${context.s.audioTotalSize}: '
              '${(context.isEnglish ? formatBytesEn(reciter.estimatedTotalBytes) : formatBytesAr(reciter.estimatedTotalBytes))}',
              style: TextStyle(color: p.muted),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Semantics(
                  selected: selected,
                  button: true,
                  label: context.isEnglish
                      ? 'Choose ${reciter.nameEn} ${reciter.bitrateKbps} kbps'
                      : 'اختيار ${reciter.nameAr} جودة ${reciter.bitrateKbps}',
                  child: selected
                      ? FilledButton.tonal(
                          onPressed: () {},
                          child: Text(
                            context.tr('القارئ المختار', 'Selected reciter'),
                          ),
                        )
                      : OutlinedButton(
                          onPressed: () => setState(() => _reciter = reciter),
                          child: Text(
                            context.tr('اختيار القارئ', 'Choose reciter'),
                          ),
                        ),
                ),
                FilledButton.icon(
                  onPressed: () async {
                    setState(() => _reciter = reciter);
                    await ref
                        .read(playerProvider.notifier)
                        .playRange(
                          reciter: reciter,
                          surah: _surah,
                          startAyah: _ayah,
                          endAyah: ayahCountForSurah(_surah),
                        );
                    if (context.mounted) context.go('/audio/player');
                  },
                  icon: const Icon(Icons.play_arrow),
                  label: Text(context.s.audioPlay),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _referencePicker(BuildContext context, Map<int, String> names) {
    final p = context.palette;
    final count = ayahCountForSurah(_surah);
    final surahName =
        names[_surah] ??
        (context.isEnglish ? 'Surah $_surah' : 'سورة ${arabicDigits(_surah)}');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.s.audioByReference, style: TextStyle(color: p.muted)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _numberStepper(
                  label: context.s.audioSurahNumber,
                  value: _surah,
                  min: 1,
                  max: 114,
                  onChanged: (v) => setState(() {
                    _surah = v;
                    _ayah = 1;
                  }),
                ),
                _numberStepper(
                  label: context.s.audioAyahNumber,
                  value: _ayah,
                  min: 1,
                  max: count,
                  onChanged: (v) => setState(() => _ayah = v),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              context.isEnglish
                  ? '$surahName · $count ayahs · '
                        '${context.s.audioEstimatedSize}: '
                        '${formatBytesEn(_reciter.estimateBytesForAyahs(count))}'
                  : '$surahName · ${ayahsLabelAr(count)} · '
                        '${context.s.audioEstimatedSize}: '
                        '${formatBytesAr(_reciter.estimateBytesForAyahs(count))}',
              style: TextStyle(color: p.text2),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: () async {
                    await ref
                        .read(playerProvider.notifier)
                        .playRange(
                          reciter: _reciter,
                          surah: _surah,
                          startAyah: _ayah,
                          endAyah: count,
                        );
                    if (context.mounted) context.go('/audio/player');
                  },
                  icon: const Icon(Icons.play_arrow),
                  label: Text(context.s.audioPlay),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final estimate = _reciter.estimateBytesForAyahs(count);
                    if (!await _confirmDownload(estimate, surahName)) return;
                    setState(
                      () => _busyLabel =
                          '${context.s.audioDownloading}: $surahName',
                    );
                    await _guard(() async {
                      final manager = await ref.read(audioReadyProvider.future);
                      await manager.downloadSurah(_reciter, _surah);
                    });
                  },
                  icon: const Icon(Icons.download_outlined),
                  label: Text(context.s.audioDownloadSurah),
                ),
                OutlinedButton.icon(
                  onPressed: () => _guard(() async {
                    final manager = await ref.read(audioReadyProvider.future);
                    await manager.deleteSurah(_reciter, _surah);
                  }),
                  icon: const Icon(Icons.delete_outline),
                  label: Text(context.s.audioDelete),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _numberStepper({
    required String label,
    required int value,
    required int min,
    required int max,
    required ValueChanged<int> onChanged,
  }) {
    return Semantics(
      label: '$label ${arabicDigits(value)}',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          IconButton(
            icon: const Icon(Icons.remove_circle_outline),
            tooltip: context.isEnglish ? 'Decrease $label' : 'إنقاص $label',
            onPressed: value > min ? () => onChanged(value - 1) : null,
          ),
          Text(
            arabicDigits(value),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: context.isEnglish ? 'Increase $label' : 'زيادة $label',
            onPressed: value < max ? () => onChanged(value + 1) : null,
          ),
        ],
      ),
    );
  }
}
