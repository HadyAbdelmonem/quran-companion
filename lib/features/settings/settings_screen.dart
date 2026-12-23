/// Settings (DS-01 v3/v4, T-30..T-34, Phase 6): appearance,
/// Mushaf + interface font sizes with live preview, wird,
/// language (full EN LTR), Hijri ±2 with calculated preview,
/// vibration, reminders engine (opt-in, permission on first
/// creation AD-04) + quiet hours, retention + model delete,
/// storage management, privacy and full clear-all-data (PR-06).
/// Everything persists in Drift settings (ST-01).
library;

import 'package:flutter/services.dart'
    show Clipboard, ClipboardData, MissingPluginException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/providers.dart';
import '../../core/dates/hijri.dart';
import '../../core/localization/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/design.dart';
import '../reminders/reminders.dart';
import '../recitation/recitation_providers.dart';
import '../study_data/file_gateway.dart';
import '../study_data/study_export.dart';
import '../wird/wird_logic.dart';
import 'storage.dart';
import 'storage_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final settings = ref.watch(settingsProvider).value ?? const AppSettings();
    final themeIndex = switch (settings.themeMode) {
      ThemeMode.light => 0,
      ThemeMode.dark => 1,
      ThemeMode.system => 2,
    };
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(backIcon(context)),
          tooltip: context.s.backToMore,
          onPressed: () => context.go('/more'),
        ),
        title: Text(context.s.menuSettings),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [
          Text(context.s.settingsSubtitle, style: TextStyle(color: p.text2)),
          // Cycle 2: honest recovery notice after a corrupt database
          // was quarantined and a fresh one opened.
          if (settings.dbRecoveryNotice) ...[
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: Icon(Icons.warning_amber_outlined, color: p.error),
                title: Text(
                  context.tr('تم استرداد قاعدة البيانات', 'Database recovered'),
                ),
                subtitle: Text(
                  context.tr(
                    'لقينا ملف بيانات تالف، حفظناه جانبًا من غير حذف وبدأنا بقاعدة جديدة. بعض بياناتك المحلية ممكن تكون غير موجودة.',
                    'A damaged data file was found, kept aside without deletion, and a fresh database was started. Some local data may be missing.',
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: context.tr('إخفاء التنبيه', 'Dismiss notice'),
                  onPressed: () => ref
                      .read(settingsProvider.notifier)
                      .dismissDbRecoveryNotice(),
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          _SectionTitle(context.s.appearance),
          SegmentedTabs(
            labels: [
              context.s.themeLight,
              context.s.themeDark,
              context.s.themeSystem,
            ],
            selected: themeIndex,
            onSelected: (i) => ref
                .read(settingsProvider.notifier)
                .setThemeMode(
                  [ThemeMode.light, ThemeMode.dark, ThemeMode.system][i],
                ),
          ),
          _SectionTitle(context.s.mushafFontSize),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('أ', style: TextStyle(fontSize: 16)),
                      Expanded(
                        child: Slider(
                          value: settings.readerFontSize,
                          min: 20,
                          max: 44,
                          divisions: 12,
                          label: context.isEnglish
                              ? '${settings.readerFontSize.round()}'
                              : arabicDigits(settings.readerFontSize.round()),
                          onChanged: (v) => ref
                              .read(settingsProvider.notifier)
                              .setReaderFontSize(v),
                        ),
                      ),
                      const Text('أ', style: TextStyle(fontSize: 28)),
                    ],
                  ),
                  // T-33: live preview at the chosen size (neutral
                  // sample text, never Qur'an text typed here).
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      context.s.fontPreviewSample,
                      style: TextStyle(
                        fontSize: settings.readerFontSize,
                        height: 1.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          _SectionTitle(context.tr('حجم خط الواجهة', 'Interface font size')),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  const Text('A', style: TextStyle(fontSize: 13)),
                  Expanded(
                    child: Slider(
                      value: settings.uiTextScale,
                      min: 0.85,
                      max: 1.5,
                      divisions: 13,
                      label: '${(settings.uiTextScale * 100).round()}%',
                      onChanged: (v) =>
                          ref.read(settingsProvider.notifier).setUiTextScale(v),
                    ),
                  ),
                  const Text('A', style: TextStyle(fontSize: 22)),
                ],
              ),
            ),
          ),
          _SectionTitle(context.s.wirdSettings),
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
                settings.wirdUnit == WirdUnit.pages
                    ? context.tr('هدف الصفحات اليومي', 'Daily page target')
                    : context.tr('هدف الآيات اليومي', 'Daily ayah target'),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    tooltip: context.tr('إنقاص', 'Decrease'),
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
                    tooltip: context.tr('زيادة', 'Increase'),
                    onPressed: () => ref
                        .read(settingsProvider.notifier)
                        .setWird(target: settings.wirdTarget + 1),
                  ),
                ],
              ),
            ),
          ),
          _SectionTitle(context.s.languageTitle),
          SegmentedTabs(
            labels: [context.s.languageArabic, context.s.languageEnglish],
            selected: settings.language == 'en' ? 1 : 0,
            onSelected: (i) => ref
                .read(settingsProvider.notifier)
                .setLanguage(i == 0 ? 'ar' : 'en'),
          ),
          Text(
            context.s.languageNote,
            style: TextStyle(color: p.muted, fontSize: 12),
          ),
          _SectionTitle(context.s.hijriAdjustTitle),
          Card(
            child: Column(
              children: [
                ListTile(
                  title: Text(
                    context.isEnglish
                        ? 'Current adjustment: ${settings.hijriAdjustDays == 0 ? 'none' : '${settings.hijriAdjustDays.abs()} day${settings.hijriAdjustDays.abs() == 1 ? '' : 's'} ${settings.hijriAdjustDays > 0 ? 'forward' : 'back'}'}'
                        : 'الضبط الحالي: '
                              '${settings.hijriAdjustDays == 0 ? 'بدون ضبط' : '${arabicDigits(settings.hijriAdjustDays.abs())} ${settings.hijriAdjustDays > 0 ? 'يوم للأمام' : 'يوم للخلف'}'}',
                  ),
                  subtitle: Text(context.s.hijriAdjustNote),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        tooltip: context.tr('إنقاص يوم', 'One day back'),
                        onPressed: settings.hijriAdjustDays > -2
                            ? () => ref
                                  .read(settingsProvider.notifier)
                                  .setHijriAdjustDays(
                                    settings.hijriAdjustDays - 1,
                                  )
                            : null,
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        tooltip: context.tr('زيادة يوم', 'One day forward'),
                        onPressed: settings.hijriAdjustDays < 2
                            ? () => ref
                                  .read(settingsProvider.notifier)
                                  .setHijriAdjustDays(
                                    settings.hijriAdjustDays + 1,
                                  )
                            : null,
                      ),
                    ],
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.calendar_month_outlined),
                  title: Text(() {
                    final now = DateTime.now();
                    final hijri = hijriFromGregorian(
                      now,
                      adjustDays: settings.hijriAdjustDays,
                    );
                    return context.isEnglish
                        ? '${hijri.formatEn()} ${context.s.hijriCalculated} • ${numericDate(now, english: true)}'
                        : '${hijri.formatAr()} ${context.s.hijriCalculated} • ${numericDate(now, english: false)}';
                  }()),
                ),
                SwitchListTile(
                  title: Text(context.s.vibrationTitle),
                  subtitle: Text(context.s.vibrationNote),
                  value: settings.vibrationEnabled,
                  onChanged: (v) => ref
                      .read(settingsProvider.notifier)
                      .setVibrationEnabled(v),
                ),
                SwitchListTile(
                  title: Text(context.s.immersiveReaderTitle),
                  subtitle: Text(context.s.immersiveReaderNote),
                  value: settings.immersiveReader,
                  onChanged: (v) =>
                      ref.read(settingsProvider.notifier).setImmersiveReader(v),
                ),
              ],
            ),
          ),
          _SectionTitle(context.s.remindersTitle),
          const _RemindersSection(),
          _SectionTitle(context.s.recitationSettings),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: Text(context.s.keepRecordings),
                  subtitle: Text(context.s.keepRecordingsNote),
                  value: settings.keepRecordings,
                  onChanged: (v) async {
                    await ref
                        .read(settingsProvider.notifier)
                        .setKeepRecordings(v);
                    ref.read(recitationProvider.notifier).syncKeepRecordings(v);
                  },
                ),
                ListTile(
                  title: Text(context.s.modelDelete),
                  subtitle: Text(context.s.modelAwaitingDevice),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: context.s.modelDelete,
                    onPressed: () async {
                      final engine = await ref.read(
                        recitationEngineProvider.future,
                      );
                      await engine.removeModel();
                      ref.invalidate(recitationEngineProvider);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              context.tr(
                                'اتحذف محرك التسميع من الجهاز.',
                                'Recitation engine deleted from the device.',
                              ),
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          _SectionTitle(context.tr('بيانات الدراسة', 'Study data')),
          const _StudyDataSection(),
          _SectionTitle(context.s.privacyTitle),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(context.s.privacyBody),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: () => _confirmDelete(context, ref),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: p.error,
                      side: BorderSide(color: p.error),
                      minimumSize: const Size(48, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(context.s.deleteAllData),
                  ),
                ],
              ),
            ),
          ),
          _SectionTitle(context.s.storageTitle),
          Card(
            child: ListTile(
              leading: Icon(Icons.storage_outlined, color: p.primary),
              title: Text(context.s.storageTitle),
              subtitle: Text(context.s.storageBody),
              trailing: Icon(forwardChevron(context)),
              onTap: () => context.go('/more/storage'),
            ),
          ),
          const SizedBox(height: 12),
          const OfflineNote(),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final p = context.palette;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: Text(context.s.deleteAllConfirmTitle),
        // Scrollable content (Cycle 2): long confirm copy overflowed
        // the dialog at 200% text on 360dp.
        content: SingleChildScrollView(
          child: Text(context.s.deleteAllConfirmBody),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: p.error),
            child: Text(context.s.deleteAllData),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    // PR-06 full scope: user tables in both databases, download /
    // model / recording files, reminders and their notifications,
    // adhkar history/counters/favourites, settings reset.
    // Qur'an text and adhkar content stay.
    final engine = await ref.read(recitationEngineProvider.future);
    await ClearAllDataService(
      db: ref.read(appDatabaseProvider),
      recitationDb: ref.read(recitationDatabaseProvider),
      storage: await ref.read(storageServiceProvider.future),
      notifications: ref.read(notificationsGatewayProvider),
      removeModel: engine.removeModel,
    ).clearAll();
    ref.invalidate(recitationEngineProvider);
    await ref.read(settingsProvider.notifier).reload();
    ref.bumpData();
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.s.deleteAllDone)));
    }
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// Reminders engine UI (T-31/T-48, §45, AD-04): clock-time
/// reminders per type with weekday selection, no prayer-time
/// labels. Creation goes through [ReminderService], which asks
/// for notification permission only on the first creation ever.
/// Quiet-hours changes re-sync the schedule immediately.
class _RemindersSection extends ConsumerWidget {
  const _RemindersSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final settings = ref.watch(settingsProvider).value ?? const AppSettings();
    ref.watch(dataRevisionProvider);
    final remindersFuture = RemindersRepository(ref.read(appDatabaseProvider))
        .all();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.s.remindersNote,
              style: TextStyle(color: p.text2, fontSize: 13),
            ),
            const SizedBox(height: 12),
            FutureBuilder(
              future: remindersFuture,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return LoadErrorCard(onRetry: () => ref.bumpData());
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final reminders = snapshot.data!;
                if (reminders.isEmpty) {
                  return Text(
                    context.tr(
                      'لا تذكيرات بعد. أضف أول تذكير بساعة تختارها.',
                      'No reminders yet. Add your first at a time you choose.',
                    ),
                    style: TextStyle(color: p.muted),
                  );
                }
                return Column(
                  children: [
                    for (final reminder in reminders)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          reminderTypeLabel(
                            reminder.type,
                            english: context.isEnglish,
                          ),
                        ),
                        subtitle: Text(
                          context.isEnglish
                              ? '${reminder.timeLocal} • ${daysMaskLabel(reminder.daysMask, english: true)}'
                              : 'الساعة ${arabicDigits(reminder.timeLocal)} • ${daysMaskLabel(reminder.daysMask, english: false)}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Semantics(
                              label: context.tr(
                                'تفعيل التذكير',
                                'Enable reminder',
                              ),
                              child: Switch(
                                value: reminder.enabled,
                                onChanged: (v) async {
                                  await ref
                                      .read(reminderServiceProvider)
                                      .setEnabled(reminder.id, v);
                                  ref.bumpData();
                                },
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              tooltip: context.tr(
                                'حذف التذكير',
                                'Delete reminder',
                              ),
                              onPressed: () async {
                                await ref
                                    .read(reminderServiceProvider)
                                    .deleteReminder(reminder.id);
                                ref.bumpData();
                              },
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.add_alarm_outlined),
              label: Text(context.s.reminderAdd),
              onPressed: () => _addReminder(context, ref),
            ),
            const Divider(height: 32),
            Text(
              context.s.quietHoursTitle,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              context.s.quietHoursNote,
              style: TextStyle(color: p.text2, fontSize: 13),
            ),
            const SizedBox(height: 8),
            Text(
              settings.quietStart == null
                  ? context.tr(
                      'ساعات الهدوء غير مفعّلة.',
                      'Quiet hours are off.',
                    )
                  : context.isEnglish
                  ? 'From ${settings.quietStart} to ${settings.quietEnd ?? ''}'
                  : 'من ${arabicDigits(settings.quietStart!)} إلى '
                        '${arabicDigits(settings.quietEnd ?? '')}',
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  onPressed: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: const TimeOfDay(hour: 22, minute: 0),
                    );
                    if (time == null) return;
                    await ref
                        .read(settingsProvider.notifier)
                        .setQuietHours(start: _hhmm(time));
                    await ref.read(reminderServiceProvider).syncSchedule();
                  },
                  child: Text(context.tr('بداية الهدوء', 'Quiet from')),
                ),
                OutlinedButton(
                  onPressed: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: const TimeOfDay(hour: 6, minute: 0),
                    );
                    if (time == null) return;
                    await ref
                        .read(settingsProvider.notifier)
                        .setQuietHours(end: _hhmm(time));
                    await ref.read(reminderServiceProvider).syncSchedule();
                  },
                  child: Text(context.tr('نهاية الهدوء', 'Quiet until')),
                ),
                if (settings.quietStart != null)
                  TextButton(
                    onPressed: () async {
                      await ref
                          .read(settingsProvider.notifier)
                          .setQuietHours(clear: true);
                      await ref.read(reminderServiceProvider).syncSchedule();
                    },
                    child: Text(context.s.quietClear),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            SegmentedTabs(
              labels: [context.s.quietSkip, context.s.quietDefer],
              selected: settings.quietAction == 'defer' ? 1 : 0,
              onSelected: (i) async {
                await ref
                    .read(settingsProvider.notifier)
                    .setQuietHours(action: i == 0 ? 'skip' : 'defer');
                await ref.read(reminderServiceProvider).syncSchedule();
              },
            ),
          ],
        ),
      ),
    );
  }

  String _hhmm(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}';

  Future<void> _addReminder(BuildContext context, WidgetRef ref) async {
    var type = 'wird_daily';
    var daysMask = 127; // every day by default (D-15)
    final chosen = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(context.s.reminderAdd),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final entry in reminderTypes.entries)
                  RadioListTile<String>(
                    value: entry.key,
                    // ignore: deprecated_member_use
                    groupValue: type,
                    title: Text(
                      reminderTypeLabel(entry.key, english: context.isEnglish),
                    ),
                    // ignore: deprecated_member_use
                    onChanged: (v) => setDialogState(() => type = v ?? type),
                  ),
                const SizedBox(height: 8),
                Text(
                  context.tr('أيام التذكير', 'Reminder days'),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (var bit = 0; bit < 7; bit++)
                      FilterChip(
                        label: Text(
                          context.isEnglish
                              ? weekdayNamesEn[bit]
                              : weekdayNamesAr[bit],
                        ),
                        selected: daysMask & (1 << bit) != 0,
                        onSelected: (selected) => setDialogState(() {
                          daysMask = selected
                              ? daysMask | (1 << bit)
                              : daysMask & ~(1 << bit);
                        }),
                      ),
                  ],
                ),
                if (daysMask == 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      context.tr(
                        'اختر يومًا واحدًا على الأقل.',
                        'Choose at least one day.',
                      ),
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(context.s.cancel),
            ),
            FilledButton(
              onPressed: daysMask == 0
                  ? null
                  : () => Navigator.pop(dialogContext, true),
              child: Text(context.tr('اختيار الساعة', 'Choose the time')),
            ),
          ],
        ),
      ),
    );
    if (chosen != true || !context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 7, minute: 0),
    );
    if (time == null) return;
    // AD-04: the service requests notification permission only
    // when this is the first reminder ever created.
    final granted = await ref
        .read(reminderServiceProvider)
        .createReminder(type: type, timeLocal: _hhmm(time), daysMask: daysMask);
    ref.bumpData();
    if (granted == false && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.tr(
              'التذكير اتحفظ، لكن إذن الإشعارات غير مفعّل؛ فعّله من إعدادات الهاتف لو حبيت يوصلك.',
              'Reminder saved, but notification permission is off; enable it in phone settings if you want it delivered.',
            ),
          ),
        ),
      );
    }
  }
}

/// Study-data export/import (Phase 9, EX-01, D-09): versioned JSON
/// of study data only (§26.2 scope — no recordings, downloads or
/// models). Android uses the system file picker; where no native
/// picker exists the same JSON moves through the clipboard, and
/// the UI says so. Import always validates first, then asks
/// merge vs replace; a bad file changes nothing.
class _StudyDataSection extends ConsumerWidget {
  const _StudyDataSection();

  StudyFileGateway get _files => const MethodChannelStudyFileGateway();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.tr(
                'صدّر علاماتك وتقدمك وحفظك وأذكارك وتذكيراتك وإعداداتك في ملف واحد، واستورده على جهاز آخر. التسجيلات والتنزيلات ونموذج التسميع لا تدخل الملف أبدًا.',
                'Export your bookmarks, progress, memorization, adhkar, reminders and settings to one file, and import it on another device. Recordings, downloads and the recitation model never enter the file.',
              ),
              style: TextStyle(color: p.text2, fontSize: 13),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  icon: const Icon(Icons.upload_file_outlined),
                  label: Text(context.tr('تصدير البيانات', 'Export data')),
                  onPressed: () => _export(context, ref),
                ),
                OutlinedButton.icon(
                  icon: const Icon(Icons.download_outlined),
                  label: Text(context.tr('استيراد البيانات', 'Import data')),
                  onPressed: () => _import(context, ref),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final json = await StudyDataService(ref.read(appDatabaseProvider))
        .exportJson();
    final stamp = DateTime.now();
    final name =
        'quran-companion-study-'
        '${stamp.year}${stamp.month.toString().padLeft(2, '0')}'
        '${stamp.day.toString().padLeft(2, '0')}.json';
    try {
      final saved = await _files.saveTextFile(name, json);
      if (saved && context.mounted) {
        _snack(
          context,
          context.tr('اتحفظ ملف بيانات الدراسة.', 'Study data file saved.'),
        );
      }
    } on MissingPluginException {
      await Clipboard.setData(ClipboardData(text: json));
      if (context.mounted) {
        _snack(
          context,
          context.tr(
            'لا يوجد منتقي ملفات هنا؛ اتنسخت البيانات للحافظة، الصقها في ملف واحفظه.',
            'No file picker here; the data was copied to the clipboard — paste it into a file and keep it.',
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        _snack(
          context,
          context.tr(
            'ما قدرناش نحفظ الملف. جرّب تاني.',
            'Could not save the file. Please try again.',
          ),
        );
      }
    }
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    String? text;
    try {
      text = await _files.openTextFile();
      if (text == null) return; // user cancelled the picker
    } on MissingPluginException {
      if (!context.mounted) return;
      text = await _pasteDialog(context);
      if (text == null || text.trim().isEmpty) return;
    } catch (_) {
      if (context.mounted) {
        _snack(
          context,
          context.tr(
            'ما قدرناش نقرأ الملف. جرّب تاني.',
            'Could not read the file. Please try again.',
          ),
        );
      }
      return;
    }
    if (!context.mounted) return;
    // Validate before asking anything: a bad file is refused with
    // nothing changed, and the user is told plainly.
    try {
      parseAndValidateStudyExport(text);
    } on StudyExportException {
      _snack(
        context,
        context.tr(
          'الملف ده مش ملف بيانات دراسة سليم من رفيق القرآن، وما اتغيّرش أي حاجة.',
          'This is not a valid Quran Companion study-data file; nothing was changed.',
        ),
      );
      return;
    }
    final mode = await showDialog<StudyImportMode>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: Text(context.tr('استيراد البيانات', 'Import data')),
        content: SingleChildScrollView(
          child: Text(
            context.tr(
              'الدمج يضيف بيانات الملف فوق بياناتك الحالية من غير ما يمسح حاجة. الاستبدال يمسح بيانات الدراسة الحالية الأول وبعدين يحط بيانات الملف. في الحالتين التسجيلات والتنزيلات والنموذج ما بيتأثروش.',
              'Merge adds the file data on top of your current data without deleting anything. Replace first clears current study data, then applies the file. Either way, recordings, downloads and the model are untouched.',
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(context.s.cancel),
          ),
          OutlinedButton(
            onPressed: () =>
                Navigator.pop(dialogContext, StudyImportMode.replace),
            child: Text(context.tr('استبدال', 'Replace')),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, StudyImportMode.merge),
            child: Text(context.tr('دمج', 'Merge')),
          ),
        ],
      ),
    );
    if (mode == null || !context.mounted) return;
    try {
      final summary = await StudyDataService(ref.read(appDatabaseProvider))
          .importJson(text, mode: mode);
      await ref.read(settingsProvider.notifier).reload();
      await ref.read(reminderServiceProvider).syncSchedule();
      ref.bumpData();
      if (context.mounted) {
        _snack(
          context,
          context.isEnglish
              ? 'Imported ${summary.total} study records.'
              : 'اتستورد ${arabicDigits(summary.total)} سجل دراسة.',
        );
      }
    } on StudyExportException {
      if (context.mounted) {
        _snack(
          context,
          context.tr(
            'الاستيراد اترفض، وما اتغيّرش أي حاجة.',
            'Import refused; nothing was changed.',
          ),
        );
      }
    }
  }

  Future<String?> _pasteDialog(BuildContext context) {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: Text(context.tr('لصق بيانات الدراسة', 'Paste study data')),
        content: SingleChildScrollView(
          child: TextField(
            controller: controller,
            maxLines: 6,
            decoration: InputDecoration(
              hintText: context.tr(
                'الصق محتوى ملف التصدير هنا',
                'Paste the export file contents here',
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(context.s.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: Text(context.tr('استيراد', 'Import')),
          ),
        ],
      ),
    );
  }

  void _snack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
