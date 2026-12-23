/// Basmala header display rules (spec §26.1, CT-06).
///
/// The stored header text comes from the seed pipeline's source-form
/// strings and is never modified. Display rules:
/// * surahs 1 and 9 show NO header (1:1 is an ayah; 9 has none);
/// * a header never shows an ayah-number mark — if the stored string
///   carries the dataset's trailing NBSP + Arabic-Indic digits, this
///   tested display function strips exactly that mark;
/// * surahs 95/97 use their own stored source form (shadda on the ba);
///   nothing here copies 1:1 or adds marks by hand.
library;

final _trailingAyahMark = RegExp(
  r'[\u00A0 ]+[\u0660-\u0669\u06F0-\u06F90-9]+$',
);

/// Header to display above [surahId], or null for surahs 1/9 and when
/// no source-form header was seeded (honest absence, never invented).
String? basmalaHeaderForDisplay(int surahId, String? storedHeader) {
  if (surahId == 1 || surahId == 9) return null;
  if (storedHeader == null || storedHeader.trim().isEmpty) return null;
  final stripped = storedHeader.replaceFirst(_trailingAyahMark, '').trim();
  return stripped.isEmpty ? null : stripped;
}
