# DS-01 v4 parity audit — Cycle 1 (23 Dec 2026)

Compared every screen in the v4 mockup
(`نماذج-تصميم-رفيق-القرآن-DS01-v4.html`, owner-approved design line
v3→v4) against the implemented Flutter screens: labels, layout
order, colour tokens, calm wird, states. Local only; no push.

## Tokens — exact match

All v4 CSS variables equal `lib/core/theme/app_theme.dart`
(`AppColors`): paper `#FAF6EC/#FFFDF6/#F1E9D6`, ink `#1C1B18`,
primary `#1F4D3A`, deep `#143527`, gilt `#B08D57` (decoration only),
gilt-deep `#8A6D3B`, rule `#D8CDB2/#E4DAC2`, success `#276B45`,
error `#A93226`; dark paper `#121512/#1B201B/#232923`, ink
`#ECE7DA`, primary `#8CC3A6`, gilt `#C9A86A`, rule `#39413A`,
success `#6BBF8E`, error `#E57368`. Radii: card 12, sheet 16,
control 10, chip 999. Nav label 13, min tap target 48. The wird
card is the calm beige well (`.well`) in both. Font: IBM Plex Sans
Arabic named but not yet bundled (T-38, needs documented font
file); Qur'an text font comes with the dataset (D-02) — both
honest waiting states, not divergences.

## Screen-by-screen

| v4 screen | Implemented | Result |
|---|---|---|
| الرئيسية (greeting, ayah of day, wird ٣/٥, stats, revision, adhkar, khatma) | `home_screen.dart` same order; continue-reading card between ayah-of-day and wird (§37.5) | match; greeting is صباح/مساء الخير by hour (T-review) instead of mockup السلام عليكم/أهلًا بك — intentional, see below |
| المصحف (search, السور/الأجزاء/الأحزاب, favorites, jump) | `mushaf_screen.dart` | match |
| القارئ (plate, search/play/bookmark/jump, immersive, pager ٢٩٤/٦٠٤) | `reader_screen.dart` | match; pager overflowed at 200%/360dp — **fixed Cycle 1** (Wrap) |
| بطاقة الآية (استماع/علامة/ملاحظة/احفظها/نسخ/مشاركة) | ayah sheet in reader | match |
| الصوتيات + إدارة التنزيلات + يُشغَّل الآن | `audio_screen.dart`, mini-player | match; size shown before download, licence notice shown |
| المشغّل (repeat ayah/range, pause ٠/٢/٥, speed) | `player_screen.dart` | match |
| التسميع + التسجيل + ملخص + حالات | `recitation_screen.dart` | match; surah dropdown crashed layout at 200% — **fixed Cycle 1** |
| الحفظ والمراجعة + إنجازات + هدف جديد | `memorization_screen.dart` | match in structure; achievement set differs — intentional (below) |
| أذكار الصباح (chips, counter ring, target, reset, next) | `adhkar_screen.dart` | match; category set/order differs — intentional (below); content waiting state honest |
| إعداد الورد والختمة + خطة جديدة | `wird_setup_screen.dart` | match |
| العلامات والملاحظات | `bookmarks_screen.dart` | match |
| بحث في الآيات (phrase/all-words, empty state) | `search_screen.dart` | match; English result count used Arabic grammar — **fixed Cycle 1** |
| المزيد | `more_screen.dart` | one extra item (إعداد الورد والختمة) — intentional entry point for T-47 screen |
| الإعدادات + الخصوصية + التخزين + مسح | `settings_screen.dart`, `storage_screen.dart` | match; reminders are 5 types with days/times (D-15/T-48) vs mockup 3 rows — spec-driven |
| حول + التراخيص | `about_screen.dart` | match; long trailing value crashed at 200% — **fixed Cycle 1** (subtitle) |
| التعريف الأول + حالات أول استخدام | `onboarding_screen.dart`, empty/loading/error/offline states | match |
| English home | LTR strings | match (Good morning/evening vs mockup Welcome — same greeting decision) |
| ملاحظة / مسح / انتقال حوارات | dialogs | match; delete dialog lists scope (T-32) |

## Intentional / spec-driven differences (not defects)

1. **Greeting**: صباح الخير/مساء الخير by hour + morning/evening
   adhkar shortcut share the split (T-10); mockup shows a static
   السلام عليكم/أهلًا بك. Owner can reverse this in one line
   (`greetingAr` in `lib/core/dates/hijri.dart`).
2. **Adhkar categories**: implemented الصباح/المساء/بعد الصلاة/
   عامة/النوم (spec §11 general + T-28 sleep); mockup chips show
   الصباح/المساء/النوم/بعد الصلاة only.
3. **Achievements**: implemented set is §37.3 exactly (first wird,
   7/30/100 reading days, first juz, first khatma); mockup also
   shows ٣٠ يومًا متتاليًا and أول سورة محفوظة, which §37.3 does
   not define — not invented.
4. **Reminders**: 5 types, multiple rows, weekday mask, quiet
   hours skip/defer (D-15/T-48/§45); mockup shows 3 single rows.
5. **More menu**: extra إعداد الورد والختمة entry (T-47 screen
   needs a home; also linked from home).
6. **Example numbers** in the mockup (٢٩٤، ٤٢ ميجا، ٧٠ سورة) are
   layout examples; the app derives every number from real data
   (T-08) and shows honest empty states while content is BLOCKED.
7. **Icon/brand board** in v4 is a design board, not an app
   screen; launcher icon remains a release task.

## Fixed in Cycle 1 (with widget tests)

- Reader pager overflow at 200% text / 360dp.
- Recitation surah dropdown `Trailing widget consumes the entire
  tile width` crash at 200%.
- About rows same crash at 200%.
- Search results count in English used Arabic count grammar.
- All remaining screens now covered at 200%/360dp both languages
  (`test/widget/cycle1_widget_test.dart`); DS-02 device
  TalkBack/VoiceOver stays PENDING_HUMAN.
