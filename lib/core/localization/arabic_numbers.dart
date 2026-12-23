/// Arabic count grammar (DS-01 T-05): one helper for every counted
/// noun in the app so «١٢ يومًا متتاليًا» is right everywhere, never
/// «١٢ يوم متتالٍ». Rules (accusative tamyiz after 11+):
/// 0 «لا X», 1 singular, 2 dual, 3–10 plural genitive, 11–99 singular
/// accusative, exact hundreds/thousands genitive singular
/// («١٠٠ يومٍ», never «١٠٠ يومًا»); above 100 the remainder decides
/// (١٠٢ يومان، ١٠٣ أيام، ١١١ يومًا). Negative counts render as zero —
/// a count is never negative in the UI. Digits are Arabic-Indic via
/// [arabicDigits]. (Cycle 1 grammar sweep.)
library;

import '../theme/app_theme.dart' show arabicDigits;

String _count(
  int n, {
  required String zero,
  required String one,
  required String two,
  required String few,
  required String many,
  required String hundred,
}) {
  if (n <= 0) return zero;
  if (n == 1) return one;
  if (n == 2) return two;
  if (n <= 10) return '${arabicDigits(n)} $few';
  if (n < 100) return '${arabicDigits(n)} $many';
  return switch (n % 100) {
    0 => '${arabicDigits(n)} $hundred',
    2 => '${arabicDigits(n)} $two',
    >= 3 && <= 10 => '${arabicDigits(n)} $few',
    _ => '${arabicDigits(n)} $many',
  };
}

/// «يوم واحد / يومان / ٥ أيام / ١٢ يومًا» (+ optional adjective pair).
String daysLabelAr(int n) => _count(
  n,
  zero: 'لا أيام',
  one: 'يوم واحد',
  two: 'يومان',
  few: 'أيام',
  many: 'يومًا',
  hundred: 'يومٍ',
);

/// Streak wording (T-05): «١٢ يومًا متتاليًا», «يومان متتاليان».
String streakLabelAr(int n) {
  if (n <= 0) return 'ابدأ أول يوم اليوم';
  if (n == 1) return 'يوم واحد متتالٍ';
  if (n == 2) return 'يومان متتاليان';
  if (n <= 10) return '${arabicDigits(n)} أيام متتالية';
  if (n < 100) return '${arabicDigits(n)} يومًا متتاليًا';
  return switch (n % 100) {
    0 => '${arabicDigits(n)} يومٍ متتالٍ',
    2 => '${arabicDigits(n)} يومان متتاليان',
    >= 3 && <= 10 => '${arabicDigits(n)} أيام متتالية',
    _ => '${arabicDigits(n)} يومًا متتاليًا',
  };
}

String pagesLabelAr(int n) => _count(
  n,
  zero: 'لا صفحات',
  one: 'صفحة واحدة',
  two: 'صفحتان',
  few: 'صفحات',
  many: 'صفحةً',
  hundred: 'صفحةٍ',
);

String ayahsCountLabelAr(int n) => _count(
  n,
  zero: 'لا آيات',
  one: 'آية واحدة',
  two: 'آيتان',
  few: 'آيات',
  many: 'آيةً',
  hundred: 'آيةٍ',
);

String surahsCountLabelAr(int n) => _count(
  n,
  zero: 'لا سور',
  one: 'سورة واحدة',
  two: 'سورتان',
  few: 'سور',
  many: 'سورةً',
  hundred: 'سورةٍ',
);

String bookmarksLabelAr(int n) => _count(
  n,
  zero: 'لا علامات',
  one: 'علامة واحدة',
  two: 'علامتان',
  few: 'علامات',
  many: 'علامةً',
  hundred: 'علامةٍ',
);

String resultsLabelAr(int n) => _count(
  n,
  zero: 'لا نتائج',
  one: 'نتيجة واحدة',
  two: 'نتيجتان',
  few: 'نتائج',
  many: 'نتيجةً',
  hundred: 'نتيجةٍ',
);

String targetsLabelAr(int n) => _count(
  n,
  zero: 'لا أهداف',
  one: 'هدف واحد',
  two: 'هدفان',
  few: 'أهداف',
  many: 'هدفًا',
  hundred: 'هدفٍ',
);

/// Parse a number typed with Latin digits, Arabic-Indic digits
/// (٠١٢٣٤٥٦٧٨٩) or Eastern Arabic digits (۰۱۲۳۴۵۶۷۸۹) — T-06.
/// Returns null when the text is not a plain non-negative integer.
int? parseArabicNumber(String input) {
  final text = input.trim();
  if (text.isEmpty) return null;
  final out = StringBuffer();
  for (final cp in text.runes) {
    if (cp >= 0x30 && cp <= 0x39) {
      out.writeCharCode(cp);
    } else if (cp >= 0x660 && cp <= 0x669) {
      out.write(cp - 0x660);
    } else if (cp >= 0x6F0 && cp <= 0x6F9) {
      out.write(cp - 0x6F0);
    } else {
      return null;
    }
  }
  return int.tryParse(out.toString());
}

String reviewsLabelAr(int n) => _count(
  n,
  zero: 'لا مراجعات',
  one: 'مراجعة واحدة',
  two: 'مراجعتان',
  few: 'مراجعات',
  many: 'مراجعةً',
  hundred: 'مراجعةٍ',
);

String achievementsLabelAr(int n) => _count(
  n,
  zero: 'لا إنجازات',
  one: 'إنجاز واحد',
  two: 'إنجازان',
  few: 'إنجازات',
  many: 'إنجازًا',
  hundred: 'إنجازٍ',
);
