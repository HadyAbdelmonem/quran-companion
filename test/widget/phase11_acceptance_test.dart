/// Phase 11 acceptance audit: close evidence gaps found walking
/// §28/§46 one by one. RD-05 names BOTH interfaces but was only
/// exercised in Arabic; UI-02 says ALL controls but the guideline
/// checks ran on a few screens only. Synthetic content only —
/// no Qur'an/hadith/adhkar text (§27).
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

import '../fixtures/synthetic_content.dart';

class _FakeGateway implements NotificationsGateway {
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<void> scheduleWeekly(List<ReminderOccurrence> occurrences) async {}
  @override
  Future<void> cancelAll() async {}
}

Future<void> pumpApp(
  WidgetTester tester, {
  bool english = false,
  bool withSyntheticContent = false,
}) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump();
  final db = AppDatabase(NativeDatabase.memory());
  final recitation = RecitationDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  addTearDown(recitation.close);
  if (withSyntheticContent) await insertSyntheticContent(db);
  final repo = ContentRepository(db);
  await repo.setSetting('onboarding_seen', 'true');
  if (english) await repo.setSetting('language', 'en');
  final storageDir = Directory.systemTemp.createTempSync('qc_p11');
  addTearDown(() => storageDir.deleteSync(recursive: true));
  appRouter.go('/');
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

Future<void> go(WidgetTester tester, String route) async {
  appRouter.go(route);
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  const routes = [
    '/',
    '/mushaf',
    '/mushaf/reader?page=1',
    '/mushaf/search',
    '/mushaf/bookmarks',
    '/recitation',
    '/audio',
    '/audio/player',
    '/more',
    '/more/adhkar',
    '/more/memorization',
    '/more/wird-setup',
    '/more/settings',
    '/more/storage',
    '/more/about',
  ];

  testWidgets('[RD-05] English LTR: left-to-right drag page 1 -> page 2', (
    tester,
  ) async {
    await pumpApp(tester, english: true, withSyntheticContent: true);
    await go(tester, '/mushaf/reader?page=1');
    expect(
      Directionality.of(tester.element(find.byType(Scaffold).first)),
      TextDirection.ltr,
    );
    // The current page is shown on the page's footer pill. It used to be
    // repeated in the app bar title, where it could not fit beside the
    // five reader actions and drew under them on a 390dp phone.
    expect(find.text('Page 1'), findsWidgets);
    await tester.drag(find.byType(PageView), const Offset(560, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Page 2'), findsWidgets);
  });

  for (final english in [false, true]) {
    testWidgets('[UI-02] every route meets tap-target + label guidelines '
        '(english=$english)', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(tester, english: english, withSyntheticContent: true);
      for (final route in routes) {
        await go(tester, route);
        expect(tester.takeException(), isNull, reason: route);
        await expectLater(
          tester,
          meetsGuideline(androidTapTargetGuideline),
          reason: '$route english=$english',
        );
        await expectLater(
          tester,
          meetsGuideline(labeledTapTargetGuideline),
          reason: '$route english=$english',
        );
      }
      handle.dispose();
    });
  }
}
