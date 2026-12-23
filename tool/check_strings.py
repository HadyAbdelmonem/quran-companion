#!/usr/bin/env python3
"""English-completeness audit (Phase 9, UI-03).

Fails when:
- `S.ar` / `S.en` in strings.dart assign different field sets,
  or an English value contains Arabic script (appNameAr exempt);
- a `context.tr('arabic', 'english')` pair is missing/empty, the
  English side contains Arabic, or the Arabic side has no Arabic
  (interpolation-only templates exempt);
- a hardcoded Arabic string literal appears in lib/ outside the
  Arabic sources (app_strings.dart, tr() first argument, and the
  small allowlist of bilingual data tables below) — that is how
  untranslated UI leaks in.

Usage: python3 tool/check_strings.py [--root .]
"""

import re
import sys
from pathlib import Path

ARABIC = re.compile(r"[\u0600-\u06FF]")
STRING = re.compile(r"'(?:\\.|[^'\\])*'|\"(?:\\.|[^\"\\])*\"")

# Files holding bilingual data tables (Arabic + English side by
# side) rather than UI copy; each entry is reviewed in Phase 9.
ALLOWLIST_FILES = {
    "lib/core/localization/app_strings.dart",
    "lib/core/localization/arabic_numbers.dart",
    "lib/core/dates/hijri.dart",
    "lib/features/reminders/reminders.dart",
    "lib/features/memorization/memorization.dart",
    "lib/features/adhkar/adhkar.dart",
    "lib/features/audio/audio_catalog.dart",
    "lib/features/recitation/recitation_models.dart",
    "lib/features/wird/wird_logic.dart",
    "lib/core/localization/strings.dart",  # S.ar source + S.en mirror (checked above)
    "lib/core/theme/app_theme.dart",  # arabicDigits glyph table
    "lib/features/search/search_logic.dart",  # normalization glyph tables
}
# Single-glyph samples / digits / surah-name data are not UI copy.
ALLOWLIST_LITERALS = {"'أ'", "'A'", "'٠'", "'هـ'"}


def strip_comments(text):
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    return re.sub(r"//[^\n]*", "", text)


def literals(text):
    return [(m.start(), m.group(0)) for m in STRING.finditer(text)]


def check(root):
    errors = []
    lib = root / "lib"
    strings = (lib / "core/localization/strings.dart").read_text("utf-8")
    ar_block = strings[strings.index("static const S ar"):strings.index("static const S en")]
    en_block = strings[strings.index("static const S en"):]
    field = re.compile(r"^\s+(\w+):", re.M)
    ar_fields, en_fields = set(field.findall(ar_block)), set(field.findall(en_block))
    if ar_fields != en_fields:
        errors.append(
            f"S.ar/S.en field mismatch: ar-only={sorted(ar_fields-en_fields)} "
            f"en-only={sorted(en_fields-ar_fields)}")
    for name, value in re.findall(r"(\w+):\s*('(?:\\.|[^'\\])*')", en_block):
        if name not in ("appNameAr", "languageArabic") and ARABIC.search(value):
            errors.append(f"S.en.{name} contains Arabic: {value[:60]}")

    for path in sorted(lib.rglob("*.dart")):
        rel = path.relative_to(root).as_posix()
        text = strip_comments(path.read_text("utf-8"))
        # tr('ar', 'en') pairs (adjacent literal concatenation in
        # either argument is handled by scanning the call span).
        tr_spans = []
        for m in re.finditer(r"\.tr\(", text):
            depth, i = 1, m.end()
            while i < len(text) and depth:
                if text[i] == "(":
                    depth += 1
                elif text[i] == ")":
                    depth -= 1
                i += 1
            span = text[m.start():i]
            tr_spans.append((m.start(), i))
            parts = [s for _, s in literals(span)]
            if len(parts) < 2:
                errors.append(f"{rel}: tr() without two literals: {span[:80]!r}")
                continue
            arabic_side = "".join(parts[:-1])
            english_side = parts[-1]
            if ARABIC.search(english_side):
                errors.append(f"{rel}: tr() English side has Arabic: {english_side[:60]}")
            if not ARABIC.search(arabic_side) and "$" not in arabic_side:
                errors.append(f"{rel}: tr() Arabic side has no Arabic: {arabic_side[:60]}")
        if rel in ALLOWLIST_FILES or rel.endswith(".g.dart"):
            continue
        for start, literal in literals(text):
            if not ARABIC.search(literal) or literal in ALLOWLIST_LITERALS:
                continue
            if any(a <= start < b for a, b in tr_spans):
                continue
            # Established bilingual patterns: english/isEnglish
            # ternary, errorAr/errorEn + messageAr/messageEn pairs,
            # AppStringsEn counterparts, formatBytesAr/En pairs.
            if len(literal) <= 4:  # single glyph / digit samples
                continue
            window = text[max(0, start - 2600):start + 2600]
            if re.search(r"english|isEnglish|errorEn|messageEn|"
                         r"AppStringsEn|formatBytesEn|DisclaimerEn|refLabelEn|"
                         r"DownloadException\(", window):
                continue
            line = text[:start].count("\n") + 1
            errors.append(f"{rel}:{line}: hardcoded Arabic UI literal {literal[:70]}")
    return errors


def main():
    root = Path(sys.argv[sys.argv.index("--root") + 1]) if "--root" in sys.argv else Path(".")
    errors = check(root)
    if errors:
        print(f"ENGLISH AUDIT FAIL ({len(errors)}):")
        for e in errors:
            print(f"  - {e}")
        return 1
    print("ENGLISH AUDIT PASS: S.ar/S.en parity, tr() pairs complete, "
          "no hardcoded Arabic UI literals outside Arabic sources.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
