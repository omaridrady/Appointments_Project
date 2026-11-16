import 'package:appointments_projects_app/Helpers/Navigation/pages_navigator.dart';
import 'package:appointments_projects_app/Helpers/Theme/app_theme.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(MaterialApp(
    theme: AppTheme.lightTheme,
    debugShowCheckedModeBanner: false,
    home: PagesNavigator(),));
}

