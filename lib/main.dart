import 'package:appointments_projects_app/Helpers/app_settings.dart';
import 'package:appointments_projects_app/Auth/presentation/screens/new_user_type_screen.dart';
import 'package:appointments_projects_app/Helpers/Theme/app_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await AppSettings.instance.load();

  runApp(
    AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (context, _) => MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: AppSettings.instance.themeMode,
        debugShowCheckedModeBanner: false,
        home: const NewUserTypeScreen(),
      ),
    ),
  );
}
// run this to connect to server

//& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" reverse tcp:5197 tcp:5197
//& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" reverse tcp:5197 tcp:5197