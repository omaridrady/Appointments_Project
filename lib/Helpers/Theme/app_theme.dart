import 'package:appointments_projects_app/Helpers/Theme/app_colors.dart';
import 'package:appointments_projects_app/Helpers/Theme/app_text.dart';
import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    scaffoldBackgroundColor: AppColors.screenColor,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.screenColor,
      titleTextStyle: AppText.header,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    navigationBarTheme: NavigationBarThemeData(
      indicatorColor: AppColors.IconsBackColor,
    ),
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      surface: AppColors.screenColor,
      surfaceContainer: AppColors.cardsColor,
      onSurfaceVariant: AppColors.inkMuted,
      onSurface: AppColors.ink,
      primaryContainer: AppColors.IconsBackColor,
      onPrimaryContainer: AppColors.IconsColor,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      shape: StadiumBorder(),
    ),
    textTheme: TextTheme(
      titleLarge: AppText.header,
      titleMedium: AppText.title,
      bodyMedium: AppText.body,
      bodySmall: AppText.caption,
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.screenColor,
      hintStyle: AppText.body.copyWith(color: AppColors.inkMuted),
      prefixIconColor: AppColors.inkMuted,
      suffixIconColor: AppColors.inkMuted,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: AppColors.IconsBackColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: AppColors.IconsBackColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.red.shade400),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.red.shade400, width: 1.5),
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: EdgeInsets.symmetric(vertical: 16),
        textStyle: AppText.body.copyWith(fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),

    // Link buttons (Forgot Password?, Sign up for free)
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        textStyle: AppText.body.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
  );

  static final ThemeData darkTheme = _buildDarkTheme();

  static ThemeData _buildDarkTheme() {
    final color = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
      primary: const Color(0xFF9ABEFF),
      onPrimary: const Color(0xFF142440),
      surface: const Color(0xFF141B27),
      surfaceContainer: const Color(0xFF202B3A),
      surfaceContainerHighest: const Color(0xFF2C3849),
      onSurface: const Color(0xFFF2F5FC),
      onSurfaceVariant: const Color(0xFFBBC7D8),
      primaryContainer: const Color(0xFF263D63),
      onPrimaryContainer: const Color(0xFFD1E2FF),
      outline: const Color(0xFF8290A4),
      outlineVariant: const Color(0xFF394659),
    );

    OutlineInputBorder inputBorder(Color borderColor, {double width = 1}) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: borderColor, width: width),
      );
    }

    return ThemeData(
      brightness: Brightness.dark,
      colorScheme: color,
      scaffoldBackgroundColor: color.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: color.surface,
        foregroundColor: color.onSurface,
        titleTextStyle: AppText.header.copyWith(color: color.onSurface),
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      navigationBarTheme: NavigationBarThemeData(
        indicatorColor: color.primaryContainer,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: color.primary,
        foregroundColor: color.onPrimary,
        shape: const StadiumBorder(),
      ),
      textTheme: TextTheme(
        titleLarge: AppText.header.copyWith(color: color.onSurface),
        titleMedium: AppText.title.copyWith(color: color.onSurface),
        bodyMedium: AppText.body.copyWith(color: color.onSurface),
        bodySmall: AppText.caption.copyWith(color: color.onSurfaceVariant),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: color.surface,
        hintStyle: AppText.body.copyWith(color: color.onSurfaceVariant),
        prefixIconColor: color.onSurfaceVariant,
        suffixIconColor: color.onSurfaceVariant,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: inputBorder(color.outlineVariant),
        enabledBorder: inputBorder(color.outlineVariant),
        focusedBorder: inputBorder(color.primary, width: 1.5),
        errorBorder: inputBorder(color.error),
        focusedErrorBorder: inputBorder(color.error, width: 1.5),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: color.primary,
          foregroundColor: color.onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle: AppText.body.copyWith(fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: color.primary,
          textStyle: AppText.body.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
