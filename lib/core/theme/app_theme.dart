import 'package:material_ui/material_ui.dart';

/// Design tokens: spec §33/§40.2 as approved in DS-01 v3
/// (owner approval 23 Dec 2026). Light = warm paper + forest green +
/// gilt decoration; dark applies to the whole app including the
/// bottom navigation. The wird card stays calm beige (.well in v3).
abstract final class AppColors {
  static const lightBackground = Color(0xFFFAF6EC);
  static const lightSurface = Color(0xFFFFFDF6);
  static const lightWell = Color(0xFFF1E9D6);
  static const lightText = Color(0xFF1C1B18);
  static const lightText2 = Color(0xFF454137);
  static const lightMuted = Color(0xFF655F50);
  static const lightPrimary = Color(0xFF1F4D3A);
  static const lightPrimaryDeep = Color(0xFF143527);
  static const lightOnPrimary = Color(0xFFF5EFE0);
  static const lightAccent = Color(0xFFB08D57); // gilt, decoration only
  static const lightAccentDeep = Color(0xFF8A6D3B);
  static const lightRule = Color(0xFFD8CDB2);
  static const lightRuleSoft = Color(0xFFE4DAC2);
  static const lightSuccess = Color(0xFF276B45);
  static const lightError = Color(0xFFA93226);

  static const darkBackground = Color(0xFF121512);
  static const darkSurface = Color(0xFF1B201B);
  static const darkWell = Color(0xFF232923);
  static const darkText = Color(0xFFECE7DA);
  static const darkText2 = Color(0xFFCFC9B8);
  static const darkMuted = Color(0xFFAAA48F);
  static const darkPrimary = Color(0xFF8CC3A6);
  static const darkOnPrimary = Color(0xFF0F2A1F);
  static const darkAccent = Color(0xFFC9A86A); // decoration only
  static const darkRule = Color(0xFF39413A);
  static const darkRuleSoft = Color(0xFF2A312B);
  static const darkSuccess = Color(0xFF6BBF8E);
  static const darkError = Color(0xFFE57368);
}

/// Semantic colours beyond ColorScheme, resolved per brightness so
/// screens never hard-code light values (dark = whole app, DS-01 v3).
class AppPalette {
  const AppPalette(this.brightness);
  final Brightness brightness;
  bool get dark => brightness == Brightness.dark;

  Color get background =>
      dark ? AppColors.darkBackground : AppColors.lightBackground;
  Color get surface => dark ? AppColors.darkSurface : AppColors.lightSurface;
  Color get well => dark ? AppColors.darkWell : AppColors.lightWell;
  Color get text => dark ? AppColors.darkText : AppColors.lightText;
  Color get text2 => dark ? AppColors.darkText2 : AppColors.lightText2;
  Color get muted => dark ? AppColors.darkMuted : AppColors.lightMuted;
  Color get primary => dark ? AppColors.darkPrimary : AppColors.lightPrimary;
  Color get onPrimary =>
      dark ? AppColors.darkOnPrimary : AppColors.lightOnPrimary;
  Color get gilt => dark ? AppColors.darkAccent : AppColors.lightAccent;
  Color get giltDeep => dark ? AppColors.darkAccent : AppColors.lightAccentDeep;
  Color get rule => dark ? AppColors.darkRule : AppColors.lightRule;
  Color get ruleSoft => dark ? AppColors.darkRuleSoft : AppColors.lightRuleSoft;
  Color get success => dark ? AppColors.darkSuccess : AppColors.lightSuccess;
  Color get error => dark ? AppColors.darkError : AppColors.lightError;
}

extension PaletteContext on BuildContext {
  AppPalette get palette => AppPalette(Theme.of(this).brightness);
}

ThemeData buildAppTheme(Brightness brightness) {
  final p = AppPalette(brightness);
  final scheme = ColorScheme.fromSeed(
    seedColor: p.primary,
    brightness: brightness,
    surface: p.background,
    onSurface: p.text,
    primary: p.primary,
    onPrimary: p.onPrimary,
    error: p.error,
    outline: p.rule,
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: p.background,
    // IBM Plex Sans Arabic is bundled once the font asset is added
    // with its OFL licence (LICENSES.md); until then the platform
    // Arabic font is used. Qur'an text uses the dataset Hafs font
    // only (D-02), never this UI font.
    fontFamily: 'IBMPlexSansArabic',
    fontFamilyFallback: const ['Noto Sans Arabic', 'sans-serif'],
    appBarTheme: AppBarTheme(
      backgroundColor: p.background,
      foregroundColor: p.text,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: p.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: p.ruleSoft),
      ),
      margin: const EdgeInsets.only(bottom: 12),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 72,
      backgroundColor: p.surface,
      indicatorColor: p.well,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 13,
          color: states.contains(WidgetState.selected) ? p.primary : p.muted,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w600
              : FontWeight.normal,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected) ? p.primary : p.muted,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.surface,
      hintStyle: TextStyle(color: p.muted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: p.muted),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: p.muted),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: p.primary, width: 1.6),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: p.primary,
        foregroundColor: p.onPrimary,
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: p.primary,
        minimumSize: const Size(48, 48),
      ),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: p.primary,
      textColor: p.text,
      minTileHeight: 56,
    ),
    dividerTheme: DividerThemeData(color: p.ruleSoft, thickness: 1),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: p.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}

/// Arabic-Indic digits for display (DS-01 v3 uses Arabic-Indic in UI).
String arabicDigits(Object value) {
  const digits = '٠١٢٣٤٥٦٧٨٩';
  return value.toString().replaceAllMapped(
    RegExp(r'[0-9]'),
    (m) => digits[int.parse(m.group(0)!)],
  );
}
