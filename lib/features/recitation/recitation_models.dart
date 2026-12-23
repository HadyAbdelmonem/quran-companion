/// Recitation domain types (spec §8/§30, DS-01 v3 screens 10–12,
/// T-20..T-24). Self-check is the mandatory baseline; engine feedback
/// is confidence-aware and never worded as a confirmed error (§8.4).
library;

/// Free practice range (T-23): surah + from-ayah + to-ayah. Structural
/// only — ayah text comes from the seeded content DB when present and
/// is never hard-coded (CT-02 honest-absent state).
class PracticeRange {
  const PracticeRange({
    required this.surah,
    required this.fromAyah,
    required this.toAyah,
  }) : assert(surah >= 1 && surah <= 114),
       assert(fromAyah >= 1),
       assert(toAyah >= fromAyah);

  final int surah;
  final int fromAyah;
  final int toAyah;

  int get ayahCount => toAyah - fromAyah + 1;

  bool containsAyah(int ayah) => ayah >= fromAyah && ayah <= toAyah;

  PracticeRange copyWith({int? surah, int? fromAyah, int? toAyah}) {
    final s = surah ?? this.surah;
    var from = fromAyah ?? this.fromAyah;
    var to = toAyah ?? this.toAyah;
    if (from < 1) from = 1;
    if (to < from) to = from;
    return PracticeRange(surah: s.clamp(1, 114), fromAyah: from, toAyah: to);
  }

  @override
  bool operator ==(Object other) =>
      other is PracticeRange &&
      other.surah == surah &&
      other.fromAyah == fromAyah &&
      other.toAyah == toAyah;

  @override
  int get hashCode => Object.hash(surah, fromAyah, toAyah);
}

/// Self grade on the summary (screen 12): جيد / متردد / نسيت.
enum SessionGrade {
  good('good', 'جيد', 'Good'),
  hesitant('hesitant', 'متردد', 'Hesitant'),
  forgot('forgot', 'نسيت', 'Forgot');

  const SessionGrade(this.id, this.labelAr, this.labelEn);
  final String id;
  final String labelAr;
  final String labelEn;
  String label({required bool english}) => english ? labelEn : labelAr;

  static SessionGrade? fromId(String? id) =>
      values.where((g) => g.id == id).firstOrNull;
}

/// v1 engine categories only (§30): omission, substitution, addition,
/// skipped passage. Pronunciation/Tajweed stays behind its flag (D-13).
enum FlagCategory {
  omission('possible_omission', 'كلمة قد تكون ناقصة', 'A word may be missing'),
  substitution(
    'possible_substitution',
    'كلمة قد تكون مختلفة',
    'A word may differ',
  ),
  addition('possible_addition', 'كلمة قد تكون زائدة', 'A word may be extra'),
  skippedPassage(
    'possible_skipped_passage',
    'آيات قد تكون تُخطّيت',
    'Ayahs may have been skipped',
  ),
  selfMark('self_mark', 'علّمتها بنفسك للمراجعة', 'You marked it for review'),
  uncertain('uncertain', 'غير مؤكد', 'Uncertain');

  const FlagCategory(this.id, this.labelAr, this.labelEn);
  final String id;
  final String labelAr;
  final String labelEn;
  String label({required bool english}) => english ? labelEn : labelAr;

  static FlagCategory fromId(String? id) =>
      values.where((c) => c.id == id).firstOrNull ?? FlagCategory.uncertain;

  /// Tilawa checker error classes → spec §8.4 categories. Unknown
  /// classes degrade to uncertain, never to a mistake claim.
  static FlagCategory fromEngineClass(String errorClass) =>
      switch (errorClass) {
        'omitted_word' => FlagCategory.omission,
        'wrong_word' => FlagCategory.substitution,
        'added_word' => FlagCategory.addition,
        'skipped_passage' => FlagCategory.skippedPassage,
        _ => FlagCategory.uncertain,
      };
}

/// Confidence floor: below this an engine observation is «غير مؤكد»
/// (uncertain), never a mistake (RC-02, §8.4). Matches the Tilawa
/// session-policy default documented in tilawa_sdk 2.5.1.
const double kMinFlagConfidence = 0.6;

/// One flagged position in a session summary (T-21): by ayah (and word
/// position when known), replayable from [startOffsetMs] when timing
/// is available, dismissible by the user (§8.4).
class SessionFlag {
  const SessionFlag({
    this.eventId,
    required this.category,
    required this.surah,
    required this.ayah,
    this.wordIndex,
    this.confidence,
    this.startOffsetMs,
    this.endOffsetMs,
    this.dismissed = false,
    this.uncertain = false,
  });

  final int? eventId;
  final FlagCategory category;
  final int surah;
  final int ayah;

  /// 1-based word position inside the ayah, when known.
  final int? wordIndex;
  final double? confidence;
  final int? startOffsetMs;
  final int? endOffsetMs;
  final bool dismissed;

  /// True when confidence/state made this «غير مؤكد» — shown apart
  /// from review positions and never counted as a mistake (RC-02).
  final bool uncertain;

  bool get isMistakeClaim => !uncertain && !dismissed;

  SessionFlag copyWith({int? eventId, bool? dismissed}) => SessionFlag(
    eventId: eventId ?? this.eventId,
    category: category,
    surah: surah,
    ayah: ayah,
    wordIndex: wordIndex,
    confidence: confidence,
    startOffsetMs: startOffsetMs,
    endOffsetMs: endOffsetMs,
    dismissed: dismissed ?? this.dismissed,
    uncertain: uncertain,
  );
}

/// Classify one raw engine observation (RC-02): low confidence, an
/// `uncertain`/`resolved` engine state, or an unknown class all yield
/// an uncertain flag — never a mistake. Wording stays «قد تكون…».
SessionFlag classifyEngineEvent({
  required String errorClass,
  required String state,
  required double confidence,
  required int surah,
  required int ayah,
  int? wordIndex,
  int? startOffsetMs,
  int? endOffsetMs,
}) {
  final category = FlagCategory.fromEngineClass(errorClass);
  final uncertain =
      confidence < kMinFlagConfidence ||
      state == 'uncertain' ||
      state == 'resolved' ||
      category == FlagCategory.uncertain;
  return SessionFlag(
    category: uncertain ? FlagCategory.uncertain : category,
    surah: surah,
    ayah: ayah,
    wordIndex: wordIndex,
    confidence: confidence,
    startOffsetMs: startOffsetMs,
    endOffsetMs: endOffsetMs,
    uncertain: uncertain,
  );
}

/// Arabic count grammar for flagged positions (T-05).
String positionsLabelAr(int n, String Function(int) digits) => switch (n) {
  0 => 'لا مواضع',
  1 => 'موضع واحد',
  2 => 'موضعان',
  >= 3 && <= 10 => '${digits(n)} مواضع',
  _ => '${digits(n)} موضعًا',
};

/// Elapsed recording time mm:ss with Arabic-Indic digits (T-20).
String elapsedLabelAr(Duration d, String Function(int) digits) {
  final m = d.inMinutes;
  final s = d.inSeconds % 60;
  return '${digits(m)}:${digits(s).padLeft(2, '٠')}';
}
