import 'package:appointments_projects_app/Helpers/Theme/app_colors.dart';
import 'package:appointments_projects_app/Helpers/Theme/app_text.dart';
import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    scaffoldBackgroundColor: AppColors.screenColor,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.screenColor,
      titleTextStyle: AppText.header,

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
      extendedSizeConstraints: BoxConstraints.tightFor(height: 48),
    ),
    textTheme: TextTheme(
      titleLarge: AppText.header,
      titleMedium: AppText.title,
      bodyMedium: AppText.body,
      bodySmall: AppText.caption,
    ),
  );
}
