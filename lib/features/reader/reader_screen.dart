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
import 'dart:convert';

import 'package:flutter/services.dart'
    show Clipboard, ClipboardData, rootBundle;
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

/// One printed line of a page: its line number (1..15) and the ayah
/// segments on it, in reading order.
typedef _PrintedLine = ({int line, int kind, List<(int, int, int)> segments});

/// Kinds of printed line in the bundled layout.
const _lineBanner = 1;
const _lineBasmala = 2;

class _ReaderData {
  const _ReaderData({
    required this.pageCount,
    required this.ayahsByPage,
    required this.surahNames,
    required this.basmalaHeaders,
    required this.ayahsPerPage,
    required this.layoutByPage,
    required this.ayahByRef,
  });
  final int pageCount;
  final Map<int, List<Ayah>> ayahsByPage;
  final Map<int, String> surahNames;
  final Map<int, String> basmalaHeaders;
  final Map<int, int> ayahsPerPage;

  /// Printed Madinah page layout (assets/content/mushaf_layout.json):
  /// page -> 15 lines, each line a list of (surah, ayah, tokenCount)
  /// in reading order, taken from the Mushaf page data. Null when the
  /// page has no layout row, in which case the reader flows the text.
  final Map<int, List<_PrintedLine>>? layoutByPage;

  /// Every ayah by (surah, number): a verse that runs over a page
  /// break continues on the next page's first lines, so the layout
  /// needs verses that are not in this page's own list.
  final Map<(int, int), Ayah> ayahByRef;
}

/// Printed page layout for the 604 Madinah pages, bundled with the
/// content (assets/content/mushaf_layout.json). Absent asset = the
/// reader flows the page text instead of reproducing the print.
Future<Map<int, List<_PrintedLine>>?> _loadLayout() async {
  try {
    final raw = await rootBundle.loadString(
      'assets/content/mushaf_layout.json',
    );
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final pages = decoded['pages'] as Map<String, dynamic>;
    return {
      for (final entry in pages.entries)
        int.parse(entry.key): [
          for (final line in entry.value as List<dynamic>)
            (
              line: (line as List<dynamic>)[0] as int,
              kind: line[1] as int,
              segments: [
                for (final segment in line[2] as List<dynamic>)
                  (
                    (segment as List<dynamic>)[0] as int,
                    segment[1] as int,
                    segment[2] as int,
                  ),
              ],
            ),
        ],
    };
  } catch (_) {
    return null;
  }
}

/// Bundled printed page layout, overridable so tests can preload it
/// (loading an asset inside a widget test never completes under the
/// test binding's clock).
final mushafLayoutProvider = FutureProvider<Map<int, List<_PrintedLine>>?>(
  (ref) => _loadLayout(),
);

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
    ayahByRef: {for (final a in ayahs) (a.surahId, a.ayahNumber): a},
    // Read the printed layout without blocking the page: until it is
    // available the page flows its text, then it re-renders with the
    // printed lines. Never let a slow asset hide the reader.
    layoutByPage: ref.watch(mushafLayoutProvider).value,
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
    final fontSize = settings?.readerFontSize ?? 44;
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
                  // The printed page carries the surah banner inside the
                  // page, so the bar only says where you are. The page
                  // number is already on the footer pill and the pager;
                  // repeating it here pushed the title under the action
                  // icons on a 390dp phone.
                  return FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      context.isEnglish
                          ? 'Juz ${first.juzNumber}'
                          : 'الجزء ${arabicDigits(first.juzNumber)}',
                      maxLines: 1,
                      softWrap: false,
                      style: const TextStyle(fontSize: 15),
                    ),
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

  /// D-03/D-17 page geometry. The seed carries each ayah's printed
  /// line span on a Madinah page (`line_start`..`line_end`, 15 lines a
  /// page). The reader lays the page out as 15 printed lines instead of
  /// stacking ayahs in a scrolling column: the text is flowed into
  /// lines that fill the page width, the surah plate and basmala take
  /// the free lines the dataset reserves above a surah's first ayah,
  /// and one type size is fitted per page so every line fits without
  /// clipping. The ayah text itself is never altered.
  static const _pageLineCount = 15;

  /// Printed Mushaf lines are tight; the Hafs face needs room for its
  /// marks, so rows are spaced at this multiple of the type size.
  static const _lineHeightFactor = 1.45;

  /// Height of the surah banner above the 15 printed lines.
  static const _bannerHeight = 36.0;

  /// Height of the page footer (page and hizb pills).
  static const _footerHeight = 22.0;

  /// Top of the reader's font-size slider. The page's fitted maximum is
  /// what this setting renders at.
  static const _maxFontSize = 44.0;

  /// Smallest share of the fitted maximum the slider can ask for.
  static const _minFontRatio = 0.55;

  /// Size the fallback flow breaks lines at when a page has no printed
  /// layout (synthetic content only).
  static const _flowReference = 28.0;

  Widget _pageView(
    BuildContext context,
    _ReaderData d,
    int page,
    double fontSize,
  ) {
    final ayahs = d.ayahsByPage[page] ?? const <Ayah>[];
    if (ayahs.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final pageWidth = constraints.maxWidth - 16;
        final pageHeight = constraints.maxHeight - 6 - _footerHeight - 2;
        final layout = _layoutPage(
          d,
          page,
          ayahs,
          pageWidth,
          pageHeight,
          fontSize,
        );
        // Every page divides its height between the lines it has: 15 on
        // a full printed page, fewer on the opening pages, which the
        // print spreads across the whole page.
        final rowHeight = pageHeight / layout.rows.length;
        final style = TextStyle(
          fontFamily: 'KFGQPC Hafs Uthmanic Script',
          fontSize: layout.size,
          height: _lineHeightFactor,
        );
        // A printed Mushaf page is a fixed layout: scaling its type would
        // break the 15 printed lines and push text out of the page. The
        // reader has its own size control (font size sheet) instead.
        return MediaQuery.withNoTextScaling(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: (details) {
              // The page is one touch target: a tap opens the ayah whose
              // printed line was touched (15 printed lines cannot each be
              // a 48dp target).
              final row = details.localPosition.dy ~/ rowHeight;
              if (row < 0 || row >= layout.rows.length) return;
              // Empty printed lines (and the header lines) have no ayah:
              // take the nearest line that does.
              String? text;
              for (var offset = 0; offset < layout.rows.length; offset++) {
                for (final candidate in [row - offset, row + offset]) {
                  if (candidate < 0 || candidate >= layout.rows.length) {
                    continue;
                  }
                  text = layout.rows[candidate].text;
                  if (text != null) break;
                }
                if (text != null) break;
              }
              final ayah = text == null ? null : _ayahForLine(d, page, text);
              if (ayah != null) _ayahSheet(context, d, ayah);
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 3, 8, 3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final row in layout.rows)
                    SizedBox(
                      height: rowHeight,
                      child: _pageRow(
                        context,
                        d,
                        row,
                        style,
                        rowHeight,
                        page,
                        pageWidth,
                        // A page with fewer than 15 printed lines is an
                        // opening page, which the print centres rather
                        // than justifies to both edges.
                        centered:
                            layout.rows.length < _pageLineCount ||
                            !layout.atMax,
                      ),
                    ),
                  _pageFooter(context, d, page),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Lays the page out. When the bundled printed layout covers the page,
  /// every line is the printed Mushaf line (same words, same breaks) and
  /// only the type size is fitted; otherwise the text is flowed. The
  /// surah plate and basmala take their printed lines either way.
  ({List<_PageRow> rows, double size, bool atMax}) _layoutPage(
    _ReaderData d,
    int page,
    List<Ayah> ayahs,
    double pageWidth,
    double pageHeight,
    double baseSize,
  ) {
    final printed = d.layoutByPage?[page];
    final List<_PageRow> rows;
    final List<String> textLines;
    if (printed != null && printed.isNotEmpty) {
      final built = _printedRows(d, page, printed);
      rows = built.rows;
      textLines = built.textLines;
    } else {
      // No printed layout for this page: flow the text into the grid.
      // Flow the fallback at a fixed reference size, not the reader's
      // setting: the line breaks of a page must not depend on how large
      // the reader likes its type.
      final measurer = _WordMeasurer();
      var size = _flowReference;
      var flowed = _flowLines(ayahs, pageWidth, size, measurer);
      while (flowed.length > _pageLineCount && size > 12) {
        size -= 0.5;
        flowed = _flowLines(ayahs, pageWidth, size, measurer);
      }
      textLines = [for (final line in flowed) line.join(' ')];
      // Without a printed layout the page still opens with the surah
      // banner and the basmala when a surah starts on it.
      final opening = ayahs.where((a) => a.ayahNumber == 1).firstOrNull;
      rows = <_PageRow>[];
      if (opening != null) {
        rows.add(_PageRow.banner(d.surahNames[opening.surahId] ?? ''));
        final header = basmalaHeaderForDisplay(
          opening.surahId,
          d.basmalaHeaders[opening.surahId],
        );
        rows.add(
          header == null ? const _PageRow.empty() : _PageRow.basmala(header),
        );
      }
      for (final line in textLines) {
        if (rows.length >= _pageLineCount) break;
        rows.add(_PageRow.text(line));
      }
      while (rows.length < _pageLineCount) {
        rows.add(const _PageRow.empty());
      }
    }
    // Fit one type size to the page: the widest printed line sets it,
    // The largest type the page can hold: the widest printed line sets
    // it, and the page's line count sets it.
    final measurer = _WordMeasurer();
    final widest = _widestOf(textLines, baseSize, measurer);
    final byWidth = widest > 0
        ? baseSize * pageWidth / widest
        : double.infinity;
    final byHeight = pageHeight / (rows.length * _lineHeightFactor);
    final maxSize = byWidth < byHeight ? byWidth : byHeight;
    // The reader's own size control scales the page against that maximum
    // (owner decision, 25 Dec 2026): the largest setting fills the page
    // as the print does, and smaller settings shrink the type without
    // touching the printed line breaks. It used to act as a cap, which
    // the width fit already met, so moving it changed nothing.
    final ratio = (baseSize / _maxFontSize).clamp(_minFontRatio, 1.0);
    final floor = maxSize < 8.0 ? maxSize : 8.0;
    final size = (maxSize * ratio).clamp(floor, maxSize);
    return (rows: rows, size: size, atMax: ratio >= 0.999);
  }

  /// Builds the page's rows straight from the bundled printed layout:
  /// every printed line keeps its number, its kind and its words.
  ({List<_PageRow> rows, List<String> textLines}) _printedRows(
    _ReaderData d,
    int page,
    List<_PrintedLine> printed,
  ) {
    final tokens = <(int, int), List<String>>{};
    final cursors = <(int, int), int>{};
    // Verses that started on the previous page continue here.
    for (final line in d.layoutByPage?[page - 1] ?? const <_PrintedLine>[]) {
      for (final segment in line.segments) {
        final ref = (segment.$1, segment.$2);
        cursors[ref] = (cursors[ref] ?? 0) + segment.$3;
      }
    }
    // A printed page may carry fewer than 15 lines (the two opening
    // pages). Keep only the lines the print actually has, so the page
    // spreads them over its height instead of pinning them to the top.
    final printedCount = printed.fold<int>(
      0,
      (m, l) => l.line > m ? l.line : m,
    );
    final rows = List<_PageRow>.filled(
      printedCount == 0 ? _pageLineCount : printedCount,
      const _PageRow.empty(),
    );
    final textLines = <String>[];
    for (final printedLine in printed) {
      final index = printedLine.line - 1;
      if (index < 0 || index >= _pageLineCount) continue;
      if (printedLine.kind == _lineBanner) {
        final surah = _surahOfLine(d, page, printedLine);
        rows[index] = _PageRow.banner(d.surahNames[surah] ?? '');
        continue;
      }
      if (printedLine.kind == _lineBasmala) {
        final surah = _surahOfLine(d, page, printedLine);
        final header = basmalaHeaderForDisplay(surah, d.basmalaHeaders[surah]);
        rows[index] = header == null
            ? const _PageRow.empty()
            : _PageRow.basmala(header);
        continue;
      }
      final words = <String>[];
      for (final segment in printedLine.segments) {
        final ref = (segment.$1, segment.$2);
        final verse = d.ayahByRef[ref];
        if (verse == null) continue;
        final verseTokens = tokens.putIfAbsent(
          ref,
          () => _tokens(verse.canonicalText),
        );
        var cursor = cursors[ref] ?? 0;
        for (var i = 0; i < segment.$3 && cursor < verseTokens.length; i++) {
          words.add(verseTokens[cursor]);
          cursor++;
        }
        cursors[ref] = cursor;
      }
      if (words.isEmpty) continue;
      final text = words.join(' ');
      rows[index] = _PageRow.text(text);
      textLines.add(text);
    }
    return (rows: rows, textLines: textLines);
  }

  /// The surah a banner or basmala line belongs to: the next line that
  /// carries words names it.
  int _surahOfLine(_ReaderData d, int page, _PrintedLine line) {
    for (final other in d.layoutByPage?[page] ?? const <_PrintedLine>[]) {
      if (other.line < line.line) continue;
      for (final segment in other.segments) {
        if (segment.$1 > 0) return segment.$1;
      }
    }
    return 0;
  }

  /// Widest of the given text lines at [size].
  double _widestOf(List<String> lines, double size, _WordMeasurer m) {
    var widest = 0.0;
    for (final line in lines) {
      final width = _widthOfText(line, size);
      if (width > widest) widest = width;
    }
    return widest;
  }

  double _widthOfText(String text, double size) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'KFGQPC Hafs Uthmanic Script',
          fontSize: size,
        ),
      ),
      textDirection: TextDirection.rtl,
      maxLines: 1,
    )..layout();
    return painter.width;
  }

  /// Splits an ayah into printed tokens: standalone Mushaf marks (rub
  /// el hizb) belong to the word that follows them, as printed.
  static const _standaloneMarks = {'\u06de', '\u06e9', '\u06dd'};
  static final _whitespace = RegExp(r'[\s\u00a0]+');

  List<String> _tokens(String text) {
    final out = <String>[];
    var pending = '';
    // The source separates the ayah-number glyph with U+00A0, which is
    // not an ASCII space: split on any whitespace so the marker is its
    // own token, exactly as the printed layout counts it.
    for (final token in text.split(_whitespace)) {
      if (token.isEmpty) continue;
      if (token.split('').every(_standaloneMarks.contains)) {
        pending += token;
        continue;
      }
      out.add(pending + token);
      pending = '';
    }
    if (pending.isNotEmpty) {
      if (out.isEmpty) {
        out.add(pending);
      } else {
        out[out.length - 1] += pending;
      }
    }
    return out;
  }

  /// Greedy flow into lines that fill the page width.
  List<List<String>> _flowLines(
    List<Ayah> ayahs,
    double pageWidth,
    double size,
    _WordMeasurer measurer,
  ) {
    final lines = <List<String>>[];
    var current = <String>[];
    var width = 0.0;
    for (final ayah in ayahs) {
      final words = ayah.canonicalText.split(' ').where((w) => w.isNotEmpty);
      for (final word in words) {
        final wordWidth = measurer.widthOf(word, size);
        final added = current.isEmpty
            ? wordWidth
            : measurer.spaceAt(size) + wordWidth;
        if (current.isNotEmpty && width + added > pageWidth) {
          lines.add(current);
          current = [word];
          width = wordWidth;
        } else {
          current.add(word);
          width += added;
        }
      }
    }
    if (current.isNotEmpty) lines.add(current);
    return lines;
  }

  /// Widest row at the fitted size, used to keep the page honest when
  /// the type size is at its floor.
  double _widthOfRow(_PageRow row, TextStyle style) {
    final text = row.text;
    if (text == null) return 0;
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.rtl,
      maxLines: 1,
    )..layout();
    return painter.width;
  }

  /// Page footer: page and hizb numbers in small pills, with the surah
  /// name on the other side (as printed).
  Widget _pageFooter(BuildContext context, _ReaderData d, int page) {
    final ayahs = d.ayahsByPage[page] ?? const <Ayah>[];
    final hizb = ayahs.isEmpty ? null : ayahs.first.hizbNumber;
    return SizedBox(
      height: _footerHeight,
      child: Row(
        children: [
          _pill(
            context,
            context.isEnglish ? 'Page $page' : 'صفحة ${arabicDigits(page)}',
          ),
          const SizedBox(width: 6),
          if (hizb != null)
            _pill(
              context,
              context.isEnglish ? 'Hizb $hizb' : 'الحزب ${arabicDigits(hizb)}',
            ),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _pill(BuildContext context, String label) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: p.well,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.rule),
      ),
      child: Text(label, style: TextStyle(fontSize: 11, color: p.text2)),
    );
  }

  /// Surah banner across the top of the page: the surah name in an
  /// ornate frame, as the print draws it (owner reference, 25 Dec 2026:
  /// a gold frame with scrollwork end-caps either side of the name).
  Widget _surahBanner(BuildContext context, String name) {
    final p = context.palette;
    return SizedBox(
      height: _bannerHeight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 2),
        child: CustomPaint(
          painter: _SurahBandPainter(ink: p.gilt, fill: p.well),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                name,
                maxLines: 1,
                softWrap: false,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: p.primary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _pageRow(
    BuildContext context,
    _ReaderData d,
    _PageRow row,
    TextStyle style,
    double rowHeight,
    int page,
    double pageWidth, {
    bool centered = false,
  }) {
    final p = context.palette;
    final text = row.text;
    if (text != null) {
      final ayah = _ayahForLine(d, page, text);
      final playing = ref.watch(playerProvider).item;
      final isPlayingThis =
          ayah != null &&
          playing != null &&
          playing.surah == ayah.surahId &&
          playing.ayah == ayah.ayahNumber;
      // Justification: a printed Mushaf fills every line to the page
      // width. The line is stretched from its start edge towards the
      // page edge, never squeezed, and the stretch is capped so a short
      // line is not visibly distorted.
      final width = _widthOfRow(row, style);
      final scale = centered || width <= 0
          ? 1.0
          : (pageWidth / width).clamp(1.0, 1.25);
      return Container(
        alignment: centered
            ? Alignment.center
            : AlignmentDirectional.centerStart,
        decoration: isPlayingThis
            ? BoxDecoration(
                color: p.well,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: p.gilt),
              )
            : null,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: centered
              ? Alignment.center
              : AlignmentDirectional.centerStart,
          child: Transform(
            // Anchor the stretch at the line's start edge (the page
            // is right-to-left in both interface languages, D-17), so
            // a short line grows towards the page edge.
            alignment: Alignment.centerRight,
            transform: Matrix4.diagonal3Values(scale, 1, 1),
            child: Text(
              text,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.visible,
              style: style,
            ),
          ),
        ),
      );
    }
    final banner = row.banner;
    if (banner != null) {
      // A short printed page gives its lines tall rows; the surah band
      // keeps its printed height at the top of its row.
      return Align(
        alignment: AlignmentDirectional.topCenter,
        child: _surahBanner(context, banner),
      );
    }
    final basmala = row.basmala;
    if (basmala != null) {
      return Center(
        child: Text(basmala, maxLines: 1, softWrap: false, style: style),
      );
    }
    return const SizedBox.shrink();
  }

  /// The ayah a printed line starts, so tapping a line opens that
  /// ayah's card. Lines that continue an ayah resolve to it too.
  Ayah? _ayahForLine(_ReaderData d, int page, String text) {
    final ayahs = d.ayahsByPage[page] ?? const <Ayah>[];
    for (final ayah in ayahs) {
      if (text.isNotEmpty && ayah.canonicalText.contains(text)) return ayah;
    }
    return ayahs.isEmpty ? null : ayahs.first;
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

/// One printed line of a Mushaf page (or the surah plate / basmala
/// that sit on the free lines above a surah's first ayah).
class _PageRow {
  const _PageRow.text(String this.text) : basmala = null, banner = null;
  const _PageRow.basmala(String this.basmala) : text = null, banner = null;
  const _PageRow.banner(String this.banner) : text = null, basmala = null;
  const _PageRow.empty() : text = null, basmala = null, banner = null;

  final String? text;
  final String? basmala;
  final String? banner;
}

/// Measures one word at a reference size; widths scale linearly with
/// the type size, so fitting a page costs one layout per distinct word.
class _WordMeasurer {
  static const _reference = 28.0;
  final Map<String, double> _cache = {};
  final TextPainter _painter = TextPainter(
    textDirection: TextDirection.rtl,
    maxLines: 1,
  );

  double widthOf(String word, double size) {
    final cached = _cache[word];
    final base =
        cached ??
        () {
          _painter.text = TextSpan(
            text: word,
            style: const TextStyle(
              fontFamily: 'KFGQPC Hafs Uthmanic Script',
              fontSize: _reference,
            ),
          );
          _painter.layout();
          final width = _painter.width;
          _cache[word] = width;
          return width;
        }();
    return base * size / _reference;
  }

  double spaceAt(double size) {
    final cached = _cache[' '];
    final base =
        cached ??
        () {
          _painter.text = const TextSpan(
            text: ' ',
            style: TextStyle(
              fontFamily: 'KFGQPC Hafs Uthmanic Script',
              fontSize: _reference,
            ),
          );
          _painter.layout();
          final width = _painter.width;
          _cache[' '] = width;
          return width;
        }();
    return base * size / _reference;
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

/// Small gold flourish at each end of the surah banner. Drawn in code:
/// the repo bundles no ornament artwork (only the Hafs font), so the
/// banner ends are an approximation of the printed frame.
/// Draws the surah plate: a gold frame with a scrollwork end-cap at
/// each side of the name, after the owner's reference screenshots.
class _SurahBandPainter extends CustomPainter {
  const _SurahBandPainter({required this.ink, required this.fill});
  final Color ink;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final frame = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(5),
    );
    canvas.drawRRect(frame, Paint()..color = fill);
    canvas.drawRRect(
      frame,
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.7,
    );
    final inner = RRect.fromRectAndRadius(
      (Offset.zero & size).deflate(2.4),
      const Radius.circular(4),
    );
    canvas.drawRRect(
      inner,
      Paint()
        ..color = ink.withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9,
    );
    final endWidth = (size.height * 2.6).clamp(40.0, size.width * 0.3);
    _end(canvas, size, endWidth, mirrored: false);
    _end(canvas, size, endWidth, mirrored: true);
  }

  /// One end-cap: the arabesque the print draws either side of the
  /// surah name - a cloud-edged field, a central rosette, scroll curls
  /// around it, and an almond lobe that reaches the frame edge.
  void _end(
    Canvas canvas,
    Size size,
    double endWidth, {
    required bool mirrored,
  }) {
    final h = size.height;
    final mid = h / 2;
    canvas.save();
    if (mirrored) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    final edge = 3.4;
    final eW = endWidth;
    final stroke = (h * 0.045).clamp(1.0, 1.6);
    final line = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final fine = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke * 0.75;

    // Cloud edge between the ornament and the name's field: two soft
    // lobes meeting at a point level with the rosette.
    canvas.drawPath(
      Path()
        ..moveTo(eW, edge)
        ..quadraticBezierTo(
          eW - eW * 0.26,
          edge + (mid - edge) * 0.45,
          eW - eW * 0.05,
          mid,
        )
        ..quadraticBezierTo(
          eW - eW * 0.26,
          h - edge - (mid - edge) * 0.45,
          eW,
          h - edge,
        ),
      fine,
    );

    final rosetteR = (h * 0.17).clamp(3.0, eW * 0.16);
    final rosette = Offset(eW * 0.52, mid);

    // Almond lobe reaching the frame edge, with the bud inside it.
    final almond = Path()
      ..moveTo(edge + 0.8, mid)
      ..quadraticBezierTo(eW * 0.13, mid - rosetteR * 1.25, eW * 0.28, mid)
      ..quadraticBezierTo(eW * 0.13, mid + rosetteR * 1.25, edge + 0.8, mid)
      ..close();
    canvas.drawPath(almond, Paint()..color = Color.lerp(fill, ink, 0.07)!);
    canvas.drawPath(almond, line);
    // The bud inside the lobe is a curl, not a dot: a dot read as an eye.
    canvas.drawArc(
      Rect.fromCircle(center: Offset(eW * 0.135, mid), radius: rosetteR * 0.45),
      1.1,
      4.6,
      false,
      fine,
    );

    // Rosette.
    canvas.drawCircle(rosette, rosetteR, line);
    canvas.drawCircle(rosette, rosetteR * 0.55, fine);
    canvas.drawCircle(rosette, rosetteR * 0.22, Paint()..color = ink);

    // Scroll curls: a pair hugging the rosette and a pair out towards
    // the cloud edge, so the ornament reaches in from the end.
    for (final pair in [
      (rosette.dx + rosetteR * 1.9, rosetteR * 0.95, eW * 0.78),
      (rosette.dx - rosetteR * 1.6, rosetteR * 0.85, eW * 0.30),
    ]) {
      for (final up in [true, false]) {
        final sign = up ? -1.0 : 1.0;
        final centre = Offset(pair.$1, mid + sign * rosetteR * 1.6);
        canvas.drawArc(
          Rect.fromCircle(center: centre, radius: pair.$2),
          (up ? 1.0 : 3.3) + (pair.$3 > eW * 0.5 ? 0.0 : 0.4),
          4.6,
          false,
          fine,
        );
        canvas.drawCircle(
          centre,
          stroke * 0.9,
          Paint()..color = ink.withValues(alpha: 0.9),
        );
      }
    }
    // Beads at the ornament's top and bottom corners.
    for (final y in [edge + h * 0.07, h - edge - h * 0.07]) {
      canvas.drawCircle(
        Offset(eW * 0.62, y),
        stroke * 0.9,
        Paint()..color = ink.withValues(alpha: 0.9),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SurahBandPainter old) =>
      old.ink != ink || old.fill != fill;
}
