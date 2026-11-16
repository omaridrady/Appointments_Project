import 'package:appointments_projects_app/Core/Theme/app_colors.dart';
import 'package:appointments_projects_app/Core/Navigation/pages_navigator.dart';
import 'package:appointments_projects_app/Core/Theme/app_theme.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(MaterialApp(
    theme: AppTheme.lightTheme,
    debugShowCheckedModeBanner: false,
    home: PagesNavigator(),));
}

