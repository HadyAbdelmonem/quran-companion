// Phase 4 widget tests: screens 10–12 (T-20..T-24), disclaimer
// (T-22/RC-07), permission denial state (PR-05), honest content
// absence. Fake recorder/player/engine — no device, no network.
import 'dart:io';
import 'dart:ui' show Tristate;

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Size;
import 'package:quran_companion/app/app.dart';
import 'package:quran_companion/app/router.dart';
import 'package:quran_companion/core/database/app_database.dart';
import 'package:quran_companion/core/database/providers.dart';
import 'package:quran_companion/core/database/recitation_database.dart';
import 'package:quran_companion/features/content/content_repository.dart';
import 'package:quran_companion/features/recitation/model_adapter.dart';
import 'package:quran_companion/features/recitation/recitation_providers.dart';

import '../unit/recitation_test.dart' show FakePlayer, FakeRecorder;

void main() {
  late Directory tmp;
  late FakeRecorder recorder;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('recitation_widget');
    recorder = FakeRecorder(writeFile: false);
  });

  tearDown(() async => tmp.delete(recursive: true));

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = AppDatabase(NativeDatabase.memory());
    final recDb = RecitationDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    addTearDown(recDb.close);
    await ContentRepository(db).setSetting('onboarding_seen', 'true');
    appRouter.go('/');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          recitationDatabaseProvider.overrideWithValue(recDb),
          recordingsDirProvider.overrideWith(
            (ref) async => Directory('${tmp.path}/recordings'),
          ),
          modelsDirProvider.overrideWith(
            (ref) async => Directory('${tmp.path}/models'),
          ),
          sessionRecorderProvider.overrideWithValue(recorder),
          replayPlayerProvider.overrideWithValue(FakePlayer()),
          recitationEngineProvider.overrideWith(
            (ref) async => MockRecitationAdapter(const [], installed: false),
          ),
        ],
        child: const QuranCompanionApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('التسميع').last);
    await tester.pumpAndSettle();
  }

  testWidgets('[RC-01][RC-07] setup: free range, hidden mode, model '
      'state with size + download, disclaimer, honest content absence', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('النطاق'), findsWidgets);
    expect(find.text('السورة'), findsWidgets);
    expect(find.text('من آية'), findsWidgets);
    expect(find.text('إلى آية'), findsWidgets);
    expect(find.text('النص مخفي'), findsWidgets);
    expect(find.text('النص ظاهر'), findsWidgets);
    expect(find.text('ابدأ التسميع'), findsWidgets);
    expect(find.text('المحتوى بانتظار المصدر الرسمي'), findsWidgets);
    await tester.scrollUntilVisible(find.text('محرك التسميع غير منزّل'), 200);
    expect(find.text('محرك التسميع غير منزّل'), findsWidgets);
    expect(find.textContaining('حجم التنزيل'), findsWidgets);
    expect(find.text('تنزيل المحرك'), findsWidgets);
    expect(find.textContaining('لا تغني أبدًا'), findsWidgets);
    expect(find.textContaining('معلم مؤهل'), findsWidgets);
    // Permission not requested on setup (PR-05).
    expect(recorder.permissionRequests, 0);
  });

  testWidgets('[RC-01] recording screen: indicator, elapsed, reveal, '
      'stop to summary with grade', (tester) async {
    await pump(tester);
    await tester.scrollUntilVisible(find.text('ابدأ التسميع'), 200);
    // Session start touches real file IO (recordings dir).
    await tester.runAsync(() async {
      await tester.tap(find.text('ابدأ التسميع'));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();
    expect(recorder.permissionRequests, 1);
    expect(find.text('جارٍ التسجيل'), findsWidgets);
    expect(find.text('إظهار النص'), findsWidgets);
    expect(find.text('إيقاف'), findsWidgets);
    await tester.tap(find.text('إظهار النص'));
    await tester.pumpAndSettle();
    // Content absent: honest state instead of fake text.
    expect(find.text('المحتوى بانتظار المصدر الرسمي'), findsWidgets);
    await tester.runAsync(() async {
      await tester.tap(find.text('إيقاف'));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();
    expect(find.text('ملخص الجلسة'), findsWidgets);
    expect(find.text('سماع التسجيل'), findsWidgets);
    await tester.ensureVisible(find.text('قيّم حفظك بنفسك بعد الجلسة').first);
    await tester.pumpAndSettle();
    expect(find.text('جيد'), findsWidgets);
    expect(find.text('متردد'), findsWidgets);
    expect(find.text('نسيت'), findsWidgets);
    await tester.tap(find.text('متردد'));
    await tester.pumpAndSettle();
    final semantics = tester.getSemantics(find.text('متردد'));
    expect(semantics.flagsCollection.isSelected, Tristate.isTrue);
  });

  testWidgets('[PR-05] permission denial shows usable state', (tester) async {
    recorder.granted = false;
    await pump(tester);
    await tester.scrollUntilVisible(find.text('ابدأ التسميع'), 200);
    await tester.tap(find.text('ابدأ التسميع'));
    await tester.pumpAndSettle();
    expect(find.textContaining('الميكروفون غير مسموح به'), findsWidgets);
    expect(find.text('ابدأ التسميع'), findsWidgets);
  });
}
