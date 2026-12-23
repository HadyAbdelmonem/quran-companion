import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/database/providers.dart';
import 'features/reminders/notification_gateway.dart';
import 'features/reminders/reminder_engine.dart';
import 'rust_bridge/frb_generated.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await RustLib.init();
  final overrides = await openDatabases();
  final container = ProviderContainer(overrides: overrides);
  // Phase 6 (§45/NT-01): re-sync the reminder schedule on start so
  // a time-zone/DST change is picked up. Never requests permission
  // here — that happens only on first reminder creation (AD-04).
  // Failure must never block app start.
  try {
    final settings = await container.read(settingsProvider.future);
    final repo = container.read(contentRepositoryProvider);
    await ReminderService(
      db: container.read(appDatabaseProvider),
      gateway: LocalNotificationsGateway(english: settings.language == 'en'),
      readSetting: repo.setting,
      writeSetting: repo.setSetting,
      quietHours: () => (
        start: settings.quietStart,
        end: settings.quietEnd,
        action: settings.quietAction,
      ),
      english: settings.language == 'en',
    ).syncSchedule();
  } catch (_) {
    // Honest degradation: reminders re-sync on next settings change.
  }
  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const QuranCompanionApp(),
    ),
  );
}
