import 'package:material_ui/material_ui.dart';

class AppColors {
  static const Color primary = Color(0xFF3E1255);
  static const Color primaryLight = Color(0xFF5E237B);
  static const Color primaryDark = Color(0xFF240933);
  static const Color background = Color(0xFFF3F1F6);
  static const Color surface = Colors.white;
  static const Color textPrimary = Color(0xFF231F29);
  static const Color textSecondary = Color(0xFF6B6575);
  static const Color divider = Color(0xFFE6E1EC);

  // Status tiles matching dashboard layout
  static const Color statusAll = Color(0xFF3BA8D8);
  static const Color statusOverspeed = Color(0xFFEF6C42);
  static const Color statusRunning = Color(0xFF28A745);
  static const Color statusIdle = Color(0xFFE3B834);
  static const Color statusStopped = Color(0xFFB3322F);

  static const LinearGradient headerGradient = LinearGradient(
    colors: [primaryDark, primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppTheme {
  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.primaryLight,
        surface: AppColors.surface,
      ),
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 1.5,
        shadowColor: Colors.black12,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFF4F3F6),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }
}
