/// Phase 6 widget tests: UI-01 every §33 screen in RTL Arabic and
/// LTR English, 200% text scale at 360dp without overflow, UI-02
/// tap-target/label guidelines on key screens, adhkar counter
/// reset confirm+undo (AD-01), onboarding language choice.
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

Future<AppDatabase> pumpApp(
  WidgetTester tester, {
  bool english = false,
  bool onboardingSeen = true,
  bool withSyntheticContent = false,
}) async {
  final db = AppDatabase(NativeDatabase.memory());
  final recitation = RecitationDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  addTearDown(recitation.close);
  if (withSyntheticContent) await insertSyntheticContent(db);
  final repo = ContentRepository(db);
  if (onboardingSeen) await repo.setSetting('onboarding_seen', 'true');
  if (english) await repo.setSetting('language', 'en');
  final storageDir = Directory.systemTemp.createTempSync('qc_widget');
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
  return db;
}

Future<void> go(WidgetTester tester, String route) async {
  appRouter.go(route);
  // Bounded pumps: some screens keep a loading indicator while a
  // platform channel is absent in tests; layout is what we assert.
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

  testWidgets('[UI-01] every screen renders RTL Arabic, no overflow', (
    tester,
  ) async {
    await pumpApp(tester, withSyntheticContent: true);
    for (final route in routes) {
      await go(tester, route);
      expect(tester.takeException(), isNull, reason: route);
      final direction = Directionality.of(
        tester.element(find.byType(Scaffold).first),
      );
      expect(direction, TextDirection.rtl, reason: route);
    }
  });

  testWidgets('[UI-01] every screen renders LTR English, no overflow', (
    tester,
  ) async {
    await pumpApp(tester, english: true, withSyntheticContent: true);
    for (final route in routes) {
      await go(tester, route);
      expect(tester.takeException(), isNull, reason: route);
      final direction = Directionality.of(
        tester.element(find.byType(Scaffold).first),
      );
      expect(direction, TextDirection.ltr, reason: route);
    }
    // English is real translation, not just direction.
    await go(tester, '/more/settings');
    expect(find.text('Settings'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('Reminders'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Reminders'), findsWidgets);
    await go(tester, '/more/adhkar');
    expect(find.text('Morning adhkar'), findsWidgets);
    expect(
      find.textContaining('waiting for the licensed source'),
      findsWidgets,
    );
    await go(tester, '/');
    expect(
      find.textContaining('Good morning').evaluate().isNotEmpty ||
          find.textContaining('Good evening').evaluate().isNotEmpty,
      isTrue,
    );
    expect(find.textContaining('Hijri (calculated)'), findsOneWidget);
  });

  testWidgets('[UI-01/UI-02] 200% text at 360dp, key screens both languages', (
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
      for (final route in [
        '/',
        '/more',
        '/more/adhkar',
        '/more/settings',
        '/more/storage',
        '/mushaf',
      ]) {
        await go(tester, route);
        expect(
          tester.takeException(),
          isNull,
          reason: '$route english=$english at 200%',
        );
        // Scroll through so below-fold content also lays out.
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

  testWidgets('[UI-02] tap targets and labels on adhkar + settings', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester);
    await go(tester, '/more/adhkar');
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    // Counter screen: big counter, reset/prev/next, favourite.
    await tester.tap(find.text('أذكار الصباح'));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await go(tester, '/more/settings');
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('[AD-01] counter taps, reset confirm and undo', (tester) async {
    await pumpApp(tester);
    await go(tester, '/more/adhkar');
    await tester.tap(find.text('أذكار الصباح'));
    await tester.pumpAndSettle();
    // Placeholder target is labelled design-only; count 3 taps.
    final counter = find.bySemanticsLabel(RegExp(r'عدّ:'));
    expect(counter, findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tester.tap(counter);
      await tester.pumpAndSettle();
    }
    expect(find.bySemanticsLabel(RegExp(r'٣ من')), findsOneWidget);
    // Reset asks first (progress would be lost), then undo restores.
    await tester.scrollUntilVisible(
      find.text('تصفير'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('تصفير'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تصفير'));
    await tester.pumpAndSettle();
    expect(find.text('تصفير العداد'), findsWidgets);
    await tester.tap(find.widgetWithText(FilledButton, 'تصفير العداد'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp(r'٠ من')), findsOneWidget);
    await tester.tap(find.text('تراجع'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp(r'٣ من')), findsOneWidget);
  });

  testWidgets('[T-35/UI-01] onboarding language choice flips to English', (
    tester,
  ) async {
    await pumpApp(tester, onboardingSeen: false);
    expect(find.text('أهلًا بك في رفيق القرآن'), findsOneWidget);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to Quran Companion'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(Scaffold).first)),
      TextDirection.ltr,
    );
    await tester.scrollUntilVisible(
      find.text('Start'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to Quran Companion'), findsNothing);
  });

  testWidgets('[ST-01] storage screen shows types and delete scope', (
    tester,
  ) async {
    await pumpApp(tester, english: true);
    await go(tester, '/more/storage');
    // Storage sizes read real files; interleave real IO with pumps
    // so the fake-async zone receives the stream events.
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      if (find.text('Audio downloads').evaluate().isNotEmpty) break;
    }
    expect(find.text('Audio downloads'), findsOneWidget);
    expect(find.text('Recitation engine'), findsOneWidget);
    expect(find.text('Session recordings'), findsOneWidget);
    expect(find.text('Built-in app content'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
