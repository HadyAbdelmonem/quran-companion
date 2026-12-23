# رفيق القرآن — Quran Companion

تطبيق كامل للقرآن الكريم لأندرويد وآيفون: مصحف المدينة برواية حفص،
قراءة وورد يومي وخطط ختمة، صوتيات قابلة للتنزيل، حفظ ومراجعة،
تسميع محلي على الجهاز، وأذكار — كل ده من غير حساب، ومن غير سيرفر،
ومن غير إنترنت للوظائف الأساسية.

A complete Qur'an companion for Android and iOS: Madinah Mushaf
(Hafs), daily wird and khatma plans, downloadable recitations,
memorization and revision, on-device recitation practice, and adhkar.
No account, no backend, no analytics; core features work offline.

## الحالة الحالية — Current status

**المراحل 0–10 منجزة محليًا (23 ديسمبر 2026)، دون أي نشر أو رفع.**
التطبيق كامل البنية (قارئ/ورد/ختمة/صوت/تسميع ذاتي ومحرك خلف
بوابات/حفظ/أذكار/تذكيرات/إنجليزي) لكنه **غير جاهز للنشر العام**:
محتوى المصحف الرسمي وترخيص الصوت وبذرة الأذكار وفحوصات الجهاز
وقرارات صاحب المشروع لسه عوائق — الحكم الكامل في
`docs/phase7/ملخص-المرحلة-7.md`.

Phases 0–10 are complete locally (23 Dec 2026), nothing published
or pushed. The app is structurally complete but **not ready for
public release**: official Mushaf content, audio licence, adhkar
seed, device gates and owner decisions remain blockers. See
`PROJECT_STATUS.md`.

## المواصفة — Specification

المرجع الوحيد هو [`MASTER_SPECIFICATION.md`](MASTER_SPECIFICATION.md)
(نسخة v4.1 المعتمدة 23 ديسمبر 2026). القرارات المقفولة: Flutter +
Rust، أندرويد وآيفون، مصحف المدينة حفص، عمل دون إنترنت، لا حساب
ولا سيرفر ولا تحليلات، صوت لكل آية قابل للتنزيل (الحصري والمنشاوي
مرتل)، تسميع محلي مرشحه Tilawa مع بديل تسميع ذاتي دائمًا.

## التقنية — Stack (verified in Phase 0, built Phases 1–7)

- Flutter + Dart (واجهة عربية RTL أولًا + إنجليزي)
- Rust core عبر `flutter_rust_bridge` (سلامة النص، البحث، جدولة المراجعة)
- Drift + SQLite محليًا، Riverpod، GoRouter
- الحد الأدنى الافتراضي: Android API 24 / iOS 15 (D-06)
- الإصدارات المثبتة بالدليل في `docs/phase0/TOOLCHAIN_MATRIX.md`

## التشغيل — Setup

- ويندوز (جهاز صاحب المشروع): `docs/setup-windows-ar.md` خطوة بخطوة.
- الملفات الثنائية (٤٠ أيقونة PNG بهوية DS-01: نجمة ثمانية ومصحف
  مفتوح) لا تسافر مباشرة في رفع اللقطة النصي؛ لها مرايا نصية
  base64 في `binary-mirrors/` مع بصمات SHA-256، وبعد أي clone
  شغّل `python3 tool/restore_binaries.py` قبل البناء لاسترجاعها
  بايت-ببايت — CI بيعمل كده تلقائيًا. توليد الأيقونات من مصدرها
  الهندسي: `python3 tool/generate_icons.py`.
- البناء الرسمي على CI (لينكس لأندرويد، ماك سحابي لآيفون من غير
  توقيع)؛ التفاصيل في المواصفة §42.
- الفحص الموحد: `bash tool/verify.sh` (§35) —
  تنسيق/تحليل/اختبارات Flutter وRust وبايثون وتدقيق أمان/خصوصية
  وتراخيص؛ بناء أندرويد يحتاج SDK platform 37، وiOS يحتاج ماك CI.

## حدود مهمة — Limitations (honest)

- التسميع بالذكاء الاصطناعي مساعد تدريب فقط، لا يغني عن معلم مؤهل،
  ومش هيتفعّل إلا بعد اجتياز بوابات التحقق في المواصفة §30؛ البديل
  الدائم هو التسميع الذاتي.
- التفسير والترجمة مش في النسخة الأولى (§38).
- النشر العام متوقف على تراخيص الصوت والمحتوى والأذكار (§43/§44).
- الريبو حاليًا عام وبدون رخصة كود (كل الحقوق محفوظة) لحد قرار
  صاحب المشروع (D-19/D-24).

## التوثيق — Documentation map

| الملف | فيه إيه |
|---|---|
| `MASTER_SPECIFICATION.md` | المواصفة الكاملة v4.1 |
| `PROJECT_STATUS.md` | المرحلة الحالية والعوائق والخطوات الجاية |
| `TASKS.md` | مهام المراحل بمعرّفات ثابتة وحالة كل مهمة |
| `LICENSES.md` | جرد تراخيص كل مكتبة وأصل |
| `HUMAN_TASKS.md` | اللي محتاجينه من صاحب المشروع |
| `AGENTS.md` | قواعد الشغل لأي وكيل برمجة |
| `docs/phase0/` … `docs/phase10/` | تقارير وملخصات المراحل بالعربي |
| `docs/owner/` | أدلة صاحب المشروع خطوة بخطوة: أرشيف المصحف، خطابات الإذن، تجربة الموبايل والتسميع، أول رفع وCI |
| `docs/improvement/` | دورات التحسين المستمرة: تدقيق parity وملخصات عربية |
| `docs/release/` | مسودات الإصدار: خصوصية/متاجر/توقيع/أول رفع (غير منشورة) |
| `docs/security/` | قوائم سماح الأذونات والشبكة (PR-01/PR-03) |
| `docs/decisions/` | سجلات القرارات المعمارية ADR |
| `docs/testing/VERIFICATION_REPORT.md` | حالة كل معيار قبول |
