// Phase 5 widget tests: memorization screen (DS-01 v4), grading
// from the queue, 200% text, semantics labels, English strings,
// wird/khatma settings. Synthetic content only.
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
import 'package:quran_companion/features/memorization/memorization.dart';
import 'package:quran_companion/features/wird/wird_logic.dart';

import '../fixtures/synthetic_content.dart';

Future<AppDatabase> pumpApp(
  WidgetTester tester, {
  bool english = false,
  double textScale = 1,
}) async {
  final db = AppDatabase(NativeDatabase.memory());
  final recitation = RecitationDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  addTearDown(recitation.close);
  await insertSyntheticContent(db);
  final content = ContentRepository(db);
  await content.setSetting('onboarding_seen', 'true');
  if (english) await content.setSetting('language', 'en');
  appRouter.go('/');
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        recitationDatabaseProvider.overrideWithValue(recitation),
      ],
      child: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: const QuranCompanionApp(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return db;
}

void main() {
  testWidgets('[MM-02/MM-03] memorization screen: stats, grade, history', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = await pumpApp(tester);
    final repo = MemorizationRepository(db);
    final today = localDateKey(DateTime.now());
    final id = await repo.addTarget(
      startAyahId: 3,
      endAyahId: 5,
      todayKey: today,
    );
    appRouter.go('/more/memorization');
    await tester.pumpAndSettle();
    expect(find.textContaining('مراجعات قصيرة في وقتها'), findsWidgets);
    expect(find.text('هدف حفظ جديد'), findsWidgets);
    expect(find.text('إنجازاتك'), findsWidgets);
    expect(find.text('مستحقة اليوم'), findsWidgets);
    // Honest audio state: nothing downloaded in the fixture.
    expect(find.textContaining('غير منزّلة بعد'), findsWidgets);
    // Grade «جيد» from today's queue.
    await tester.scrollUntilVisible(
      find.text('جيد'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('جيد').first);
    await tester.pumpAndSettle();
    final target = await repo.targetById(id);
    expect(target!.box, 1);
    expect(target.nextReviewAt, addDaysToKey(today, 3));
    expect(await repo.reviewsFor(id), hasLength(1));
    // History section shows the attempt.
    await tester.scrollUntilVisible(
      find.text('سجل المراجعات'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('سجل المراجعات'), findsWidgets);
  });

  testWidgets('[MM-02] 200% text + semantics labels, no overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = await pumpApp(tester, textScale: 2);
    await MemorizationRepository(db).addTarget(
      startAyahId: 1,
      endAyahId: 2,
      todayKey: localDateKey(DateTime.now()),
    );
    appRouter.go('/more/memorization');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.bySemanticsLabel(RegExp('مستحقة اليوم')), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('إنجازاتك'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('[Phase 5] English strings on memorization screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester, english: true);
    appRouter.go('/more/memorization');
    await tester.pumpAndSettle();
    expect(find.text('Memorization & revision'), findsWidgets);
    expect(find.text('New memorization target'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('Your achievements'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Your achievements'), findsWidgets);
    expect(find.text('Locked'), findsWidgets);
  });

  testWidgets('[WI-03] wird setup: streak + out-of-order + custom plan', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 3400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester);
    appRouter.go('/more/wird-setup');
    await tester.pumpAndSettle();
    expect(find.text('حساب السلسلة'), findsWidgets);
    expect(find.text('بإتمام الورد'), findsWidgets);
    expect(find.text('بأي قراءة'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('حساب القراءة خارج الترتيب في الختمة'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('حساب القراءة خارج الترتيب في الختمة'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('صفحة البداية'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('صفحة البداية'), findsWidgets);
    expect(find.text('صفحات في اليوم'), findsWidgets);
    expect(find.text('تاريخ الإنهاء المستهدف'), findsWidgets);
  });
}
