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

  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.darkScreenColor,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.darkScreenColor,
      foregroundColor: AppColors.darkInk,
      titleTextStyle: AppText.header.copyWith(color: AppColors.darkInk),
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    navigationBarTheme: NavigationBarThemeData(
      indicatorColor: AppColors.darkIconsBackColor,
    ),
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.dark,
      primary: AppColors.darkPrimary,
      onPrimary: AppColors.darkOnPrimary,
      surface: AppColors.darkScreenColor,
      surfaceContainer: AppColors.darkCardsColor,
      surfaceContainerHighest: AppColors.darkHighestCardsColor,
      onSurfaceVariant: AppColors.darkInkMuted,
      onSurface: AppColors.darkInk,
      primaryContainer: AppColors.darkIconsBackColor,
      onPrimaryContainer: AppColors.darkIconsColor,
      outline: AppColors.darkOutline,
      outlineVariant: AppColors.darkBorder,
      error: AppColors.darkError,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AppColors.darkPrimary,
      foregroundColor: AppColors.darkOnPrimary,
      shape: StadiumBorder(),
    ),
    textTheme: TextTheme(
      titleLarge: AppText.header.copyWith(color: AppColors.darkInk),
      titleMedium: AppText.title.copyWith(color: AppColors.darkInk),
      bodyMedium: AppText.body.copyWith(color: AppColors.darkInk),
      bodySmall: AppText.caption.copyWith(color: AppColors.darkInkMuted),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.darkScreenColor,
      hintStyle: AppText.body.copyWith(color: AppColors.darkInkMuted),
      prefixIconColor: AppColors.darkInkMuted,
      suffixIconColor: AppColors.darkInkMuted,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: AppColors.darkBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: AppColors.darkBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: AppColors.darkPrimary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: AppColors.darkError),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: AppColors.darkError, width: 1.5),
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.darkPrimary,
        foregroundColor: AppColors.darkOnPrimary,
        elevation: 0,
        padding: EdgeInsets.symmetric(vertical: 16),
        textStyle: AppText.body.copyWith(fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),

    // Link buttons (Forgot Password?, Sign up for free)
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.darkPrimary,
        textStyle: AppText.body.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
  );
}
