/// Phase 9 widget tests: study-data export/import section in
/// Settings (EX-01) in English LTR and Arabic RTL at 200% text,
/// DS-01 card layout, no overflow.
library;

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_companion/app/app.dart';
import 'package:quran_companion/app/router.dart';
import 'package:quran_companion/core/database/app_database.dart';
import 'package:quran_companion/core/database/providers.dart';
import 'package:quran_companion/core/database/recitation_database.dart';
import 'package:quran_companion/features/content/content_repository.dart';
import 'package:quran_companion/features/reminders/reminder_engine.dart';
import 'package:quran_companion/features/settings/storage.dart';
import 'package:quran_companion/features/settings/storage_screen.dart';

class _FakeGateway implements NotificationsGateway {
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<void> scheduleWeekly(List<ReminderOccurrence> occurrences) async {}
  @override
  Future<void> cancelAll() async {}
}

Future<void> pumpSettings(WidgetTester tester, {required bool english}) async {
  final db = AppDatabase(NativeDatabase.memory());
  final recitation = RecitationDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  addTearDown(recitation.close);
  final repo = ContentRepository(db);
  await repo.setSetting('onboarding_seen', 'true');
  if (english) await repo.setSetting('language', 'en');
  final storageDir = Directory.systemTemp.createTempSync('qc_p9');
  addTearDown(() => storageDir.deleteSync(recursive: true));
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  appRouter.go('/more/settings');
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        recitationDatabaseProvider.overrideWithValue(recitation),
        notificationsGatewayProvider.overrideWithValue(_FakeGateway()),
        storageServiceProvider.overrideWith(
          (ref) async => StorageService(
            db: db,
            audioDir: Directory('${storageDir.path}/audio'),
            modelsDir: Directory('${storageDir.path}/models'),
            recordingsDir: Directory('${storageDir.path}/recordings'),
          ),
        ),
      ],
      child: const QuranCompanionApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('[EX-01] study data section, English LTR 200%', (tester) async {
    await pumpSettings(tester, english: true);
    final export = find.text('Export data');
    await tester.scrollUntilVisible(export, 300);
    await tester.pumpAndSettle();
    expect(export, findsOneWidget);
    expect(find.text('Import data'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('[EX-01] study data section, Arabic RTL 200%', (tester) async {
    await pumpSettings(tester, english: false);
    final export = find.text('تصدير البيانات');
    await tester.scrollUntilVisible(export, 300);
    await tester.pumpAndSettle();
    expect(export, findsOneWidget);
    expect(find.text('استيراد البيانات'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
