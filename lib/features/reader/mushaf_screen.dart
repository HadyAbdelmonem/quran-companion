/// Surah list (DS-01 v3): search field filtering, السور/الأجزاء/
/// الأحزاب tabs, medallion numbers, favorites, jump to page.
/// Names/metadata come only from the seeded DB; while content is
/// blocked the honest waiting card shows instead of a fake list.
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
import '../search/search_logic.dart';

class _MushafData {
  const _MushafData({
    required this.surahs,
    required this.favorites,
    required this.juz,
    required this.hizb,
    required this.pageCount,
    required this.firstPages,
  });
  final List<Surah> surahs;
  final Set<int> favorites;
  final List<({int number, int firstPage, int firstSurah, int firstAyah})> juz;
  final List<({int number, int firstPage, int firstSurah, int firstAyah})> hizb;
  final int pageCount;
  final Map<int, int> firstPages;
}

final _mushafDataProvider = FutureProvider<_MushafData>((ref) async {
  ref.watch(dataRevisionProvider);
  final repo = ref.read(contentRepositoryProvider);
  final surahs = await repo.surahs();
  final firstPages = <int, int>{};
  for (final s in surahs) {
    final page = await repo.pageForSurah(s.id);
    if (page != null) firstPages[s.id] = page;
  }
  return _MushafData(
    surahs: surahs,
    favorites: await repo.favoriteSurahIds(),
    juz: await repo.juzIndex(),
    hizb: await repo.hizbIndex(),
    pageCount: await repo.pageCount(),
    firstPages: firstPages,
  );
});

class MushafScreen extends ConsumerStatefulWidget {
  const MushafScreen({super.key});

  @override
  ConsumerState<MushafScreen> createState() => _MushafScreenState();
}

class _MushafScreenState extends ConsumerState<MushafScreen> {
  int _tab = 0;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final data = ref.watch(_mushafDataProvider);
    return Scaffold(
      body: SafeArea(
        child: data.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Padding(
            padding: const EdgeInsets.all(16),
            child: LoadErrorCard(
              onRetry: () => ref.invalidate(_mushafDataProvider),
            ),
          ),
          data: (d) {
            if (d.surahs.isEmpty) {
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
                children: [
                  ScreenHeading(
                    title: context.s.navMushaf,
                    subtitle: context.s.mushafSubtitle,
                  ),
                  ContentWaitingCard(),
                ],
              );
            }
            // T-06: §31 normalization (ة/ه, hamza forms) + surah
            // number in Arabic-Indic or Latin digits.
            final normalizedQuery = normalizeSearchTextDart(_query);
            final queryNumber = parseArabicNumber(_query);
            final filtered = d.surahs.where((s) {
              if (_query.trim().isEmpty) return true;
              return normalizeSearchTextDart(s.nameAr)
                      .contains(normalizedQuery) ||
                  s.id == queryNumber;
            }).toList();
            final favoriteNames = d.surahs
                .where((s) => d.favorites.contains(s.id))
                .map((s) => s.nameAr)
                .join(context.isEnglish ? ', ' : '، ');
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ScreenHeading(
                        title: context.s.navMushaf,
                        subtitle: context.s.mushafSubtitle,
                      ),
                    ),
                    IconButton(
                      tooltip: context.s.bookmarksAndNotes,
                      icon: const Icon(Icons.bookmark_outline),
                      onPressed: () => context.go('/mushaf/bookmarks'),
                    ),
                    IconButton(
                      tooltip: context.s.searchInAyahs,
                      icon: const Icon(Icons.search),
                      onPressed: () => context.go('/mushaf/search'),
                    ),
                  ],
                ),
                TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: context.s.surahSearchHint,
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: 16),
                SegmentedTabs(
                  labels: [
                    context.s.tabSurahs,
                    context.s.tabJuz,
                    context.s.tabHizb,
                  ],
                  selected: _tab,
                  onSelected: (i) => setState(() => _tab = i),
                ),
                if (_tab == 0) ...[
                  if (filtered.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        context.s.noSurahMatch,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: p.muted),
                      ),
                    ),
                  for (final s in filtered)
                    Card(
                      child: ListTile(
                        leading: Medallion(number: s.id),
                        title: Text(
                          s.nameAr,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          [
                            if (s.revelationType.isNotEmpty) s.revelationType,
                            context.isEnglish
                                ? '${s.ayahCount} ayahs'
                                : ayahsCountLabelAr(s.ayahCount),
                          ].join(context.isEnglish ? ', ' : '، '),
                          style: TextStyle(color: p.muted),
                        ),
                        // T-15/T-07: independent favorite toggle
                        // with a spoken label + selected state.
                        trailing: Semantics(
                          button: true,
                          selected: d.favorites.contains(s.id),
                          label: context.isEnglish
                              ? (d.favorites.contains(s.id)
                                    ? 'Remove ${s.nameAr} from favorites'
                                    : 'Add ${s.nameAr} to favorites')
                              : (d.favorites.contains(s.id)
                                    ? 'إزالة ${s.nameAr} من المفضلة'
                                    : 'إضافة ${s.nameAr} إلى المفضلة'),
                          child: IconButton(
                            tooltip: context.isEnglish
                                ? (d.favorites.contains(s.id)
                                      ? 'Remove from favorites'
                                      : 'Add to favorites')
                                : (d.favorites.contains(s.id)
                                      ? 'إزالة من المفضلة'
                                      : 'إضافة إلى المفضلة'),
                            icon: Icon(
                              d.favorites.contains(s.id)
                                  ? Icons.star
                                  : Icons.star_border,
                              color: d.favorites.contains(s.id)
                                  ? p.giltDeep
                                  : p.muted,
                            ),
                            onPressed: () async {
                              await ref
                                  .read(contentRepositoryProvider)
                                  .toggleFavoriteSurah(s.id);
                              ref.bumpData();
                            },
                          ),
                        ),
                        onTap: () => context.go(
                          '/mushaf/reader?page=${d.firstPages[s.id] ?? 1}',
                        ),
                      ),
                    ),
                  if (favoriteNames.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      context.s.favoriteSurahs,
                      style: TextStyle(color: p.muted, fontSize: 13),
                    ),
                    Text(favoriteNames),
                  ],
                ] else
                  for (final entry in (_tab == 1 ? d.juz : d.hizb))
                    Card(
                      child: ListTile(
                        leading: Medallion(number: entry.number),
                        title: Text(
                          context.isEnglish
                              ? '${_tab == 1 ? 'Juz' : 'Hizb'} ${entry.number}'
                              : '${_tab == 1 ? 'الجزء' : 'الحزب'} ${arabicDigits(entry.number)}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          context.isEnglish
                              ? 'Starts on page ${entry.firstPage}'
                              : 'يبدأ صفحة ${arabicDigits(entry.firstPage)}',
                          style: TextStyle(color: p.muted),
                        ),
                        onTap: () => context.go(
                          '/mushaf/reader?page=${entry.firstPage}',
                        ),
                      ),
                    ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  icon: const Icon(Icons.my_location_outlined),
                  label: Text(context.s.jumpToPage),
                  onPressed: () => _jumpDialog(context, d.pageCount),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _jumpDialog(BuildContext context, int pageCount) async {
    final controller = TextEditingController();
    final page = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.s.jumpToPage),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: InputDecoration(
            hintText: context.isEnglish
                ? '1 – $pageCount'
                : '١ – ${arabicDigits(pageCount)}',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(context.s.cancel),
          ),
          FilledButton(
            onPressed: () {
              final value = parseArabicNumber(controller.text);
              Navigator.pop(dialogContext, value);
            },
            child: Text(context.tr('انتقال', 'Go')),
          ),
        ],
      ),
    );
    if (page != null && page >= 1 && page <= pageCount && context.mounted) {
      context.go('/mushaf/reader?page=$page');
    }
  }
}
