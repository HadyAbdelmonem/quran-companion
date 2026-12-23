/// Ayah sharing format (SH-01): unmodified canonical text, surah
/// name, ayah number and attribution. Nothing is normalized or
/// retyped; the canonical string is passed through byte-identical.
String formatAyahShare({
  required String canonicalText,
  required String surahName,
  required int ayahNumber,
  required String attribution,
  bool english = false,
}) {
  return english
      ? '$canonicalText\n\n— $surahName, ayah $ayahNumber\n$attribution'
      : '$canonicalText\n\n— $surahName، آية $ayahNumber\n$attribution';
}

/// Attribution line used until the seeded dataset names its exact
/// source/version, at which point the seed's source_version is used.
const defaultAttribution = 'رفيق القرآن';
