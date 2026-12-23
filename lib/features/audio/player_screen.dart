/// Full player (DS-01 v3, T-18) + mini-player fixed above the bottom
/// navigation (T-19). Previous points right and next points left in
/// RTL (v3 fix); pause is two filled rectangles (T-01, Icons.pause);
/// the currently playing ayah is highlighted (T-12).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide RepeatMode;

import '../../core/localization/strings.dart';
import '../../core/theme/app_theme.dart';
import 'audio_catalog.dart';
import 'audio_providers.dart';
import 'player_controller.dart';
import 'playlist.dart';
import '../../core/widgets/design.dart';

String _fmt(Duration d) {
  final m = d.inMinutes;
  final s = d.inSeconds % 60;
  return arabicDigits('$m:${s.toString().padLeft(2, '0')}');
}

String _itemLabel(BuildContext context, PlayerState state) {
  final item = state.item;
  if (item == null) return context.s.audioPlayerTitle;
  if (item.kind == PlaylistItemKind.basmala) {
    return context.tr('البسملة', 'Basmala');
  }
  return context.isEnglish
      ? 'Surah ${item.surah}, ayah ${item.ayah}'
      : 'سورة ${arabicDigits(item.surah)}، آية ${arabicDigits(item.ayah)}';
}

/// Mini-player (T-19): rendered by the shell directly above the
/// bottom navigation whenever something is loaded.
class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(playerProvider);
    if (state.item == null || state.status == PlayerStatus.idle) {
      return const SizedBox.shrink();
    }
    final p = context.palette;
    return Semantics(
      label:
          '${context.s.audioNowPlaying}: ${_itemLabel(context, state)}'
          '${state.reciterName == null ? '' : '، ${state.reciterName}'}',
      child: Container(
        decoration: BoxDecoration(
          color: p.well,
          border: Border(top: BorderSide(color: p.ruleSoft)),
        ),
        child: ListTile(
          dense: true,
          title: Text(
            '${context.s.audioNowPlaying} · ${_itemLabel(context, state)}',
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: state.reciterName == null
              ? null
              : Text(state.reciterName!, overflow: TextOverflow.ellipsis),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                // RTL (v3): previous points right.
                icon: const Icon(Icons.skip_next),
                tooltip: context.s.audioPreviousAyah,
                onPressed: () => ref.read(playerProvider.notifier).previous(),
              ),
              IconButton(
                icon: Icon(state.isPlaying ? Icons.pause : Icons.play_arrow),
                tooltip: state.isPlaying
                    ? context.s.audioPause
                    : context.s.audioPlay,
                onPressed: () => ref.read(playerProvider.notifier).toggle(),
              ),
              IconButton(
                // RTL (v3): next points left.
                icon: const Icon(Icons.skip_previous),
                tooltip: context.s.audioNextAyah,
                onPressed: () => ref.read(playerProvider.notifier).next(),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                tooltip: context.s.audioClosePlayer,
                onPressed: () => ref.read(playerProvider.notifier).stop(),
              ),
            ],
          ),
          onTap: () => context.go('/audio/player'),
        ),
      ),
    );
  }
}

class PlayerScreen extends ConsumerStatefulWidget {
  const PlayerScreen({super.key});
  @override
  ConsumerState<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends ConsumerState<PlayerScreen> {
  RepeatMode _mode = RepeatMode.none;
  int _count = 1;
  int _pauseSeconds = 0;

  Future<void> _applyRepeat() async {
    final notifier = ref.read(playerProvider.notifier);
    final state = ref.read(playerProvider);
    final item = state.item;
    if (item == null) return;
    await notifier.playRange(
      reciter: notifier.reciter,
      surah: item.surah,
      startAyah: item.kind == PlaylistItemKind.basmala ? 1 : item.ayah,
      endAyah: _mode == RepeatMode.ayah
          ? (item.kind == PlaylistItemKind.basmala ? 1 : item.ayah)
          : _surahEnd(item.surah),
      repeat: RepeatSettings(
        mode: _mode,
        count: _count,
        pauseBetween: Duration(seconds: _pauseSeconds),
      ),
    );
  }

  int _surahEnd(int surah) => ayahCountForSurah(surah);

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final state = ref.watch(playerProvider);
    final notifier = ref.read(playerProvider.notifier);
    final duration = state.duration ?? Duration.zero;
    final position = state.position > duration ? duration : state.position;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(backIcon(context)),
          tooltip: context.s.navAudio,
          onPressed: () => context.go('/audio'),
        ),
        title: Text(context.s.audioPlayerTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (state.item == null)
            Text(context.s.audioStorageEmpty, style: TextStyle(color: p.muted))
          else ...[
            Semantics(
              liveRegion: true,
              label:
                  '${context.s.audioNowPlaying}: ${_itemLabel(context, state)}',
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: p.well,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: p.gilt),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.s.audioNowPlaying,
                      style: TextStyle(color: p.muted),
                    ),
                    Text(
                      _itemLabel(context, state),
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: p.primary,
                      ),
                    ),
                    if (state.reciterName != null)
                      Text(
                        state.reciterName!,
                        style: TextStyle(color: p.text2),
                      ),
                  ],
                ),
              ),
            ),
            if (state.status == PlayerStatus.error && state.errorAr != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  context.isEnglish
                      ? (state.errorEn ?? state.errorAr!)
                      : state.errorAr!,
                  style: TextStyle(color: p.error),
                ),
              ),
            if (state.status == PlayerStatus.loading)
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: LinearProgressIndicator(),
              ),
            const SizedBox(height: 16),
            Semantics(
              label: context.s.audioSeek,
              child: Slider(
                value: duration.inMilliseconds == 0
                    ? 0
                    : position.inMilliseconds / duration.inMilliseconds,
                onChanged: duration.inMilliseconds == 0
                    ? null
                    : (v) => notifier.seek(
                        Duration(
                          milliseconds: (v * duration.inMilliseconds).round(),
                        ),
                      ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [Text(_fmt(position)), Text(_fmt(duration))],
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                IconButton(
                  iconSize: 36,
                  // RTL (v3): previous points right.
                  icon: const Icon(Icons.skip_next),
                  tooltip: context.s.audioPreviousAyah,
                  onPressed: notifier.previous,
                ),
                Semantics(
                  button: true,
                  label: state.isPlaying
                      ? context.s.audioPause
                      : context.s.audioPlay,
                  child: FilledButton(
                    onPressed: notifier.toggle,
                    // T-01: pause = two filled rectangles.
                    child: Icon(
                      state.isPlaying ? Icons.pause : Icons.play_arrow,
                      size: 32,
                    ),
                  ),
                ),
                IconButton(
                  iconSize: 36,
                  // RTL (v3): next points left.
                  icon: const Icon(Icons.skip_previous),
                  tooltip: context.s.audioNextAyah,
                  onPressed: notifier.next,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (mode, label) in [
                  (RepeatMode.none, context.s.audioRepeatNone),
                  (RepeatMode.ayah, context.s.audioRepeatAyah),
                  (RepeatMode.range, context.s.audioRepeatRange),
                  (RepeatMode.surah, context.s.audioRepeatSurah),
                ])
                  Semantics(
                    selected: _mode == mode,
                    button: true,
                    label: label,
                    child: ChoiceChip(
                      label: Text(label),
                      selected: _mode == mode,
                      onSelected: (_) {
                        setState(() => _mode = mode);
                        _applyRepeat();
                      },
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            _stepper(
              label: context.s.audioRepeatCount,
              value: _count,
              min: 1,
              max: 100,
              onChanged: (v) {
                setState(() => _count = v);
                if (_mode != RepeatMode.none) _applyRepeat();
              },
            ),
            _stepper(
              label:
                  '${context.s.audioPauseBetween} (${context.tr('ثوانٍ', 'seconds')})',
              value: _pauseSeconds,
              min: 0,
              max: 30,
              onChanged: (v) {
                setState(() => _pauseSeconds = v);
                if (_mode != RepeatMode.none) _applyRepeat();
              },
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(context.s.audioSpeed),
                for (final speed in [0.5, 0.75, 1.0, 1.25, 1.5, 2.0])
                  Semantics(
                    selected: state.speed == speed,
                    button: true,
                    label:
                        '${context.s.audioSpeed} ${context.isEnglish ? speed : arabicDigits(speed)}',
                    child: ChoiceChip(
                      label: Text(
                        context.isEnglish ? '$speed' : arabicDigits(speed),
                      ),
                      selected: state.speed == speed,
                      onSelected: (_) => notifier.setSpeed(speed),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Text(context.s.audioLicenceNotice, style: TextStyle(color: p.muted)),
        ],
      ),
    );
  }

  Widget _stepper({
    required String label,
    required int value,
    required int min,
    required int max,
    required ValueChanged<int> onChanged,
  }) {
    return Semantics(
      label: context.isEnglish
          ? '$label $value'
          : '$label ${arabicDigits(value)}',
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 4,
        children: [
          Text(label),
          IconButton(
            icon: const Icon(Icons.remove_circle_outline),
            tooltip: context.isEnglish ? 'Decrease $label' : 'إنقاص $label',
            onPressed: value > min ? () => onChanged(value - 1) : null,
          ),
          Text(
            context.isEnglish ? '$value' : arabicDigits(value),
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
