/// Complete Arabic/English UI strings (spec §13.2, D-08, UI-01).
///
/// [AppStrings] stays the Arabic source of truth (DS-01 labels,
/// literally); [S.en] is the full English mirror — every field
/// exists in both languages, enforced by the generator check and
/// by tests. Screens read `context.s.<field>`; the locale comes
/// from the persisted language setting, so layout direction flips
/// with it (RTL Arabic / LTR English).
library;

import 'package:material_ui/material_ui.dart';

import 'app_strings.dart';

class S {
  const S({
    required this.appNameAr,
    required this.appNameEn,
    required this.navHome,
    required this.navMushaf,
    required this.navRecitation,
    required this.navAudio,
    required this.navMore,
    required this.continueReading,
    required this.comingInPhase,
    required this.contentWaitingTitle,
    required this.contentWaitingBody,
    required this.contentWaitingAction,
    required this.wirdToday,
    required this.wirdCalm,
    required this.lastPosition,
    required this.noLastPosition,
    required this.streakDays,
    required this.pagesThisWeek,
    required this.bookmarksCount,
    required this.khatmaPlan,
    required this.ayahOfDay,
    required this.ayahOfDayEmpty,
    required this.morningAdhkar,
    required this.eveningAdhkar,
    required this.wirdDone,
    required this.wirdCountingNote,
    required this.mushafSubtitle,
    required this.surahSearchHint,
    required this.tabSurahs,
    required this.tabJuz,
    required this.tabHizb,
    required this.jumpToPage,
    required this.favoriteSurahs,
    required this.noSurahMatch,
    required this.searchInAyahs,
    required this.bookmarksAndNotes,
    required this.previousPage,
    required this.nextPage,
    required this.ayahSheetTitle,
    required this.ayahSheetHint,
    required this.actionListen,
    required this.actionBookmark,
    required this.actionNote,
    required this.actionMemorize,
    required this.actionCopy,
    required this.actionShare,
    required this.backToMushaf,
    required this.copiedForShare,
    required this.listenLater,
    required this.memorizeLater,
    required this.noteHint,
    required this.save,
    required this.cancel,
    required this.delete,
    required this.edit,
    required this.searchTitle,
    required this.searchHint,
    required this.searchPhrase,
    required this.searchAllWords,
    required this.searchEmpty,
    required this.searchNote,
    required this.moreSubtitle,
    required this.menuAdhkar,
    required this.menuMemorization,
    required this.menuSettings,
    required this.menuAbout,
    required this.privacyLine,
    required this.settingsSubtitle,
    required this.appearance,
    required this.themeLight,
    required this.themeDark,
    required this.themeSystem,
    required this.mushafFontSize,
    required this.wirdSettings,
    required this.wirdUnitPages,
    required this.wirdUnitAyahs,
    required this.privacyTitle,
    required this.privacyBody,
    required this.deleteAllData,
    required this.deleteAllConfirmTitle,
    required this.deleteAllConfirmBody,
    required this.deleteAllDone,
    required this.storageTitle,
    required this.storageBody,
    required this.aboutSubtitle,
    required this.aboutVersion,
    required this.aboutVersionValue,
    required this.aboutMushafSource,
    required this.aboutMushafWaiting,
    required this.aboutAudio,
    required this.aboutAudioWaiting,
    required this.aboutAudioBody,
    required this.aboutLicenses,
    required this.aboutLicensesBody,
    required this.backToMore,
    required this.audioSubtitle,
    required this.audioLicenceNotice,
    required this.audioNotDownloaded,
    required this.audioDownloadSurah,
    required this.audioPlay,
    required this.audioPause,
    required this.audioResume,
    required this.audioRetry,
    required this.audioDelete,
    required this.audioDownloading,
    required this.audioPausedState,
    required this.audioFailed,
    required this.audioReady,
    required this.audioChooseSurah,
    required this.audioDownloadsTitle,
    required this.audioStorageEmpty,
    required this.audioOfflineNote,
    required this.audioMeteredWarning,
    required this.audioNowPlaying,
    required this.audioPreviousAyah,
    required this.audioNextAyah,
    required this.audioRepeatAyah,
    required this.audioRepeatRange,
    required this.audioRepeatSurah,
    required this.audioRepeatNone,
    required this.audioRepeatCount,
    required this.audioPauseBetween,
    required this.audioSpeed,
    required this.audioSeek,
    required this.audioPlayerTitle,
    required this.audioOpenPlayer,
    required this.audioClosePlayer,
    required this.audioEstimatedSize,
    required this.audioTotalSize,
    required this.audioByReference,
    required this.audioSurahNumber,
    required this.audioAyahNumber,
    required this.audioContentAbsentNote,
    required this.khatmaStart,
    required this.khatmaDays30,
    required this.khatmaDays60,
    required this.khatmaDays90,
    required this.khatmaPause,
    required this.khatmaResume,
    required this.khatmaPaused,
    required this.recitationSubtitle,
    required this.practiceRange,
    required this.practiceSurah,
    required this.practiceFromAyah,
    required this.practiceToAyah,
    required this.practiceMode,
    required this.textHiddenMode,
    required this.textShownMode,
    required this.startRecitation,
    required this.selfCheckNote,
    required this.recordingNow,
    required this.stopRecording,
    required this.revealText,
    required this.hideText,
    required this.textHiddenHint,
    required this.sessionSummary,
    required this.replayRecording,
    required this.stopReplay,
    required this.reviewPositions,
    required this.uncertainPositions,
    required this.noReviewPositions,
    required this.playPosition,
    required this.dismissFlag,
    required this.selfMarkTitle,
    required this.selfMarkAyah,
    required this.selfMarkWord,
    required this.selfMarkAdd,
    required this.gradeTitle,
    required this.retrySession,
    required this.finishSession,
    required this.deleteSession,
    required this.analyzing,
    required this.modelNotDownloaded,
    required this.modelDownload,
    required this.modelDownloading,
    required this.modelInstalled,
    required this.modelAwaitingDevice,
    required this.modelDelete,
    required this.keepRecordings,
    required this.keepRecordingsNote,
    required this.recitationSettings,
    required this.hijriCalculated,
    required this.wirdSetupTitle,
    required this.wirdSetupLink,
    required this.khatmaCustom,
    required this.khatmaCustomDays,
    required this.khatmaStartCustom,
    required this.revisionToday,
    required this.noRevisionToday,
    required this.onboardingTitle,
    required this.onboardingBody,
    required this.onboardingStart,
    required this.languageTitle,
    required this.languageArabic,
    required this.languageEnglish,
    required this.languageNote,
    required this.vibrationTitle,
    required this.vibrationNote,
    required this.hijriAdjustTitle,
    required this.hijriAdjustNote,
    required this.quietHoursTitle,
    required this.quietHoursNote,
    required this.quietSkip,
    required this.quietDefer,
    required this.quietClear,
    required this.remindersTitle,
    required this.remindersNote,
    required this.reminderAdd,
    required this.immersiveReaderTitle,
    required this.immersiveReaderNote,
    required this.fontPreviewSample,
    required this.adhkarPendingTitle,
    required this.adhkarPendingBody,
    required this.adhkarPlaceholderItem,
    required this.adhkarTypePending,
    required this.adhkarSourcePending,
    required this.adhkarCounterReset,
    required this.adhkarCountTap,
    required this.memorizationBasicsNote,
    required this.memorizationNewTarget,
    required this.memorizationDueToday,
    required this.memorizationMemorizedTargets,
    required this.memorizationReviewDays,
    required this.memorizationNoTargets,
    required this.memorizationRepeatListen,
    required this.memorizationRepeatCount,
    required this.memorizationAudioNotDownloaded,
    required this.memorizationAudioReady,
    required this.memorizationEditTarget,
    required this.memorizationDeleteTarget,
    required this.memorizationDeleteConfirm,
    required this.memorizationPause,
    required this.memorizationResume,
    required this.memorizationPaused,
    required this.memorizationStatus,
    required this.memorizationOverlapHint,
    required this.memorizationGradeToday,
    required this.memorizationEarlyReview,
    required this.memorizationEarlyOverride,
    required this.memorizationEarlyNote,
    required this.memorizationNextReview,
    required this.memorizationLastReview,
    required this.memorizationNeverReviewed,
    required this.memorizationHistory,
    required this.memorizationNoHistory,
    required this.memorizationQueueLimit,
    required this.memorizationFilterAll,
    required this.memorizationMethodManual,
    required this.memorizationMethodSelfCheck,
    required this.achievementsYours,
    required this.streakSettingTitle,
    required this.streakSettingWird,
    required this.streakSettingAny,
    required this.khatmaOutOfOrderTitle,
    required this.khatmaOutOfOrderNote,
    required this.khatmaStartPage,
    required this.khatmaPagesPerDay,
    required this.khatmaTargetDate,
    required this.khatmaHistoryTitle,
    required this.achievementsTitle,
    required this.achievementLocked,
    required this.achievementUnlocked,
    required this.retry,
    required this.loadError,
    required this.jumpTitle,
    required this.jumpSurah,
    required this.jumpAyah,
    required this.jumpJuz,
    required this.jumpHizb,
    required this.jumpPage,
  });

  final String appNameAr;
  final String appNameEn;
  final String navHome;
  final String navMushaf;
  final String navRecitation;
  final String navAudio;
  final String navMore;
  final String continueReading;
  final String comingInPhase;
  final String contentWaitingTitle;
  final String contentWaitingBody;
  final String contentWaitingAction;
  final String wirdToday;
  final String wirdCalm;
  final String lastPosition;
  final String noLastPosition;
  final String streakDays;
  final String pagesThisWeek;
  final String bookmarksCount;
  final String khatmaPlan;
  final String ayahOfDay;
  final String ayahOfDayEmpty;
  final String morningAdhkar;
  final String eveningAdhkar;
  final String wirdDone;
  final String wirdCountingNote;
  final String mushafSubtitle;
  final String surahSearchHint;
  final String tabSurahs;
  final String tabJuz;
  final String tabHizb;
  final String jumpToPage;
  final String favoriteSurahs;
  final String noSurahMatch;
  final String searchInAyahs;
  final String bookmarksAndNotes;
  final String previousPage;
  final String nextPage;
  final String ayahSheetTitle;
  final String ayahSheetHint;
  final String actionListen;
  final String actionBookmark;
  final String actionNote;
  final String actionMemorize;
  final String actionCopy;
  final String actionShare;
  final String backToMushaf;
  final String copiedForShare;
  final String listenLater;
  final String memorizeLater;
  final String noteHint;
  final String save;
  final String cancel;
  final String delete;
  final String edit;
  final String searchTitle;
  final String searchHint;
  final String searchPhrase;
  final String searchAllWords;
  final String searchEmpty;
  final String searchNote;
  final String moreSubtitle;
  final String menuAdhkar;
  final String menuMemorization;
  final String menuSettings;
  final String menuAbout;
  final String privacyLine;
  final String settingsSubtitle;
  final String appearance;
  final String themeLight;
  final String themeDark;
  final String themeSystem;
  final String mushafFontSize;
  final String wirdSettings;
  final String wirdUnitPages;
  final String wirdUnitAyahs;
  final String privacyTitle;
  final String privacyBody;
  final String deleteAllData;
  final String deleteAllConfirmTitle;
  final String deleteAllConfirmBody;
  final String deleteAllDone;
  final String storageTitle;
  final String storageBody;
  final String aboutSubtitle;
  final String aboutVersion;
  final String aboutVersionValue;
  final String aboutMushafSource;
  final String aboutMushafWaiting;
  final String aboutAudio;
  final String aboutAudioWaiting;
  final String aboutAudioBody;
  final String aboutLicenses;
  final String aboutLicensesBody;
  final String backToMore;
  final String audioSubtitle;
  final String audioLicenceNotice;
  final String audioNotDownloaded;
  final String audioDownloadSurah;
  final String audioPlay;
  final String audioPause;
  final String audioResume;
  final String audioRetry;
  final String audioDelete;
  final String audioDownloading;
  final String audioPausedState;
  final String audioFailed;
  final String audioReady;
  final String audioChooseSurah;
  final String audioDownloadsTitle;
  final String audioStorageEmpty;
  final String audioOfflineNote;
  final String audioMeteredWarning;
  final String audioNowPlaying;
  final String audioPreviousAyah;
  final String audioNextAyah;
  final String audioRepeatAyah;
  final String audioRepeatRange;
  final String audioRepeatSurah;
  final String audioRepeatNone;
  final String audioRepeatCount;
  final String audioPauseBetween;
  final String audioSpeed;
  final String audioSeek;
  final String audioPlayerTitle;
  final String audioOpenPlayer;
  final String audioClosePlayer;
  final String audioEstimatedSize;
  final String audioTotalSize;
  final String audioByReference;
  final String audioSurahNumber;
  final String audioAyahNumber;
  final String audioContentAbsentNote;
  final String khatmaStart;
  final String khatmaDays30;
  final String khatmaDays60;
  final String khatmaDays90;
  final String khatmaPause;
  final String khatmaResume;
  final String khatmaPaused;
  final String recitationSubtitle;
  final String practiceRange;
  final String practiceSurah;
  final String practiceFromAyah;
  final String practiceToAyah;
  final String practiceMode;
  final String textHiddenMode;
  final String textShownMode;
  final String startRecitation;
  final String selfCheckNote;
  final String recordingNow;
  final String stopRecording;
  final String revealText;
  final String hideText;
  final String textHiddenHint;
  final String sessionSummary;
  final String replayRecording;
  final String stopReplay;
  final String reviewPositions;
  final String uncertainPositions;
  final String noReviewPositions;
  final String playPosition;
  final String dismissFlag;
  final String selfMarkTitle;
  final String selfMarkAyah;
  final String selfMarkWord;
  final String selfMarkAdd;
  final String gradeTitle;
  final String retrySession;
  final String finishSession;
  final String deleteSession;
  final String analyzing;
  final String modelNotDownloaded;
  final String modelDownload;
  final String modelDownloading;
  final String modelInstalled;
  final String modelAwaitingDevice;
  final String modelDelete;
  final String keepRecordings;
  final String keepRecordingsNote;
  final String recitationSettings;
  final String hijriCalculated;
  final String wirdSetupTitle;
  final String wirdSetupLink;
  final String khatmaCustom;
  final String khatmaCustomDays;
  final String khatmaStartCustom;
  final String revisionToday;
  final String noRevisionToday;
  final String onboardingTitle;
  final String onboardingBody;
  final String onboardingStart;
  final String languageTitle;
  final String languageArabic;
  final String languageEnglish;
  final String languageNote;
  final String vibrationTitle;
  final String vibrationNote;
  final String hijriAdjustTitle;
  final String hijriAdjustNote;
  final String quietHoursTitle;
  final String quietHoursNote;
  final String quietSkip;
  final String quietDefer;
  final String quietClear;
  final String remindersTitle;
  final String remindersNote;
  final String reminderAdd;
  final String immersiveReaderTitle;
  final String immersiveReaderNote;
  final String fontPreviewSample;
  final String adhkarPendingTitle;
  final String adhkarPendingBody;
  final String adhkarPlaceholderItem;
  final String adhkarTypePending;
  final String adhkarSourcePending;
  final String adhkarCounterReset;
  final String adhkarCountTap;
  final String memorizationBasicsNote;
  final String memorizationNewTarget;
  final String memorizationDueToday;
  final String memorizationMemorizedTargets;
  final String memorizationReviewDays;
  final String memorizationNoTargets;
  final String memorizationRepeatListen;
  final String memorizationRepeatCount;
  final String memorizationAudioNotDownloaded;
  final String memorizationAudioReady;
  final String memorizationEditTarget;
  final String memorizationDeleteTarget;
  final String memorizationDeleteConfirm;
  final String memorizationPause;
  final String memorizationResume;
  final String memorizationPaused;
  final String memorizationStatus;
  final String memorizationOverlapHint;
  final String memorizationGradeToday;
  final String memorizationEarlyReview;
  final String memorizationEarlyOverride;
  final String memorizationEarlyNote;
  final String memorizationNextReview;
  final String memorizationLastReview;
  final String memorizationNeverReviewed;
  final String memorizationHistory;
  final String memorizationNoHistory;
  final String memorizationQueueLimit;
  final String memorizationFilterAll;
  final String memorizationMethodManual;
  final String memorizationMethodSelfCheck;
  final String achievementsYours;
  final String streakSettingTitle;
  final String streakSettingWird;
  final String streakSettingAny;
  final String khatmaOutOfOrderTitle;
  final String khatmaOutOfOrderNote;
  final String khatmaStartPage;
  final String khatmaPagesPerDay;
  final String khatmaTargetDate;
  final String khatmaHistoryTitle;
  final String achievementsTitle;
  final String achievementLocked;
  final String achievementUnlocked;
  final String retry;
  final String loadError;
  final String jumpTitle;
  final String jumpSurah;
  final String jumpAyah;
  final String jumpJuz;
  final String jumpHizb;
  final String jumpPage;

  bool get isEnglish => identical(this, en);

  static const S ar = S(
    appNameAr: AppStrings.appNameAr,
    appNameEn: AppStrings.appNameEn,
    navHome: AppStrings.navHome,
    navMushaf: AppStrings.navMushaf,
    navRecitation: AppStrings.navRecitation,
    navAudio: AppStrings.navAudio,
    navMore: AppStrings.navMore,
    continueReading: AppStrings.continueReading,
    comingInPhase: AppStrings.comingInPhase,
    contentWaitingTitle: AppStrings.contentWaitingTitle,
    contentWaitingBody: AppStrings.contentWaitingBody,
    contentWaitingAction: AppStrings.contentWaitingAction,
    wirdToday: AppStrings.wirdToday,
    wirdCalm: AppStrings.wirdCalm,
    lastPosition: AppStrings.lastPosition,
    noLastPosition: AppStrings.noLastPosition,
    streakDays: AppStrings.streakDays,
    pagesThisWeek: AppStrings.pagesThisWeek,
    bookmarksCount: AppStrings.bookmarksCount,
    khatmaPlan: AppStrings.khatmaPlan,
    ayahOfDay: AppStrings.ayahOfDay,
    ayahOfDayEmpty: AppStrings.ayahOfDayEmpty,
    morningAdhkar: AppStrings.morningAdhkar,
    eveningAdhkar: AppStrings.eveningAdhkar,
    wirdDone: AppStrings.wirdDone,
    wirdCountingNote: AppStrings.wirdCountingNote,
    mushafSubtitle: AppStrings.mushafSubtitle,
    surahSearchHint: AppStrings.surahSearchHint,
    tabSurahs: AppStrings.tabSurahs,
    tabJuz: AppStrings.tabJuz,
    tabHizb: AppStrings.tabHizb,
    jumpToPage: AppStrings.jumpToPage,
    favoriteSurahs: AppStrings.favoriteSurahs,
    noSurahMatch: AppStrings.noSurahMatch,
    searchInAyahs: AppStrings.searchInAyahs,
    bookmarksAndNotes: AppStrings.bookmarksAndNotes,
    previousPage: AppStrings.previousPage,
    nextPage: AppStrings.nextPage,
    ayahSheetTitle: AppStrings.ayahSheetTitle,
    ayahSheetHint: AppStrings.ayahSheetHint,
    actionListen: AppStrings.actionListen,
    actionBookmark: AppStrings.actionBookmark,
    actionNote: AppStrings.actionNote,
    actionMemorize: AppStrings.actionMemorize,
    actionCopy: AppStrings.actionCopy,
    actionShare: AppStrings.actionShare,
    backToMushaf: AppStrings.backToMushaf,
    copiedForShare: AppStrings.copiedForShare,
    listenLater: AppStrings.listenLater,
    memorizeLater: AppStrings.memorizeLater,
    noteHint: AppStrings.noteHint,
    save: AppStrings.save,
    cancel: AppStrings.cancel,
    delete: AppStrings.delete,
    edit: AppStrings.edit,
    searchTitle: AppStrings.searchTitle,
    searchHint: AppStrings.searchHint,
    searchPhrase: AppStrings.searchPhrase,
    searchAllWords: AppStrings.searchAllWords,
    searchEmpty: AppStrings.searchEmpty,
    searchNote: AppStrings.searchNote,
    moreSubtitle: AppStrings.moreSubtitle,
    menuAdhkar: AppStrings.menuAdhkar,
    menuMemorization: AppStrings.menuMemorization,
    menuSettings: AppStrings.menuSettings,
    menuAbout: AppStrings.menuAbout,
    privacyLine: AppStrings.privacyLine,
    settingsSubtitle: AppStrings.settingsSubtitle,
    appearance: AppStrings.appearance,
    themeLight: AppStrings.themeLight,
    themeDark: AppStrings.themeDark,
    themeSystem: AppStrings.themeSystem,
    mushafFontSize: AppStrings.mushafFontSize,
    wirdSettings: AppStrings.wirdSettings,
    wirdUnitPages: AppStrings.wirdUnitPages,
    wirdUnitAyahs: AppStrings.wirdUnitAyahs,
    privacyTitle: AppStrings.privacyTitle,
    privacyBody: AppStrings.privacyBody,
    deleteAllData: AppStrings.deleteAllData,
    deleteAllConfirmTitle: AppStrings.deleteAllConfirmTitle,
    deleteAllConfirmBody: AppStrings.deleteAllConfirmBody,
    deleteAllDone: AppStrings.deleteAllDone,
    storageTitle: AppStrings.storageTitle,
    storageBody: AppStrings.storageBody,
    aboutSubtitle: AppStrings.aboutSubtitle,
    aboutVersion: AppStrings.aboutVersion,
    aboutVersionValue: AppStrings.aboutVersionValue,
    aboutMushafSource: AppStrings.aboutMushafSource,
    aboutMushafWaiting: AppStrings.aboutMushafWaiting,
    aboutAudio: AppStrings.aboutAudio,
    aboutAudioWaiting: AppStrings.aboutAudioWaiting,
    aboutAudioBody: AppStrings.aboutAudioBody,
    aboutLicenses: AppStrings.aboutLicenses,
    aboutLicensesBody: AppStrings.aboutLicensesBody,
    backToMore: AppStrings.backToMore,
    audioSubtitle: AppStrings.audioSubtitle,
    audioLicenceNotice: AppStrings.audioLicenceNotice,
    audioNotDownloaded: AppStrings.audioNotDownloaded,
    audioDownloadSurah: AppStrings.audioDownloadSurah,
    audioPlay: AppStrings.audioPlay,
    audioPause: AppStrings.audioPause,
    audioResume: AppStrings.audioResume,
    audioRetry: AppStrings.audioRetry,
    audioDelete: AppStrings.audioDelete,
    audioDownloading: AppStrings.audioDownloading,
    audioPausedState: AppStrings.audioPausedState,
    audioFailed: AppStrings.audioFailed,
    audioReady: AppStrings.audioReady,
    audioChooseSurah: AppStrings.audioChooseSurah,
    audioDownloadsTitle: AppStrings.audioDownloadsTitle,
    audioStorageEmpty: AppStrings.audioStorageEmpty,
    audioOfflineNote: AppStrings.audioOfflineNote,
    audioMeteredWarning: AppStrings.audioMeteredWarning,
    audioNowPlaying: AppStrings.audioNowPlaying,
    audioPreviousAyah: AppStrings.audioPreviousAyah,
    audioNextAyah: AppStrings.audioNextAyah,
    audioRepeatAyah: AppStrings.audioRepeatAyah,
    audioRepeatRange: AppStrings.audioRepeatRange,
    audioRepeatSurah: AppStrings.audioRepeatSurah,
    audioRepeatNone: AppStrings.audioRepeatNone,
    audioRepeatCount: AppStrings.audioRepeatCount,
    audioPauseBetween: AppStrings.audioPauseBetween,
    audioSpeed: AppStrings.audioSpeed,
    audioSeek: AppStrings.audioSeek,
    audioPlayerTitle: AppStrings.audioPlayerTitle,
    audioOpenPlayer: AppStrings.audioOpenPlayer,
    audioClosePlayer: AppStrings.audioClosePlayer,
    audioEstimatedSize: AppStrings.audioEstimatedSize,
    audioTotalSize: AppStrings.audioTotalSize,
    audioByReference: AppStrings.audioByReference,
    audioSurahNumber: AppStrings.audioSurahNumber,
    audioAyahNumber: AppStrings.audioAyahNumber,
    audioContentAbsentNote: AppStrings.audioContentAbsentNote,
    khatmaStart: AppStrings.khatmaStart,
    khatmaDays30: AppStrings.khatmaDays30,
    khatmaDays60: AppStrings.khatmaDays60,
    khatmaDays90: AppStrings.khatmaDays90,
    khatmaPause: AppStrings.khatmaPause,
    khatmaResume: AppStrings.khatmaResume,
    khatmaPaused: AppStrings.khatmaPaused,
    recitationSubtitle: AppStrings.recitationSubtitle,
    practiceRange: AppStrings.practiceRange,
    practiceSurah: AppStrings.practiceSurah,
    practiceFromAyah: AppStrings.practiceFromAyah,
    practiceToAyah: AppStrings.practiceToAyah,
    practiceMode: AppStrings.practiceMode,
    textHiddenMode: AppStrings.textHiddenMode,
    textShownMode: AppStrings.textShownMode,
    startRecitation: AppStrings.startRecitation,
    selfCheckNote: AppStrings.selfCheckNote,
    recordingNow: AppStrings.recordingNow,
    stopRecording: AppStrings.stopRecording,
    revealText: AppStrings.revealText,
    hideText: AppStrings.hideText,
    textHiddenHint: AppStrings.textHiddenHint,
    sessionSummary: AppStrings.sessionSummary,
    replayRecording: AppStrings.replayRecording,
    stopReplay: AppStrings.stopReplay,
    reviewPositions: AppStrings.reviewPositions,
    uncertainPositions: AppStrings.uncertainPositions,
    noReviewPositions: AppStrings.noReviewPositions,
    playPosition: AppStrings.playPosition,
    dismissFlag: AppStrings.dismissFlag,
    selfMarkTitle: AppStrings.selfMarkTitle,
    selfMarkAyah: AppStrings.selfMarkAyah,
    selfMarkWord: AppStrings.selfMarkWord,
    selfMarkAdd: AppStrings.selfMarkAdd,
    gradeTitle: AppStrings.gradeTitle,
    retrySession: AppStrings.retrySession,
    finishSession: AppStrings.finishSession,
    deleteSession: AppStrings.deleteSession,
    analyzing: AppStrings.analyzing,
    modelNotDownloaded: AppStrings.modelNotDownloaded,
    modelDownload: AppStrings.modelDownload,
    modelDownloading: AppStrings.modelDownloading,
    modelInstalled: AppStrings.modelInstalled,
    modelAwaitingDevice: AppStrings.modelAwaitingDevice,
    modelDelete: AppStrings.modelDelete,
    keepRecordings: AppStrings.keepRecordings,
    keepRecordingsNote: AppStrings.keepRecordingsNote,
    recitationSettings: AppStrings.recitationSettings,
    hijriCalculated: AppStrings.hijriCalculated,
    wirdSetupTitle: AppStrings.wirdSetupTitle,
    wirdSetupLink: AppStrings.wirdSetupLink,
    khatmaCustom: AppStrings.khatmaCustom,
    khatmaCustomDays: AppStrings.khatmaCustomDays,
    khatmaStartCustom: AppStrings.khatmaStartCustom,
    revisionToday: AppStrings.revisionToday,
    noRevisionToday: AppStrings.noRevisionToday,
    onboardingTitle: AppStrings.onboardingTitle,
    onboardingBody: AppStrings.onboardingBody,
    onboardingStart: AppStrings.onboardingStart,
    languageTitle: AppStrings.languageTitle,
    languageArabic: AppStrings.languageArabic,
    languageEnglish: AppStrings.languageEnglish,
    languageNote: AppStrings.languageNote,
    vibrationTitle: AppStrings.vibrationTitle,
    vibrationNote: AppStrings.vibrationNote,
    hijriAdjustTitle: AppStrings.hijriAdjustTitle,
    hijriAdjustNote: AppStrings.hijriAdjustNote,
    quietHoursTitle: AppStrings.quietHoursTitle,
    quietHoursNote: AppStrings.quietHoursNote,
    quietSkip: AppStrings.quietSkip,
    quietDefer: AppStrings.quietDefer,
    quietClear: AppStrings.quietClear,
    remindersTitle: AppStrings.remindersTitle,
    remindersNote: AppStrings.remindersNote,
    reminderAdd: AppStrings.reminderAdd,
    immersiveReaderTitle: AppStrings.immersiveReaderTitle,
    immersiveReaderNote: AppStrings.immersiveReaderNote,
    fontPreviewSample: AppStrings.fontPreviewSample,
    adhkarPendingTitle: AppStrings.adhkarPendingTitle,
    adhkarPendingBody: AppStrings.adhkarPendingBody,
    adhkarPlaceholderItem: AppStrings.adhkarPlaceholderItem,
    adhkarTypePending: AppStrings.adhkarTypePending,
    adhkarSourcePending: AppStrings.adhkarSourcePending,
    adhkarCounterReset: AppStrings.adhkarCounterReset,
    adhkarCountTap: AppStrings.adhkarCountTap,
    memorizationBasicsNote: AppStrings.memorizationBasicsNote,
    memorizationNewTarget: AppStrings.memorizationNewTarget,
    memorizationDueToday: AppStrings.memorizationDueToday,
    memorizationMemorizedTargets: AppStrings.memorizationMemorizedTargets,
    memorizationReviewDays: AppStrings.memorizationReviewDays,
    memorizationNoTargets: AppStrings.memorizationNoTargets,
    memorizationRepeatListen: AppStrings.memorizationRepeatListen,
    memorizationRepeatCount: AppStrings.memorizationRepeatCount,
    memorizationAudioNotDownloaded: AppStrings.memorizationAudioNotDownloaded,
    memorizationAudioReady: AppStrings.memorizationAudioReady,
    memorizationEditTarget: AppStrings.memorizationEditTarget,
    memorizationDeleteTarget: AppStrings.memorizationDeleteTarget,
    memorizationDeleteConfirm: AppStrings.memorizationDeleteConfirm,
    memorizationPause: AppStrings.memorizationPause,
    memorizationResume: AppStrings.memorizationResume,
    memorizationPaused: AppStrings.memorizationPaused,
    memorizationStatus: AppStrings.memorizationStatus,
    memorizationOverlapHint: AppStrings.memorizationOverlapHint,
    memorizationGradeToday: AppStrings.memorizationGradeToday,
    memorizationEarlyReview: AppStrings.memorizationEarlyReview,
    memorizationEarlyOverride: AppStrings.memorizationEarlyOverride,
    memorizationEarlyNote: AppStrings.memorizationEarlyNote,
    memorizationNextReview: AppStrings.memorizationNextReview,
    memorizationLastReview: AppStrings.memorizationLastReview,
    memorizationNeverReviewed: AppStrings.memorizationNeverReviewed,
    memorizationHistory: AppStrings.memorizationHistory,
    memorizationNoHistory: AppStrings.memorizationNoHistory,
    memorizationQueueLimit: AppStrings.memorizationQueueLimit,
    memorizationFilterAll: AppStrings.memorizationFilterAll,
    memorizationMethodManual: AppStrings.memorizationMethodManual,
    memorizationMethodSelfCheck: AppStrings.memorizationMethodSelfCheck,
    achievementsYours: AppStrings.achievementsYours,
    streakSettingTitle: AppStrings.streakSettingTitle,
    streakSettingWird: AppStrings.streakSettingWird,
    streakSettingAny: AppStrings.streakSettingAny,
    khatmaOutOfOrderTitle: AppStrings.khatmaOutOfOrderTitle,
    khatmaOutOfOrderNote: AppStrings.khatmaOutOfOrderNote,
    khatmaStartPage: AppStrings.khatmaStartPage,
    khatmaPagesPerDay: AppStrings.khatmaPagesPerDay,
    khatmaTargetDate: AppStrings.khatmaTargetDate,
    khatmaHistoryTitle: AppStrings.khatmaHistoryTitle,
    achievementsTitle: AppStrings.achievementsTitle,
    achievementLocked: AppStrings.achievementLocked,
    achievementUnlocked: AppStrings.achievementUnlocked,
    retry: AppStrings.retry,
    loadError: AppStrings.loadError,
    jumpTitle: AppStrings.jumpTitle,
    jumpSurah: AppStrings.jumpSurah,
    jumpAyah: AppStrings.jumpAyah,
    jumpJuz: AppStrings.jumpJuz,
    jumpHizb: AppStrings.jumpHizb,
    jumpPage: AppStrings.jumpPage,
  );

  static const S en = S(
    appNameAr: 'Quran Companion',
    appNameEn: 'Quran Companion',
    navHome: 'Home',
    navMushaf: 'Mushaf',
    navRecitation: 'Recitation',
    navAudio: 'Audio',
    navMore: 'More',
    continueReading: 'Continue reading',
    comingInPhase: 'Coming in its phase, per the specification',
    contentWaitingTitle: 'Content is waiting for the official source',
    contentWaitingBody: 'The Mushaf text and font from the King Fahd Complex have not arrived with a clear licence yet, so the app will not show any ayahs until the official source is available and verified.',
    contentWaitingAction: 'Required step: place the official data archive in data/source/ and run the seed pipeline (tool/README.md).',
    wirdToday: 'Today\'s wird',
    wirdCalm: 'One page brings you closer, at your pace, no pressure',
    lastPosition: 'Last position you reached',
    noLastPosition:
        'You have not started reading yet. The first page is waiting.',
    streakDays: 'consecutive days',
    pagesThisWeek: 'pages this week',
    bookmarksCount: 'saved bookmarks',
    khatmaPlan: 'Khatma plan',
    ayahOfDay: 'Ayah of the day',
    ayahOfDayEmpty: 'The ayah of the day from the list you approve will appear here, in the official Mushaf font',
    morningAdhkar: 'Morning adhkar',
    eveningAdhkar: 'Evening adhkar',
    wirdDone: 'You completed today\'s wird, may Allah accept it',
    wirdCountingNote: 'The wird counts pages you stay on for at least 3 seconds, and the same page counts once per day.',
    mushafSubtitle: 'Choose a surah, or jump by page number',
    surahSearchHint: 'Search by surah name or number',
    tabSurahs: 'Surahs',
    tabJuz: 'Juz',
    tabHizb: 'Hizb',
    jumpToPage: 'Jump to page',
    favoriteSurahs: 'Your favorite surahs',
    noSurahMatch: 'No surah with this name in the list shown.',
    searchInAyahs: 'Search in ayahs',
    bookmarksAndNotes: 'Bookmarks and notes',
    previousPage: 'Previous page',
    nextPage: 'Next page',
    ayahSheetTitle: 'Ayah card',
    ayahSheetHint: 'Appears from the bottom of the screen when you tap an ayah',
    actionListen: 'Listen',
    actionBookmark: 'Bookmark',
    actionNote: 'Note',
    actionMemorize: 'Memorize it',
    actionCopy: 'Copy',
    actionShare: 'Share',
    backToMushaf: 'Back to Mushaf',
    copiedForShare:
        'The ayah and its reference are copied; paste them in any app to share',
    listenLater: 'Listening is on the Audio screen',
    memorizeLater: 'Memorization and revision are in their phase',
    noteHint: 'Write your note on the ayah',
    save: 'Save',
    cancel: 'Cancel',
    delete: 'Delete',
    edit: 'Edit',
    searchTitle: 'Search in ayahs',
    searchHint: 'Type a word or phrase to search',
    searchPhrase: 'Whole phrase',
    searchAllWords: 'All words',
    searchEmpty: 'No matching results. Try other words.',
    searchNote: 'Search runs on the imlaei text, ignoring diacritics and hamzas; the displayed text stays exactly as sourced.',
    moreSubtitle: 'Adhkar, memorization and settings in one place',
    menuAdhkar: 'Adhkar',
    menuMemorization: 'Memorization & revision',
    menuSettings: 'Settings',
    menuAbout: 'About & licences',
    privacyLine: 'No account, no tracking, no ads. Your phone backup may include your bookmarks and memorization, but not your recordings or audio downloads',
    settingsSubtitle:
        'Everything is on your device, and you can change it any time',
    appearance: 'Appearance',
    themeLight: 'Light',
    themeDark: 'Dark',
    themeSystem: 'System',
    mushafFontSize: 'Mushaf font size',
    wirdSettings: 'Daily wird',
    wirdUnitPages: 'By pages',
    wirdUnitAyahs: 'By ayahs',
    privacyTitle: 'Privacy',
    privacyBody: 'No account, no tracking, no ads. Your phone backup may include your bookmarks and memorization, but not your recordings or audio downloads, and you can clear all your local data from here',
    deleteAllData: 'Clear all local data',
    deleteAllConfirmTitle: 'Clear all local data?',
    deleteAllConfirmBody: 'This will be deleted permanently, with no undo:\n• Bookmarks, notes and favorite surahs\n• Reading progress, last position, wird, streak and khatma plans\n• Memorization targets, reviews and achievements\n• Adhkar counters, favorites and history\n• Reminders, their notifications, quiet hours and all settings\n• Recitation sessions, their recordings and the recitation engine\n• Audio downloads\nThe Mushaf text and built-in adhkar (the app content itself) will stay as they are.',
    deleteAllDone: 'Local data cleared. A clean new start.',
    storageTitle: 'Storage',
    storageBody: 'Audio downloads, the recitation engine and recordings, with their sizes and delete options. Built-in content stays on the device.',
    aboutSubtitle:
        'Quran Companion — reading, memorization and recitation offline',
    aboutVersion: 'Version',
    aboutVersionValue: 'Set at release',
    aboutMushafSource: 'Mushaf text and font',
    aboutMushafWaiting: 'Waiting for the licensed source',
    aboutAudio: 'Audio recitations',
    aboutAudioWaiting:
        'From everyayah.com — waiting for public-release permission',
    aboutAudioBody: 'The recitations of Mahmoud Khalil Al-Husary and Muhammad Siddiq Al-Minshawi are from everyayah.com, downloaded at your request directly to your device, never bundled in the app or re-hosted. Public release waits for written permission.',
    aboutLicenses: 'Licences',
    aboutLicensesBody: 'The interface font is IBM Plex Sans Arabic under the open OFL licence, bundled inside the app. Final source names and licences will be shown here in full before release, and no content is published before its permission is complete',
    backToMore: 'Back to More',
    audioSubtitle:
        'Download per surah or ayah; it resumes from where it stopped',
    audioLicenceNotice: 'Recitations are from everyayah.com and download at your request directly to your device; they are not bundled in the app. Public release needs written permission first, so downloading now is for personal trial until permission arrives.',
    audioNotDownloaded: 'Not downloaded yet',
    audioDownloadSurah: 'Download surah',
    audioPlay: 'Play',
    audioPause: 'Pause',
    audioResume: 'Resume',
    audioRetry: 'Retry',
    audioDelete: 'Delete download',
    audioDownloading: 'Downloading',
    audioPausedState: 'Paused; resumes from where it stopped',
    audioFailed: 'Download failed',
    audioReady: 'Downloaded, works offline',
    audioChooseSurah: 'Choose the surah',
    audioDownloadsTitle: 'Downloads & storage management',
    audioStorageEmpty: 'No downloads yet. Choose a reciter and surah, and the size will show before downloading.',
    audioOfflineNote: 'Downloading needs a connection; playback after download works fully offline.',
    audioMeteredWarning: 'Note: if your connection is metered, downloading will use your data. The estimated size shows before you start.',
    audioNowPlaying: 'Now playing',
    audioPreviousAyah: 'Previous ayah',
    audioNextAyah: 'Next ayah',
    audioRepeatAyah: 'Repeat ayah',
    audioRepeatRange: 'Repeat range',
    audioRepeatSurah: 'Repeat surah',
    audioRepeatNone: 'No repeat',
    audioRepeatCount: 'Number of plays',
    audioPauseBetween: 'Pause between repeats',
    audioSpeed: 'Playback speed',
    audioSeek: 'Move playback position',
    audioPlayerTitle: 'Player',
    audioOpenPlayer: 'Open player',
    audioClosePlayer: 'Close player',
    audioEstimatedSize: 'Estimated size before download',
    audioTotalSize: 'Estimated total size for the whole Mushaf',
    audioByReference: 'Play or download by ayah reference',
    audioSurahNumber: 'Surah number',
    audioAyahNumber: 'Ayah number',
    audioContentAbsentNote: 'Surah names and text are waiting for the official source, but audio works by surah and ayah number.',
    khatmaStart: 'Start a khatma plan',
    khatmaDays30: 'Khatma in 30 days',
    khatmaDays60: 'Khatma in 60 days',
    khatmaDays90: 'Khatma in 90 days',
    khatmaPause: 'Pause',
    khatmaResume: 'Resume',
    khatmaPaused: 'The plan is paused, at your pace',
    recitationSubtitle: 'Recording and analysis are on your device only; your voice never leaves the phone',
    practiceRange: 'Range',
    practiceSurah: 'Surah',
    practiceFromAyah: 'From ayah',
    practiceToAyah: 'To ayah',
    practiceMode: 'Mode',
    textHiddenMode: 'Text hidden',
    textShownMode: 'Text shown',
    startRecitation: 'Start recitation',
    selfCheckNote: 'Self-check always works without any model: recite from memory, then listen to your recording and mark the positions you want to review.',
    recordingNow: 'Recording',
    stopRecording: 'Stop',
    revealText: 'Reveal text',
    hideText: 'Hide text',
    textHiddenHint: 'The text is hidden. Recite from memory, and reveal it whenever you need.',
    sessionSummary: 'Session summary',
    replayRecording: 'Listen to the recording',
    stopReplay: 'Stop listening',
    reviewPositions: 'Positions to review; listen to your recording at them',
    uncertainPositions: 'Uncertain positions, not counted as errors',
    noReviewPositions: 'You marked no positions for review.',
    playPosition: 'Listen to this position',
    dismissFlag: 'Dismiss the note',
    selfMarkTitle: 'Mark a position yourself',
    selfMarkAyah: 'Ayah number',
    selfMarkWord: 'Word number (optional)',
    selfMarkAdd: 'Mark for review',
    gradeTitle: 'Grade your memorization yourself after the session',
    retrySession: 'Retry',
    finishSession: 'Finish',
    deleteSession: 'Delete session and its recording',
    analyzing: 'Analyzing the recording on your device…',
    modelNotDownloaded: 'Recitation engine not downloaded',
    modelDownload: 'Download the engine',
    modelDownloading: 'Downloading the engine…',
    modelInstalled: 'Recitation engine downloaded, works offline',
    modelAwaitingDevice: 'The engine is waiting for device trial and validation before it can be relied on; its results are review notes only.',
    modelDelete: 'Delete the engine',
    keepRecordings: 'Keep session recordings',
    keepRecordingsNote: 'By default a recording is deleted when you leave the summary or retry. Turn this on only if you want to keep it on your device.',
    recitationSettings: 'Recitation',
    hijriCalculated: 'Hijri (calculated)',
    wirdSetupTitle: 'Wird & khatma setup',
    wirdSetupLink: 'Wird & khatma setup',
    khatmaCustom: 'Custom khatma',
    khatmaCustomDays: 'Khatma days',
    khatmaStartCustom: 'Start the custom khatma',
    revisionToday: 'Today\'s revision',
    noRevisionToday: 'No reviews due today',
    onboardingTitle: 'Welcome to Quran Companion',
    onboardingBody: 'Reading, memorization, recitation and adhkar — all on your device and offline.\n\nNo account, no tracking, no ads, and your recordings never leave the phone. Your phone backup may include your bookmarks and memorization, but not your recordings or audio downloads.\n\nThe internet is used only if you ask to download a recitation or the recitation engine; everything else works fully offline.',
    onboardingStart: 'Start',
    languageTitle: 'Interface language',
    languageArabic: 'العربية',
    languageEnglish: 'English',
    languageNote: 'Arabic is the default interface language; English flips the whole interface to left-to-right with full translation. Qur\'an text stays Arabic.',
    vibrationTitle: 'Vibration',
    vibrationNote: 'A gentle vibration when an adhkar counter completes.',
    hijriAdjustTitle: 'Hijri date adjustment',
    hijriAdjustNote: 'The Hijri date is calculated, not official; adjust it by a day or two if it differs in your country.',
    quietHoursTitle: 'Quiet hours',
    quietHoursNote: 'Reminders inside quiet hours are skipped or deferred to their end, as you choose.',
    quietSkip: 'Skip the reminder',
    quietDefer: 'Defer to end of quiet hours',
    quietClear: 'Clear quiet hours',
    remindersTitle: 'Reminders',
    remindersNote: 'Reminders at a clock time you choose for each type, with no prayer times. They are opt-in only: notification permission is requested when you create your first reminder, not when you open the app.',
    reminderAdd: 'Add reminder',
    immersiveReaderTitle: 'Immersive reading',
    immersiveReaderNote: 'Hide the reader bars while reading, with a small button to show them. Off by default.',
    fontPreviewSample: 'Preview of the Mushaf font size before you read',
    adhkarPendingTitle: 'Adhkar content is waiting for the licensed source',
    adhkarPendingBody: 'The categories and counter are ready, but the adhkar texts, counts and sources are still waiting for a licensed source and review, so what is shown is clearly labelled placeholder slots with no dhikr text.',
    adhkarPlaceholderItem: 'Design placeholder — waiting for the source',
    adhkarTypePending: 'Type: waiting for the source',
    adhkarSourcePending: 'Source: waiting for the licensed source',
    adhkarCounterReset: 'Reset counter',
    adhkarCountTap: 'Count',
    memorizationBasicsNote:
        'Short reviews at the right time keep what you memorized',
    memorizationNewTarget: 'New memorization target',
    memorizationDueToday: 'Due today',
    memorizationMemorizedTargets: 'Memorized targets',
    memorizationReviewDays: 'Review days',
    memorizationNoTargets: 'No memorization targets yet. Add the first by surah, ayah range, or page.',
    memorizationRepeatListen: 'Repeat listen',
    memorizationRepeatCount: 'Range repeat count',
    memorizationAudioNotDownloaded: 'Some ayahs of this target are not downloaded yet; playing downloads them at your request and needs a connection, then works offline.',
    memorizationAudioReady: 'Target audio downloaded, works offline',
    memorizationEditTarget: 'Edit target',
    memorizationDeleteTarget: 'Delete target',
    memorizationDeleteConfirm: 'The target and its review history will be deleted permanently. This cannot be undone.',
    memorizationPause: 'Pause',
    memorizationResume: 'Resume',
    memorizationPaused: 'Paused, out of today\'s queue',
    memorizationStatus: 'Target status',
    memorizationOverlapHint:
        'This target overlaps another; each keeps its own schedule.',
    memorizationGradeToday: 'Grade today\'s review:',
    memorizationEarlyReview: 'Review early, before its date',
    memorizationEarlyOverride:
        'Count an early “good” and move the date (override)',
    memorizationEarlyNote: 'An early “good” is logged but changes nothing unless you override; “forgot” always applies.',
    memorizationNextReview: 'Next review',
    memorizationLastReview: 'Last review',
    memorizationNeverReviewed: 'Not reviewed yet',
    memorizationHistory: 'Review history',
    memorizationNoHistory: 'No reviews recorded yet.',
    memorizationQueueLimit: 'Daily queue limit',
    memorizationFilterAll: 'All',
    memorizationMethodManual: 'Manual',
    memorizationMethodSelfCheck: 'From a recitation session',
    achievementsYours: 'Your achievements',
    streakSettingTitle: 'Streak counting',
    streakSettingWird: 'By completing the wird',
    streakSettingAny: 'By any reading',
    khatmaOutOfOrderTitle: 'Count out-of-order reading in the khatma',
    khatmaOutOfOrderNote: 'On: every page you read advances the khatma. Off: only sequential progress from the start page. Out-of-order reading counts for the wird and streak either way.',
    khatmaStartPage: 'Start page',
    khatmaPagesPerDay: 'Pages per day',
    khatmaTargetDate: 'Target finish date',
    khatmaHistoryTitle: 'Previous khatmas',
    achievementsTitle: 'Achievements',
    achievementLocked: 'Locked',
    achievementUnlocked: 'Unlocked',
    retry: 'Try again',
    loadError: 'Something went wrong loading local data.',
    jumpTitle: 'Jump to',
    jumpSurah: 'Surah',
    jumpAyah: 'Ayah',
    jumpJuz: 'Juz',
    jumpHizb: 'Hizb',
    jumpPage: 'Page',
  );

  static S of(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'en' ? en : ar;
}

extension LocalizedStrings on BuildContext {
  S get s => S.of(this);
  bool get isEnglish => s.isEnglish;

  /// Inline two-language string for labels that are built with
  /// values (counts, dates) rather than fixed fields.
  String tr(String arabic, String english) => isEnglish ? english : arabic;
}
