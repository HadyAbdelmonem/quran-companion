import 'dart:async' show unawaited;

import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/database/providers.dart';
import '../core/localization/strings.dart';
import '../core/theme/app_theme.dart';
import '../features/home/onboarding_screen.dart';
import 'router.dart';

/// Arabic-first app shell (D-08): default locale Arabic RTL,
/// English interface fully translated LTR (Phase 6, UI-01).
/// Appearance and the interface text-scale multiplier come from
/// persisted settings (ST-01) and cover the whole app including
/// the bottom navigation (DS-01 v3/v4). The system text scale is
/// multiplied, never capped (T-04).
class QuranCompanionApp extends ConsumerStatefulWidget {
  const QuranCompanionApp({super.key});

  @override
  ConsumerState<QuranCompanionApp> createState() => _QuranCompanionAppState();
}

class _QuranCompanionAppState extends ConsumerState<QuranCompanionApp>
    with WidgetsBindingObserver {
  // Last seen UTC offset + local date (Cycle 2): a resume after a
  // time-zone change or a new day re-syncs the reminder schedule,
  // not only a cold start.
  Duration _lastOffset = DateTime.now().timeZoneOffset;
  String _lastDate = _dateKey(DateTime.now());

  static String _dateKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    final now = DateTime.now();
    final offset = now.timeZoneOffset;
    final date = _dateKey(now);
    if (offset == _lastOffset && date == _lastDate) return;
    _lastOffset = offset;
    _lastDate = date;
    // Never requests permission (AD-04); failure retries next resume.
    unawaited(
      ref
          .read(reminderServiceProvider)
          .syncSchedule()
          .then((_) {}, onError: (_) {}),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider).value;
    final themeMode = settings?.themeMode ?? ThemeMode.system;
    final english = settings?.language == 'en';
    final uiTextScale = settings?.uiTextScale ?? 1.0;

    Widget scaled(BuildContext context, Widget? child) {
      final media = MediaQuery.of(context);
      return MediaQuery(
        data: media.copyWith(
          textScaler: TextScaler.linear(
            media.textScaler.scale(1) * uiTextScale,
          ),
        ),
        child: child ?? const SizedBox.shrink(),
      );
    }

    final delegates = <LocalizationsDelegate<dynamic>>[
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ];
    // T-35: first-run onboarding (privacy/offline) shown once,
    // without shell navigation, in the chosen language. While
    // settings load, show nothing rather than flashing onboarding
    // at returning users.
    if (settings != null && !settings.onboardingSeen) {
      return MaterialApp(
        title: english ? S.en.appNameEn : S.ar.appNameAr,
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(Brightness.light),
        darkTheme: buildAppTheme(Brightness.dark),
        themeMode: themeMode,
        locale: Locale(english ? 'en' : 'ar'),
        supportedLocales: const [Locale('ar'), Locale('en')],
        localizationsDelegates: delegates,
        builder: scaled,
        home: const OnboardingScreen(),
      );
    }
    return MaterialApp.router(
      title: english ? S.en.appNameEn : S.ar.appNameAr,
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: themeMode,
      locale: Locale(english ? 'en' : 'ar'), // T-30
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: delegates,
      builder: scaled,
      routerConfig: appRouter,
    );
  }
}
