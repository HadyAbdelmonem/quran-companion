/// Search logic tests (§31) on SYNTHETIC Arabic words only — never
/// real ayah text. The SR criteria that name real references
/// (SR-01/02/03/05/06/07) stay BLOCKED/PENDING content in the
/// verification report; what passes here is the matching logic:
/// normalization, attached particles, ال→لل contraction, short-word
/// exactness, phrase vs all-words, empty state.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_companion/features/search/search_logic.dart';

void main() {
  // Synthetic imlaei-like strings (placeholder words, not ayahs).
  const texts = [
    'الكتاب على المكتب', // 0
    'والمدرسة قريبة من البيت', // 1: attached و
    'ذهب الطالب للمدرسة صباحا', // 2: للمدرسة contraction
    'سهرنا لليل طويل', // 3: لليل (الليل with two lams)
    'هذا له وحده', // 4: short word له
    'الإشارة واضحة اليوم', // 5: hamza form
    'كتاب مدرسة قلم', // 6
  ];

  test('[SR-03-logic] hamza/diacritic-insensitive normalization', () {
    expect(normalizeSearchTextDart('الإشارة'), 'الاشاره');
    expect(normalizeSearchTextDart('  الكتابُ  '), 'الكتاب');
    expect(
      searchAllWordsDart('الاشارة', texts),
      searchAllWordsDart('الإشارة', texts),
    );
    expect(searchAllWordsDart('الاشارة', texts), contains(5));
  });

  test('[SR-05-logic] attached particle و matches', () {
    expect(wordMatchesDart('المدرسه', 'والمدرسه'), isTrue);
    expect(wordMatchesDart('المدرسه', 'وبالمدرسه'), isTrue);
    expect(searchAllWordsDart('المدرسة', texts), containsAll([1, 2]));
  });

  test('[SR-07-logic] ال… matches لل… incl. two-lam form', () {
    expect(wordMatchesDart('المدرسه', 'للمدرسه'), isTrue);
    expect(wordMatchesDart('الليل', 'لليل'), isTrue);
    expect(wordMatchesDart('الكتاب', 'للكتاب'), isTrue);
    expect(searchAllWordsDart('الليل', texts), contains(3));
  });

  test('[SR-06-logic] short query words match exactly only', () {
    expect(wordMatchesDart('له', 'لله'), isFalse);
    expect(wordMatchesDart('له', 'له'), isTrue);
    expect(searchAllWordsDart('له', texts), [4]);
  });

  test('[SR-02-logic] phrase search is consecutive and ordered', () {
    expect(searchPhraseDart('كتاب مدرسة', texts), [6]);
    expect(searchPhraseDart('مدرسة كتاب', texts), isEmpty);
    expect(searchAllWordsDart('مدرسة كتاب', texts), contains(6));
  });

  test('[SR-04-logic] no match is empty; canonical text untouched', () {
    final before = List.of(texts);
    expect(searchPhraseDart('كلمة غائبة تماما', texts), isEmpty);
    expect(searchAllWordsDart('', texts), isEmpty);
    expect(texts, before);
  });

  test('[SR-01-logic] results keep Mushaf (input) order', () {
    expect(searchAllWordsDart('المدرسة', texts), [1, 2]);
  });
}
