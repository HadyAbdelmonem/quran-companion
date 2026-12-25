/// Ayah search (§31): phrase + all-words over the imlaei index via
/// the Rust bridge; whole-ayah results in Mushaf order; canonical
/// text unchanged. Empty state when nothing matches (SR-04).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/database/providers.dart';
import '../../core/localization/strings.dart';
import '../../core/localization/arabic_numbers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/design.dart';
import 'search_logic.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  SearchMode _mode = SearchMode.phrase;
  String _query = '';
  final _controller = TextEditingController();
  List<Ayah> _results = const [];
  Map<int, String> _surahNames = const {};
  bool _searched = false;
  bool _hasContent = true;
  bool _loading = false;
  bool _failed = false;
  // Content is static for the session (Cycle 1 perf): load the ayah
  // index once instead of re-reading all rows on every search.
  List<Ayah>? _indexCache;
  Map<int, String>? _surahNamesCache;

  Future<void> _runSearch() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final repo = ref.read(contentRepositoryProvider);
      final ayahs = _indexCache ??= await repo.allAyahs();
      final surahNames = _surahNamesCache ??= {
        for (final s in await repo.surahs()) s.id: s.nameAr,
      };
      final service = ref.read(searchServiceProvider);
      final indices = service.search(
        _query,
        ayahs.map((a) => a.searchText).toList(),
        _mode,
      );
      setState(() {
        _hasContent = ayahs.isNotEmpty;
        _surahNames = surahNames;
        _results = indices.map((i) => ayahs[i]).toList();
        _searched = true;
        _loading = false;
      });
    } catch (_) {
      // T-36 error state with retry, never a silent empty list.
      if (mounted) {
        setState(() {
          _loading = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(backIcon(context)),
          tooltip: context.s.backToMushaf,
          onPressed: () => context.go('/mushaf'),
        ),
        title: Text(context.s.searchTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        children: [
          TextField(
            autofocus: true,
            // Phase 9: bounded query (matching is whole-word; a
            // pasted page is never a useful query).
            maxLength: 200,
            controller: _controller,
            onChanged: (v) => setState(() => _query = v),
            onSubmitted: (_) => _runSearch(),
            decoration: InputDecoration(
              hintText: context.s.searchHint,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_query.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.clear),
                      tooltip: context.tr('مسح البحث', 'Clear search'),
                      onPressed: () => setState(() {
                        _query = '';
                        _controller.clear();
                        _results = const [];
                        _searched = false;
                      }),
                    ),
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    tooltip: context.s.searchTitle,
                    onPressed: _runSearch,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          SegmentedTabs(
            labels: [context.s.searchPhrase, context.s.searchAllWords],
            selected: _mode == SearchMode.phrase ? 0 : 1,
            onSelected: (i) {
              setState(
                () => _mode = i == 0 ? SearchMode.phrase : SearchMode.allWords,
              );
              if (_searched) _runSearch();
            },
          ),
          Text(
            context.s.searchNote,
            style: TextStyle(color: p.muted, fontSize: 12),
          ),
          const SizedBox(height: 16),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (_failed)
            LoadErrorCard(onRetry: _runSearch)
          else if (!_hasContent)
            const ContentWaitingCard()
          else if (_searched && _results.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Text(
                context.s.searchEmpty,
                textAlign: TextAlign.center,
                style: TextStyle(color: p.muted),
              ),
            )
          else ...[
            if (_searched)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  resultsLabelAr(_results.length),
                  style: TextStyle(color: p.muted),
                ),
              ),
            for (final ayah in _results)
              Card(
                child: ListTile(
                  title: Text(
                    ayah.canonicalText,
                    style: const TextStyle(
                      fontFamily: 'KFGQPC Hafs Uthmanic Script',
                      fontSize: 20,
                      height: 1.8,
                    ),
                  ),
                  subtitle: Text(
                    context.isEnglish
                        ? '${_surahNames[ayah.surahId] ?? ''}, ayah ${ayah.ayahNumber} — page ${ayah.pageNumber}'
                        : '${_surahNames[ayah.surahId] ?? ''}، '
                              'آية ${arabicDigits(ayah.ayahNumber)} — '
                              'صفحة ${arabicDigits(ayah.pageNumber)}',
                    style: TextStyle(color: p.muted),
                  ),
                  onTap: () =>
                      context.go('/mushaf/reader?page=${ayah.pageNumber}'),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
