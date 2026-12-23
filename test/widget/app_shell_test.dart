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

import '../fixtures/synthetic_content.dart';

Future<AppDatabase> pumpApp(
  WidgetTester tester, {
  bool withSyntheticContent = false,
}) async {
  final db = AppDatabase(NativeDatabase.memory());
  final recitation = RecitationDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  addTearDown(recitation.close);
  if (withSyntheticContent) await insertSyntheticContent(db);
  // T-35: returning user — onboarding already seen.
  await ContentRepository(db).setSetting('onboarding_seen', 'true');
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
  testWidgets('[UI-01] Arabic RTL shell, nav, honest blocked content', (
    tester,
  ) async {
    await pumpApp(tester);
    final context = tester.element(find.byType(Scaffold).first);
    expect(Directionality.of(context), TextDirection.rtl);
    for (final label in [
      'الرئيسية',
      'المصحف',
      'التسميع',
      'الصوتيات',
      'المزيد',
    ]) {
      expect(find.text(label), findsWidgets, reason: label);
    }
    // Home: wird card + honest ayah-of-day/content states, no fake ayahs.
    await tester.scrollUntilVisible(
      find.text('ورد اليوم'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('ورد اليوم'), findsWidgets);
    expect(find.text('المحتوى بانتظار المصدر الرسمي'), findsWidgets);
    expect(find.textContaining('نص اختبار'), findsNothing);

    // Mushaf branch: honest waiting state instead of a fake surah list.
    await tester.tap(find.text('المصحف').last);
    await tester.pumpAndSettle();
    expect(find.text('المحتوى بانتظار المصدر الرسمي'), findsWidgets);
  });

  testWidgets('[UI-01] المزيد menu matches DS-01 v3', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('المزيد').last);
    await tester.pumpAndSettle();
    for (final label in [
      'الأذكار',
      'الحفظ والمراجعة',
      'الإعدادات',
      'حول التطبيق والتراخيص',
      'مفيش حساب ولا تتبّع ولا إعلانات. النسخ الاحتياطي لهاتفك ممكن يشمل علاماتك وحفظك، ومش بيشمل تسجيلاتك ولا التنزيلات الصوتية',
    ]) {
      expect(find.text(label), findsWidgets, reason: label);
    }
    await tester.tap(find.text('الإعدادات'));
    await tester.pumpAndSettle();
    expect(find.text('المظهر'), findsWidgets);
    expect(find.text('فاتح'), findsWidgets);
    expect(find.text('داكن'), findsWidgets);
    expect(find.text('النظام'), findsWidgets);
    // Dark appearance applies to the whole app incl. navigation.
    await tester.tap(find.text('داكن'));
    await tester.pumpAndSettle();
    final navContext = tester.element(find.byType(Scaffold).first);
    expect(Theme.of(navContext).brightness, Brightness.dark);

    await tester.scrollUntilVisible(find.text('مسح كل البيانات المحلية'), 200);
    expect(find.text('مسح كل البيانات المحلية'), findsWidgets);
  });

  testWidgets('[RD-05] left-to-right drag goes page 1 -> page 2', (
    tester,
  ) async {
    await pumpApp(tester, withSyntheticContent: true);
    await tester.tap(find.text('المصحف').last);
    await tester.pumpAndSettle();
    // Surah list with search field + tabs (synthetic names, test only).
    expect(find.text('ابحث باسم السورة أو رقمها'), findsWidgets); // T-06
    expect(find.text('السور'), findsWidgets);
    expect(find.text('الأجزاء'), findsWidgets);
    expect(find.text('الأحزاب'), findsWidgets);
    expect(find.text('سورة اختبار 1'), findsWidgets);

    // Search field filters the list.
    await tester.enterText(find.byType(TextField).first, 'اختبار 95');
    await tester.pumpAndSettle();
    expect(find.text('سورة اختبار 95'), findsWidgets);
    expect(find.text('سورة اختبار 1'), findsNothing);
    await tester.enterText(find.byType(TextField).first, '');
    await tester.pumpAndSettle();

    // Open page 1, then drag left-to-right (D-17) to advance.
    await tester.tap(find.text('سورة اختبار 1'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('صفحة ١'), findsWidgets);
    await tester.drag(find.byType(PageView), const Offset(560, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('صفحة ٢'), findsWidgets);
    // Basmala header shows for surah 2 (synthetic placeholder header).
    expect(find.text('عنوان اختبار سورة اثنين'), findsWidgets);
  });

  testWidgets('[BM-01] ayah tap opens sheet; bookmark persists', (
    tester,
  ) async {
    final db = await pumpApp(tester, withSyntheticContent: true);
    appRouter.go('/mushaf/reader?page=2');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.textContaining('نص اختبار صفحة 2 آية 1'));
    await tester.pumpAndSettle();
    expect(find.text('بطاقة الآية'), findsWidgets);
    for (final label in [
      'استماع',
      'علامة',
      'ملاحظة',
      'احفظها',
      'نسخ',
      'مشاركة',
    ]) {
      expect(find.text(label), findsWidgets, reason: label);
    }
    await tester.tap(find.text('علامة'));
    await tester.pumpAndSettle();
    final bookmarks = await ContentRepository(db).bookmarks();
    expect(bookmarks, hasLength(1));
  });
}
