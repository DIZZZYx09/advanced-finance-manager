import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  // Existing aliases (preserved for backwards compatibility across all screens)
  static const Color slateNavy = Color(0xFF0F172A);
  static const Color tealAccent = Color(0xFF0D9488);
  static const Color incomeGreen = Color(0xFF16A34A);
  static const Color expenseRed = Color(0xFFDC2626);
  static const Color warningAmber = Color(0xFFD97706);
  static const Color exceededCrimson = Color(0xFFB91C1C);

  // Light Mode tokens (from AFMindex.css)
  static const Color lightBackground = Color(0xFFF8FAFC); // --canvas
  static const Color lightSurface = Color(0xFFFFFFFF); // --panel
  static const Color lightBorder = Color(0xFFE2E8F0); // --line
  static const Color lightInk = Color(0xFF0F172A); // --ink
  static const Color lightMuted = Color(0xFF526176); // --muted
  static const Color lightWell = Color(0xFFF0F4F8); // --well
  static const Color lightTealInk = Color(0xFF0F766E); // --teal-ink
  static const Color lightTealWash = Color(0xFFE4F5F2); // --teal-wash
  static const Color lightGood = Color(0xFF166534); // --good
  static const Color lightGoodWash = Color(0xFFE5F4EB); // --good-wash
  static const Color lightBad = Color(0xFFB91C1C); // --bad
  static const Color lightBadWash = Color(0xFFFBE9E9); // --bad-wash
  static const Color lightWarn = Color(0xFF92400E); // --warn
  static const Color lightWarnWash = Color(0xFFFDF0D9); // --warn-wash
  static const Color lightBlueInk = Color(0xFF1D4ED8); // --blue-ink
  static const Color lightBlueWash = Color(0xFFEAF0FF); // --blue-wash
  static const Color lightVioletInk = Color(0xFF6D28D9); // --violet-ink
  static const Color lightVioletWash = Color(0xFFF0EBFF); // --violet-wash

  // Dark Mode tokens (from AFMindex.css)
  static const Color darkBackground = Color(0xFF0B1120); // --canvas
  static const Color darkSurface = Color(0xFF162032); // --panel
  static const Color darkBorder = Color(0xFF243248); // --line
  static const Color darkInk = Color(0xFFF1F5F9); // --ink
  static const Color darkMuted = Color(0xFFAEBED2); // --muted
  static const Color darkWell = Color(0xFF1E2B40); // --well
  static const Color darkTealInk = Color(0xFF73E3D3); // --teal-ink
  static const Color darkTealWash = Color(0xFF153A3E); // --teal-wash
  static const Color darkGood = Color(0xFF86EFAC); // --good
  static const Color darkGoodWash = Color(0xFF1B3B33); // --good-wash
  static const Color darkBad = Color(0xFFFCA5A5); // --bad
  static const Color darkBadWash = Color(0xFF422B38); // --bad-wash
  static const Color darkWarn = Color(0xFFFCD58B); // --warn
  static const Color darkWarnWash = Color(0xFF423426); // --warn-wash
  static const Color darkBlueInk = Color(0xFFA8C4FF); // --blue-ink
  static const Color darkBlueWash = Color(0xFF243958); // --blue-wash
  static const Color darkVioletInk = Color(0xFFD8C3FF); // --violet-ink
  static const Color darkVioletWash = Color(0xFF332951); // --violet-wash

  // Hero card wave accent
  static const Color heroWaveMint = Color(0xFF79E4D2);
}

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.tealAccent,
        primary: AppColors.lightTealInk,
        secondary: AppColors.tealAccent,
        surface: AppColors.lightSurface,
        onSurface: AppColors.lightInk,
        outline: AppColors.lightBorder,
        surfaceContainerHighest: AppColors.lightWell,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: AppColors.lightBackground,
      hintColor: AppColors.lightMuted,
      dividerColor: AppColors.lightBorder,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.lightBackground,
        foregroundColor: AppColors.lightInk,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.lightBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.lightSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.lightTealInk, width: 1.5),
        ),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: AppColors.lightSurface,
        indicatorColor: AppColors.lightTealWash,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.tealAccent,
        primary: AppColors.darkTealInk,
        secondary: AppColors.darkTealInk,
        surface: AppColors.darkSurface,
        onSurface: AppColors.darkInk,
        outline: AppColors.darkBorder,
        surfaceContainerHighest: AppColors.darkWell,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: AppColors.darkBackground,
      hintColor: AppColors.darkMuted,
      dividerColor: AppColors.darkBorder,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkBackground,
        foregroundColor: AppColors.darkInk,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.darkBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.darkTealInk, width: 1.5),
        ),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: AppColors.darkSurface,
        indicatorColor: AppColors.darkTealWash,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
    );
  }
}