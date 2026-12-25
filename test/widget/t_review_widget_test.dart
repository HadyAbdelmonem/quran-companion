/// DS-01 T-review widget tests: T-04 200% text scale, T-07
/// semantics, T-09/T-10 home, T-13 reader actions, T-15 favorite,
/// T-28/T-29 adhkar design, T-32 delete-all list, T-33 font
/// preview, T-35 onboarding once. Synthetic content only.
library;

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_companion/app/app.dart';
import 'package:quran_companion/app/router.dart';
import 'package:quran_companion/core/database/app_database.dart';
import 'package:quran_companion/core/database/providers.dart';
import 'package:quran_companion/core/database/recitation_database.dart';
import 'package:quran_companion/features/adhkar/adhkar_screen.dart';
import 'package:quran_companion/features/content/content_repository.dart';

import '../fixtures/synthetic_content.dart';

Future<AppDatabase> pumpApp(
  WidgetTester tester, {
  bool withSyntheticContent = false,
  bool onboardingSeen = true,
}) async {
  final db = AppDatabase(NativeDatabase.memory());
  final recitation = RecitationDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  addTearDown(recitation.close);
  if (withSyntheticContent) await insertSyntheticContent(db);
  if (onboardingSeen) {
    await ContentRepository(db).setSetting('onboarding_seen', 'true');
  }
  appRouter.go('/');
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        recitationDatabaseProvider.overrideWithValue(recitation),
      ],
      child: const QuranCompanionApp(),
    ),
  );
  await tester.pumpAndSettle();
  return db;
}

void main() {
  testWidgets('[T-35] onboarding first run, shown once', (tester) async {
    await pumpApp(tester, onboardingSeen: false);
    expect(find.text('أهلًا بك في رفيق القرآن'), findsOneWidget);
    expect(find.textContaining('مفيش حساب ولا تتبّع'), findsWidgets);
    // No shell navigation on onboarding (T-45 spirit).
    expect(find.text('المصحف'), findsNothing);
    await tester.tap(find.text('ابدأ'));
    await tester.pumpAndSettle();
    expect(find.text('أهلًا بك في رفيق القرآن'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('ورد اليوم'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('ورد اليوم'), findsWidgets);
  });

  testWidgets('[T-09/T-10] home greeting, dates, wird ring, continue', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(
      find.textContaining('صباح الخير').evaluate().isNotEmpty ||
          find.textContaining('مساء الخير').evaluate().isNotEmpty,
      isTrue,
    );
    expect(find.textContaining('هجري (محسوب)'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('ورد اليوم'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byType(CircularProgressIndicator), findsWidgets);
    expect(find.text('أكمل القراءة'), findsWidgets);
    expect(find.text('إعداد الورد والختمة'), findsWidgets);
    // No fake example stats (T-08): first use says so (T-36).
    expect(find.textContaining('ابدأ أول يوم'), findsWidgets);
    expect(find.textContaining('٩٢٪'), findsNothing);
  });

  testWidgets('[T-04] home + nav survive 200% text scale, no cap', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(
      () => tester.platformDispatcher.clearTextScaleFactorTestValue(),
    );
    await pumpApp(tester);
    // Every nav label still present (wraps, never disappears).
    for (final label in [
      'الرئيسية',
      'المصحف',
      'التسميع',
      'الصوتيات',
      'المزيد',
    ]) {
      expect(find.text(label), findsWidgets, reason: label);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('[T-06/T-15] surah search by number + favorite semantics', (
    tester,
  ) async {
    final db = await pumpApp(tester, withSyntheticContent: true);
    appRouter.go('/mushaf');
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '٩٥');
    await tester.pumpAndSettle();
    expect(find.text('سورة اختبار 95'), findsWidgets);
    expect(find.text('سورة اختبار 1'), findsNothing);
    // Independent favorite toggle with spoken label (T-07/T-15).
    expect(
      find.bySemanticsLabel('إضافة سورة اختبار 95 إلى المفضلة'),
      findsWidgets,
    );
    await tester.tap(find.byIcon(Icons.star_border).first);
    await tester.pumpAndSettle();
    expect(await ContentRepository(db).favoriteSurahIds(), contains(95));
  });

  testWidgets('[T-13/T-44] reader actions + surah name once', (tester) async {
    await pumpApp(tester, withSyntheticContent: true);
    appRouter.go('/mushaf/reader?page=2');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byIcon(Icons.search), findsWidgets);
    expect(find.byIcon(Icons.play_arrow_outlined), findsWidgets);
    expect(find.byIcon(Icons.bookmark_outline), findsWidgets);
    expect(find.byIcon(Icons.my_location_outlined), findsWidgets);
    // Page 2 starts surah 2: name on the plate only, not the app bar.
    expect(find.text('سورة اختبار 2'), findsOneWidget);
  });

  testWidgets('[T-28/T-29/T-02] adhkar design categories + counter', (
    tester,
  ) async {
    await pumpApp(tester);
    appRouter.go('/more/adhkar');
    await tester.pumpAndSettle();
    expect(find.text('محتوى الأذكار بانتظار المصدر المرخّص'), findsWidgets);
    // Six categories (after_fajr_maghrib added for the Quls count) no
    // longer fit one viewport, and the list is lazy, so walk it. The
    // shell's /more list is still mounted behind this route, so scroll
    // this screen's own list rather than the last Scrollable in the tree.
    final adhkarScroll = find.descendant(
      of: find.byType(AdhkarScreen),
      matching: find.byType(Scrollable),
    );
    for (final label in [
      'أذكار الصباح',
      'أذكار المساء',
      'أذكار بعد الصلاة',
      'بعد الفجر والمغرب',
      'أذكار عامة',
      'أذكار النوم',
    ]) {
      await tester.scrollUntilVisible(
        find.text(label),
        200,
        scrollable: adhkarScroll.first,
      );
      expect(find.text(label), findsWidgets, reason: label);
    }
    await tester.drag(adhkarScroll.first, const Offset(0, 1500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('أذكار الصباح'));
    await tester.pumpAndSettle();
    expect(find.textContaining('الذكر ١ من ١٥'), findsWidgets);
    expect(find.textContaining('النوع: بانتظار المصدر'), findsWidgets);
    expect(find.textContaining('المصدر: بانتظار المصدر'), findsWidgets);
    // Counter semantics announce the count (T-07).
    expect(find.bySemanticsLabel(RegExp('عدّ: ٠ من ٣٣')), findsWidgets);
  });

  testWidgets('[T-25/T-27] memorization basics + achievements locked', (
    tester,
  ) async {
    await pumpApp(tester, withSyntheticContent: true);
    appRouter.go('/more/memorization');
    await tester.pumpAndSettle();
    expect(find.textContaining('مراجعات قصيرة في وقتها'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('إنجازاتك'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('إنجازاتك'), findsWidgets);
    expect(find.text('مقفول'), findsWidgets);
    expect(find.textContaining('٩٢٪'), findsNothing);
  });

  testWidgets('[T-11] wird setup: target + khatma 30/60/90/custom', (
    tester,
  ) async {
    await pumpApp(tester);
    appRouter.go('/more/wird-setup');
    await tester.pumpAndSettle();
    expect(find.text('إعداد الورد والختمة'), findsWidgets);
    expect(find.text('بالصفحات'), findsWidgets);
    expect(find.text('بالآيات'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('ختمة في ٣٠ يومًا'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('ختمة في ٣٠ يومًا'), findsWidgets);
    expect(find.text('ختمة في ٦٠ يومًا'), findsWidgets);
    expect(find.text('ختمة في ٩٠ يومًا'), findsWidgets);
    expect(find.text('ختمة مخصصة'), findsWidgets);
  });

  testWidgets('[T-32/T-33] settings preview + delete-all lists items', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester);
    appRouter.go('/more/settings');
    await tester.pumpAndSettle();
    expect(find.text('معاينة حجم خط المصحف قبل ما تقرأ'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('لغة الواجهة'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('لغة الواجهة'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('التذكيرات'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('التذكيرات'), findsWidgets);
    await tester.scrollUntilVisible(find.text('مسح كل البيانات المحلية'), 200);
    await tester.tap(find.text('مسح كل البيانات المحلية'));
    await tester.pumpAndSettle();
    expect(find.textContaining('العلامات والملاحظات'), findsWidgets);
    expect(find.textContaining('التنزيلات الصوتية'), findsWidgets);
    expect(find.textContaining('مفيش تراجع'), findsWidgets);
  });
}
