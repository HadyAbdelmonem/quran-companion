/// Memorization & revision (Phase 5, DS-01 v4 «الحفظ والمراجعة»):
/// stats (due today / memorized targets / review days), today's
/// queue with manual grading via Rust §32, targets by surah / ayah
/// range / page with status lifecycle, edit/delete/pause, overlap
/// hint, early review with override, repeat-listen through the
/// Phase 3 player with honest not-downloaded state, progress
/// history, and §37.3 achievements locked vs unlocked (no
/// undefined percentages). Content absence stays honest (CT-02).
library;

import 'package:drift/drift.dart' hide Column;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/database/providers.dart';
import '../../core/localization/app_strings.dart';
import '../../core/localization/strings.dart';
import '../../core/localization/arabic_numbers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/design.dart';
import '../audio/audio_catalog.dart';
import '../audio/audio_providers.dart';
import '../audio/playlist.dart' hide RepeatMode;
import '../audio/playlist.dart' as playlist show RepeatMode;
import '../wird/wird_logic.dart';
import 'memorization.dart';

class _TargetRow {
  const _TargetRow({
    required this.target,
    required this.start,
    required this.end,
    required this.surahName,
    required this.endSurahName,
    required this.refs,
    required this.downloadedCount,
    required this.overlaps,
  });
  final MemorizationProgressData target;
  final Ayah? start;
  final Ayah? end;
  final String surahName;
  final String endSurahName;
  final List<({int surah, int ayah})> refs;
  final int downloadedCount;
  final bool overlaps;

  bool get audioReady => refs.isNotEmpty && downloadedCount >= refs.length;

  String label({required bool english}) {
    if (start == null || end == null) {
      return english ? AppStringsEn.targetLabel : 'هدف حفظ';
    }
    String n(int v) => english ? '$v' : arabicDigits(v);
    if (start!.surahId == end!.surahId) {
      return english
          ? '$surahName, ayahs ${n(start!.ayahNumber)}–${n(end!.ayahNumber)}'
          : '$surahName، الآيات ${n(start!.ayahNumber)} إلى ${n(end!.ayahNumber)}';
    }
    return english
        ? '$surahName ${n(start!.ayahNumber)} – $endSurahName ${n(end!.ayahNumber)}'
        : '$surahName آية ${n(start!.ayahNumber)} إلى $endSurahName آية ${n(end!.ayahNumber)}';
  }
}

class _MemoData {
  const _MemoData({
    required this.hasContent,
    required this.rows,
    required this.dueIds,
    required this.dueTotal,
    required this.unlocked,
    required this.memorized,
    required this.reviewDays,
    required this.history,
    required this.queueLimit,
  });
  final bool hasContent;
  final List<_TargetRow> rows;
  final Set<int> dueIds;
  final int dueTotal;
  final Set<String> unlocked;
  final int memorized;
  final int reviewDays;
  final List<({MemorizationReview review, String labelAr, String labelEn})>
  history;
  final int queueLimit;
}

final _memoDataProvider = FutureProvider<_MemoData>((ref) async {
  ref.watch(dataRevisionProvider);
  final settings = await ref.watch(settingsProvider.future);
  final db = ref.read(appDatabaseProvider);
  final content = ref.read(contentRepositoryProvider);
  final memo = MemorizationRepository(db);
  final today = localDateKey(DateTime.now());
  final hasContent = await content.hasContent();
  final allAyahs = hasContent ? await content.allAyahs() : const <Ayah>[];
  final ayahById = {for (final a in allAyahs) a.id: a};
  final surahs = hasContent ? await content.surahs() : const <Surah>[];
  final surahName = {for (final s in surahs) s.id: s.nameAr};
  final readyTracks =
      await (db.select(db.audioTracks)..where(
            (t) =>
                t.reciterId.equals(defaultReciter.id) &
                t.downloadStatus.equals(DownloadStatus.ready),
          ))
          .get();
  final readyRefs = {
    for (final t in readyTracks) (surah: t.surahId, ayah: t.ayahNumber),
  };
  final targets = await memo.targets();
  final rows = <_TargetRow>[];
  for (final target in targets) {
    final refs = <({int surah, int ayah})>[
      for (var id = target.startAyahId; id <= target.endAyahId; id++)
        if (ayahById[id] != null)
          (surah: ayahById[id]!.surahId, ayah: ayahById[id]!.ayahNumber),
    ];
    final start = ayahById[target.startAyahId];
    final end = ayahById[target.endAyahId];
    rows.add(
      _TargetRow(
        target: target,
        start: start,
        end: end,
        surahName: start == null ? '' : (surahName[start.surahId] ?? ''),
        endSurahName: end == null ? '' : (surahName[end.surahId] ?? ''),
        refs: refs,
        downloadedCount: refs.where(readyRefs.contains).length,
        overlaps: targets.any(
          (o) =>
              o.id != target.id &&
              o.startAyahId <= target.endAyahId &&
              target.startAyahId <= o.endAyahId,
        ),
      ),
    );
  }
  final due = await memo.dueQueue(today, limit: settings.reviewQueueLimit);
  // §37.3 achievements from real history; first-juz needs content
  // page mapping (any juz) and stays locked without it.
  final days = await ref.read(wirdRepositoryProvider).allDays();
  final completedPages = await db.select(db.completedPages).get();
  var firstJuz = false;
  if (hasContent) {
    final juzPages = <int, Set<int>>{};
    for (final ayah in allAyahs) {
      juzPages.putIfAbsent(ayah.juzNumber, () => {}).add(ayah.pageNumber);
    }
    firstJuz = anyJuzComplete(
      completedPages.map((r) => r.pageNumber).toSet(),
      juzPages,
    );
  }
  final plans = await db.select(db.khatmaPlans).get();
  final unlocked = await syncAchievements(
    db,
    wirdCompletedDays: days.where((d) => d.wirdCompleted).length,
    totalReadingDays: days
        .where((d) => d.pagesRead > 0 || d.ayahsRead > 0)
        .length,
    firstJuzComplete: firstJuz,
    khatmaCompleted: plans.any((plan) => plan.status == 'completed'),
  );
  final overview = await memo.progressOverview();
  final labelArById = {
    for (final row in rows) row.target.id: row.label(english: false),
  };
  final labelEnById = {
    for (final row in rows) row.target.id: row.label(english: true),
  };
  final history = [
    for (final review in await memo.recentReviews(limit: 20))
      (
        review: review,
        labelAr: labelArById[review.progressId] ?? 'هدف حفظ',
        labelEn: labelEnById[review.progressId] ?? AppStringsEn.targetLabel,
      ),
  ];
  return _MemoData(
    hasContent: hasContent,
    rows: rows,
    dueIds: due.map((t) => t.id).toSet(),
    dueTotal: await memo.dueCount(today),
    unlocked: unlocked,
    memorized: overview.memorized,
    reviewDays: overview.reviewDays,
    history: history,
    queueLimit: settings.reviewQueueLimit,
  );
});

class MemorizationScreen extends ConsumerStatefulWidget {
  const MemorizationScreen({super.key});

  @override
  ConsumerState<MemorizationScreen> createState() => _MemorizationScreenState();
}

class _MemorizationScreenState extends ConsumerState<MemorizationScreen> {
  MemorizationStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final english = ref.watch(settingsProvider).value?.language == 'en';
    final data = ref.watch(_memoDataProvider);
    String n(int v) => english ? '$v' : arabicDigits(v);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(backIcon(context)),
          tooltip: english ? AppStringsEn.back : context.s.backToMore,
          onPressed: () => context.go('/more'),
        ),
        title: Text(
          english ? AppStringsEn.memorizationTitle : context.s.menuMemorization,
        ),
      ),
      body: data.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Padding(
          padding: const EdgeInsets.all(16),
          child: LoadErrorCard(
            onRetry: () => ref.invalidate(_memoDataProvider),
          ),
        ),
        data: (d) {
          final visible = _filter == null
              ? d.rows
              : d.rows
                    .where(
                      (r) =>
                          MemorizationStatus.fromId(r.target.status) == _filter,
                    )
                    .toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            children: [
              Text(
                english
                    ? AppStringsEn.memorizationSubtitle
                    : context.s.memorizationBasicsNote,
                style: TextStyle(color: p.text2),
              ),
              const SizedBox(height: 12),
              // DS-01 v4 stats row: due / memorized / review days.
              Semantics(
                label: english
                    ? '${d.dueTotal} due today, ${d.memorized} memorized targets, ${d.reviewDays} review days'
                    : '${targetsLabelAr(d.dueTotal)} مستحقة اليوم، '
                          '${targetsLabelAr(d.memorized)} محفوظة، '
                          '${daysLabelAr(d.reviewDays)} مراجعة',
                child: Row(
                  children: [
                    _stat(
                      context,
                      n(d.dueTotal),
                      english
                          ? AppStringsEn.dueToday
                          : context.s.memorizationDueToday,
                    ),
                    _stat(
                      context,
                      n(d.memorized),
                      english
                          ? AppStringsEn.memorizedTargets
                          : context.s.memorizationMemorizedTargets,
                    ),
                    _stat(
                      context,
                      n(d.reviewDays),
                      english
                          ? AppStringsEn.reviewDays
                          : context.s.memorizationReviewDays,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (!d.hasContent) const ContentWaitingCard(),
              FilledButton.icon(
                icon: const Icon(Icons.add),
                label: Text(
                  english
                      ? AppStringsEn.newTarget
                      : context.s.memorizationNewTarget,
                ),
                onPressed: d.hasContent
                    ? () => _targetDialog(context, english: english)
                    : null,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '${english ? AppStringsEn.revisionToday : context.s.revisionToday}: '
                '${d.dueTotal == 0
                    ? (english ? AppStringsEn.noRevisionToday : context.s.noRevisionToday)
                    : english
                    ? '${d.dueTotal} due'
                    : '${targetsLabelAr(d.dueTotal)} مستحقة'}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              // §10 review frequency: daily queue limit.
              Card(
                child: ListTile(
                  title: Text(
                    english
                        ? AppStringsEn.queueLimit
                        : context.s.memorizationQueueLimit,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        tooltip: english ? 'Decrease' : 'إنقاص الحد',
                        onPressed: d.queueLimit > 1
                            ? () async {
                                await ref
                                    .read(settingsProvider.notifier)
                                    .setReviewQueueLimit(d.queueLimit - 1);
                                ref.bumpData();
                              }
                            : null,
                      ),
                      Semantics(
                        label:
                            '${english ? AppStringsEn.queueLimit : context.s.memorizationQueueLimit}: ${n(d.queueLimit)}',
                        child: Text(
                          n(d.queueLimit),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        tooltip: english ? 'Increase' : 'زيادة الحد',
                        onPressed: d.queueLimit < 100
                            ? () async {
                                await ref
                                    .read(settingsProvider.notifier)
                                    .setReviewQueueLimit(d.queueLimit + 1);
                                ref.bumpData();
                              }
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
              // Progress filter by status (§33 screen 15).
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: Text(
                      english
                          ? AppStringsEn.filterAll
                          : context.s.memorizationFilterAll,
                    ),
                    selected: _filter == null,
                    onSelected: (_) => setState(() => _filter = null),
                  ),
                  for (final s in MemorizationStatus.values)
                    ChoiceChip(
                      label: Text(s.label(english: english)),
                      selected: _filter == s,
                      onSelected: (_) => setState(() => _filter = s),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (d.rows.isEmpty)
                Text(
                  english
                      ? AppStringsEn.noTargets
                      : context.s.memorizationNoTargets,
                  style: TextStyle(color: p.muted),
                ),
              for (final row in visible)
                _TargetCard(
                  row: row,
                  due: d.dueIds.contains(row.target.id),
                  english: english,
                  onEdit: d.hasContent
                      ? () => _targetDialog(
                          context,
                          english: english,
                          existing: row,
                        )
                      : null,
                ),
              const SizedBox(height: 20),
              Text(
                english ? AppStringsEn.history : context.s.memorizationHistory,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              if (d.history.isEmpty)
                Text(
                  english
                      ? AppStringsEn.noHistory
                      : context.s.memorizationNoHistory,
                  style: TextStyle(color: p.muted),
                ),
              for (final entry in d.history)
                Card(
                  child: ListTile(
                    leading: Icon(
                      Icons.history,
                      color: p.giltDeep,
                      semanticLabel: english ? 'Review' : 'مراجعة',
                    ),
                    title: Text(english ? entry.labelEn : entry.labelAr),
                    subtitle: Text(
                      '${displayDateAr(entry.review.localDate, english ? (v) => '$v' : arabicDigits)}'
                      ' • ${ReviewGrade.fromId(entry.review.grade).label(english: english)}'
                      ' • ${entry.review.method == 'self_check' ? (english ? AppStringsEn.methodSelfCheck : context.s.memorizationMethodSelfCheck) : (english ? AppStringsEn.methodManual : context.s.memorizationMethodManual)}',
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              Text(
                english
                    ? AppStringsEn.achievements
                    : context.s.achievementsYours,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              for (final def in achievementDefs)
                Card(
                  child: ListTile(
                    leading: Icon(
                      d.unlocked.contains(def.id)
                          ? Icons.emoji_events
                          : Icons.lock_outline,
                      color: d.unlocked.contains(def.id) ? p.giltDeep : p.muted,
                    ),
                    title: Text(def.title(english: english)),
                    subtitle: Text(def.rule(english: english)),
                    trailing: Text(
                      d.unlocked.contains(def.id)
                          ? (english
                                ? AppStringsEn.unlocked
                                : context.s.achievementUnlocked)
                          : (english
                                ? AppStringsEn.locked
                                : context.s.achievementLocked),
                      style: TextStyle(
                        color: d.unlocked.contains(def.id)
                            ? p.primary
                            : p.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _stat(BuildContext context, String value, String label) {
    final p = context.palette;
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          child: Column(
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: p.primary,
                ),
              ),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(color: p.muted, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Add or edit a target by surah / ayah range / page (DS-01 v4
  /// «هدف حفظ جديد» + §33 edit). Edit pre-fills the range.
  Future<void> _targetDialog(
    BuildContext context, {
    required bool english,
    _TargetRow? existing,
  }) async {
    final surahController = TextEditingController(
      text: existing?.start?.surahId.toString() ?? '',
    );
    final fromController = TextEditingController(
      text: existing?.start?.ayahNumber.toString() ?? '',
    );
    final toController = TextEditingController(
      text: existing?.end?.ayahNumber.toString() ?? '',
    );
    final pageController = TextEditingController();
    var mode = existing == null ? 0 : 1; // 0 surah, 1 range, 2 page
    var status = existing == null
        ? MemorizationStatus.newTarget
        : MemorizationStatus.fromId(existing.target.status);
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            existing == null
                ? (english
                      ? AppStringsEn.newTarget
                      : context.s.memorizationNewTarget)
                : (english
                      ? AppStringsEn.editTarget
                      : context.s.memorizationEditTarget),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SegmentedTabs(
                  labels: english
                      ? const [
                          AppStringsEn.surah,
                          AppStringsEn.ayahRange,
                          AppStringsEn.page,
                        ]
                      : const ['سورة', 'نطاق آيات', 'صفحة'],
                  selected: mode,
                  onSelected: (i) => setDialogState(() => mode = i),
                ),
                if (mode != 2)
                  TextField(
                    controller: surahController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: english
                          ? AppStringsEn.surahNumber
                          : 'رقم السورة',
                    ),
                  ),
                if (mode == 1) ...[
                  TextField(
                    controller: fromController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: english ? AppStringsEn.fromAyah : 'من آية',
                    ),
                  ),
                  TextField(
                    controller: toController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: english ? AppStringsEn.toAyah : 'إلى آية',
                    ),
                  ),
                ],
                if (mode == 2)
                  TextField(
                    controller: pageController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: english
                          ? AppStringsEn.pageNumber
                          : 'رقم الصفحة',
                    ),
                  ),
                const SizedBox(height: 12),
                Text(
                  english ? AppStringsEn.status : context.s.memorizationStatus,
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final s in MemorizationStatus.values)
                      ChoiceChip(
                        label: Text(s.label(english: english)),
                        selected: status == s,
                        onSelected: (_) => setDialogState(() => status = s),
                      ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(english ? AppStringsEn.cancel : context.s.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(english ? AppStringsEn.save : context.s.save),
            ),
          ],
        ),
      ),
    );
    if (saved != true || !context.mounted) return;
    final content = ref.read(contentRepositoryProvider);
    int? startId;
    int? endId;
    if (mode == 2) {
      final page = parseArabicNumber(pageController.text);
      final ayahs = page == null ? const [] : await content.ayahsOnPage(page);
      if (ayahs.isNotEmpty) {
        startId = ayahs.first.id;
        endId = ayahs.last.id;
      }
    } else {
      final surah = parseArabicNumber(surahController.text);
      if (surah != null) {
        final from = mode == 1
            ? (parseArabicNumber(fromController.text) ?? 1)
            : 1;
        final surahRow = await content.surahById(surah);
        final to = mode == 1
            ? (parseArabicNumber(toController.text) ?? from)
            : (surahRow?.ayahCount ?? from);
        startId = (await content.ayahByRef(surah, from))?.id;
        endId = (await content.ayahByRef(surah, to))?.id;
      }
    }
    if (startId == null || endId == null || endId < startId) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              english
                  ? AppStringsEn.checkRange
                  : 'تأكد من رقم السورة والآيات أو الصفحة',
            ),
          ),
        );
      }
      return;
    }
    final repo = MemorizationRepository(ref.read(appDatabaseProvider));
    if (existing == null) {
      await repo.addTarget(
        startAyahId: startId,
        endAyahId: endId,
        status: status,
        todayKey: localDateKey(DateTime.now()),
      );
    } else {
      await repo.editTarget(
        id: existing.target.id,
        startAyahId: startId,
        endAyahId: endId,
        status: status,
      );
    }
    ref.bumpData();
  }
}

class _TargetCard extends ConsumerStatefulWidget {
  const _TargetCard({
    required this.row,
    required this.due,
    required this.english,
    required this.onEdit,
  });
  final _TargetRow row;
  final bool due;
  final bool english;
  final VoidCallback? onEdit;

  @override
  ConsumerState<_TargetCard> createState() => _TargetCardState();
}

class _TargetCardState extends ConsumerState<_TargetCard> {
  int _repeatCount = 3;
  bool _showEarly = false;
  bool _overrideEarly = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final english = widget.english;
    final row = widget.row;
    final target = row.target;
    final status = MemorizationStatus.fromId(target.status);
    final today = localDateKey(DateTime.now());
    final early =
        !widget.due &&
        !target.paused &&
        target.nextReviewAt != null &&
        target.nextReviewAt!.compareTo(today) > 0;
    String n(Object v) => english ? '$v' : arabicDigits(v);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (row.start != null) Medallion(number: row.start!.surahId),
                Text(
                  row.label(english: english),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Chip(label: Text(status.label(english: english))),
                if (widget.due)
                  Chip(
                    label: Text(
                      english
                          ? AppStringsEn.dueToday
                          : context.s.memorizationDueToday,
                    ),
                  ),
                if (target.paused)
                  Chip(
                    label: Text(
                      english
                          ? AppStringsEn.paused
                          : context.s.memorizationPaused,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${english ? AppStringsEn.nextReview : context.s.memorizationNextReview}: '
              '${target.nextReviewAt == null ? n(today) : displayDateAr(target.nextReviewAt!, n)}'
              ' • ${english ? AppStringsEn.lastReview : context.s.memorizationLastReview}: '
              '${target.lastReviewedAt == null ? (english ? AppStringsEn.neverReviewed : context.s.memorizationNeverReviewed) : displayDateAr(localDateKey(target.lastReviewedAt!), n)}'
              ' • ${english ? '${target.reviewCount} reviews' : reviewsLabelAr(target.reviewCount)}',
              style: TextStyle(color: p.muted, fontSize: 13),
            ),
            if (row.overlaps)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, size: 16, color: p.giltDeep),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        english
                            ? AppStringsEn.overlapHint
                            : context.s.memorizationOverlapHint,
                        style: TextStyle(color: p.text2, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            // Repeat-listen: count + honest download state.
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OutlinedButton.icon(
                  icon: const Icon(Icons.repeat),
                  label: Text(
                    english
                        ? AppStringsEn.repeatListen
                        : context.s.memorizationRepeatListen,
                  ),
                  onPressed: row.refs.isEmpty
                      ? null
                      : () async {
                          await ref
                              .read(playerProvider.notifier)
                              .playRefs(
                                reciter: defaultReciter,
                                refs: row.refs,
                                repeat: RepeatSettings(
                                  mode: playlist.RepeatMode.range,
                                  count: _repeatCount,
                                ),
                              );
                          if (context.mounted) context.go('/audio/player');
                        },
                ),
                Semantics(
                  label:
                      '${english ? AppStringsEn.repeatCount : context.s.memorizationRepeatCount}: ${n(_repeatCount)}',
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        tooltip: english ? 'Decrease repeat' : 'إنقاص التكرار',
                        onPressed: _repeatCount > 1
                            ? () => setState(() => _repeatCount--)
                            : null,
                      ),
                      Text(
                        '×${n(_repeatCount)}',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        tooltip: english ? 'Increase repeat' : 'زيادة التكرار',
                        onPressed: _repeatCount < 20
                            ? () => setState(() => _repeatCount++)
                            : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (row.refs.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  row.audioReady
                      ? (english
                            ? AppStringsEn.audioReady
                            : context.s.memorizationAudioReady)
                      : (english
                            ? AppStringsEn.audioNotDownloaded
                            : context.s.memorizationAudioNotDownloaded),
                  style: TextStyle(color: p.muted, fontSize: 13),
                ),
              ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                PopupMenuButton<MemorizationStatus>(
                  tooltip: english
                      ? AppStringsEn.status
                      : context.s.memorizationStatus,
                  onSelected: (s) async {
                    await MemorizationRepository(ref.read(appDatabaseProvider))
                        .setStatus(target.id, s);
                    ref.bumpData();
                  },
                  itemBuilder: (_) => [
                    for (final s in MemorizationStatus.values)
                      PopupMenuItem(
                        value: s,
                        child: Text(s.label(english: english)),
                      ),
                  ],
                  child: Chip(
                    avatar: const Icon(Icons.flag_outlined, size: 18),
                    label: Text(
                      english
                          ? AppStringsEn.status
                          : context.s.memorizationStatus,
                    ),
                  ),
                ),
                OutlinedButton.icon(
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(
                    english
                        ? AppStringsEn.editTarget
                        : context.s.memorizationEditTarget,
                  ),
                  onPressed: widget.onEdit,
                ),
                OutlinedButton.icon(
                  icon: Icon(
                    target.paused
                        ? Icons.play_arrow_outlined
                        : Icons.pause_circle_outline,
                  ),
                  label: Text(
                    target.paused
                        ? (english
                              ? AppStringsEn.resume
                              : context.s.memorizationResume)
                        : (english
                              ? AppStringsEn.pause
                              : context.s.memorizationPause),
                  ),
                  onPressed: () async {
                    await MemorizationRepository(ref.read(appDatabaseProvider))
                        .setPaused(
                          target.id,
                          paused: !target.paused,
                          todayKey: today,
                        );
                    ref.bumpData();
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: english
                      ? AppStringsEn.deleteTarget
                      : context.s.memorizationDeleteTarget,
                  onPressed: () => _confirmDelete(context),
                ),
              ],
            ),
            if (widget.due && !target.paused) ...[
              const SizedBox(height: 12),
              Text(
                english
                    ? AppStringsEn.gradeToday
                    : context.s.memorizationGradeToday,
              ),
              const SizedBox(height: 8),
              SegmentedTabs(
                labels: [
                  for (final g in ReviewGrade.values) g.label(english: english),
                ],
                selected: -1,
                onSelected: (i) => _grade(ReviewGrade.values[i]),
              ),
            ] else if (early) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                icon: Icon(_showEarly ? Icons.expand_less : Icons.expand_more),
                label: Text(
                  english
                      ? AppStringsEn.earlyReview
                      : context.s.memorizationEarlyReview,
                ),
                onPressed: () => setState(() => _showEarly = !_showEarly),
              ),
              if (_showEarly) ...[
                Text(
                  english
                      ? AppStringsEn.earlyNote
                      : context.s.memorizationEarlyNote,
                  style: TextStyle(color: p.muted, fontSize: 13),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    english
                        ? AppStringsEn.earlyOverride
                        : context.s.memorizationEarlyOverride,
                  ),
                  value: _overrideEarly,
                  onChanged: (v) => setState(() => _overrideEarly = v),
                ),
                SegmentedTabs(
                  labels: [
                    for (final g in ReviewGrade.values)
                      g.label(english: english),
                  ],
                  selected: -1,
                  onSelected: (i) =>
                      _grade(ReviewGrade.values[i], override: _overrideEarly),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _grade(ReviewGrade grade, {bool override = false}) async {
    await MemorizationRepository(ref.read(appDatabaseProvider)).gradeManually(
      progressId: widget.row.target.id,
      grade: grade,
      todayKey: localDateKey(DateTime.now()),
      overrideEarly: override,
    );
    ref.bumpData();
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final english = widget.english;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          english
              ? AppStringsEn.deleteTarget
              : context.s.memorizationDeleteTarget,
        ),
        content: SingleChildScrollView(
          child: Text(
            english
                ? AppStringsEn.deleteConfirm
                : context.s.memorizationDeleteConfirm,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(english ? AppStringsEn.cancel : context.s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(english ? AppStringsEn.delete : context.s.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await MemorizationRepository(ref.read(appDatabaseProvider))
        .deleteTarget(widget.row.target.id);
    ref.bumpData();
  }
}
