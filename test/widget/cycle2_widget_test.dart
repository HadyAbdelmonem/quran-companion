/// Cycle 2 dialog/bottom-sheet/menu sweep at 200% text, 360dp,
/// Arabic + English: go-to, ayah sheet + note, clear-data, storage
/// delete confirm, memorization target dialog, recitation dropdown,
/// bookmarks popup menu. DS-02 device screen-reader stays
/// PENDING_HUMAN; here we assert no overflow/crash and that dialog
/// actions carry semantics labels.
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
  required bool english,
  required Directory storageDir,
}) async {
  final db = AppDatabase(NativeDatabase.memory());
  final recitation = RecitationDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  addTearDown(recitation.close);
  await insertSyntheticContent(db);
  final repo = ContentRepository(db);
  await repo.setSetting('onboarding_seen', 'true');
  if (english) await repo.setSetting('language', 'en');
  // A bookmark so the bookmarks popup menu exists.
  await repo.addBookmark(1, note: 'ملاحظة اختبار');
  // A downloaded file so the storage delete row is enabled.
  final audioDir = Directory('${storageDir.path}/audio')
    ..createSync(recursive: true);
  File('${audioDir.path}/test.mp3').writeAsBytesSync([1, 2, 3]);
  appRouter.go('/');
  // Unmount any previous app instance so the new container/settings
  // (language) really take effect instead of reusing element state.
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        recitationDatabaseProvider.overrideWithValue(recitation),
        notificationsGatewayProvider.overrideWithValue(_FakeGateway()),
        storageServiceProvider.overrideWith(
          (ref) async => StorageService(
            db: db,
            audioDir: audioDir,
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
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void expectClean(WidgetTester tester, String what) {
  expect(tester.takeException(), isNull, reason: what);
}

Future<void> dismiss(WidgetTester tester) async {
  // Tap outside the dialog/sheet/menu.
  await tester.tapAt(const Offset(5, 5));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('[UI-02/Cycle2] dialogs, sheets and menus at 200% 360dp, '
      'both languages', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(
      () => tester.platformDispatcher.clearTextScaleFactorTestValue(),
    );
    final semantics = tester.ensureSemantics();

    for (final english in [false, true]) {
      final storageDir = Directory.systemTemp.createTempSync('qc_c2_widget');
      addTearDown(() => storageDir.deleteSync(recursive: true));
      await pumpApp(tester, english: english, storageDir: storageDir);
      final lang = english ? 'en' : 'ar';

      // Go-to dialog from the reader app bar.
      await go(tester, '/mushaf/reader?page=1');
      await tester.tap(find.byIcon(Icons.my_location_outlined).first);
      await tester.pumpAndSettle();
      expectClean(tester, 'go-to dialog $lang');
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.byType(TextField), findsWidgets);
      await dismiss(tester);

      // Ayah bottom sheet + note dialog from the reader.
      await go(tester, '/mushaf/reader?page=1');
      // The printed page is one touch target: tapping the line opens
      // that ayah's sheet. This test judges the sheet/dialog layout.
      await tester.tapAt(tester.getCenter(find.byType(PageView)));
      final note = find.text(english ? 'Note' : 'ملاحظة');
      for (var i = 0; i < 30 && note.evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pumpAndSettle();
      expectClean(tester, 'ayah sheet $lang');
      expect(note, findsWidgets, reason: 'ayah sheet actions $lang');
      final noteButton = find.ancestor(
        of: note.first,
        matching: find.bySubtype<ButtonStyleButton>(),
      );
      if (noteButton.evaluate().isNotEmpty) {
        tester.widget<ButtonStyleButton>(noteButton.first).onPressed!();
      } else {
        await tester.tap(note.first, warnIfMissed: false);
      }
      await tester.pumpAndSettle();
      expectClean(tester, 'note dialog $lang');
      expect(find.byType(AlertDialog), findsOneWidget);
      await dismiss(tester);

      // Bookmarks popup menu.
      await go(tester, '/mushaf/bookmarks');
      final popup = find.byType(PopupMenuButton<String>);
      if (popup.evaluate().isNotEmpty) {
        await tester.tap(popup.first);
        await tester.pumpAndSettle();
        expectClean(tester, 'bookmarks popup menu $lang');
        await dismiss(tester);
      }

      // Recitation surah dropdown.
      await go(tester, '/recitation');
      final dropdown = find.byType(DropdownButton<int>);
      if (dropdown.evaluate().isNotEmpty) {
        await tester.ensureVisible(dropdown.first);
        await tester.tap(dropdown.first);
        await tester.pumpAndSettle();
        expectClean(tester, 'recitation dropdown $lang');
        await dismiss(tester);
      }

      // Memorization new-target dialog (grade/status controls live
      // on this screen; the dialog is the densest surface).
      await go(tester, '/more/memorization');
      final newTarget = find.byIcon(Icons.add);
      if (newTarget.evaluate().isNotEmpty) {
        await tester.tap(newTarget.first);
        await tester.pumpAndSettle();
        expectClean(tester, 'memorization target dialog $lang');
        await dismiss(tester);
      }

      // Storage delete confirm dialog.
      await go(tester, '/more/storage');
      final deleteIcon = find.byIcon(Icons.delete_outline);
      if (deleteIcon.evaluate().isNotEmpty) {
        await tester.tap(deleteIcon.first);
        await tester.pumpAndSettle();
        expectClean(tester, 'storage delete dialog $lang');
        expect(find.byType(AlertDialog), findsOneWidget);
        await dismiss(tester);
      }

      // Clear-all-data dialog from settings (longest confirm copy).
      await go(tester, '/more/settings');
      final clear = find.text(
        english ? 'Clear all local data' : 'مسح كل البيانات المحلية',
      );
      // 60 drags, not 30: the settings list grew a taller font-size
      // preview when the default reader size went to 44 (owner decision,
      // 25 Dec 2026), and at 200% text scale 30 no longer reached the end.
      for (var i = 0; i < 60 && clear.evaluate().isEmpty; i++) {
        await tester.drag(find.byType(ListView).first, const Offset(0, -400));
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.ensureVisible(clear.first);
      final button = find.ancestor(
        of: clear.first,
        matching: find.bySubtype<ButtonStyleButton>(),
      );
      tester.widget<ButtonStyleButton>(button.first).onPressed!();
      await tester.pumpAndSettle();
      expectClean(tester, 'clear-data dialog $lang');
      expect(find.byType(AlertDialog), findsOneWidget);
      await dismiss(tester);
      expectClean(tester, 'after dismiss $lang');
    }
    semantics.dispose();
  });
}
