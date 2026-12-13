import 'package:material_ui/material_ui.dart';

/// Central theme file: every colour, text size and spacing value comes from here
/// (Assignment 1 style guide, section 5.3).
class AppColors {
  static const primary = Color(0xFF4F46E5);
  static const accent = Color(0xFFF59E0B);
  static const background = Color(0xFFF8FAFC);
  static const text = Color(0xFF1E293B);
  static const success = Color(0xFF16A34A);
  static const danger = Color(0xFFDC2626);
  static const border = Color(0xFFE2E8F0);
  static const muted = Color(0xFF475569);
  static const completedBg = Color(0xFFDCFCE7);
}

class AppSpacing {
  static const double unit = 8;
  static const double screen = 16;
  static const double card = 16;
  static const double radiusCard = 12;
  static const double radiusButton = 8;
  static const double minTouch = 48;
}

class AppTheme {
  static const TextTheme _textTheme = TextTheme(
    headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.text),
    titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: AppColors.text),
    bodyLarge: TextStyle(fontSize: 16, color: AppColors.text),
    bodyMedium: TextStyle(fontSize: 16, color: AppColors.text),
    bodySmall: TextStyle(fontSize: 12, color: AppColors.muted),
    labelLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
  );

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(seedColor: AppColors.primary).copyWith(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      secondary: AppColors.accent,
      onSecondary: AppColors.text,
      surface: Colors.white,
      onSurface: AppColors.text,
      error: AppColors.danger,
    );
    final buttonShape =
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radiusButton));

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Roboto',
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.background,
      textTheme: _textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.muted,
        selectedLabelStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
        unselectedLabelStyle: TextStyle(fontSize: 12),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.text,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, AppSpacing.minTouch),
          shape: buttonShape,
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, AppSpacing.minTouch),
          shape: buttonShape,
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }

  /// Shared text-field / dropdown look (used by AppTextField and AppDropdown).
  static InputDecoration inputDecoration({
    required String label,
    String? hint,
    Widget? prefixIcon,
    Widget? suffixIcon,
    EdgeInsetsGeometry? contentPadding,
  }) {
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
          borderSide: BorderSide(color: c, width: w),
        );
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white,
      contentPadding: contentPadding,
      labelStyle: const TextStyle(color: AppColors.muted),
      border: border(AppColors.border),
      enabledBorder: border(AppColors.border),
      focusedBorder: border(AppColors.primary, 2),
      errorBorder: border(AppColors.danger),
      focusedErrorBorder: border(AppColors.danger, 2),
    );
  }
}
