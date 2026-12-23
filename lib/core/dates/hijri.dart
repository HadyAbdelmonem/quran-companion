/// Hijri date display (spec §45, DS-01 T-10): a documented tabular
/// (arithmetical / civil) calculation, labelled «محسوب» in the UI —
/// never presented as the official moon-sighting date. The user can
/// adjust by ±2 days in Settings; the adjustment is applied before
/// conversion so month boundaries move honestly.
library;

import '../theme/app_theme.dart' show arabicDigits;

const hijriMonthNamesAr = <String>[
  'محرم',
  'صفر',
  'ربيع الأول',
  'ربيع الآخر',
  'جمادى الأولى',
  'جمادى الآخرة',
  'رجب',
  'شعبان',
  'رمضان',
  'شوال',
  'ذو القعدة',
  'ذو الحجة',
];

const gregorianMonthNamesAr = <String>[
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

class HijriDate {
  const HijriDate(this.year, this.month, this.day);
  final int year;
  final int month; // 1..12
  final int day; // 1..30

  String formatAr() =>
      '${arabicDigits(day)} ${hijriMonthNamesAr[month - 1]} '
      '${arabicDigits(year)} هـ';
}

/// Julian day number for a Gregorian calendar date (Fliegel–Van
/// Flandern), date-only so time zones never shift the result.
int _julianDayNumber(int y, int m, int d) =>
    (1461 * (y + 4800 + (m - 14) ~/ 12)) ~/ 4 +
    (367 * (m - 2 - 12 * ((m - 14) ~/ 12))) ~/ 12 -
    (3 * ((y + 4900 + (m - 14) ~/ 12) ~/ 100)) ~/ 4 +
    d -
    32075;

/// Tabular Islamic conversion (Kuwaiti algorithm, civil epoch
/// JD 1948440 = 1 Muharram 1 AH). [adjustDays] is the user's ±2
/// setting (§45), clamped to that range.
HijriDate hijriFromGregorian(DateTime date, {int adjustDays = 0}) {
  final adjust = adjustDays.clamp(-2, 2);
  final local = DateTime(date.year, date.month, date.day + adjust);
  final jd = _julianDayNumber(local.year, local.month, local.day);
  var l = jd - 1948440 + 10632;
  final n = (l - 1) ~/ 10631;
  l = l - 10631 * n + 354;
  final j =
      ((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719) +
      (l ~/ 5670) * ((43 * l) ~/ 15238);
  l =
      l -
      ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) -
      (j ~/ 16) * ((15238 * j) ~/ 43) +
      29;
  final month = (24 * l) ~/ 709;
  final day = l - (709 * month) ~/ 24;
  final year = 30 * n + j - 30;
  return HijriDate(year, month, day);
}

String gregorianFormatAr(DateTime date) =>
    '${arabicDigits(date.day)} ${gregorianMonthNamesAr[date.month - 1]} '
    '${arabicDigits(date.year)} م';

/// Time-of-day greeting (T-10). Morning adhkar shortcut uses the
/// same split so greeting and shortcut never disagree.
bool isMorningHour(int hour) => hour >= 4 && hour < 12;

String greetingAr(DateTime now) =>
    isMorningHour(now.hour) ? 'صباح الخير' : 'مساء الخير';

const hijriMonthNamesEn = <String>[
  'Muharram',
  'Safar',
  "Rabi' al-awwal",
  "Rabi' al-thani",
  'Jumada al-awwal',
  'Jumada al-thani',
  'Rajab',
  "Sha'ban",
  'Ramadan',
  'Shawwal',
  "Dhu al-Qa'dah",
  'Dhu al-Hijjah',
];

const gregorianMonthNamesEn = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

extension HijriDateEn on HijriDate {
  String formatEn() => '$day ${hijriMonthNamesEn[month - 1]} $year AH';
}

String gregorianFormatEn(DateTime date) =>
    '${date.day} ${gregorianMonthNamesEn[date.month - 1]} ${date.year}';

/// Numeric date, always day/month/year in both interfaces
/// (owner rule, 13 Dec 2026). Arabic-Indic digits in Arabic,
/// Latin digits in English; the stored value never changes.
String numericDate(DateTime date, {required bool english}) {
  final raw = '${date.day}/${date.month}/${date.year}';
  return english ? raw : arabicDigits(raw);
}

String greetingEn(DateTime now) =>
    isMorningHour(now.hour) ? 'Good morning' : 'Good evening';
