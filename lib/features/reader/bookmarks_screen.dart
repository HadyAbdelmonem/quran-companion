/// Bookmarks & notes list (BM-01): add/edit/remove persist in Drift
/// and survive restart.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/database/providers.dart';
import '../../core/localization/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/design.dart';

class _BookmarkRow {
  const _BookmarkRow(this.bookmark, this.ayah, this.surahName);
  final Bookmark bookmark;
  final Ayah? ayah;
  final String surahName;
}

final _bookmarksProvider = FutureProvider<List<_BookmarkRow>>((ref) async {
  ref.watch(dataRevisionProvider);
  final repo = ref.read(contentRepositoryProvider);
  final rows = <_BookmarkRow>[];
  for (final b in await repo.bookmarks()) {
    final ayah = await repo.ayahById(b.ayahId);
    final surah = ayah == null ? null : await repo.surahById(ayah.surahId);
    rows.add(_BookmarkRow(b, ayah, surah?.nameAr ?? ''));
  }
  return rows;
});

class BookmarksScreen extends ConsumerWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final data = ref.watch(_bookmarksProvider);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(backIcon(context)),
          tooltip: context.s.backToMushaf,
          onPressed: () => context.go('/mushaf'),
        ),
        title: Text(context.s.bookmarksAndNotes),
      ),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Padding(
          padding: const EdgeInsets.all(16),
          child: LoadErrorCard(
            onRetry: () => ref.invalidate(_bookmarksProvider),
          ),
        ),
        data: (rows) {
          if (rows.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  context.tr(
                    'لا علامات بعد. اضغط على أي آية في المصحف وأضف علامة أو ملاحظة.',
                    'No bookmarks yet. Tap any ayah in the Mushaf and add a bookmark or note.',
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: p.muted),
                ),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final row in rows)
                Card(
                  child: ListTile(
                    leading: Icon(Icons.bookmark, color: p.giltDeep),
                    title: Text(
                      row.ayah?.canonicalText ??
                          context.tr(
                            'آية محذوفة من المحتوى',
                            'Ayah removed from content',
                          ),
                      style: const TextStyle(
                        fontFamily: 'KFGQPC Hafs Uthmanic Script',
                        fontSize: 18,
                        height: 1.7,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          row.ayah == null
                              ? ''
                              : context.isEnglish
                              ? '${row.surahName}, ayah ${row.ayah!.ayahNumber}'
                              : '${row.surahName}، آية ${arabicDigits(row.ayah!.ayahNumber)}',
                          style: TextStyle(color: p.muted),
                        ),
                        if (row.bookmark.note != null &&
                            row.bookmark.note!.isNotEmpty)
                          Text(row.bookmark.note!),
                      ],
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (action) async {
                        final repo = ref.read(contentRepositoryProvider);
                        if (action == 'delete') {
                          await repo.removeBookmark(row.bookmark.id);
                          ref.bumpData();
                        } else if (action == 'edit') {
                          await _editNote(context, ref, row);
                        }
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: 'edit',
                          child: Text(context.s.edit),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text(context.s.delete),
                        ),
                      ],
                    ),
                    onTap: row.ayah == null
                        ? null
                        : () => context.go(
                            '/mushaf/reader?page=${row.ayah!.pageNumber}',
                          ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _editNote(
    BuildContext context,
    WidgetRef ref,
    _BookmarkRow row,
  ) async {
    final controller = TextEditingController(text: row.bookmark.note ?? '');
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
          .updateBookmark(
            row.bookmark.id,
            label: row.bookmark.label,
            note: controller.text.trim(),
          );
      ref.bumpData();
    }
  }
}
