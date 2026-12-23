/// Storage management (spec §33 screen 19, ST-01): sizes by type
/// (audio downloads, recitation engine, recordings) with scoped
/// delete; built-in content is reported and never deleted here.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/providers.dart';
import '../../core/localization/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/design.dart';
import '../audio/audio_providers.dart';
import '../recitation/recitation_providers.dart';
import 'storage.dart';

final storageServiceProvider = FutureProvider<StorageService>((ref) async {
  final manager = await ref.watch(audioReadyProvider.future);
  return StorageService(
    db: ref.watch(appDatabaseProvider),
    audioDir: await ref.watch(audioStorageDirProvider.future),
    modelsDir: await ref.watch(modelsDirProvider.future),
    recordingsDir: await ref.watch(recordingsDirProvider.future),
    // Deleting downloads first stops in-flight transfers (Cycle 2).
    cancelDownloads: manager.cancelAllDownloads,
  );
});

final storageBreakdownProvider = FutureProvider<StorageBreakdown>((ref) async {
  ref.watch(dataRevisionProvider);
  final service = await ref.watch(storageServiceProvider.future);
  return service.breakdown();
});

String formatBytes(BuildContext context, int bytes) {
  String n(String v) => context.isEnglish ? v : arabicDigits(v);
  if (bytes < 1024) return '${n('$bytes')} ${context.tr('بايت', 'bytes')}';
  if (bytes < 1024 * 1024) {
    return '${n((bytes / 1024).toStringAsFixed(0))} '
        '${context.tr('كيلوبايت', 'KB')}';
  }
  if (bytes < 1024 * 1024 * 1024) {
    return '${n((bytes / (1024 * 1024)).toStringAsFixed(1))} '
        '${context.tr('ميجابايت', 'MB')}';
  }
  return '${n((bytes / (1024 * 1024 * 1024)).toStringAsFixed(2))} '
      '${context.tr('جيجابايت', 'GB')}';
}

class StorageScreen extends ConsumerWidget {
  const StorageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final breakdown = ref.watch(storageBreakdownProvider);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(backIcon(context)),
          tooltip: context.s.backToMore,
          onPressed: () => context.go('/more/settings'),
        ),
        title: Text(context.s.storageTitle),
      ),
      body: breakdown.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Padding(
          padding: const EdgeInsets.all(16),
          child: LoadErrorCard(
            onRetry: () => ref.invalidate(storageBreakdownProvider),
          ),
        ),
        data: (d) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          children: [
            Text(context.s.storageBody, style: TextStyle(color: p.text2)),
            const SizedBox(height: 16),
            _StorageRow(
              icon: Icons.headphones_outlined,
              title: context.tr('التنزيلات الصوتية', 'Audio downloads'),
              subtitle:
                  '${formatBytes(context, d.audioBytes)} • '
                  '${context.isEnglish ? '${d.audioFiles} files' : '${arabicDigits(d.audioFiles)} ملف'}',
              deleteLabel: context.tr('حذف التنزيلات', 'Delete downloads'),
              enabled: d.audioFiles > 0,
              onDelete: () async {
                final service = await ref.read(storageServiceProvider.future);
                await service.deleteAudioDownloads();
                ref.bumpData();
              },
            ),
            _StorageRow(
              icon: Icons.mic_none_outlined,
              title: context.tr('محرك التسميع', 'Recitation engine'),
              subtitle:
                  '${formatBytes(context, d.modelBytes)} • '
                  '${context.isEnglish ? '${d.modelFiles} files' : '${arabicDigits(d.modelFiles)} ملف'}',
              deleteLabel: context.s.modelDelete,
              enabled: d.modelFiles > 0,
              onDelete: () async {
                final service = await ref.read(storageServiceProvider.future);
                await service.deleteModel();
                ref.invalidate(recitationEngineProvider);
                ref.bumpData();
              },
            ),
            _StorageRow(
              icon: Icons.fiber_manual_record_outlined,
              title: context.tr('تسجيلات الجلسات', 'Session recordings'),
              subtitle:
                  '${formatBytes(context, d.recordingBytes)} • '
                  '${context.isEnglish ? '${d.recordingFiles} files' : '${arabicDigits(d.recordingFiles)} ملف'}',
              deleteLabel: context.tr('حذف التسجيلات', 'Delete recordings'),
              enabled: d.recordingFiles > 0,
              onDelete: () async {
                final service = await ref.read(storageServiceProvider.future);
                await service.deleteRecordings();
                ref.bumpData();
              },
            ),
            Card(
              child: ListTile(
                leading: Icon(Icons.menu_book_outlined, color: p.primary),
                title: Text(
                  context.tr('محتوى التطبيق المدمج', 'Built-in app content'),
                ),
                subtitle: Text(
                  d.contentAyahs == 0
                      ? context.s.contentWaitingTitle
                      : context.isEnglish
                      ? '${d.contentAyahs} ayahs • ${d.adhkarItems} adhkar items — stays on the device'
                      : '${arabicDigits(d.contentAyahs)} آية • ${arabicDigits(d.adhkarItems)} ذكر — يفضل على الجهاز',
                ),
              ),
            ),
            const SizedBox(height: 12),
            const OfflineNote(),
          ],
        ),
      ),
    );
  }
}

class _StorageRow extends StatelessWidget {
  const _StorageRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.deleteLabel,
    required this.enabled,
    required this.onDelete,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String deleteLabel;
  final bool enabled;
  final Future<void> Function() onDelete;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Card(
      child: ListTile(
        leading: Icon(icon, color: p.primary),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          tooltip: deleteLabel,
          onPressed: enabled
              ? () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: Text(deleteLabel),
                      content: SingleChildScrollView(
                        child: Text(
                          context.tr(
                            'هيتمسح نهائيًا من الجهاز. تقدر تنزّله تاني وقت ما تحب.',
                            'This will be deleted permanently from the device. You can download it again any time.',
                          ),
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext, false),
                          child: Text(context.s.cancel),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(dialogContext, true),
                          child: Text(context.s.delete),
                        ),
                      ],
                    ),
                  );
                  if (confirmed == true) await onDelete();
                }
              : null,
        ),
      ),
    );
  }
}
