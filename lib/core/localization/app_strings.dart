/// Arabic-first UI strings (spec §13.2, D-08). Labels follow the
/// owner-approved DS-01 v3 mockups literally.
abstract final class AppStrings {
  static const appNameAr = 'رفيق القرآن';
  static const appNameEn = 'Quran Companion';

  static const navHome = 'الرئيسية';
  static const navMushaf = 'المصحف';
  static const navRecitation = 'التسميع';
  static const navAudio = 'الصوتيات';
  static const navMore = 'المزيد';

  static const continueReading = 'أكمل القراءة';
  static const comingInPhase = 'ييجي في مرحلته حسب المواصفة';

  // Honest blocked-content state (CT-02): no fake ayahs anywhere.
  static const contentWaitingTitle = 'المحتوى بانتظار المصدر الرسمي';
  static const contentWaitingBody =
      'نص المصحف وخطه من مجمع الملك فهد لسه ما وصلوش بترخيص واضح، '
      'فالتطبيق مش هيعرض أي آيات لحد ما المصدر الرسمي يتوفر ويتحقق منه.';
  static const contentWaitingAction =
      'الخطوة المطلوبة: وضع أرشيف البيانات الرسمي في data/source/ '
      'وتشغيل خط البذر (tool/README.md).';

  // Home (DS-01 v3)
  static const wirdToday = 'ورد اليوم';
  static const wirdCalm = 'صفحة واحدة تقرّبك، على وتيرتك ومن غير ضغط';
  static const lastPosition = 'آخر موضع وصلت له';
  static const noLastPosition = 'لسه ما بدأتش قراءة. أول صفحة تستناك.';
  static const streakDays =
      'أيام متتالية'; // T-05: full phrase via streakLabelAr
  static const pagesThisWeek = 'صفحة هذا الأسبوع';
  static const bookmarksCount = 'علامة محفوظة';
  static const khatmaPlan = 'خطة الختمة';
  static const ayahOfDay = 'آية اليوم';
  static const ayahOfDayEmpty =
      'تظهر هنا آية اليوم من القائمة التي تعتمدها، بخط المصحف الرسمي';
  static const morningAdhkar = 'أذكار الصباح';
  static const eveningAdhkar = 'أذكار المساء';
  static const wirdDone = 'أتممت ورد اليوم، تقبّل الله';
  static const wirdCountingNote =
      'يُحسب الورد من الصفحات التي تبقى عليها ٣ ثوانٍ على الأقل، '
      'والصفحة نفسها تُحسب مرة واحدة في اليوم.';

  // Mushaf / surah list (DS-01 v3)
  static const mushafSubtitle = 'اختر سورة، أو انتقل برقم الصفحة';
  static const surahSearchHint =
      'ابحث باسم السورة أو رقمها'; // T-06 honest label
  static const tabSurahs = 'السور';
  static const tabJuz = 'الأجزاء';
  static const tabHizb = 'الأحزاب';
  static const jumpToPage = 'الانتقال إلى صفحة';
  static const favoriteSurahs = 'سورك المفضلة';
  static const noSurahMatch = 'لا توجد سورة بهذا الاسم في القائمة المعروضة.';
  static const searchInAyahs = 'بحث في الآيات';
  static const bookmarksAndNotes = 'العلامات والملاحظات';

  // Reader (DS-01 v3)
  static const previousPage = 'الصفحة السابقة';
  static const nextPage = 'الصفحة التالية';
  static const ayahSheetTitle = 'بطاقة الآية';
  static const ayahSheetHint = 'تظهر من أسفل الشاشة عند الضغط على آية';
  static const actionListen = 'استماع';
  static const actionBookmark = 'علامة';
  static const actionNote = 'ملاحظة';
  static const actionMemorize = 'احفظها';
  static const actionCopy = 'نسخ';
  static const actionShare = 'مشاركة';
  static const backToMushaf = 'رجوع للمصحف';
  static const copiedForShare =
      'اتنسخت الآية ومرجعها، الصقها في أي تطبيق للمشاركة';
  static const listenLater = 'الاستماع من شاشة الصوتيات';
  static const memorizeLater = 'الحفظ والمراجعة في مرحلتهما';
  static const noteHint = 'اكتب ملاحظتك على الآية';
  static const save = 'حفظ';
  static const cancel = 'إلغاء';
  static const delete = 'حذف';
  static const edit = 'تعديل';

  // Search (§31)
  static const searchTitle = 'بحث في الآيات';
  static const searchHint = 'اكتب كلمة أو عبارة للبحث';
  static const searchPhrase = 'عبارة كاملة';
  static const searchAllWords = 'كل الكلمات';
  static const searchEmpty = 'لا توجد نتائج مطابقة. جرّب كلمات أخرى.'; // T-16
  static const searchNote =
      'البحث على النص الإملائي مع تجاهل التشكيل والهمزات، '
      'والنص المعروض يفضل زي ما هو من المصدر.';

  // More menu (DS-01 v3)
  static const moreSubtitle = 'الأذكار والحفظ والإعدادات في مكان واحد';
  static const menuAdhkar = 'الأذكار';
  static const menuMemorization = 'الحفظ والمراجعة';
  static const menuSettings = 'الإعدادات';
  static const menuAbout = 'حول التطبيق والتراخيص';
  static const privacyLine =
      'مفيش حساب ولا تتبّع ولا إعلانات. النسخ الاحتياطي لهاتفك ممكن يشمل علاماتك وحفظك، ومش بيشمل تسجيلاتك ولا التنزيلات الصوتية';

  // Settings (DS-01 v3)
  static const settingsSubtitle = 'كل شيء على جهازك، وتقدر تغيّره في أي وقت';
  static const appearance = 'المظهر';
  static const themeLight = 'فاتح';
  static const themeDark = 'داكن';
  static const themeSystem = 'النظام';
  static const mushafFontSize = 'حجم خط المصحف';
  static const wirdSettings = 'الورد اليومي';
  static const wirdUnitPages = 'بالصفحات';
  static const wirdUnitAyahs = 'بالآيات';
  static const privacyTitle = 'الخصوصية';
  static const privacyBody =
      'مفيش حساب ولا تتبّع ولا إعلانات. النسخ الاحتياطي لهاتفك ممكن '
      'يشمل علاماتك وحفظك، ومش بيشمل تسجيلاتك ولا التنزيلات الصوتية، '
      'وتقدر تمسح بياناتك المحلية كلها من هنا';
  static const deleteAllData = 'مسح كل البيانات المحلية';
  static const deleteAllConfirmTitle = 'مسح كل البيانات المحلية؟';
  // T-32: the confirmation lists exactly what is deleted.
  static const deleteAllConfirmBody =
      'هيتمسح نهائيًا ومفيش تراجع:\n'
      '• العلامات والملاحظات والسور المفضلة\n'
      '• تقدم القراءة وآخر موضع والورد والسلسلة وخطط الختمة\n'
      '• أهداف الحفظ ومراجعاتها والإنجازات\n'
      '• عدّادات الأذكار ومفضلتها وسجلها\n'
      '• التذكيرات وساعات الهدوء وكل الإعدادات\n'
      '• جلسات التسميع وتسجيلاتها ومحرك التسميع\n'
      '• التنزيلات الصوتية\n'
      'نص المصحف والأذكار المدمجة (محتوى التطبيق نفسه) هتفضل زي ما هي.';
  static const deleteAllDone = 'اتمسحت البيانات المحلية. بداية جديدة نظيفة.';
  static const storageTitle = 'التخزين';
  static const storageBody =
      'التنزيلات الصوتية ومحرك التسميع والتسجيلات، بأحجامها وخيارات '
      'حذفها. المحتوى المدمج يفضل على الجهاز.';

  // About (DS-01 v3)
  static const aboutSubtitle = 'رفيق القرآن، قراءة وحفظ وتسميع دون اتصال';
  static const aboutVersion = 'الإصدار';
  static const aboutVersionValue = 'يُحدَّد عند الإطلاق';
  static const aboutMushafSource = 'نص المصحف وخطه';
  static const aboutMushafWaiting = 'بانتظار المصدر المرخّص';
  static const aboutAudio = 'التلاوات الصوتية';
  static const aboutAudioWaiting = 'من everyayah.com — بانتظار إذن النشر العام';
  static const aboutAudioBody =
      'تلاوتا محمود خليل الحصري ومحمد صديق المنشاوي من موقع '
      'everyayah.com، وتُنزَّلان بطلبك مباشرة إلى جهازك ولا تُضمَّنان '
      'في التطبيق ولا يعاد نشرهما. الإطلاق العام بانتظار الإذن المكتوب.';
  static const aboutLicenses = 'التراخيص';
  static const aboutLicensesBody =
      'خط الواجهة IBM Plex Sans Arabic برخصة OFL المفتوحة، ويُضمَّن داخل '
      'التطبيق. أسماء المصادر وتراخيصها النهائية تُعرض هنا كاملة قبل '
      'الإطلاق، ولا يُنشر أي محتوى قبل اكتمال إذنه';
  static const backToMore = 'رجوع إلى المزيد';

  // Audio (DS-01 v3 screens 7-9, §7/§44; T-17/T-18/T-19)
  static const audioSubtitle = 'تنزيل لكل سورة أو آية، ويستكمل من مكان ما وقف';
  static const audioLicenceNotice =
      'التلاوات من موقع everyayah.com وتُنزَّل بطلبك مباشرة إلى جهازك، '
      'ولا تُضمَّن في التطبيق. الإطلاق العام يحتاج إذن النشر المكتوب أولًا، '
      'فالتنزيل الآن للتجربة الشخصية حتى يصل الإذن.';
  static const audioNotDownloaded = 'لم يُنزَّل بعد';
  static const audioDownloadSurah = 'تنزيل سورة';
  static const audioPlay = 'تشغيل';
  static const audioPause = 'إيقاف مؤقت';
  static const audioResume = 'استكمال';
  static const audioRetry = 'إعادة المحاولة';
  static const audioDelete = 'حذف التنزيل';
  static const audioDownloading = 'جارٍ التنزيل';
  static const audioPausedState = 'متوقف مؤقتًا، والاستكمال من مكان ما وقف';
  static const audioFailed = 'تعذّر التنزيل';
  static const audioReady = 'منزّلة وتعمل دون إنترنت';
  static const audioChooseSurah = 'اختر السورة';
  static const audioDownloadsTitle = 'إدارة التنزيلات والتخزين';
  static const audioStorageEmpty =
      'لا توجد تنزيلات بعد. اختر قارئًا وسورة، وسيظهر الحجم قبل التنزيل.';
  static const audioOfflineNote =
      'التنزيل يحتاج اتصالًا؛ والتشغيل بعد التنزيل يعمل دون إنترنت تمامًا.';
  static const audioMeteredWarning =
      'تنبيه: لو اتصالك محدود البيانات، فالتنزيل هيستهلك من باقتك. '
      'الحجم التقديري ظاهر قبل ما تبدأ.';
  static const audioNowPlaying = 'يُشغَّل الآن';
  static const audioPreviousAyah = 'الآية السابقة';
  static const audioNextAyah = 'الآية التالية';
  static const audioRepeatAyah = 'تكرار الآية';
  static const audioRepeatRange = 'تكرار المقطع';
  static const audioRepeatSurah = 'تكرار السورة';
  static const audioRepeatNone = 'بدون تكرار';
  static const audioRepeatCount = 'عدد مرات التشغيل';
  static const audioPauseBetween = 'فاصل بين التكرارات';
  static const audioSpeed = 'سرعة التشغيل';
  static const audioSeek = 'تحريك موضع التشغيل';
  static const audioPlayerTitle = 'المشغّل';
  static const audioOpenPlayer = 'فتح المشغّل';
  static const audioClosePlayer = 'إغلاق المشغّل';
  static const audioEstimatedSize = 'الحجم التقديري قبل التنزيل';
  static const audioTotalSize = 'الحجم الكلي التقديري للمصحف كاملًا';
  static const audioByReference = 'تشغيل أو تنزيل بمرجع الآية';
  static const audioSurahNumber = 'رقم السورة';
  static const audioAyahNumber = 'رقم الآية';
  static const audioContentAbsentNote =
      'أسماء السور ونصها بانتظار المصدر الرسمي، لكن الصوت يعمل برقم '
      'السورة والآية.';

  // Khatma (§37.2)
  static const khatmaStart = 'ابدأ خطة ختمة';
  static const khatmaDays30 = 'ختمة في ٣٠ يومًا';
  static const khatmaDays60 = 'ختمة في ٦٠ يومًا';
  static const khatmaDays90 = 'ختمة في ٩٠ يومًا';
  static const khatmaPause = 'إيقاف مؤقت';
  static const khatmaResume = 'استئناف';
  static const khatmaPaused = 'الخطة متوقفة مؤقتًا، على وتيرتك';

  // Recitation (DS-01 v3 screens 10-12, §8/§30; T-20..T-24)
  static const recitationSubtitle =
      'التسجيل والتحليل على جهازك فقط، ولا يخرج صوتك من الهاتف';
  static const practiceRange = 'النطاق';
  static const practiceSurah = 'السورة';
  static const practiceFromAyah = 'من آية';
  static const practiceToAyah = 'إلى آية';
  static const practiceMode = 'الوضع';
  static const textHiddenMode = 'النص مخفي';
  static const textShownMode = 'النص ظاهر';
  static const startRecitation = 'ابدأ التسميع';
  static const selfCheckNote =
      'التسميع الذاتي يعمل دائمًا من غير أي نموذج: سمّع من حفظك، '
      'ثم اسمع تسجيلك وعلّم المواضع التي تريد مراجعتها.';
  static const recordingNow = 'جارٍ التسجيل';
  static const stopRecording = 'إيقاف';
  static const revealText = 'إظهار النص';
  static const hideText = 'إخفاء النص';
  static const textHiddenHint = 'النص مخفي. سمّع من حفظك، وأظهره متى احتجت.';
  static const sessionSummary = 'ملخص الجلسة';
  static const replayRecording = 'سماع التسجيل';
  static const stopReplay = 'إيقاف السماع';
  static const reviewPositions = 'مواضع تحتاج مراجعة، واسمع تسجيلك عندها';
  static const uncertainPositions = 'مواضع غير مؤكدة، لا تُحسب أخطاء';
  static const noReviewPositions = 'لم تعلّم أي موضع للمراجعة.';
  static const playPosition = 'سماع هذا الموضع';
  static const dismissFlag = 'تجاهل الملاحظة';
  static const selfMarkTitle = 'علّم موضعًا بنفسك';
  static const selfMarkAyah = 'رقم الآية';
  static const selfMarkWord = 'رقم الكلمة (اختياري)';
  static const selfMarkAdd = 'علّم للمراجعة';
  static const gradeTitle = 'قيّم حفظك بنفسك بعد الجلسة';
  static const retrySession = 'إعادة المحاولة';
  static const finishSession = 'إنهاء';
  static const deleteSession = 'حذف الجلسة وتسجيلها';
  static const analyzing = 'جارٍ تحليل التسجيل على جهازك…';
  static const modelNotDownloaded = 'محرك التسميع غير منزّل';
  static const modelDownload = 'تنزيل المحرك';
  static const modelDownloading = 'جارٍ تنزيل المحرك…';
  static const modelInstalled = 'محرك التسميع منزّل ويعمل دون إنترنت';
  static const modelAwaitingDevice =
      'المحرك بانتظار تجربة الجهاز والتحقق قبل الاعتماد عليه؛ '
      'نتائجه ملاحظات للمراجعة فقط.';
  static const modelDelete = 'حذف المحرك';
  static const keepRecordings = 'الاحتفاظ بتسجيلات الجلسات';
  static const keepRecordingsNote =
      'الأصل أن يُحذف التسجيل عند مغادرة الملخص أو إعادة المحاولة. '
      'فعّل هذا فقط لو أردت الاحتفاظ به على جهازك.';
  static const recitationSettings = 'التسميع';

  // DS-01 T-review amendments (Phases 2–4 pass)
  static const hijriCalculated = 'هجري (محسوب)';
  static const wirdSetupTitle = 'إعداد الورد والختمة';
  static const wirdSetupLink = 'إعداد الورد والختمة';
  static const khatmaCustom = 'ختمة مخصصة';
  static const khatmaCustomDays = 'عدد أيام الختمة';
  static const khatmaStartCustom = 'ابدأ الختمة المخصصة';
  static const revisionToday = 'مراجعة اليوم';
  static const noRevisionToday = 'لا مراجعات مستحقة اليوم';
  static const onboardingTitle = 'أهلًا بك في رفيق القرآن';
  static const onboardingBody =
      'قراءة وحفظ وتسميع وأذكار، كلها على جهازك ودون اتصال.\n\n'
      'مفيش حساب ولا تتبّع ولا إعلانات، وتسجيلاتك ما بتخرجش من '
      'الهاتف أبدًا. النسخ الاحتياطي لهاتفك ممكن يشمل علاماتك '
      'وحفظك، ومش بيشمل تسجيلاتك ولا التنزيلات الصوتية.\n\n'
      'الإنترنت يُستخدم فقط لو طلبت تنزيل تلاوة أو محرك تسميع، '
      'وكل شيء آخر يعمل دون اتصال تمامًا.';
  static const onboardingStart = 'ابدأ';
  static const languageTitle = 'لغة الواجهة';
  static const languageArabic = 'العربية';
  static const languageEnglish = 'English';
  static const languageNote =
      'العربية هي لغة الواجهة الافتراضية؛ واختيار English يحوّل '
      'الواجهة كلها لليسار لليمين بترجمة كاملة. نص القرآن يفضل بالعربي.';
  static const vibrationTitle = 'الاهتزاز';
  static const vibrationNote = 'اهتزاز خفيف عند إتمام عدّاد الأذكار.';
  static const hijriAdjustTitle = 'ضبط التاريخ الهجري';
  static const hijriAdjustNote =
      'التاريخ الهجري محسوب حسابيًا وليس رسميًا؛ عدّله بيوم أو يومين '
      'لو اختلف عن بلدك.';
  static const quietHoursTitle = 'ساعات الهدوء';
  static const quietHoursNote =
      'التذكيرات داخل ساعات الهدوء تُتخطى أو تُؤجَّل لنهايتها، '
      'حسب اختيارك.';
  static const quietSkip = 'تخطي التذكير';
  static const quietDefer = 'تأجيل لنهاية الهدوء';
  static const quietClear = 'إلغاء ساعات الهدوء';
  static const remindersTitle = 'التذكيرات';
  static const remindersNote =
      'تذكيرات بساعة تختارها لكل نوع، من غير مواقيت صلاة. '
      'اختيارية تمامًا: إذن الإشعارات هيتطلب عند إنشاء أول تذكير، '
      'مش عند فتح التطبيق.';
  static const reminderAdd = 'إضافة تذكير';
  static const immersiveReaderTitle = 'قراءة غامرة';
  static const immersiveReaderNote =
      'إخفاء أشرطة شاشة القراءة أثناء القراءة، مع زر صغير لإظهارها. '
      'مقفولة افتراضيًا.';
  static const fontPreviewSample = 'معاينة حجم خط المصحف قبل ما تقرأ';
  static const adhkarPendingTitle = 'محتوى الأذكار بانتظار المصدر المرخّص';
  static const adhkarPendingBody =
      'الأقسام والعداد جاهزين كتصميم، لكن نصوص الأذكار وأعدادها '
      'ومصادرها لسه بانتظار مصدر مرخّص ومراجعة، فالمعروض أماكن '
      'مؤقتة للتصميم فقط من غير أي نص ذكر.';
  static const adhkarPlaceholderItem = 'مكان مؤقت للتصميم — بانتظار المصدر';
  static const adhkarTypePending = 'النوع: بانتظار المصدر';
  static const adhkarSourcePending = 'المصدر: بانتظار المصدر المرخّص';
  static const adhkarCounterReset = 'تصفير العداد';
  static const adhkarCountTap = 'عدّ';
  // Phase 5 memorization (DS-01 v4 screen «الحفظ والمراجعة»).
  static const memorizationBasicsNote = 'مراجعات قصيرة في وقتها تثبّت ما حفظت';
  static const memorizationNewTarget = 'هدف حفظ جديد';
  static const memorizationDueToday = 'مستحقة اليوم';
  static const memorizationMemorizedTargets = 'أهداف محفوظة';
  static const memorizationReviewDays = 'أيام مراجعة';
  static const memorizationNoTargets =
      'لا أهداف حفظ بعد. أضف أول هدف بسورة أو نطاق آيات أو صفحة.';
  static const memorizationRepeatListen = 'استماع متكرر';
  static const memorizationRepeatCount = 'عدد مرات تكرار المقطع';
  static const memorizationAudioNotDownloaded =
      'بعض آيات الهدف غير منزّلة بعد؛ عند التشغيل ستُنزَّل بطلبك '
      'وتحتاج اتصالًا، وبعدها تعمل دون إنترنت.';
  static const memorizationAudioReady = 'صوت الهدف منزّل ويعمل دون إنترنت';
  static const memorizationEditTarget = 'تعديل الهدف';
  static const memorizationDeleteTarget = 'حذف الهدف';
  static const memorizationDeleteConfirm =
      'سيُحذف الهدف وسجل مراجعاته نهائيًا. لا يمكن التراجع.';
  static const memorizationPause = 'إيقاف مؤقت';
  static const memorizationResume = 'استئناف';
  static const memorizationPaused = 'متوقف مؤقتًا، خارج قائمة اليوم';
  static const memorizationStatus = 'حالة الهدف';
  static const memorizationOverlapHint =
      'يتداخل هذا الهدف مع هدف آخر؛ كل هدف مستقل بجدولته.';
  static const memorizationGradeToday = 'قيّم مراجعتك اليوم:';
  static const memorizationEarlyReview = 'مراجعة مبكرة قبل موعدها';
  static const memorizationEarlyOverride =
      'احتساب «جيد» المبكرة وتقديم الموعد (تجاوز)';
  static const memorizationEarlyNote =
      '«جيد» قبل الموعد تُسجَّل ولا تغيّر الجدولة إلا بالتجاوز؛ '
      '«نسيت» تطبَّق دائمًا.';
  static const memorizationNextReview = 'المراجعة التالية';
  static const memorizationLastReview = 'آخر مراجعة';
  static const memorizationNeverReviewed = 'لم تُراجَع بعد';
  static const memorizationHistory = 'سجل المراجعات';
  static const memorizationNoHistory = 'لا مراجعات مسجلة بعد.';
  static const memorizationQueueLimit = 'أهداف قائمة اليوم كحد أقصى';
  static const memorizationFilterAll = 'الكل';
  static const memorizationMethodManual = 'يدوي';
  static const memorizationMethodSelfCheck = 'من جلسة تسميع';
  static const achievementsYours = 'إنجازاتك';
  static const streakSettingTitle = 'حساب السلسلة';
  static const streakSettingWird = 'بإتمام الورد';
  static const streakSettingAny = 'بأي قراءة';
  static const khatmaOutOfOrderTitle = 'حساب القراءة خارج الترتيب في الختمة';
  static const khatmaOutOfOrderNote =
      'مفعّل: كل صفحة تقرأها تقدّم الختمة. مقفول: التقدم المتسلسل '
      'من صفحة البداية فقط. القراءة خارج الترتيب تُحسب للورد '
      'والسلسلة في الحالتين.';
  static const khatmaStartPage = 'صفحة البداية';
  static const khatmaPagesPerDay = 'صفحات في اليوم';
  static const khatmaTargetDate = 'تاريخ الإنهاء المستهدف';
  static const khatmaHistoryTitle = 'ختمات سابقة';
  static const achievementsTitle = 'الإنجازات';
  static const achievementLocked = 'مقفول';
  static const achievementUnlocked = 'مفتوح';
  static const retry = 'حاول تاني';
  static const loadError = 'حصلت مشكلة في تحميل البيانات المحلية.';
  static const jumpTitle = 'الانتقال إلى';
  static const jumpSurah = 'سورة';
  static const jumpAyah = 'آية';
  static const jumpJuz = 'جزء';
  static const jumpHizb = 'حزب';
  static const jumpPage = 'صفحة';
}

/// English strings for Phase 5 UI (memorization/khatma/streak).
/// The rest of the interface translation completes in Phase 6
/// (stated honestly in Settings); Phase 5 screens switch fully.
abstract final class AppStringsEn {
  static const memorizationTitle = 'Memorization & revision';
  static const memorizationSubtitle =
      'Short reviews at the right time keep what you memorized';
  static const newTarget = 'New memorization target';
  static const dueToday = 'Due today';
  static const memorizedTargets = 'Memorized targets';
  static const reviewDays = 'Review days';
  static const revisionToday = 'Today\'s revision';
  static const noRevisionToday = 'No reviews due today';
  static const noTargets =
      'No memorization targets yet. Add one by surah, ayah range, or page.';
  static const repeatListen = 'Repeat listen';
  static const repeatCount = 'Range repeat count';
  static const audioNotDownloaded =
      'Some ayahs of this target are not downloaded yet; playing '
      'downloads them at your request and needs a connection, '
      'then works offline.';
  static const audioReady = 'Target audio downloaded, works offline';
  static const editTarget = 'Edit target';
  static const deleteTarget = 'Delete target';
  static const deleteConfirm =
      'The target and its review history will be deleted permanently.';
  static const pause = 'Pause';
  static const resume = 'Resume';
  static const paused = 'Paused, out of today\'s queue';
  static const status = 'Target status';
  static const overlapHint =
      'This target overlaps another; each keeps its own schedule.';
  static const gradeToday = 'Grade today\'s review:';
  static const earlyReview = 'Review early, before its date';
  static const earlyOverride = 'Count an early “good” and move the date';
  static const earlyNote =
      'An early “good” is logged but changes nothing unless you '
      'override; “forgot” always applies.';
  static const nextReview = 'Next review';
  static const lastReview = 'Last review';
  static const neverReviewed = 'Not reviewed yet';
  static const history = 'Review history';
  static const noHistory = 'No reviews recorded yet.';
  static const queueLimit = 'Daily queue limit';
  static const filterAll = 'All';
  static const methodManual = 'Manual';
  static const methodSelfCheck = 'From a recitation session';
  static const achievements = 'Your achievements';
  static const locked = 'Locked';
  static const unlocked = 'Unlocked';
  static const cancel = 'Cancel';
  static const save = 'Save';
  static const delete = 'Delete';
  static const back = 'Back';
  static const surah = 'Surah';
  static const ayahRange = 'Ayah range';
  static const page = 'Page';
  static const surahNumber = 'Surah number';
  static const fromAyah = 'From ayah';
  static const toAyah = 'To ayah';
  static const pageNumber = 'Page number';
  static const checkRange = 'Check the surah, ayahs, or page number';
  static const targetLabel = 'Memorization target';
}
