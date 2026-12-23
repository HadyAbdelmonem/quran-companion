# أدوات المحتوى — خط بذر المصحف (Phase 2)

المرجع: المواصفة §5 و§26.1 و§39 و§44، ونتائج Phase 0 في
`docs/phase0/CONTENT_SOURCE.md`. **الحالة الحالية: BLOCKED** — رابط
مطوري مجمع الملك فهد 404 و`data/source/` فارغ، فلا يوجد نص مصحف في
التطبيق، والواجهة تعرض «المحتوى بانتظار المصدر الرسمي» بصدق. لا
يُستبدل المصدر بصمت أبدًا، ولا يُكتب نص قرآن من الذاكرة.

## لما يوصل الأرشيف الرسمي من صاحب المشروع

1. فكّ الأرشيف وحط ملفاته في `data/source/` (أو مرّر ملف `.zip`
   مباشرة بـ`--source`). المجلد ده مستثنى من git.
2. الملفات المتوقعة (حقول Hafs v18 الموثقة في CONTENT_SOURCE §2.2؛
   أي إصدار أحدث يتراجع حقل حقل قبل الاستخدام):
   - صفوف الآيات CSV أو JSON بالحقول: `id`، `jozz`، `sora`
     (أو `sora_no`)، `sora_name_ar`، `sora_name_en`، `page`،
     `line_start`، `line_end`، `aya_no`، `aya_text` (نص العرض؛
     D-02 يسميه `aya_text_unicode` — السكربت يقبل الاسمين ويسجل
     الربط صراحة في تقرير المصدر)، `aya_text_emlaey` (نص البحث §31).
   - `basmala_headers.json` بصيغة
     `{"source": "…", "headers": {"2": "…", …, "114": "…"}}`:
     عناوين بسملة بصيغة المصدر المتوافقة مع خط البيانات (§26.1)،
     من غير عنوان لسورة 1 و9، ومن غير علامة رقم آية، وبصيغة الشدة
     على الباء لسورة 95 و97. غياب أي عنوان = فشل صريح، ونسخ 1:1
     لكل السور ممنوع ولا يعدّي فحص 95/97.
   - حدود الأحزاب: البيانات مفيهاش حقل حزب، فتيجي من بيانات Tanzil
     الوصفية (D-02) في ملف JSON بصيغة
     `{"hizb_quarters": [[surah, ayah], …]}` بعدد 240 بداية ربع حزب
     بترتيب المصحف، ويمرر بـ`--tanzil-metadata`.
3. شغّل:

```bash
python3 tool/content_pipeline.py \
  --source data/source \
  --source-version "<الإصدار الرسمي كما هو مكتوب في المصدر>" \
  --tanzil-metadata data/source/hizb_quarters.json \
  --tanzil-text data/source/tanzil.txt   # اختياري: مقارنة فقط
```

السكربت يتحقق: CT-01 (114 سورة، 6236 آية، 30 جزء، 60 حزب، 604
صفحة)، CT-03 (نقاط ربط الصفحات)، CT-06 (قواعد البسملة)، ترتيب
وعدم تكرار واتصال ترقيم الآيات، وبصمة SHA-256 لكل آية وللمجموعة
كلها. الناتج: `assets/content/seed.json` (يقرأه التطبيق عند أول
تشغيل ويبذر قاعدة Drift) وتقرير مصدر في `docs/content-provenance/`.
نص Tanzil للمقارنة فقط (§44): الفروق تتعد وتتبلغ، ولا تتعرض ولا
تصحح النص أبدًا.

4. تحقق السلامة (CT-04 — تغيير حرف واحد يفشّله):

```bash
python3 tool/check_content_integrity.py            # على البذرة المشحونة
python3 tool/check_content_integrity.py --require-seed  # في CI الإصدار
```

من غير بذرة، السكربت بيقول BLOCKED صراحة ويرجع 0 عشان
`tool/verify.sh` يكمل أثناء حظر المحتوى من غير ما يدّعي نجاحًا.

## اختبارات الخط

```bash
python3 tool/test_content_pipeline.py
```

14 اختبارًا على بيانات اصطناعية مولّدة («نص اختبار…»، للاختبار فقط،
لا تُشحن أبدًا): منطق التحقق كله، قواعد البسملة، كشف تغيير حرف
(CT-04)، تعيين الأحزاب، مقارنة Tanzil، ورفض كتابة البذرة
الاصطناعية داخل `assets/`. وضع `--synthetic-test` في سكربت البذر
للاختبارات بس ويرفض أي مخرج داخل `assets/`.

## ما يتبقى بعد وصول المصدر

CT-05 (مقارنة 20 صفحة بمصحف مطبوع — HUMAN)، خط حفص من نفس إصدار
البيانات بلا تعديل (D-02)، ومراجعة ترخيص النص/الخط في `LICENSES.md`
قبل أي نشر.

## بذرة الأذكار القرآنية (Phase 6، D-16)

مراجع فقط — لا نص ذكر/حديث/قرآن في البذرة أبدًا. القائمة تيجي من
مصدر يوفّره أو يعتمده صاحب المشروع (D-05/AD-03)، والتحقق:

```bash
python3 tool/adhkar_seed_pipeline.py قائمة-المراجع.json \
  --ayah-counts counts.json \
  --out assets/content/adhkar_seed.json
python3 tool/test_adhkar_seed_pipeline.py   # 8 اختبارات اصطناعية موسومة
```

كل عنصر: `surah_id`، `start_ayah`، `end_ayah`، `repeat_count`،
`category`، `source_reference` (إلزامي AD-02)، ومع المستند مصدر
وترخيص ومراجع وإصدار (provenance). أي حقل نصي يرفض البذرة كلها.
التطبيق يستوردها عند التشغيل ويحلّ النص من جدول `ayahs`؛ من غير
محتوى مصحف أو من غير بذرة معتمدة تفضل حالة الانتظار الصادقة.

## أيقونات DS-01 ومرايا الثنائيات (Phase 8)

```bash
python3 tool/generate_icons.py            # توليد 40 PNG من الهندسة
python3 tool/restore_binaries.py --update # تحديث المرايا بعد أي تغيير ثنائي
python3 tool/restore_binaries.py          # استرجاع الثنائيات بايت-ببايت
python3 tool/restore_binaries.py --check --require-present  # فحص التزامن
python3 tool/test_icons_binaries.py       # 14 اختبار أيقونة/مرايا
```

الموصل نصي فقط فالثنائيات بتسافر مرايا base64 في `binary-mirrors/`
مع مانيفست SHA-256؛ الحكم والإجراء في `docs/phase8/BINARY_UPLOAD.md`.

## بروفة الرفع الكامل (Phase 10)

```bash
python3 tool/upload_rehearsal.py            # اختيار + حدود + إثبات استرجاع + جرد
python3 tool/upload_rehearsal.py --no-inventory  # فحص بس (ده اللي في verify.sh)
python3 tool/test_upload_rehearsal.py       # 4 اختبارات بروفة
```

بيختار المتتبع + غير المتجاهل (من غير سجلات المزامنة)، يتحقق إن
النصي UTF-8 وداخل حدود الرفع (2000 ملف / 16MiB)، وإن كل ثنائي له
مرآة وبصمة جوه الرفع، ويثبت الاسترجاع بايت-ببايت من ملفات الرفع
لوحدها في مجلد مؤقت. بيكتب مانيفست المسارات بره الريبو (ملف شقيق)
والجرد الكامل في `docs/phase10/UPLOAD_INVENTORY.md`. ما بيرفعش حاجة.
