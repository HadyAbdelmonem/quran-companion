/// Cycle 1 accessibility sweep: the screens not covered at 200%
/// text / 360dp in Phase 6 (reader, search, bookmarks, recitation,
/// audio, player, memorization, wird-setup, about, onboarding),
/// both languages, plus tap-target guidelines on audio/memorization.
/// DS-02 (TalkBack/VoiceOver on device) stays PENDING_HUMAN.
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
  bool onboardingSeen = true,
}) async {
  final db = AppDatabase(NativeDatabase.memory());
  final recitation = RecitationDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  addTearDown(recitation.close);
  await insertSyntheticContent(db);
  final repo = ContentRepository(db);
  if (onboardingSeen) await repo.setSetting('onboarding_seen', 'true');
  if (english) await repo.setSetting('language', 'en');
  final storageDir = Directory.systemTemp.createTempSync('qc_cycle1_widget');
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
  const remainingRoutes = [
    '/mushaf/reader?page=1',
    '/mushaf/search',
    '/mushaf/bookmarks',
    '/recitation',
    '/audio',
    '/audio/player',
    '/more/memorization',
    '/more/wird-setup',
    '/more/about',
  ];

  testWidgets('[UI-01/UI-02] remaining screens 200% at 360dp, both languages', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(
      () => tester.platformDispatcher.clearTextScaleFactorTestValue(),
    );
    for (final english in [false, true]) {
      await pumpApp(tester, english: english);
      for (final route in remainingRoutes) {
        await go(tester, route);
        expect(
          tester.takeException(),
          isNull,
          reason: '$route english=$english at 200%',
        );
        final scrollable = find.byType(Scrollable);
        if (scrollable.evaluate().isNotEmpty) {
          await tester.drag(scrollable.first, const Offset(0, -600));
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: '$route scrolled english=$english at 200%',
          );
        }
      }
    }
  });

  testWidgets('[UI-02] onboarding 200% at 360dp, both languages', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(
      () => tester.platformDispatcher.clearTextScaleFactorTestValue(),
    );
    for (final english in [false, true]) {
      await pumpApp(tester, english: english, onboardingSeen: false);
      expect(
        tester.takeException(),
        isNull,
        reason: 'onboarding english=$english at 200%',
      );
    }
  });

  testWidgets('[UI-02] tap targets + labels on audio and memorization', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester);
    for (final route in ['/audio', '/more/memorization']) {
      await go(tester, route);
      await expectLater(
        tester,
        meetsGuideline(androidTapTargetGuideline),
        reason: route,
      );
      await expectLater(
        tester,
        meetsGuideline(labeledTapTargetGuideline),
        reason: route,
      );
    }
    handle.dispose();
  });

  testWidgets('[Cycle1] reader deep link with invalid page clamps safely', (
    tester,
  ) async {
    await pumpApp(tester);
    for (final route in [
      '/mushaf/reader?page=0',
      '/mushaf/reader?page=-5',
      '/mushaf/reader?page=9999',
      '/mushaf/reader?page=abc',
    ]) {
      await go(tester, route);
      expect(tester.takeException(), isNull, reason: route);
    }
  });
}
