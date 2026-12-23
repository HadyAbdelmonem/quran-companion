/// Playlist construction: basmala-once rule (§26.1/AU-05) and repeat
/// expansion (§7.2/AU-04). Pure logic — the player and tests share it.
library;

import 'audio_catalog.dart';

enum PlaylistItemKind { basmala, ayah }

class PlaylistItem {
  const PlaylistItem({
    required this.surah,
    required this.ayah,
    required this.kind,
  });

  final int surah;

  /// 0 only for a separate basmala file (Minshawi SSS000.mp3).
  final int ayah;
  final PlaylistItemKind kind;

  String get refLabel =>
      kind == PlaylistItemKind.basmala ? 'بسملة' : '$surah:$ayah';

  String get refLabelEn =>
      kind == PlaylistItemKind.basmala ? 'Basmala' : '$surah:$ayah';

  @override
  bool operator ==(Object other) =>
      other is PlaylistItem &&
      other.surah == surah &&
      other.ayah == ayah &&
      other.kind == kind;

  @override
  int get hashCode => Object.hash(surah, ayah, kind);

  @override
  String toString() => 'PlaylistItem($surah,$ayah,${kind.name})';
}

/// Build the play sequence for [startAyah]..[endAyah] of [surah].
///
/// Basmala (§26.1): heard once at surah start only.
/// - Husary (insideFirstAyah): SSS001 already contains it — never
///   prepend; starting mid-surah plays no basmala.
/// - Minshawi (separateFile): prepend SSS000 only when starting at
///   ayah 1 of a surah other than 1 (basmala is 1:1) and 9 (none).
/// - Mid-surah starts never insert a basmala for either reciter.
List<PlaylistItem> buildPlaylist({
  required ReciterEntry reciter,
  required int surah,
  required int startAyah,
  required int endAyah,
}) {
  // Release-safe bounds (Cycle 2): asserts vanish in release, and an
  // inverted/huge range must not build an unbounded playlist.
  final start = startAyah.clamp(1, 286);
  final end = endAyah.clamp(start, 286);
  return [
    if (reciter.basmalaRule == BasmalaRule.separateFile &&
        start == 1 &&
        surah != 1 &&
        surah != 9)
      PlaylistItem(surah: surah, ayah: 0, kind: PlaylistItemKind.basmala),
    for (var a = start; a <= end; a++)
      PlaylistItem(surah: surah, ayah: a, kind: PlaylistItemKind.ayah),
  ];
}

enum RepeatMode { none, ayah, range, surah }

class RepeatSettings {
  const RepeatSettings({
    this.mode = RepeatMode.none,
    this.count = 1,
    this.pauseBetween = Duration.zero,
  });

  final RepeatMode mode;

  /// Total plays of the repeated unit (1 = play once, no repeat).
  final int count;
  final Duration pauseBetween;

  RepeatSettings copyWith({
    RepeatMode? mode,
    int? count,
    Duration? pauseBetween,
  }) => RepeatSettings(
    mode: mode ?? this.mode,
    count: count ?? this.count,
    pauseBetween: pauseBetween ?? this.pauseBetween,
  );
}

/// One step of an expanded sequence: either play an item or pause.
sealed class PlayStep {
  const PlayStep();
}

class PlayItem extends PlayStep {
  const PlayItem(this.item);
  final PlaylistItem item;
  @override
  String toString() => 'play ${item.refLabel}';
}

class PlayPause extends PlayStep {
  const PlayPause(this.duration);
  final Duration duration;
  @override
  String toString() => 'pause ${duration.inMilliseconds}ms';
}

/// Expand [items] under [repeat] into the exact step sequence (AU-04).
/// - ayah: each ayah item repeats [RepeatSettings.count] times before
///   moving on (basmala item plays once, never repeats).
/// - range/surah: the whole item list repeats count times.
/// A pause step is inserted between repetitions when configured.
List<PlayStep> expandRepeat(List<PlaylistItem> items, RepeatSettings repeat) {
  // Bounded (Cycle 2): the UI offers at most 100 repeats / 30s pause;
  // a corrupt or hostile value must not expand into an unbounded list.
  final count = repeat.count.clamp(1, 100);
  final pauseBetween = repeat.pauseBetween.isNegative
      ? Duration.zero
      : (repeat.pauseBetween > const Duration(seconds: 60)
            ? const Duration(seconds: 60)
            : repeat.pauseBetween);
  final steps = <PlayStep>[];
  void addWithPause(void Function() add, bool first) {
    if (!first && pauseBetween > Duration.zero) {
      steps.add(PlayPause(pauseBetween));
    }
    add();
  }

  switch (repeat.mode) {
    case RepeatMode.none:
      for (final item in items) {
        steps.add(PlayItem(item));
      }
    case RepeatMode.ayah:
      for (final item in items) {
        final n = item.kind == PlaylistItemKind.basmala ? 1 : count;
        for (var i = 0; i < n; i++) {
          addWithPause(() => steps.add(PlayItem(item)), i == 0);
        }
      }
    case RepeatMode.range:
    case RepeatMode.surah:
      for (var i = 0; i < count; i++) {
        addWithPause(() {
          for (final item in items) {
            steps.add(PlayItem(item));
          }
        }, i == 0);
      }
  }
  return steps;
}

/// Build the play sequence for an explicit ayah-ref list, which may
/// cross surah boundaries (memorization target repeat-listen,
/// Phase 5). Basmala rule (§26.1) applies at every surah start
/// inside the range, exactly as in [buildPlaylist].
List<PlaylistItem> buildPlaylistForRefs({
  required ReciterEntry reciter,
  required List<({int surah, int ayah})> refs,
}) {
  final items = <PlaylistItem>[];
  for (final ref in refs) {
    if (reciter.basmalaRule == BasmalaRule.separateFile &&
        ref.ayah == 1 &&
        ref.surah != 1 &&
        ref.surah != 9) {
      items.add(
        PlaylistItem(surah: ref.surah, ayah: 0, kind: PlaylistItemKind.basmala),
      );
    }
    items.add(
      PlaylistItem(
        surah: ref.surah,
        ayah: ref.ayah,
        kind: PlaylistItemKind.ayah,
      ),
    );
  }
  return items;
}
