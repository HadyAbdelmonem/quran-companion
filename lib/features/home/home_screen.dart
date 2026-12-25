/// Home (DS-01 v3, §37.5 order): greeting + Hijri (calculated,
/// labelled, §45) and Gregorian date, ayah of the day in a calm
/// gilt frame (T-41), continue reading, today's wird as the largest
/// element with progress ring + read/target + «أكمل القراءة»
/// (T-09/T-40), today's revision count, adhkar shortcut by time of
/// day (T-10), khatma summary. Fully offline; first-use, loading
/// and error states are honest (T-36). Example numbers are never
/// shown — every number is the user's own (T-08).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/providers.dart';
import '../../core/dates/hijri.dart';
import '../../core/localization/strings.dart';
import '../../core/localization/arabic_numbers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/design.dart';
import '../memorization/memorization.dart';
import '../wird/wird_logic.dart';
import 'home_widget_service.dart';

class _HomeData {
  const _HomeData({
    required this.hasContent,
    required this.lastPage,
    required this.lastSurahName,
    required this.wirdDone,
    required this.wirdTarget,
    required this.wirdUnit,
    required this.wirdCompleted,
    required this.streak,
    required this.pagesThisWeek,
    required this.bookmarks,
    required this.khatmaRead,
    required this.khatmaTotal,
    required this.khatmaPaused,
    required this.ayahOfDayText,
    required this.ayahOfDaySurah,
    required this.ayahOfDayAyah,
    required this.revisionDue,
  });
  final bool hasContent;
  final int? lastPage;
  final String? lastSurahName;
  final int wirdDone;
  final int wirdTarget;
  final WirdUnit wirdUnit;
  final bool wirdCompleted;
  final int streak;
  final int pagesThisWeek;
  final int bookmarks;
  final int? khatmaRead;
  final int khatmaTotal;
  final bool khatmaPaused;
  final String? ayahOfDayText;
  final String? ayahOfDaySurah;
  final int? ayahOfDayAyah;
  final int revisionDue;
}

final _homeDataProvider = FutureProvider<_HomeData>((ref) async {
  ref.watch(dataRevisionProvider);
  final settings = await ref.watch(settingsProvider.future);
  final content = ref.read(contentRepositoryProvider);
  final wird = ref.read(wirdRepositoryProvider);
  final today = localDateKey(DateTime.now());

  final hasContent = await content.hasContent();
  final last = await content.lastRead();
  String? lastSurahName;
  if (last.ayahId != null) {
    final ayah = await content.ayahById(last.ayahId!);
    if (ayah != null) {
      lastSurahName = (await content.surahById(ayah.surahId))?.nameAr;
    }
  }
  final credited = await wird.creditedPagesOn(today);
  final ayahsPerPage = hasContent ? await content.ayahsPerPage() : <int, int>{};
  final progress = wirdProgress(
    unit: settings.wirdUnit,
    target: settings.wirdTarget,
    creditedPages: credited,
    ayahsPerPage: ayahsPerPage,
  );
  final streak = await wird.streak(
    today,
    anyReadingCounts: settings.streakAnyReading,
  );
  final week = await wird.pagesReadSince(addDaysToKey(today, -6));
  final plan = await wird.activeKhatma();
  final khatmaRead = plan == null ? null : await wird.khatmaProgressCount(plan);
  final revisionDue = await MemorizationRepository(
    ref.read(appDatabaseProvider),
  ).dueCount(today);

  String? aodText;
  String? aodSurah;
  int? aodAyah;
  final aod = ayahOfDay(today); // empty seed until owner approves (§36)
  if (aod != null && hasContent) {
    final ayah = await content.ayahByRef(aod.surah, aod.ayah);
    if (ayah != null) {
      aodText = ayah.canonicalText;
      final surah = await content.surahById(aod.surah);
      aodSurah = surah?.nameAr;
      aodAyah = aod.ayah;
    }
  }

  // WG-01: keep the Android home-screen widget in sync with the
  // same local numbers shown here (fire-and-forget, no ayah text).
  pushHomeWidgetData(
    HomeWidgetData(
      wirdDone: progress.done,
      wirdTarget: progress.target,
      wirdUnit: settings.wirdUnit.name,
      wirdCompleted: progress.completed,
      lastPage: last.page,
      streak: streak.current,
      english: settings.language == 'en',
    ),
  );
  return _HomeData(
    hasContent: hasContent,
    lastPage: last.page,
    lastSurahName: lastSurahName,
    wirdDone: progress.done,
    wirdTarget: progress.target,
    wirdUnit: settings.wirdUnit,
    wirdCompleted: progress.completed,
    streak: streak.current,
    pagesThisWeek: week,
    bookmarks: (await content.bookmarks()).length,
    khatmaRead: khatmaRead,
    khatmaTotal: 604,
    khatmaPaused: plan?.status == 'paused',
    ayahOfDayText: aodText,
    ayahOfDaySurah: aodSurah,
    ayahOfDayAyah: aodAyah,
    revisionDue: revisionDue,
  );
});

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final data = ref.watch(_homeDataProvider);
    final settings = ref.watch(settingsProvider).value ?? const AppSettings();
    final now = DateTime.now();
    final hijri = hijriFromGregorian(now, adjustDays: settings.hijriAdjustDays);
    final isMorning = isMorningHour(now.hour);
    return Scaffold(
      body: SafeArea(
        child: data.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Padding(
            padding: const EdgeInsets.all(16),
            child: LoadErrorCard(
              onRetry: () => ref.invalidate(_homeDataProvider),
            ),
          ),
          data: (d) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
            children: [
              // §37.5: greeting + Hijri (calculated) + Gregorian.
              Text(
                context.isEnglish ? greetingEn(now) : greetingAr(now),
                style: TextStyle(
                  fontSize: 28,
                  height: 1.35,
                  fontWeight: FontWeight.w600,
                  color: p.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                context.isEnglish
                    ? '${hijri.formatEn()} ${context.s.hijriCalculated} • '
                          '${gregorianFormatEn(now)} • '
                          '${numericDate(now, english: true)}'
                    : '${hijri.formatAr()} ${context.s.hijriCalculated} • '
                          '${gregorianFormatAr(now)} • '
                          '${numericDate(now, english: false)}',
                style: TextStyle(color: p.text2),
              ),
              const SizedBox(height: 16),
              if (!d.hasContent) const ContentWaitingCard(),
              // Ayah of the day, high in a calm gilt frame (T-41);
              // honest-empty until seed + content exist.
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: p.gilt),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.s.ayahOfDay,
                          style: TextStyle(color: p.muted, fontSize: 13),
                        ),
                        const SizedBox(height: 8),
                        if (d.ayahOfDayText != null) ...[
                          Text(
                            d.ayahOfDayText!,
                            style: const TextStyle(
                              fontFamily: 'KFGQPC Hafs Uthmanic Script',
                              fontSize: 24,
                              height: 1.9,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            context.isEnglish
                                ? '${d.ayahOfDaySurah ?? ''}, ayah ${d.ayahOfDayAyah ?? ''}'
                                : '${d.ayahOfDaySurah ?? ''}، آية ${arabicDigits(d.ayahOfDayAyah ?? 0)}',
                            style: TextStyle(color: p.muted, fontSize: 13),
                          ),
                        ] else
                          Text(
                            context.s.ayahOfDayEmpty,
                            style: TextStyle(color: p.text2),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              // Continue reading (§37.5).
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.s.lastPosition,
                        style: TextStyle(color: p.muted, fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        d.lastPage == null
                            ? context.s.noLastPosition
                            : context.isEnglish
                            ? '${d.lastSurahName ?? ''}, page ${d.lastPage}'
                            : '${d.lastSurahName ?? ''}، صفحة ${arabicDigits(d.lastPage!)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: d.hasContent
                            ? () => context.go(
                                '/mushaf/reader?page=${d.lastPage ?? 1}',
                              )
                            : null,
                        child: Text(context.s.continueReading),
                      ),
                    ],
                  ),
                ),
              ),
              // Wird: largest element (T-40), ring + read/target +
              // «أكمل القراءة» (T-09), calm beige well (owner colour).
              WellCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.s.wirdToday,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: p.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      d.wirdCompleted ? context.s.wirdDone : context.s.wirdCalm,
                      style: TextStyle(color: p.text2),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 20,
                      runSpacing: 12,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Semantics(
                          label: context.isEnglish
                              ? "Today's wird progress: ${d.wirdDone} of ${d.wirdTarget} ${d.wirdUnit == WirdUnit.pages ? 'pages' : 'ayahs'}"
                              : 'تقدم ورد اليوم: '
                                    '${d.wirdUnit == WirdUnit.pages ? pagesLabelAr(d.wirdDone) : ayahsCountLabelAr(d.wirdDone)} '
                                    'من ${d.wirdUnit == WirdUnit.pages ? pagesLabelAr(d.wirdTarget) : ayahsCountLabelAr(d.wirdTarget)}',
                          child: SizedBox(
                            width: 120,
                            height: 120,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                SizedBox(
                                  width: 120,
                                  height: 120,
                                  child: CircularProgressIndicator(
                                    value: d.wirdTarget == 0
                                        ? 0
                                        : (d.wirdDone / d.wirdTarget)
                                              .clamp(0, 1)
                                              .toDouble(),
                                    strokeWidth: 10,
                                    color: p.primary,
                                    backgroundColor: p.surface,
                                  ),
                                ),
                                Text(
                                  context.isEnglish
                                      ? '${d.wirdDone} / ${d.wirdTarget}'
                                      : '${arabicDigits(d.wirdDone)} / ${arabicDigits(d.wirdTarget)}',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w600,
                                    color: p.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.isEnglish
                                  ? 'Read today ${d.wirdDone} of a ${d.wirdTarget} ${d.wirdUnit == WirdUnit.pages ? 'page' : 'ayah'} target'
                                  : 'قرأت اليوم '
                                        '${d.wirdUnit == WirdUnit.pages ? pagesLabelAr(d.wirdDone) : ayahsCountLabelAr(d.wirdDone)} '
                                        'من هدف '
                                        '${d.wirdUnit == WirdUnit.pages ? pagesLabelAr(d.wirdTarget) : ayahsCountLabelAr(d.wirdTarget)}',
                              style: TextStyle(color: p.text2),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                FilledButton(
                                  onPressed: d.hasContent
                                      ? () => context.go(
                                          '/mushaf/reader?page=${d.lastPage ?? 1}',
                                        )
                                      : null,
                                  child: Text(context.s.continueReading),
                                ),
                                OutlinedButton(
                                  onPressed: () =>
                                      context.go('/more/wird-setup'),
                                  child: Text(context.s.wirdSetupLink),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: d.wirdTarget == 0
                          ? 0
                          : (d.wirdDone / d.wirdTarget).clamp(0, 1).toDouble(),
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(999),
                      color: p.primary,
                      backgroundColor: p.surface,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      context.s.wirdCountingNote,
                      style: TextStyle(color: p.muted, fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    // Small stats (T-40) with T-05 grammar; first
                    // use says so instead of fake zeros (T-36).
                    Text(
                      context.isEnglish
                          ? '${d.streak == 0 ? 'Start your first day today' : '${d.streak} consecutive ${d.streak == 1 ? 'day' : 'days'}'} • '
                                '${d.pagesThisWeek} pages this week • '
                                '${d.bookmarks} saved bookmarks'
                          : '${streakLabelAr(d.streak)} • '
                                '${pagesLabelAr(d.pagesThisWeek)} هذا الأسبوع • '
                                '${bookmarksLabelAr(d.bookmarks)} محفوظة',
                      style: TextStyle(color: p.text2, fontSize: 13),
                    ),
                  ],
                ),
              ),
              // Today's revision queue count (§37.5, T-26 basics).
              Card(
                child: ListTile(
                  leading: Icon(Icons.school_outlined, color: p.primary),
                  title: Text(context.s.revisionToday),
                  subtitle: Text(
                    d.revisionDue == 0
                        ? context.s.noRevisionToday
                        : context.isEnglish
                        ? '${d.revisionDue} due for review'
                        : '${targetsLabelAr(d.revisionDue)} مستحقة للمراجعة',
                  ),
                  trailing: Icon(forwardChevron(context)),
                  onTap: () => context.go('/more/memorization'),
                ),
              ),
              // Adhkar shortcut by time of day (§37.5/T-10).
              Card(
                child: ListTile(
                  leading: Icon(
                    isMorning
                        ? Icons.wb_sunny_outlined
                        : Icons.nightlight_outlined,
                    color: p.primary,
                  ),
                  title: Text(
                    isMorning
                        ? context.s.morningAdhkar
                        : context.s.eveningAdhkar,
                  ),
                  trailing: Icon(forwardChevron(context)),
                  onTap: () => context.go('/more/adhkar'),
                ),
              ),
              // Khatma summary if active (§37.5); setup lives on
              // the T-11/T-47 screen. Numbers derive from the plan
              // itself, always consistent (T-08).
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.s.khatmaPlan,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (d.khatmaRead != null) ...[
                        Text(
                          context.isEnglish
                              ? 'Completed ${d.khatmaRead} of ${d.khatmaTotal} pages, '
                                    '${d.khatmaTotal - d.khatmaRead!} remaining, at your pace, no pressure'
                              : 'أنجزت ${pagesLabelAr(d.khatmaRead!)} من '
                                    '${pagesLabelAr(d.khatmaTotal)}، وتبقّى '
                                    '${pagesLabelAr(d.khatmaTotal - d.khatmaRead!)} '
                                    'على وتيرتك الحالية، من غير ضغط',
                          style: TextStyle(color: p.text2),
                        ),
                        if (d.khatmaPaused)
                          Text(
                            context.s.khatmaPaused,
                            style: TextStyle(color: p.muted, fontSize: 13),
                          ),
                      ] else
                        Text(
                          context.tr(
                            'ابدأ خطة ختمة في ٣٠ أو ٦٠ أو ٩٠ يومًا أو خطة مخصصة، من شاشة إعداد الورد والختمة.',
                            'Start a 30, 60 or 90-day khatma plan, or a custom plan, from the wird & khatma setup screen.',
                          ),
                          style: TextStyle(color: p.text2),
                        ),
                      const SizedBox(height: 8),
                      OutlinedButton(
                        onPressed: () => context.go('/more/wird-setup'),
                        child: Text(context.s.wirdSetupLink),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
