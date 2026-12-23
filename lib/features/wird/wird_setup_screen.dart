/// «إعداد الورد والختمة» (DS-01 T-11/T-47 + Phase 5 §37.2/§37.3):
/// wird target in pages or ayahs, streak-day definition, khatma
/// 30/60/90/custom (days, pages/day, or target date) from a start
/// page, out-of-order counting setting, expected page /
/// ahead-behind (neutral wording) / projected finish, pause/resume
/// and completed-plan history. Plan numbers derive from reading
/// history so remaining, rate and days left always agree (T-08).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/providers.dart';
import '../../core/localization/strings.dart';
import '../../core/localization/arabic_numbers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/design.dart';
import 'wird_logic.dart';

final _khatmaProvider = FutureProvider((ref) async {
  ref.watch(dataRevisionProvider);
  final wird = ref.read(wirdRepositoryProvider);
  final today = localDateKey(DateTime.now());
  final plan = await wird.activeKhatma();
  final history = await wird.khatmaHistory();
  if (plan == null) return (plan: null, math: null, history: history);
  final math = await wird.khatmaMath(today);
  return (plan: plan, math: math, history: history);
});

class WirdSetupScreen extends ConsumerStatefulWidget {
  const WirdSetupScreen({super.key});

  @override
  ConsumerState<WirdSetupScreen> createState() => _WirdSetupScreenState();
}

class _WirdSetupScreenState extends ConsumerState<WirdSetupScreen> {
  final _customDays = TextEditingController();
  final _customPagesPerDay = TextEditingController();
  final _startPage = TextEditingController(text: '1');

  @override
  void dispose() {
    _customDays.dispose();
    _customPagesPerDay.dispose();
    _startPage.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final settings = ref.watch(settingsProvider).value ?? const AppSettings();
    final khatma = ref.watch(_khatmaProvider);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(backIcon(context)),
          tooltip: context.s.backToMore,
          onPressed: () => context.go('/more'),
        ),
        title: Text(context.s.wirdSetupTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          Text(
            context.s.wirdSettings,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          SegmentedTabs(
            labels: [context.s.wirdUnitPages, context.s.wirdUnitAyahs],
            selected: settings.wirdUnit == WirdUnit.pages ? 0 : 1,
            onSelected: (i) => ref
                .read(settingsProvider.notifier)
                .setWird(unit: i == 0 ? WirdUnit.pages : WirdUnit.ayahs),
          ),
          Card(
            child: ListTile(
              title: Text(
                context.isEnglish
                    ? (settings.wirdUnit == WirdUnit.pages
                          ? 'Daily page target: ${settings.wirdTarget} pages'
                          : 'Daily ayah target: ${settings.wirdTarget} ayahs')
                    : (settings.wirdUnit == WirdUnit.pages
                          ? 'هدف الصفحات اليومي: ${pagesLabelAr(settings.wirdTarget)}'
                          : 'هدف الآيات اليومي: ${ayahsCountLabelAr(settings.wirdTarget)}'),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    tooltip: context.tr('إنقاص الهدف', 'Decrease target'),
                    onPressed: settings.wirdTarget > 1
                        ? () => ref
                              .read(settingsProvider.notifier)
                              .setWird(target: settings.wirdTarget - 1)
                        : null,
                  ),
                  Text(
                    context.isEnglish
                        ? '${settings.wirdTarget}'
                        : arabicDigits(settings.wirdTarget),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    tooltip: context.tr('زيادة الهدف', 'Increase target'),
                    onPressed: () => ref
                        .read(settingsProvider.notifier)
                        .setWird(target: settings.wirdTarget + 1),
                  ),
                ],
              ),
            ),
          ),
          Text(
            context.s.wirdCountingNote,
            style: TextStyle(color: p.muted, fontSize: 12),
          ),
          const SizedBox(height: 16),
          Text(
            context.s.streakSettingTitle,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          SegmentedTabs(
            labels: [context.s.streakSettingWird, context.s.streakSettingAny],
            selected: settings.streakAnyReading ? 1 : 0,
            onSelected: (i) async {
              await ref
                  .read(settingsProvider.notifier)
                  .setStreakAnyReading(i == 1);
              ref.bumpData();
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(context.s.khatmaOutOfOrderTitle),
            subtitle: Text(
              context.s.khatmaOutOfOrderNote,
              style: TextStyle(color: p.muted, fontSize: 12),
            ),
            value: settings.khatmaCountOutOfOrder,
            onChanged: (v) async {
              await ref
                  .read(settingsProvider.notifier)
                  .setKhatmaCountOutOfOrder(v);
              ref.bumpData();
            },
          ),
          const SizedBox(height: 20),
          Text(
            context.s.khatmaPlan,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          khatma.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) =>
                LoadErrorCard(onRetry: () => ref.invalidate(_khatmaProvider)),
            data: (data) {
              if (data.plan == null) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.isEnglish
                              ? 'A plan over 604 pages, at a pace you choose, no pressure. You can pause it any time.'
                              : 'خطة على أساس ${pagesLabelAr(604)}، بوتيرة '
                                    'تختارها ومن غير ضغط. تقدر توقفها مؤقتًا في أي وقت.',
                          style: TextStyle(color: p.text2),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final (days, label) in [
                              (30, context.s.khatmaDays30),
                              (60, context.s.khatmaDays60),
                              (90, context.s.khatmaDays90),
                            ])
                              OutlinedButton(
                                onPressed: () => _start(days),
                                child: Text(label),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          context.s.khatmaCustom,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: p.primary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            SizedBox(
                              width: 140,
                              child: TextField(
                                controller: _startPage,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: context.s.khatmaStartPage,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 160,
                              child: TextField(
                                controller: _customPagesPerDay,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: context.s.khatmaPagesPerDay,
                                ),
                              ),
                            ),
                            OutlinedButton.icon(
                              icon: const Icon(Icons.event_outlined),
                              label: Text(context.s.khatmaTargetDate),
                              onPressed: _startByTargetDate,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            SizedBox(
                              width: 160,
                              child: TextField(
                                controller: _customDays,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: context.s.khatmaCustomDays,
                                  hintText: context.tr(
                                    'مثال: ٤٥',
                                    'Example: 45',
                                  ),
                                ),
                              ),
                            ),
                            FilledButton(
                              onPressed: () {
                                final days = parseArabicNumber(
                                  _customDays.text,
                                );
                                if (days == null || days < 1) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        context.tr(
                                          'اكتب عدد أيام صحيحًا أكبر من صفر',
                                          'Enter a whole number of days above zero',
                                        ),
                                      ),
                                    ),
                                  );
                                  return;
                                }
                                _start(days);
                              },
                              child: Text(context.s.khatmaStartCustom),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }
              final plan = data.plan!;
              final math = data.math;
              final paused = plan.status == 'paused';
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (math != null)
                        Text(
                          context.isEnglish
                              ? 'Completed ${math.readPages} of ${math.totalPages} pages, '
                                    '${math.remainingPages} remaining. Your pace is about '
                                    '${math.pagesPerDay.ceil()} pages a day, so about '
                                    '${math.daysRemaining} days remain at this pace.\n'
                                    'Expected by today: up to page ${math.expectedPageToday}; '
                                    '${math.dueTodayPages == 0 ? 'you are on plan or ahead, at your pace.' : '${math.dueTodayPages} pages remain for today\'s wird.'} '
                                    'Projected finish at this pace: '
                                    '${math.projectedFinishKey(localDateKey(DateTime.now())).split('-').reversed.join('/')}'
                              : 'أنجزت ${pagesLabelAr(math.readPages)} من '
                                    '${pagesLabelAr(math.totalPages)}، وتبقّى '
                                    '${pagesLabelAr(math.remainingPages)}. '
                                    'معدلك ${pagesLabelAr(math.pagesPerDay.ceil())} '
                                    'في اليوم تقريبًا، يعني حوالي '
                                    '${daysLabelAr(math.daysRemaining)} متبقية '
                                    'على نفس الوتيرة.\n'
                                    'المتوقع اليوم حتى صفحة '
                                    '${arabicDigits(math.expectedPageToday)}؛ '
                                    '${math.dueTodayPages == 0 ? 'أنت على الخطة أو متقدم عنها، على وتيرتك.' : 'تبقّى ${pagesLabelAr(math.dueTodayPages)} لورد اليوم.'} '
                                    'الإنهاء المتوقع على نفس الوتيرة: '
                                    '${math.projectedFinishKey(localDateKey(DateTime.now())).split('-').reversed.map(arabicDigits).join('/')}',
                          style: TextStyle(color: p.text2),
                        ),
                      if (paused)
                        Text(
                          context.s.khatmaPaused,
                          style: TextStyle(color: p.muted, fontSize: 13),
                        ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () async {
                          final wird = ref.read(wirdRepositoryProvider);
                          final today = localDateKey(DateTime.now());
                          if (paused) {
                            await wird.resumeKhatma(plan, today);
                          } else {
                            await wird.pauseKhatma(plan.id, today);
                          }
                          ref.bumpData();
                        },
                        child: Text(
                          paused
                              ? context.s.khatmaResume
                              : context.s.khatmaPause,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          if (khatma.value?.history.isNotEmpty ?? false) ...[
            const SizedBox(height: 20),
            Text(
              context.s.khatmaHistoryTitle,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            for (final done in khatma.value!.history)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.emoji_events_outlined),
                  title: Text(
                    context.isEnglish
                        ? 'Khatma from page ${done.startPage}'
                        : 'ختمة من صفحة ${arabicDigits(done.startPage)}',
                  ),
                  subtitle: Text(
                    context.isEnglish
                        ? 'Started ${done.startedOn.split('-').reversed.join('/')}'
                              '${done.completedOn == null ? '' : ', completed ${done.completedOn!.split('-').reversed.join('/')}'}'
                        : 'بدأت ${done.startedOn.split('-').reversed.map(arabicDigits).join('/')}'
                              '${done.completedOn == null ? '' : ' واكتملت ${done.completedOn!.split('-').reversed.map(arabicDigits).join('/')}'}',
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  int get _startPageValue {
    final page = parseArabicNumber(_startPage.text) ?? 1;
    return page.clamp(1, 604);
  }

  Future<void> _startByTargetDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 30)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 3650)),
    );
    if (picked == null) return;
    await ref
        .read(wirdRepositoryProvider)
        .startKhatma(
          todayKey: localDateKey(now),
          startPage: _startPageValue,
          targetDateKey: localDateKey(picked),
        );
    ref.bumpData();
  }

  Future<void> _start(int days) async {
    final ppd = parseArabicNumber(_customPagesPerDay.text);
    await ref
        .read(wirdRepositoryProvider)
        .startKhatma(
          todayKey: localDateKey(DateTime.now()),
          startPage: _startPageValue,
          targetDays: ppd == null ? days : null,
          pagesPerDay: ppd?.toDouble(),
        );
    ref.bumpData();
  }
}
