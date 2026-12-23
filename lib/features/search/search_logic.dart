/// Search matching (spec §31, D-11).
///
/// The single source of truth is the Rust implementation
/// (`rust/crates/quran_core/src/search.rs`) reached through the
/// flutter_rust_bridge functions in `lib/rust_bridge/api/simple.dart`.
/// This Dart port mirrors it rule-for-rule ONLY as a fallback for
/// contexts where the native bridge is not initialized (unit/widget
/// tests, and never silently in production: [SearchService] tries the
/// bridge first). Both implementations are held to the same test
/// vectors ([SR-01]..[SR-07] logic on synthetic words).
library;

import '../../rust_bridge/api/simple.dart' as bridge;

/// Normalize imlaei search text or a query (§31): remove
/// U+064B..U+065F, U+0670, U+06D6..U+06ED, U+0640; map
/// أ إ آ ٱ→ا, ى→ي, ة→ه, ؤ→و, ئ→ي; collapse spaces.
String normalizeSearchTextDart(String input) {
  final out = StringBuffer();
  var lastWasSpace = true;
  for (final cp in input.runes) {
    if ((cp >= 0x064B && cp <= 0x065F) ||
        cp == 0x0670 ||
        (cp >= 0x06D6 && cp <= 0x06ED) ||
        cp == 0x0640) {
      continue;
    }
    // Phase 9 hardening (mirrors Rust): bidi/zero-width controls
    // dropped, Arabic-Indic digits fold to Latin, punctuation is
    // a word separator.
    if ((cp >= 0x202A && cp <= 0x202E) ||
        (cp >= 0x2066 && cp <= 0x2069) ||
        cp == 0xFEFF ||
        cp == 0x200B) {
      continue;
    }
    var ch = String.fromCharCode(cp);
    ch = switch (ch) {
      'أ' || 'إ' || 'آ' || 'ٱ' => 'ا',
      'ى' => 'ي',
      'ة' => 'ه',
      'ؤ' => 'و',
      'ئ' => 'ي',
      _ when cp >= 0x0660 && cp <= 0x0669 => '${cp - 0x0660}',
      _ when cp >= 0x06F0 && cp <= 0x06F9 => '${cp - 0x06F0}',
      _ => ch,
    };
    if (ch.trim().isEmpty || _searchPunctuation.contains(ch)) {
      if (!lastWasSpace) {
        out.write(' ');
        lastWasSpace = true;
      }
    } else {
      out.write(ch);
      lastWasSpace = false;
    }
  }
  var result = out.toString();
  if (result.endsWith(' ')) result = result.substring(0, result.length - 1);
  return result;
}

const _searchPunctuation = {
  '،',
  '؛',
  '؟',
  '۔',
  '.',
  ',',
  '!',
  '?',
  ':',
  ';',
  '«',
  '»',
  '"',
  "'",
  '(',
  ')',
  '[',
  ']',
  '{',
  '}',
  '…',
  '—',
  '–',
  '-',
  '/',
  '\\',
  '|',
  '•',
  '*',
};

const _particles = {'و', 'ف', 'ب', 'ك', 'ل', 'س'};

/// Whole-word match with attached particles (§31): query words of 3+
/// letters also match text words adding و ف ب ك ل س (incl. pairs);
/// «ال…» also matches «لل…» (two lams only when the next letter is ل).
/// Shorter query words match exactly (SR-06).
bool wordMatchesDart(String queryWord, String textWord) {
  if (queryWord == textWord) return true;
  if (queryWord.runes.length < 3) return false;
  final forms = <String>[queryWord];
  if (queryWord.startsWith('ال')) {
    final rest = queryWord.substring(2);
    forms.add(rest.startsWith('ل') ? 'ل$rest' : 'لل$rest');
  }
  for (final form in forms) {
    if (textWord == form) return true;
    if (textWord.endsWith(form) && textWord.length > form.length) {
      final prefix = textWord.substring(0, textWord.length - form.length);
      if (prefix.runes.length <= 2 &&
          prefix.runes.every(
            (r) => _particles.contains(String.fromCharCode(r)),
          )) {
        return true;
      }
    }
  }
  return false;
}

List<String> _words(String normalized) =>
    normalized.split(' ').where((w) => w.isNotEmpty).toList();

/// Phrase search over raw imlaei texts; matching indices in input
/// (Mushaf) order. Highlighting is whole-ayah (§31).
List<int> searchPhraseDart(String query, List<String> ayahSearchTexts) {
  final qWords = _words(normalizeSearchTextDart(query));
  if (qWords.isEmpty) return const [];
  final hits = <int>[];
  for (var i = 0; i < ayahSearchTexts.length; i++) {
    final tWords = _words(normalizeSearchTextDart(ayahSearchTexts[i]));
    if (tWords.length < qWords.length) continue;
    var found = false;
    for (
      var start = 0;
      start + qWords.length <= tWords.length && !found;
      start++
    ) {
      found = true;
      for (var j = 0; j < qWords.length; j++) {
        if (!wordMatchesDart(qWords[j], tWords[start + j])) {
          found = false;
          break;
        }
      }
    }
    if (found) hits.add(i);
  }
  return hits;
}

/// All-words search: every query word must match some word.
List<int> searchAllWordsDart(String query, List<String> ayahSearchTexts) {
  final qWords = _words(normalizeSearchTextDart(query));
  if (qWords.isEmpty) return const [];
  final hits = <int>[];
  for (var i = 0; i < ayahSearchTexts.length; i++) {
    final tWords = _words(normalizeSearchTextDart(ayahSearchTexts[i]));
    if (qWords.every((qw) => tWords.any((tw) => wordMatchesDart(qw, tw)))) {
      hits.add(i);
    }
  }
  return hits;
}

enum SearchMode { phrase, allWords }

/// Bridge-first search service. The Rust bridge is initialized in
/// `main()`; if it is unavailable (tests), the synced Dart port runs.
class SearchService {
  const SearchService({this.preferBridge = true});
  final bool preferBridge;

  String normalize(String input) {
    if (preferBridge) {
      try {
        return bridge.normalizeSearchText(input: input);
      } catch (_) {
        // Bridge not initialized (tests): fall through to Dart port.
      }
    }
    return normalizeSearchTextDart(input);
  }

  List<int> search(
    String query,
    List<String> ayahSearchTexts,
    SearchMode mode,
  ) {
    if (preferBridge) {
      try {
        final result = mode == SearchMode.phrase
            ? bridge.searchPhrase(
                query: query,
                ayahSearchTexts: ayahSearchTexts,
              )
            : bridge.searchAllWords(
                query: query,
                ayahSearchTexts: ayahSearchTexts,
              );
        return result.toList();
      } catch (_) {
        // Bridge not initialized (tests): fall through to Dart port.
      }
    }
    return mode == SearchMode.phrase
        ? searchPhraseDart(query, ayahSearchTexts)
        : searchAllWordsDart(query, ayahSearchTexts);
  }
}
