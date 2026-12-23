# ملخص إصلاح CI #5

- أندرويد: تسجيل فرض compileSdk 37 بقى قبل تقييم كل مشروع فرعي
  (`gradle.beforeProject`) بدل `subprojects { afterEvaluate }`
  اللي فشل في CI لأن `:app` اتقيّم بدري. `:app` أصلًا
  compileSdk 37 بنفسه.
- iOS: `registrar` اختياري في Swift، بقى `guard let` قبل
  استخدام `.messenger()`.
- مفيش تغيير تصميم، ومفيش رفع من غير اعتماد صاحب المشروع.
