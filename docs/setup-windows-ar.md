# دليل تجهيز ويندوز — رفيق القرآن (خطوة بخطوة)

الدليل ده مكتوب لهادي على جهازه الويندوز. هنمشي بالراحة، خطوة
خطوة، وكل خطوة فيها أمر تنسخه زي ما هو وتتحقق من نتيجته قبل ما
تكمل. **مش هنلمس نسخة Node القديمة المثبتة على الجهاز ولا XAMPP**؛
Flutter وRust بيشتغلوا لوحدهم ومش محتاجين Node أصلًا.

> الإصدارات المذكورة هنا هي اللي اتحقق منها في Phase 0 بتاريخ
> 23 ديسمبر 2026 (التفاصيل في `docs/phase0/TOOLCHAIN_MATRIX.md`).
> لو ظهر إصدار أحدث، ما تحدّثش من نفسك؛ إحنا بنثبّت الإصدارات
> عشان الشغل يبقى قابل للتكرار.

## قبل ما تبدأ

- مساحة فاضية على القرص: على الأقل 15 جيجا (Flutter وAndroid SDK
  وRust وكاش البناء).
- إنترنت للتنزيل أول مرة بس.
- موبايل أندرويد وكابل USB.
- هنعمل مجلد شغل واحد: `C:\dev` وكل حاجة هتتحط جواه.

افتح PowerShell كمسؤول (كليك يمين على أيقونة PowerShell واختر
Run as administrator) ونفّذ:

```powershell
mkdir C:\dev -Force
```

## الخطوة 1: تثبيت Git (لو مش موجود)

اتحقق الأول:

```powershell
git --version
```

لو ظهر رقم إصدار، كمّل للخطوة اللي بعدها. لو ظهر خطأ، نزّل Git من
https://git-scm.com/download/win وثبّته بالإعدادات الافتراضية،
وبعدين اقفل PowerShell وافتحه تاني وكرر الأمر.

## الخطوة 2: تثبيت Flutter

1. نزّل ملف Flutter stable لويندوز من الصفحة الرسمية:
   https://docs.flutter.dev/get-started/install/windows
   الإصدار المتحقق منه في Phase 0: Flutter 3.50.4 مع Dart 3.14.4.
2. فك الضغط في `C:\dev` بحيث يبقى المسار `C:\dev\flutter`.
   **مهم:** ما تحطوش في `C:\Program Files` عشان صلاحيات الكتابة.
3. ضيف `C:\dev\flutter\bin` لمتغير PATH:
   - ابحث في ويندوز عن "Environment Variables" وافتح
     "Edit the system environment variables".
   - دوس Environment Variables، واختار Path من قسم User variables،
     ودوس Edit، وبعدين New، والصق `C:\dev\flutter\bin`، وبعدين OK
     في كل النوافذ.
4. اقفل PowerShell وافتحه من جديد، واتحقق:

```powershell
flutter --version
dart --version
```

لازم يظهر رقم إصدار Flutter وDart. لو ظهر "not recognized"،
يبقى PATH ما اتظبطش؛ راجع الخطوة 3.

## الخطوة 3: تثبيت Android Studio وأدوات أندرويد

1. نزّل Android Studio من https://developer.android.com/studio
   وثبّته بالإعدادات الافتراضية، وسيبه ينزّل Android SDK أول مرة.
2. افتح Android Studio، ومن الشاشة الرئيسية اختر
   More Actions ثم SDK Manager.
3. في تبويب SDK Platforms علّم على **Android SDK Platform 37**
   تحديدًا (المشروع compileSdk 37 لشرط حزمة الإشعارات؛ 36 بس
   مش كفاية والبناء هيقف)، وفي تبويب
   SDK Tools علّم على: Android SDK Command-line Tools، و
   Android SDK Platform-Tools، وAndroid SDK Build-Tools.
4. وافق على التراخيص من PowerShell:

```powershell
flutter doctor --android-licenses
```

دوس `y` على كل سؤال لحد ما يخلص.

ملحوظة: Android Studio بييجي معاه JDK مدمج (JBR) وFlutter
بيستخدمه؛ الحد الأدنى المطلوب JDK 17. مش محتاج تثبّت Java لوحدك
إلا لو `flutter doctor` طلب كده صراحة.

## الخطوة 4: تثبيت Rust

1. نزّل `rustup-init.exe` من https://rustup.rs وشغّله.
   الإصدار المتحقق منه في Phase 0: Rust 1.100.1.
2. اختر التثبيت الافتراضي (دوس Enter). لو طلب تثبيت أدوات
   Visual Studio C++، وافق؛ دي مطلوبة لبناء Rust على ويندوز.
3. اقفل PowerShell وافتحه، واتحقق:

```powershell
rustc --version
cargo --version
```

4. ضيف أهداف أندرويد اللي هنحتاجها بعدين:

```powershell
rustup target add aarch64-linux-android armv7-linux-androideabi x86_64-linux-android
```

## الخطوة 5: الفحص الشامل

```powershell
flutter doctor -v
```

المطلوب: علامات صح قدام Flutter وAndroid toolchain وAndroid
Studio. أي علامة تعجب أو X انسخ نصها وابعتها لي زي ما هي، وما
تحاولش تصلح من عندك بتثبيت حاجات عشوائية.

ملحوظة: سطر Visual Studio في النتيجة خاص بتطبيقات ويندوز
المكتبية، مش مطلوب لمشروعنا (أندرويد وآيفون بس)؛ تجاهله.

## الخطوة 6: تجهيز الموبايل (USB debugging)

1. على الموبايل: الإعدادات ← حول الهاتف ← دوس على "رقم الإصدار"
   7 مرات لحد ما تظهر رسالة إنك بقيت مطوّر.
2. الإعدادات ← خيارات المطوّر ← فعّل "تصحيح أخطاء USB"
   (USB debugging).
3. وصّل الموبايل بالكابل، ووافق على رسالة "السماح بتصحيح
   الأخطاء" اللي هتظهر على الموبايل.
4. اتحقق من الكمبيوتر:

```powershell
flutter devices
```

لازم موبايلك يظهر في القائمة. لو ما ظهرش: جرّب كابل تاني (في
كابلات شحن بس)، واتأكد إن وضع USB على "نقل الملفات".

## الخطوة 7: تشغيل المشروع على موبايلك

لما الكود يوصلك (بعد اعتماد الرفع أو نسخة محلية)، الأوامر بالترتيب:

```powershell
cd C:\dev\quran-companion
py tool\restore_binaries.py
flutter pub get
flutter run
```

سطر `restore_binaries.py` بيرجّع كل الملفات الثنائية (٤٠ أيقونة
PNG بهوية DS-01) بايت-ببايت من مرايا نصية base64 في
`binary-mirrors/` وبيتحقق من بصمة SHA-256 لكل ملف (مكتبة بايثون
القياسية فقط، من غير أي تثبيت إضافي) لأن رفع اللقطة على GitHub
نصي وما بيحملش ملفات ثنائية مباشرة؛ لو `py` مش
متعرف عليه ثبّت Python 3 من https://www.python.org/downloads/
وعلّم على "Add python.exe to PATH" وبعدين كرر الأمر.

أول تشغيل بياخد وقت أطول عشان التنزيل والبناء. بعد ما التطبيق
يفتح على الموبايل، أي تعديل كود يوصلك بـ `git pull` وبعدين
`flutter run` تاني، أو دوس `r` في نفس نافذة PowerShell للتحميل
السريع (hot reload) و`q` للخروج.

## مشاكل شائعة

| المشكلة | الحل |
|---|---|
| `flutter` مش متعرف عليه | PATH ناقص `C:\dev\flutter\bin`، راجع خطوة 2 وافتح PowerShell جديد |
| `flutter doctor` بيشتكي من تراخيص أندرويد | شغّل `flutter doctor --android-licenses` ووافق بـ `y` |
| الموبايل مش ظاهر في `flutter devices` | كابل بيانات، وضع نقل ملفات، وموافقة تصحيح الأخطاء على الموبايل |
| البناء بطيء أول مرة | طبيعي؛ التنزيلات والكاش أول مرة بس |
| خطأ في Rust أو ربطه | انسخ نص الخطأ كامل وابعهته؛ ما تغيّرش إصدارات من عندك |

## اللي ما تعملوش

- ما تحدّثش Node المثبت على الجهاز؛ مشاريع الشركة معتمدة عليه،
  ومشروعنا مش محتاجه.
- ما تنقلش مجلد Flutter بعد التثبيت من غير تحديث PATH.
- ما تثبّتش إصدارات أحدث من المكتوبة هنا من نفسك؛ التثبيت
  بالإصدارات المتحقق منها جزء من خطة المشروع.
