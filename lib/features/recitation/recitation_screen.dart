/// Recitation screens 10–12 (DS-01 v3): practice setup with free
/// range (T-23), recording with indicator/elapsed/stop/reveal
/// (T-20), session summary with flagged positions, replay, dismiss,
/// retry and self grade (T-21). Disclaimer always visible (T-22);
/// model-not-downloaded state shows size + download (T-24); content
/// absence is honest — structural range, no fake ayah text (CT-02).
/// Font scaling is never capped (T-04).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/database/providers.dart';
import '../../core/localization/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/design.dart';
import '../audio/audio_providers.dart'
    show formatBytesAr, formatBytesEn, ayahsLabelAr;
import 'model_adapter.dart';
import 'recitation_controller.dart';
import 'recitation_models.dart';
import 'recitation_providers.dart';

final _rangeAyahsProvider = FutureProvider.family<List<Ayah>, PracticeRange>((
  ref,
  range,
) async {
  final repo = ref.watch(contentRepositoryProvider);
  final ayahs = <Ayah>[];
  for (var n = range.fromAyah; n <= range.toAyah; n++) {
    final ayah = await repo.ayahByRef(range.surah, n);
    if (ayah != null) ayahs.add(ayah);
  }
  return ayahs;
});

final _surahsProvider = FutureProvider<List<Surah>>(
  (ref) => ref.watch(contentRepositoryProvider).surahs(),
);

class RecitationScreen extends ConsumerWidget {
  const RecitationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(recitationProvider);
    return Scaffold(
      body: SafeArea(
        child: switch (state.stage) {
          RecitationStage.setup => const _SetupStage(),
          RecitationStage.recording => const _RecordingStage(),
          RecitationStage.summary => const _SummaryStage(),
        },
      ),
    );
  }
}

RecitationController? _controller(WidgetRef ref) =>
    ref.read(recitationProvider.notifier).controller;

class _Disclaimer extends StatelessWidget {
  const _Disclaimer();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.school_outlined, size: 18, color: p.giltDeep),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              context.isEnglish
                  ? kRecitationDisclaimerEn
                  : kRecitationDisclaimerAr,
              style: TextStyle(color: p.text2, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max = 999,
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(label),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.remove_circle_outline),
              tooltip: context.isEnglish ? 'Decrease $label' : 'إنقاص $label',
              onPressed: value > min ? () => onChanged(value - 1) : null,
            ),
            Semantics(
              label: context.isEnglish
                  ? '$label $value'
                  : '$label ${arabicDigits(value)}',
              child: Text(
                context.isEnglish ? '$value' : arabicDigits(value),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              tooltip: context.isEnglish ? 'Increase $label' : 'زيادة $label',
              onPressed: value < max ? () => onChanged(value + 1) : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _SetupStage extends ConsumerWidget {
  const _SetupStage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final state = ref.watch(recitationProvider);
    final surahs = ref.watch(_surahsProvider).value ?? const <Surah>[];
    final range = state.range;
    final surahName = surahs
        .where((s) => s.id == range.surah)
        .map((s) => s.nameAr)
        .firstOrNull;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      children: [
        ScreenHeading(
          title: context.s.navRecitation,
          subtitle: context.s.recitationSubtitle,
        ),
        Text(
          context.s.practiceRange,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        if (surahs.isNotEmpty)
          Card(
            child: ListTile(
              title: Text(context.s.practiceSurah),
              // Constrained + expanded (Cycle 1): at 200% text the
              // dropdown consumed the whole tile and crashed layout.
              trailing: SizedBox(
                width: 150,
                child: DropdownButton<int>(
                  isExpanded: true,
                  value: surahs.any((s) => s.id == range.surah)
                      ? range.surah
                      : surahs.first.id,
                  items: [
                    for (final s in surahs)
                      DropdownMenuItem(
                        value: s.id,
                        child: Text('${arabicDigits(s.id)} — ${s.nameAr}'),
                      ),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      _controller(ref)?.setRange(range.copyWith(surah: v));
                    }
                  },
                ),
              ),
            ),
          )
        else
          _Stepper(
            label: context.s.practiceSurah,
            value: range.surah,
            max: 114,
            onChanged: (v) =>
                _controller(ref)?.setRange(range.copyWith(surah: v)),
          ),
        _Stepper(
          label: context.s.practiceFromAyah,
          value: range.fromAyah,
          onChanged: (v) =>
              _controller(ref)?.setRange(range.copyWith(fromAyah: v)),
        ),
        _Stepper(
          label: context.s.practiceToAyah,
          value: range.toAyah,
          onChanged: (v) =>
              _controller(ref)?.setRange(range.copyWith(toAyah: v)),
        ),
        Text(
          context.isEnglish
              ? '${surahName ?? 'Surah ${range.surah}'}, ayahs ${range.fromAyah} to ${range.toAyah} (${range.ayahCount} ayahs)'
              : '${surahName ?? 'سورة ${arabicDigits(range.surah)}'}، '
                    'الآيات ${arabicDigits(range.fromAyah)} إلى '
                    '${arabicDigits(range.toAyah)} (${ayahsLabelAr(range.ayahCount)})',
          style: TextStyle(color: p.text2),
        ),
        if (surahs.isEmpty) ...[
          const SizedBox(height: 12),
          const ContentWaitingCard(),
        ],
        const SizedBox(height: 16),
        Text(
          context.s.practiceMode,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        SegmentedTabs(
          labels: [context.s.textHiddenMode, context.s.textShownMode],
          selected: state.textHidden ? 0 : 1,
          onSelected: (i) => _controller(ref)?.setTextHidden(i == 0),
        ),
        if (state.errorAr != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                context.isEnglish
                    ? (state.errorEn ?? state.errorAr!)
                    : state.errorAr!,
                style: TextStyle(color: p.error),
              ),
            ),
          ),
        FilledButton.icon(
          onPressed: () => _controller(ref)?.startSession(),
          icon: const Icon(Icons.mic),
          label: Text(context.s.startRecitation),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
        ),
        const SizedBox(height: 12),
        Text(context.s.selfCheckNote, style: TextStyle(color: p.text2)),
        const SizedBox(height: 16),
        const _ModelCard(),
        const _Disclaimer(),
      ],
    );
  }
}

/// T-24: model-not-downloaded state with size + download button;
/// installed state with delete (T-30 also in Settings).
class _ModelCard extends ConsumerWidget {
  const _ModelCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final state = ref.watch(recitationProvider);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            switch (state.modelState) {
              ModelInstallState.notInstalled ||
              ModelInstallState.failed => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    context.s.modelNotDownloaded,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.isEnglish
                        ? 'Download size ${formatBytesEn(kModelManifest.totalDownloadBytes)}, once at your request, then it works offline. ${context.s.modelAwaitingDevice}'
                        : 'حجم التنزيل ${formatBytesAr(kModelManifest.totalDownloadBytes)} '
                              'مرة واحدة بطلبك، ثم يعمل دون إنترنت. '
                              '${context.s.modelAwaitingDevice}',
                    style: TextStyle(color: p.text2),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => _controller(ref)?.downloadModel(),
                    icon: const Icon(Icons.download_outlined),
                    label: Text(context.s.modelDownload),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                ],
              ),
              ModelInstallState.downloading => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(context.s.modelDownloading),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: state.modelProgress),
                ],
              ),
              ModelInstallState.installed => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    context.s.modelInstalled,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.s.modelAwaitingDevice,
                    style: TextStyle(color: p.text2),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => _controller(ref)?.removeModel(),
                    icon: const Icon(Icons.delete_outline),
                    label: Text(context.s.modelDelete),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                ],
              ),
            },
          ],
        ),
      ),
    );
  }
}

class _RecordingStage extends ConsumerWidget {
  const _RecordingStage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final state = ref.watch(recitationProvider);
    final ayahs =
        ref.watch(_rangeAyahsProvider(state.range)).value ?? const <Ayah>[];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      children: [
        ScreenHeading(
          title: context.s.navRecitation,
          subtitle: context.isEnglish
              ? 'Surah ${state.range.surah}, ayahs ${state.range.fromAyah} to ${state.range.toAyah}'
              : 'سورة ${arabicDigits(state.range.surah)}، الآيات '
                    '${arabicDigits(state.range.fromAyah)} إلى '
                    '${arabicDigits(state.range.toAyah)}',
        ),
        WellCard(
          child: Row(
            children: [
              Semantics(
                label: context.s.recordingNow,
                child: Icon(Icons.fiber_manual_record, color: p.error),
              ),
              const SizedBox(width: 8),
              Text(
                context.s.recordingNow,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Semantics(
                label: context.isEnglish
                    ? 'Elapsed time ${elapsedLabelAr(state.elapsed, (v) => '$v')}'
                    : 'الوقت المنقضي ${elapsedLabelAr(state.elapsed, arabicDigits)}',
                child: Text(
                  context.isEnglish
                      ? elapsedLabelAr(state.elapsed, (v) => '$v')
                      : elapsedLabelAr(state.elapsed, arabicDigits),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (state.textHidden)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                context.s.textHiddenHint,
                style: TextStyle(color: p.text2, fontSize: 16),
              ),
            ),
          )
        else if (ayahs.isEmpty)
          const ContentWaitingCard()
        else
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                ayahs.map((a) => a.canonicalText).join(' '),
                style: const TextStyle(
                  fontFamily: 'KFGQPC Hafs Uthmanic Script',
                  fontSize: 26,
                  height: 1.9,
                ),
              ),
            ),
          ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () =>
                    _controller(ref)?.setTextHidden(!state.textHidden),
                icon: Icon(
                  state.textHidden
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
                label: Text(
                  state.textHidden ? context.s.revealText : context.s.hideText,
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _controller(ref)?.stopSession(),
                icon: const Icon(Icons.stop),
                label: Text(context.s.stopRecording),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
              ),
            ),
          ],
        ),
        const _Disclaimer(),
      ],
    );
  }
}

class _SummaryStage extends ConsumerStatefulWidget {
  const _SummaryStage();

  @override
  ConsumerState<_SummaryStage> createState() => _SummaryStageState();
}

class _SummaryStageState extends ConsumerState<_SummaryStage> {
  int _markAyah = 1;
  final _wordController = TextEditingController();

  @override
  void dispose() {
    _wordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final state = ref.watch(recitationProvider);
    final review = state.reviewFlags;
    final uncertain = state.uncertainFlags;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      children: [
        ScreenHeading(
          title: context.s.sessionSummary,
          subtitle: context.isEnglish
              ? 'Surah ${state.range.surah}, ayahs ${state.range.fromAyah} to ${state.range.toAyah}'
              : 'سورة ${arabicDigits(state.range.surah)}، الآيات '
                    '${arabicDigits(state.range.fromAyah)} إلى '
                    '${arabicDigits(state.range.toAyah)}',
        ),
        if (state.analyzing) ...[
          const LinearProgressIndicator(),
          const SizedBox(height: 8),
          Text(context.s.analyzing),
          const SizedBox(height: 12),
        ],
        if (state.errorAr != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                context.isEnglish
                    ? (state.errorEn ?? state.errorAr!)
                    : state.errorAr!,
                style: TextStyle(color: p.error),
              ),
            ),
          ),
        FilledButton.icon(
          onPressed: state.recordingPath == null
              ? null
              : () => _controller(ref)?.replay(),
          icon: const Icon(Icons.play_arrow),
          label: Text(context.s.replayRecording),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
        ),
        const SizedBox(height: 20),
        Text(
          '${context.s.reviewPositions} '
          '(${positionsLabelAr(review.length, arabicDigits)})',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        if (review.isEmpty)
          Text(context.s.noReviewPositions, style: TextStyle(color: p.text2)),
        for (final flag in review) _FlagTile(flag: flag),
        if (uncertain.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            '${context.s.uncertainPositions} '
            '(${positionsLabelAr(uncertain.length, arabicDigits)})',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          for (final flag in uncertain) _FlagTile(flag: flag),
        ],
        const SizedBox(height: 20),
        Text(
          context.s.selfMarkTitle,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        _Stepper(
          label: context.s.selfMarkAyah,
          value: _markAyah.clamp(state.range.fromAyah, state.range.toAyah),
          min: state.range.fromAyah,
          max: state.range.toAyah,
          onChanged: (v) => setState(() => _markAyah = v),
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _wordController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: context.s.selfMarkWord),
            ),
          ),
        ),
        OutlinedButton.icon(
          onPressed: () => _controller(ref)?.selfMark(
            ayah: _markAyah.clamp(state.range.fromAyah, state.range.toAyah),
            wordIndex: int.tryParse(_wordController.text.trim()),
          ),
          icon: const Icon(Icons.bookmark_add_outlined),
          label: Text(context.s.selfMarkAdd),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          context.s.gradeTitle,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        SegmentedTabs(
          labels: [
            for (final g in SessionGrade.values)
              g.label(english: context.isEnglish),
          ],
          selected: state.grade == null
              ? -1
              : SessionGrade.values.indexOf(state.grade!),
          onSelected: (i) => _controller(ref)?.setGrade(SessionGrade.values[i]),
        ),
        // MM-04: grade feeds the memorization target of this range.
        if (state.gradeAppliedToTarget)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Icon(Icons.check_circle_outline, color: p.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.tr(
                      'اتسجّل التقييم في هدف الحفظ، واتجدولت مراجعته التالية.',
                      'The grade was recorded on the memorization target and its next review scheduled.',
                    ),
                  ),
                ),
              ],
            ),
          )
        else if (state.targetStartAyahId > 0 &&
            state.memorizationTargetId == null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: OutlinedButton.icon(
              onPressed: () => _controller(ref)?.createMemorizationTarget(),
              icon: const Icon(Icons.flag_outlined),
              label: Text(
                context.tr(
                  'اجعل هذا النطاق هدف حفظ',
                  'Make this range a memorization target',
                ),
              ),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          )
        else if (state.memorizationTargetId != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              context.tr(
                'هذا النطاق هدف حفظ؛ تقييمك هنا يضيف مراجعة ويجدول التالية.',
                'This range is a memorization target; your grade here adds a review and schedules the next.',
              ),
              style: TextStyle(color: p.text2),
            ),
          ),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _controller(ref)?.retry(),
                icon: const Icon(Icons.replay),
                label: Text(context.s.retrySession),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: () => _controller(ref)?.leaveSummary(),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                child: Text(context.s.finishSession),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: () => _controller(ref)?.deleteSession(),
          icon: Icon(Icons.delete_outline, color: p.error),
          label: Text(
            context.s.deleteSession,
            style: TextStyle(color: p.error),
          ),
        ),
        const _Disclaimer(),
      ],
    );
  }
}

class _FlagTile extends ConsumerWidget {
  const _FlagTile({required this.flag});

  final SessionFlag flag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final position = context.isEnglish
        ? 'Ayah ${flag.ayah}${flag.wordIndex == null ? '' : ', word ${flag.wordIndex}'}'
        : 'آية ${arabicDigits(flag.ayah)}'
              '${flag.wordIndex == null ? '' : '، كلمة ${arabicDigits(flag.wordIndex!)}'}';
    return Card(
      child: ListTile(
        leading: Medallion(number: flag.ayah),
        title: Text(position),
        subtitle: Text(
          flag.uncertain
              ? context.tr(
                  'غير مؤكد — لا يُحسب خطأ، اسمع تسجيلك عند هذا الموضع',
                  'Uncertain — not counted as an error; listen to your recording at this position',
                )
              : flag.category.label(english: context.isEnglish),
          style: TextStyle(color: flag.uncertain ? p.muted : p.text2),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.play_circle_outline),
              tooltip: '${context.s.playPosition}: $position',
              onPressed: () => _controller(ref)?.replay(flag: flag),
            ),
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: '${context.s.dismissFlag}: $position',
              onPressed: () => _controller(ref)?.dismissFlag(flag),
            ),
          ],
        ),
      ),
    );
  }
}
