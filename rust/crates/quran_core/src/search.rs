//! Search normalization and matching, spec §31.
//!
//! One function normalizes both index and query. Matching is whole
//! normalized words, allowing attached particles for query words of
//! 3+ letters, and «ال…» also matches «لل…».

/// Normalize imlaei search text or a query (spec §31):
/// remove U+064B..=U+065F, U+0670, U+06D6..=U+06ED, U+0640;
/// map أ إ آ ٱ -> ا, ى -> ي, ة -> ه, ؤ -> و, ئ -> ي; collapse spaces.
pub fn normalize_search_text(input: &str) -> String {
    let mut out = String::with_capacity(input.len());
    let mut last_was_space = true; // also trims leading space
    for ch in input.chars() {
        let cp = ch as u32;
        if (0x064B..=0x065F).contains(&cp)
            || cp == 0x0670
            || (0x06D6..=0x06ED).contains(&cp)
            || cp == 0x0640
        {
            continue;
        }
        // Phase 9 hardening: bidi/zero-width controls never reach
        // matching (pasted queries), Arabic-Indic digits fold to
        // Latin, and punctuation is a word separator so a query
        // typed with «،» or «؟» still matches whole words.
        if (0x202A..=0x202E).contains(&cp)
            || (0x2066..=0x2069).contains(&cp)
            || cp == 0xFEFF
            || cp == 0x200B
        {
            continue;
        }
        let mapped = match ch {
            'أ' | 'إ' | 'آ' | 'ٱ' => 'ا',
            'ى' => 'ي',
            'ة' => 'ه',
            'ؤ' => 'و',
            'ئ' => 'ي',
            '٠'..='٩' => char::from_digit(cp - 0x0660, 10).unwrap_or(ch),
            '۰'..='۹' => char::from_digit(cp - 0x06F0, 10).unwrap_or(ch),
            other => other,
        };
        if mapped.is_whitespace() || is_search_punctuation(mapped) {
            if !last_was_space {
                out.push(' ');
                last_was_space = true;
            }
        } else {
            out.push(mapped);
            last_was_space = false;
        }
    }
    if out.ends_with(' ') {
        out.pop();
    }
    out
}

fn is_search_punctuation(ch: char) -> bool {
    matches!(
        ch,
        '،' | '؛'
            | '؟'
            | '۔'
            | '.'
            | ','
            | '!'
            | '?'
            | ':'
            | ';'
            | '«'
            | '»'
            | '"'
            | '\''
            | '('
            | ')'
            | '['
            | ']'
            | '{'
            | '}'
            | '…'
            | '—'
            | '–'
            | '-'
            | '/'
            | '\\'
            | '|'
            | '•'
            | '*'
    )
}

const PARTICLES: [char; 6] = ['و', 'ف', 'ب', 'ك', 'ل', 'س'];

/// Does one normalized text word match one normalized query word?
///
/// - Exact match always counts.
/// - Query words shorter than 3 letters match exactly only
///   (so «له» does not match «لله», SR-06).
/// - Query words of 3+ letters also match a text word that adds
///   attached particles (و ف ب ك ل س, including pairs such as وب),
///   so «الصلاة» matches «والصلاة» (SR-05).
/// - «ال…» also matches «لل…»: «الله» matches «لله» (SR-07). When the
///   letter after «ال» is ل, the contracted form has two lams only.
///   The لل-form may itself carry attached particles (e.g. «ولله»).
pub fn word_matches(query_word: &str, text_word: &str) -> bool {
    if query_word == text_word {
        return true;
    }
    if query_word.chars().count() < 3 {
        return false;
    }
    // Candidate forms of the query word as it may appear in text.
    let mut forms: Vec<String> = vec![query_word.to_string()];
    if let Some(rest) = query_word.strip_prefix("ال") {
        // «الله» -> «لله», «الليل» -> «لليل» (two lams only when the
        // letter after «ال» is ل), «الكتاب» -> «للكتاب».
        if rest.starts_with('ل') {
            forms.push(format!("ل{rest}"));
        } else {
            forms.push(format!("لل{rest}"));
        }
    }
    for form in &forms {
        if text_word == form {
            return true;
        }
        if let Some(prefix) = text_word.strip_suffix(form.as_str()) {
            if !prefix.is_empty()
                && prefix.chars().count() <= 2
                && prefix.chars().all(|c| PARTICLES.contains(&c))
            {
                return true;
            }
        }
    }
    false
}

fn words(normalized: &str) -> Vec<&str> {
    normalized.split(' ').filter(|w| !w.is_empty()).collect()
}

/// Phrase search: query words must appear consecutively, in order.
/// `ayah_search_texts` are raw imlaei texts; returns matching indices
/// in Mushaf (input) order. Highlighting is whole-ayah (§31).
pub fn search_phrase(query: &str, ayah_search_texts: &[String]) -> Vec<u32> {
    let q = normalize_search_text(query);
    let q_words = words(&q);
    if q_words.is_empty() {
        return Vec::new();
    }
    let mut hits = Vec::new();
    for (i, text) in ayah_search_texts.iter().enumerate() {
        let t = normalize_search_text(text);
        let t_words = words(&t);
        if t_words.len() < q_words.len() {
            continue;
        }
        let found = t_words.windows(q_words.len()).any(|window| {
            window
                .iter()
                .zip(q_words.iter())
                .all(|(tw, qw)| word_matches(qw, tw))
        });
        if found {
            hits.push(i as u32);
        }
    }
    hits
}

/// All-words search: every query word must match some word in the ayah.
pub fn search_all_words(query: &str, ayah_search_texts: &[String]) -> Vec<u32> {
    let q = normalize_search_text(query);
    let q_words = words(&q);
    if q_words.is_empty() {
        return Vec::new();
    }
    let mut hits = Vec::new();
    for (i, text) in ayah_search_texts.iter().enumerate() {
        let t = normalize_search_text(text);
        let t_words = words(&t);
        if q_words
            .iter()
            .all(|qw| t_words.iter().any(|tw| word_matches(qw, tw)))
        {
            hits.push(i as u32);
        }
    }
    hits
}

#[cfg(test)]
mod tests {
    use super::*;

    // NOTE: test strings below are search-query words and synthetic
    // fragments from the spec's own acceptance examples (§28/§31),
    // never canonical Qur'an text typed from memory.
    #[test]
    fn sr_normalize_strips_diacritics_and_maps_letters() {
        assert_eq!(normalize_search_text("إبراهيم"), "ابراهيم");
        assert_eq!(normalize_search_text("  الصلاةُ  "), "الصلاه");
        assert_eq!(normalize_search_text("قل   هو"), "قل هو");
    }

    #[test]
    fn phase9_punctuation_digits_and_bidi_controls() {
        assert_eq!(normalize_search_text("كتاب، قلم؟"), "كتاب قلم");
        assert_eq!(normalize_search_text("صفحة ٤٢"), "صفحه 42");
        assert_eq!(normalize_search_text("\u{202E}كتاب\u{FEFF}"), "كتاب");
        let texts = vec!["synthetic one two".to_string()];
        assert_eq!(search_phrase("one, two!", &texts), vec![0]);
    }

    #[test]
    fn sr_05_attached_waw_matches() {
        assert!(word_matches("الصلاه", "والصلاه"));
        assert!(word_matches("الصلاه", "وبالصلاه"));
        assert!(!word_matches("الصلاه", "فالصلاهx"));
    }

    #[test]
    fn sr_06_short_word_exact_only() {
        assert!(!word_matches("له", "لله"));
        assert!(word_matches("له", "له"));
    }

    #[test]
    fn sr_07_allah_matches_lillah() {
        assert!(word_matches("الله", "لله"));
        assert!(word_matches("الله", "ولله"));
        assert!(word_matches("الليل", "لليل"));
        assert!(word_matches("الكتاب", "للكتاب"));
    }

    #[test]
    fn sr_phrase_and_all_words() {
        let texts = vec![
            "synthetic one two three".to_string(),
            "synthetic three two one".to_string(),
        ];
        assert_eq!(search_phrase("one two", &texts), vec![0]);
        assert_eq!(search_all_words("one three", &texts), vec![0, 1]);
        assert!(search_phrase("", &texts).is_empty());
    }
    #[test]
    fn cycle2_normalize_idempotent_and_empty_queries() {
        for sample in [
            "كِتَابٌ مُدَرَّسَةٌ",
            "  أ إ آ ٱ ى ة ؤ ئ  ",
            "\u{064B}\u{064C}\u{0651}",
            "a  b\tc\nd",
            "",
            "   ",
        ] {
            let once = normalize_search_text(sample);
            assert_eq!(normalize_search_text(&once), once, "{sample:?}");
        }
        let texts = vec!["كتاب مدرسة".to_string()];
        assert!(search_phrase("\u{064B}\u{064C}", &texts).is_empty());
        assert!(search_all_words("   ", &texts).is_empty());
        assert!(search_phrase("", &texts).is_empty());
    }
}
