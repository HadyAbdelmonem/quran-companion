import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Which font does the engine actually use for the dhikr text?
///
/// The theme asks for 'IBMPlexSansArabic', which the app does not
/// bundle. This probe renders the same Qur'anic dhikr string under the
/// three family setups and prints the width the engine laid out, next
/// to the widths of the two candidate fonts measured directly. Whichever
/// matches is the font on screen.
const _dhikr =
    'قُلۡ هُوَ ٱللَّهُ أَحَدٌ \uFC00 ٱللَّهُ ٱلصَّمَدُ \uFC01 لَمۡ يَلِدۡ وَلَمۡ يُولَدۡ \uFC02';

Future<ByteData> _bytes(String path) async =>
    ByteData.view((await File(path).readAsBytes()).buffer);

Future<void> _register(String family, List<String> paths) async {
  final loader = FontLoader(family);
  var any = false;
  for (final p in paths) {
    if (!File(p).existsSync()) continue;
    loader.addFont(_bytes(p));
    any = true;
  }
  if (any) await loader.load();
}

const _noto = '/usr/share/fonts/truetype/noto/NotoSansArabic-Regular.ttf';
const _latin = '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf';

double _widthOf(String text, TextStyle style) {
  final tp = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.rtl,
  )..layout();
  return tp.width;
}

void main() {
  setUpAll(() async {
    final hafs = FontLoader('KFGQPC Hafs Uthmanic Script')
      ..addFont(rootBundle.load('assets/fonts/uthmanic_hafs_v20.ttf'));
    await hafs.load();
    await _register('sans-serif', [_noto, _latin]);
    await _register('IBMPlexSansArabic', [_noto, _latin]);
  });

  Future<void> probeText(
    WidgetTester tester,
    String label,
    String text,
    TextStyle style,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          fontFamily: 'IBMPlexSansArabic',
          fontFamilyFallback: const ['Noto Sans Arabic', 'sans-serif'],
        ),
        home: Scaffold(
          body: Center(child: Text(text, style: style)),
        ),
      ),
    );
    final rp = tester.allRenderObjects.whereType<RenderParagraph>().first;
    final hafs = _widthOf(
      text,
      const TextStyle(fontFamily: 'KFGQPC Hafs Uthmanic Script', fontSize: 20),
    );
    final ui = _widthOf(
      text,
      const TextStyle(fontFamily: 'sans-serif', fontSize: 20),
    );
    // ignore: avoid_print
    print(
      'PROBE $label: engine=${rp.size} | hafs=$hafs ui=$ui '
      '=> ${(rp.size.width - hafs).abs() < 1 ? 'HAFS' : ((rp.size.width - ui).abs() < 1 ? 'UI' : 'OTHER')}',
    );
  }

  const plain = 'السلام عليكم ورحمة الله وبركاته';
  const dhikrNoPua =
      'قُلۡ هُوَ ٱللَّهُ أَحَدٌ ٱللَّهُ ٱلصَّمَدُ لَمۡ يَلِدۡ وَلَمۡ يُولَدۡ';

  testWidgets('font resolution probe', (tester) async {
    const inherited = TextStyle(fontSize: 20, height: 1.7);
    // Does one glyph the UI font lacks drag the whole run into the
    // bundled Hafs face? U+E000 is private-use: no real font has it.
    await probeText(
      tester,
      'plain arabic + PUA glyph',
      '$plain\uE000',
      inherited,
    );
    await probeText(
      tester,
      'plain arabic + PUA glyph / sans-serif',
      '$plain\uE000',
      const TextStyle(fontFamily: 'sans-serif', fontSize: 20, height: 1.7),
    );
    await probeText(tester, 'plain arabic / inherited', plain, inherited);
    await probeText(
      tester,
      'plain arabic / sans-serif',
      plain,
      const TextStyle(fontFamily: 'sans-serif', fontSize: 20, height: 1.7),
    );
    await probeText(tester, 'dhikr no PUA / inherited', dhikrNoPua, inherited);
    await probeText(
      tester,
      'dhikr no PUA / sans-serif',
      dhikrNoPua,
      const TextStyle(fontFamily: 'sans-serif', fontSize: 20, height: 1.7),
    );
    await probeText(tester, 'dhikr with PUA / inherited', _dhikr, inherited);
    await probeText(
      tester,
      'dhikr with PUA / sans-serif',
      _dhikr,
      const TextStyle(fontFamily: 'sans-serif', fontSize: 20, height: 1.7),
    );
  });
}
