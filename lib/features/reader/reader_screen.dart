/// Mushaf reader (DS-01 v3, §5.4/§6, D-17/RD-05).
///
/// Page 1 is rightmost in both interface languages; dragging
/// left-to-right advances to the next page. Pages are the dataset's
/// Madinah page numbers (D-03: no line-for-line claim). Ayah tap
/// opens the ayah sheet (bookmark/note/share). Wird dwell counting
/// (§37.1) runs while reading. While content is blocked, the honest
/// waiting card shows — no placeholder ayahs.
library;

import 'dart:async';

import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/database/providers.dart';
import '../../core/localization/strings.dart';
import '../../core/localization/arabic_numbers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/design.dart';
import '../audio/audio_catalog.dart';
import '../audio/audio_providers.dart';
import '../memorization/memorization.dart';
import '../wird/wird_logic.dart';
import '../wird/wird_repository.dart';
import 'basmala.dart';
import 'share_ayah.dart';

class _ReaderData {
  const _ReaderData({
    required this.pageCount,
    required this.ayahsByPage,
    required this.surahNames,
    required this.basmalaHeaders,
    required this.ayahsPerPage,
  });
  final int pageCount;
  final Map<int, List<Ayah>> ayahsByPage;
  final Map<int, String> surahNames;
  final Map<int, String> basmalaHeaders;
  final Map<int, int> ayahsPerPage;
}

final _readerDataProvider = FutureProvider<_ReaderData>((ref) async {
  final repo = ref.read(contentRepositoryProvider);
  final ayahs = await repo.allAyahs();
  final byPage = <int, List<Ayah>>{};
  for (final a in ayahs) {
    byPage.putIfAbsent(a.pageNumber, () => []).add(a);
  }
  final surahs = await repo.surahs();
  final headers = <int, String>{};
  for (final s in surahs) {
    final h = await repo.basmalaHeader(s.id);
    if (h != null) headers[s.id] = h;
  }
  return _ReaderData(
    pageCount: await repo.pageCount(),
    ayahsByPage: byPage,
    surahNames: {for (final s in surahs) s.id: s.nameAr},
    basmalaHeaders: headers,
    ayahsPerPage: {for (final e in byPage.entries) e.key: e.value.length},
  );
});

class ReaderScreen extends ConsumerStatefulWidget {
  const ReaderScreen({super.key, this.initialPage = 1, this.dwellOverride});
  final int initialPage;

  /// Test hook: shorter dwell threshold for widget tests.
  final Duration? dwellOverride;

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen>
    with WidgetsBindingObserver {
  late final PageController _controller;
  late int _page;
  late final DwellTracker _dwell;
  Timer? _timer;
  _ReaderData? _data;
  // Captured while mounted so dispose() never touches ref.
  WirdRepository? _wirdRepo;
  // Local date the dwell tracker is counting for (Cycle 1 rollover).
  String _dwellDate = localDateKey(DateTime.now());
  bool _chromeVisible = true; // T-42 immersive, default OFF in settings

  @override
  void initState() {
    super.initState();
    // Deep links / restored state can carry an invalid page
    // (Cycle 1): never open or credit a page outside the Mushaf.
    _page = widget.initialPage.clamp(1, 604);
    _controller = PageController(initialPage: _page - 1);
    _dwell = DwellTracker(
      minDwell: widget.dwellOverride ?? const Duration(seconds: 3),
    );
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      final now = DateTime.now();
      _rolloverIfNeeded(now);
      if (_dwell.poll(now)) {
        _persistCredited(_dwell.currentPage!);
      }
      // Poll-gap banked segment (app was suspended): persist once.
      final banked = _dwell.takePendingSegment();
      if (banked != null) {
        _addSeconds(banked.page, banked.dwell.inSeconds);
        if (banked.credited) _persistCredited(banked.page);
      }
    });
  }

  /// Lifecycle honesty (Cycle 2): backgrounding finalizes the dwell
  /// segment so suspended hours never count as reading seconds;
  /// resuming re-checks the local date and starts a fresh segment.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final now = DateTime.now();
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      final left = _dwell.suspend(now);
      if (left != null) {
        _addSeconds(left.page, left.dwell.inSeconds);
        if (left.credited) _persistCredited(left.page);
      }
    } else if (state == AppLifecycleState.resumed) {
      _rolloverIfNeeded(now);
      _dwell.resume(now);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    final left = _dwell.close(DateTime.now());
    if (left != null) {
      _addSeconds(left.page, left.dwell.inSeconds);
      if (left.credited) _persistCredited(left.page);
    }
    _controller.dispose();
    super.dispose();
  }

  /// Midnight while reading (Cycle 1): persist yesterday's segment
  /// under yesterday's date, then the open page must dwell again
  /// today before it counts toward today's wird.
  void _rolloverIfNeeded(DateTime now) {
    final today = localDateKey(now);
    if (today == _dwellDate) return;
    final yesterday = _dwellDate;
    _dwellDate = today;
    final left = _dwell.close(now);
    if (left != null) {
      _addSeconds(left.page, left.dwell.inSeconds, date: yesterday);
      if (left.credited) _persistCredited(left.page, date: yesterday);
    }
    _dwell.startNewDay(now: now);
    _dwell.openPage(_page, now);
  }

  Future<void> _persistCredited(int page, {String? date}) async {
    final settings = ref.read(settingsProvider).value;
    await ref
        .read(wirdRepositoryProvider)
        .recordCreditedPage(
          page: page,
          localDate: date ?? _dwellDate,
          unit: settings?.wirdUnit ?? WirdUnit.pages,
          target: settings?.wirdTarget ?? 1,
          ayahsPerPage: _data?.ayahsPerPage ?? const {},
        );
    if (mounted) ref.bumpData();
  }

  Future<void> _addSeconds(int page, int seconds, {String? date}) async {
    await _wirdRepo?.addSeconds(date ?? _dwellDate, seconds);
  }

  void _onPageChanged(int index) {
    final page = index + 1;
    final left = _dwell.openPage(page, DateTime.now());
    if (left != null) {
      _addSeconds(left.page, left.dwell.inSeconds);
      if (left.credited) _persistCredited(left.page);
    }
    setState(() => _page = page);
    final firstAyah = _data?.ayahsByPage[page]?.firstOrNull;
    ref
        .read(contentRepositoryProvider)
        .saveLastRead(ayahId: firstAyah?.id, page: page);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    _wirdRepo = ref.read(wirdRepositoryProvider);
    final data = ref.watch(_readerDataProvider);
    final settings = ref.watch(settingsProvider).value;
    final fontSize = settings?.readerFontSize ?? 28;
    final immersive = settings?.immersiveReader ?? false;
    final showChrome = !immersive || _chromeVisible;
    return Scaffold(
      floatingActionButton: immersive
          ? FloatingActionButton.small(
              tooltip: _chromeVisible
                  ? context.tr('إخفاء الأشرطة', 'Hide bars')
                  : context.tr('إظهار الأشرطة', 'Show bars'),
              onPressed: () => setState(() => _chromeVisible = !_chromeVisible),
              child: Icon(
                _chromeVisible ? Icons.fullscreen : Icons.fullscreen_exit,
              ),
            )
          : null,
      appBar: showChrome
          ? AppBar(
              leading: IconButton(
                icon: Icon(backIcon(context)),
                tooltip: context.s.backToMushaf,
                onPressed: () => context.go('/mushaf'),
              ),
              // T-44: surah name once — on the plate when the page starts
              // a surah, otherwise here in the app bar.
              title: data.whenOrNull(
                data: (d) {
                  final first = d.ayahsByPage[_page]?.firstOrNull;
                  if (first == null) return Text(context.s.navMushaf);
                  final plateShowsName = first.ayahNumber == 1;
                  return Text(
                    context.isEnglish
                        ? '${plateShowsName ? '' : '${d.surahNames[first.surahId] ?? ''} — '}'
                              'Juz ${first.juzNumber}, page $_page of ${d.pageCount}'
                        : '${plateShowsName ? '' : '${d.surahNames[first.surahId] ?? ''} — '}'
                              'الجزء ${arabicDigits(first.juzNumber)}، '
                              'صفحة ${arabicDigits(_page)} من ${arabicDigits(d.pageCount)}',
                    style: const TextStyle(fontSize: 16),
                  );
                },
              ),
              // T-13: search / play / bookmarks / jump from the reader.
              actions: [
                IconButton(
                  tooltip: context.s.searchInAyahs,
                  icon: const Icon(Icons.search),
                  onPressed: () => context.go('/mushaf/search'),
                ),
                IconButton(
                  tooltip: context.s.actionListen,
                  icon: const Icon(Icons.play_arrow_outlined),
                  onPressed: () => _playCurrentPage(context),
                ),
                IconButton(
                  tooltip: context.s.bookmarksAndNotes,
                  icon: const Icon(Icons.bookmark_outline),
                  onPressed: () => context.go('/mushaf/bookmarks'),
                ),
                IconButton(
                  tooltip: context.s.jumpTitle,
                  icon: const Icon(Icons.my_location_outlined),
                  onPressed: () => _jumpDialog(context),
                ),
                IconButton(
                  tooltip: context.s.mushafFontSize,
                  icon: const Icon(Icons.text_fields),
                  onPressed: () => _fontSizeSheet(context, fontSize),
                ),
              ],
            )
          : null,
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Padding(
          padding: const EdgeInsets.all(16),
          child: LoadErrorCard(
            onRetry: () => ref.invalidate(_readerDataProvider),
          ),
        ),
        data: (d) {
          _data = d;
          if (d.pageCount == 0) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: ContentWaitingCard(),
            );
          }
          if (_dwell.currentPage == null) {
            _dwell.openPage(_page, DateTime.now());
            final firstAyah = d.ayahsByPage[_page]?.firstOrNull;
            ref
                .read(contentRepositoryProvider)
                .saveLastRead(ayahId: firstAyah?.id, page: _page);
          }
          return Column(
            children: [
              Expanded(
                // D-17/RD-05: page 1 rightmost in both languages;
                // drag left-to-right advances.
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: d.pageCount,
                    onPageChanged: _onPageChanged,
                    itemBuilder: (context, index) =>
                        _pageView(context, d, index + 1, fontSize),
                  ),
                ),
              ),
              // Pager (v3 .pager); hidden in immersive mode (T-42).
              if (showChrome)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  // Wrap, not Row (Cycle 1): at 200% text on 360dp the
                  // pager labels overflowed a fixed row.
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      TextButton.icon(
                        onPressed: _page > 1
                            ? () => _controller.previousPage(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeOut,
                              )
                            : null,
                        icon: const Icon(Icons.chevron_right),
                        label: Text(context.s.previousPage),
                      ),
                      Text(
                        context.isEnglish
                            ? '$_page / ${d.pageCount}'
                            : '${arabicDigits(_page)} / ${arabicDigits(d.pageCount)}',
                        style: TextStyle(color: p.muted),
                      ),
                      TextButton.icon(
                        onPressed: _page < d.pageCount
                            ? () => _controller.nextPage(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeOut,
                              )
                            : null,
                        icon: Icon(forwardChevron(context)),
                        label: Text(context.s.nextPage),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _pageView(
    BuildContext context,
    _ReaderData d,
    int page,
    double fontSize,
  ) {
    final p = context.palette;
    final ayahs = d.ayahsByPage[page] ?? const <Ayah>[];
    final children = <Widget>[];
    int? lastSurah;
    for (final ayah in ayahs) {
      if (ayah.surahId != lastSurah && ayah.ayahNumber == 1) {
        // Surah plate + basmala header (§26.1: none for 1 and 9,
        // source form otherwise, no ayah number in the header).
        children.add(
          Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(vertical: 12),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
            decoration: BoxDecoration(
              color: p.well,
              border: Border.all(color: p.gilt),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              d.surahNames[ayah.surahId] ?? '',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: p.primary,
              ),
            ),
          ),
        );
        final header = basmalaHeaderForDisplay(
          ayah.surahId,
          d.basmalaHeaders[ayah.surahId],
        );
        if (header != null) {
          children.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                header,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'KFGQPC Hafs Uthmanic Script',
                  fontSize: fontSize,
                  height: 1.9,
                ),
              ),
            ),
          );
        }
      }
      lastSurah = ayah.surahId;
      final playing = ref.watch(playerProvider).item;
      final isPlayingThis =
          playing != null &&
          playing.surah == ayah.surahId &&
          playing.ayah == ayah.ayahNumber;
      children.add(
        InkWell(
          onTap: () => _ayahSheet(context, d, ayah),
          child: Container(
            // Phase 9 a11y: every ayah is a >=48dp touch target.
            constraints: const BoxConstraints(minHeight: 48),
            alignment: AlignmentDirectional.centerStart,
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
            decoration: isPlayingThis
                ? BoxDecoration(
                    color: p.well,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: p.gilt),
                  )
                : null,
            child: Semantics(
              button: true,
              selected: isPlayingThis,
              hint: context.tr(
                'اضغط لفتح بطاقة الآية',
                'Tap to open ayah actions',
              ),
              label: isPlayingThis
                  ? context.tr('الآية التي تُشغَّل الآن', 'Ayah now playing')
                  : null,
              child: Text(
                ayah.canonicalText,
                style: TextStyle(
                  fontFamily: 'KFGQPC Hafs Uthmanic Script',
                  fontSize: fontSize,
                  height: 1.9,
                ),
              ),
            ),
          ),
        ),
      );
    }
    // D-17: at large text scales the page scrolls vertically.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }

  Future<void> _playCurrentPage(BuildContext context) async {
    final first = _data?.ayahsByPage[_page]?.firstOrNull;
    if (first == null) return;
    await ref
        .read(playerProvider.notifier)
        .playRange(
          reciter: defaultReciter,
          surah: first.surahId,
          startAyah: first.ayahNumber,
          endAyah: ayahCountForSurah(first.surahId),
        );
    if (context.mounted) context.go('/audio/player');
  }

  /// T-13 jump: surah / ayah / juz / hizb / page, numbers in
  /// Arabic-Indic or Latin digits (T-06).
  Future<void> _jumpDialog(BuildContext context) async {
    final data = _data;
    if (data == null || data.pageCount == 0) return;
    final repo = ref.read(contentRepositoryProvider);
    var mode = 0;
    final firstController = TextEditingController();
    final secondController = TextEditingController();
    final page = await showDialog<int>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(context.s.jumpTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SegmentedTabs(
                  labels: [
                    context.s.jumpSurah,
                    context.s.jumpAyah,
                    context.s.jumpJuz,
                    context.s.jumpHizb,
                    context.s.jumpPage,
                  ],
                  selected: mode,
                  onSelected: (i) => setDialogState(() => mode = i),
                ),
                TextField(
                  controller: firstController,
                  keyboardType: TextInputType.number,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: switch (mode) {
                      0 || 1 => context.s.audioSurahNumber,
                      2 => context.tr('رقم الجزء', 'Juz number'),
                      3 => context.tr('رقم الحزب', 'Hizb number'),
                      _ => context.tr('رقم الصفحة', 'Page number'),
                    },
                  ),
                ),
                if (mode == 1)
                  TextField(
                    controller: secondController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: context.s.audioAyahNumber,
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(context.s.cancel),
            ),
            FilledButton(
              onPressed: () async {
                final first = parseArabicNumber(firstController.text);
                final second = parseArabicNumber(secondController.text);
                int? target;
                if (first != null) {
                  target = switch (mode) {
                    0 => await repo.pageForSurah(first),
                    1 =>
                      second == null
                          ? null
                          : await repo.pageForAyah(first, second),
                    2 => await repo.pageForJuz(first),
                    3 => await repo.pageForHizb(first),
                    _ => first,
                  };
                }
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext, target);
                }
              },
              child: Text(context.tr('انتقال', 'Go')),
            ),
          ],
        ),
      ),
    );
    if (page != null && page >= 1 && page <= data.pageCount) {
      _controller.jumpToPage(page - 1);
    }
  }

  Future<void> _fontSizeSheet(BuildContext context, double current) async {
    var value = current;
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.s.mushafFontSize,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              Slider(
                value: value,
                min: 20,
                max: 44,
                divisions: 12,
                label: arabicDigits(value.round()),
                onChanged: (v) => setSheetState(() => value = v),
                onChangeEnd: (v) =>
                    ref.read(settingsProvider.notifier).setReaderFontSize(v),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _ayahSheet(
    BuildContext context,
    _ReaderData d,
    Ayah ayah,
  ) async {
    final repo = ref.read(contentRepositoryProvider);
    final existing = await repo.bookmarkForAyah(ayah.id);
    if (!context.mounted) return;
    final surahName = d.surahNames[ayah.surahId] ?? '';
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        final p = sheetContext.palette;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.s.ayahSheetTitle,
                style: TextStyle(color: p.muted, fontSize: 13),
              ),
              const SizedBox(height: 8),
              Text(
                ayah.canonicalText,
                style: const TextStyle(
                  fontFamily: 'KFGQPC Hafs Uthmanic Script',
                  fontSize: 26,
                  height: 1.9,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                context.isEnglish
                    ? '$surahName, ayah ${ayah.ayahNumber}'
                    : '$surahName، آية ${arabicDigits(ayah.ayahNumber)}',
                style: TextStyle(color: p.muted),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _SheetAction(
                    icon: Icons.play_arrow_outlined,
                    label: context.s.actionListen,
                    // استماع: download (on request) + play this ayah
                    // onward with the default reciter (Phase 3).
                    onTap: () async {
                      Navigator.pop(sheetContext);
                      await ref
                          .read(playerProvider.notifier)
                          .playRange(
                            reciter: defaultReciter,
                            surah: ayah.surahId,
                            startAyah: ayah.ayahNumber,
                            endAyah: ayahCountForSurah(ayah.surahId),
                          );
                      if (context.mounted) context.go('/audio/player');
                    },
                  ),
                  _SheetAction(
                    icon: existing != null
                        ? Icons.bookmark
                        : Icons.bookmark_border,
                    label: context.s.actionBookmark,
                    onTap: () async {
                      if (existing != null) {
                        await repo.removeBookmark(existing.id);
                      } else {
                        await repo.addBookmark(ayah.id);
                      }
                      ref.bumpData();
                      if (sheetContext.mounted) Navigator.pop(sheetContext);
                    },
                  ),
                  _SheetAction(
                    icon: Icons.note_alt_outlined,
                    label: context.s.actionNote,
                    onTap: () async {
                      Navigator.pop(sheetContext);
                      await _noteDialog(context, ayah, existing?.note);
                    },
                  ),
                  _SheetAction(
                    icon: Icons.school_outlined,
                    label: context.s.actionMemorize,
                    // T-25 basics: add this ayah as a target.
                    onTap: () async {
                      await MemorizationRepository(
                        ref.read(appDatabaseProvider),
                      ).addTarget(
                        startAyahId: ayah.id,
                        endAyahId: ayah.id,
                        todayKey: localDateKey(DateTime.now()),
                      );
                      ref.bumpData();
                      if (sheetContext.mounted) {
                        _snack(
                          sheetContext,
                          context.tr(
                            'اتضافت الآية لأهداف الحفظ',
                            'Ayah added to memorization targets',
                          ),
                        );
                      }
                    },
                  ),
                  _SheetAction(
                    icon: Icons.copy_outlined,
                    label: context.s.actionCopy,
                    onTap: () async {
                      await Clipboard.setData(
                        ClipboardData(text: ayah.canonicalText),
                      );
                      if (sheetContext.mounted) {
                        _snack(sheetContext, context.s.copiedForShare);
                      }
                    },
                  ),
                  _SheetAction(
                    icon: Icons.share_outlined,
                    label: context.s.actionShare,
                    onTap: () async {
                      await Clipboard.setData(
                        ClipboardData(
                          text: formatAyahShare(
                            canonicalText: ayah.canonicalText,
                            surahName: surahName,
                            ayahNumber: ayah.ayahNumber,
                            attribution: context.isEnglish
                                ? 'Quran Companion'
                                : defaultAttribution,
                            english: context.isEnglish,
                          ),
                        ),
                      );
                      if (sheetContext.mounted) {
                        _snack(sheetContext, context.s.copiedForShare);
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _noteDialog(
    BuildContext context,
    Ayah ayah,
    String? currentNote,
  ) async {
    final controller = TextEditingController(text: currentNote ?? '');
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.s.actionNote),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 4,
          decoration: InputDecoration(hintText: context.s.noteHint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(context.s.save),
          ),
        ],
      ),
    );
    if (saved == true) {
      await ref
          .read(contentRepositoryProvider)
          .setAyahNote(ayah.id, controller.text.trim());
      ref.bumpData();
    }
  }

  void _snack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class _SheetAction extends StatelessWidget {
  const _SheetAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, color: p.primary),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        side: BorderSide(color: p.rule),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
