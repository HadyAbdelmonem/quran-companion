# Privacy Policy — سياسة الخصوصية (DRAFT / مسودة)

> **Status: draft prepared in Phase 7 (23 Dec 2026), NOT published.**
> Before any store submission the owner must publish this policy at
> a public URL he controls, fill in the support contact below, and
> confirm the app name / bundle ID. Nothing here invents a domain,
> company, or contact. Spec §15/§26.2/§43; allowlists:
> `docs/security/permissions_allowlist.json`,
> `docs/security/network_allowlist.json`.

## English

**Quran Companion («رفيق القرآن»)** is an offline-first Qur'an
reading, listening, memorization and recitation-practice app.

### Data we collect

**None.** The app has no account, no backend server, no analytics,
no advertising, and no crash-report upload. We do not collect,
sell, or share personal data.

### Data stored on your device

Everything you create stays on your device: bookmarks, notes,
reading/wird/khatma progress, memorization targets and reviews,
adhkar counters/favourites/history, reminders, and settings.

- **Recordings:** recitation-practice recordings are stored only
  on your device and are **never uploaded**. By default a
  recording is deleted when you leave the summary screen, retry,
  or next start the app; you may change this in Settings. You can
  delete sessions and recordings at any time.
- **Microphone:** requested only when you start a recitation
  session, never at app start. Denying it keeps the rest of the
  app fully usable.
- **Notifications:** requested only when you create your first
  reminder. Reminders are scheduled locally on the device; there
  is no push server.

### Network use (only at your explicit request)

The app makes network requests to exactly two destinations, and
only when you tap to download:

1. **everyayah.com** — per-ayah recitation audio files you choose
   to download. The app does not bundle or re-host this audio.
2. **tilawa.dev** — a one-time download of the on-device
   recitation-practice model (pinned version, checksum-verified),
   only if you choose to install it. Analysis runs on your
   device; the model's telemetry is forced off and its
   problem-report feature is not connected.

Reading, search, bookmarks, progress, adhkar, downloaded-audio
playback, and self-check recitation all work fully offline. As
with any download, the destination server sees your IP address
and standard request metadata; that is between you and that
server, and no app data, recording, or identifier is sent.

### Backup and device transfer

Your study data (bookmarks, notes, progress, adhkar history,
settings, reminders) is included in your operating system's
backup/device-transfer, under your OS account's rules.
Recordings, recitation sessions, downloaded audio, and the
recitation model are **excluded** from backup and transfer.

### Deleting your data

Settings → «Clear all local data» removes bookmarks, notes,
progress, reviews, sessions, recordings, downloads, the model,
reminders and their notifications, adhkar history/favourites/
counters, and resets settings. Qur'an text and adhkar content
stay. Uninstalling the app removes its local data subject to
your OS backup settings.

### Children

The app collects no data from anyone, including children.
Recordings never leave the device.

### Contact

Support contact: **[OWNER TO PROVIDE — a public support email
before any store submission; none is invented here.]**

### Changes

If this policy changes, the updated version will be published at
the same URL with a new date before it takes effect.

---

## العربية

**«رفيق القرآن» (Quran Companion)** تطبيق لقراءة القرآن
والاستماع والحفظ والمراجعة والتسميع، يعمل أساسًا دون إنترنت.

### البيانات التي نجمعها

**لا شيء.** لا حساب في التطبيق، ولا خادم خلفي، ولا تحليلات،
ولا إعلانات، ولا رفع لتقارير أعطال. لا نجمع بيانات شخصية
ولا نبيعها ولا نشاركها.

### البيانات المخزنة على جهازك

كل ما تنشئه يبقى على جهازك: العلامات والملاحظات، تقدم
القراءة والورد والختمة، أهداف الحفظ ومراجعاته، عدّادات
الأذكار ومفضلتها وسجلها، التذكيرات، والإعدادات.

- **التسجيلات:** تسجيلات التسميع تُحفظ على جهازك فقط
  و**لا تُرفع أبدًا** (never uploaded). افتراضيًا يُحذف
  التسجيل عند مغادرة شاشة الملخص أو الإعادة أو بدء التطبيق
  التالي، ويمكنك تغيير ذلك من الإعدادات، وحذف الجلسات
  والتسجيلات في أي وقت.
- **الميكروفون:** يُطلب فقط عند بدء جلسة تسميع، لا عند
  تشغيل التطبيق. رفضه يبقي بقية التطبيق قابلة للاستخدام
  بالكامل.
- **الإشعارات:** تُطلب فقط عند إنشاء أول تذكير. التذكيرات
  مجدولة محليًا على الجهاز؛ لا يوجد خادم إشعارات.

### استخدام الشبكة (بطلب صريح منك فقط)

يتصل التطبيق بوجهتين فقط، وعند ضغطك زر التنزيل فقط:

1. **everyayah.com** — ملفات صوت التلاوة لكل آية تختار
   تنزيلها. التطبيق لا يضمّن هذا الصوت ولا يعيد استضافته.
2. **tilawa.dev** — تنزيل لمرة واحدة لنموذج التسميع على
   الجهاز (إصدار مثبت ومتحقق بالبصمة) إن اخترت تثبيته.
   التحليل يعمل على جهازك؛ إحصاءات النموذج مقفولة إجباريًا
   وخاصية تقارير المشاكل غير موصّلة.

القراءة والبحث والعلامات والتقدم والأذكار وتشغيل الصوت
المنزّل والتسميع الذاتي كلها تعمل دون إنترنت بالكامل. وكأي
تنزيل، يرى خادم الوجهة عنوان IP وبيانات الطلب المعتادة؛
هذا بينك وبين ذلك الخادم، ولا تُرسل أي بيانات من التطبيق
أو تسجيل أو معرّف.

### النسخ الاحتياطي ونقل الجهاز

بيانات دراستك (العلامات والملاحظات والتقدم وسجل الأذكار
والإعدادات والتذكيرات) تدخل في نسخ نظام التشغيل الاحتياطي
ونقل الجهاز وفق قواعد حسابك في النظام. التسجيلات وجلسات
التسميع والصوت المنزّل ونموذج التسميع **مستثناة** من
النسخ والنقل.

### حذف بياناتك

الإعدادات ← «مسح كل البيانات المحلية» يمسح العلامات
والملاحظات والتقدم والمراجعات والجلسات والتسجيلات
والتنزيلات والنموذج والتذكيرات وإشعاراتها وسجل الأذكار
ومفضلتها وعدّاداتها ويصفّر الإعدادات. يبقى نص القرآن
ومحتوى الأذكار. إلغاء تثبيت التطبيق يزيل بياناته المحلية
وفق إعدادات النسخ الاحتياطي في نظامك.

### الأطفال

التطبيق لا يجمع بيانات من أي شخص، بمن فيهم الأطفال.
التسجيلات لا تغادر الجهاز أبدًا.

### التواصل

بريد الدعم: **[يوفّره صاحب المشروع قبل أي تقديم للمتاجر —
لا يُخترع هنا.]**

### التغييرات

عند تغيير هذه السياسة تُنشر النسخة المحدثة على الرابط نفسه
بتاريخ جديد قبل سريانها.
