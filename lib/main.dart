import 'package:appointments_projects_app/Auth/presentation/screens/new_user_type_screen.dart';
import 'package:appointments_projects_app/Helpers/Theme/app_theme.dart';
import 'package:appointments_projects_app/Profile/Bloc/Settings/settings_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/Settings/settings_state.dart';
import 'package:appointments_projects_app/Profile/Data/settings_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  final savedSettings = await SettingsService.getSettings();

  runApp(
    BlocProvider(
      create: (_) => SettingsBloc(savedSettings: savedSettings),
      child: BlocBuilder<SettingsBloc, SettingsState>(
        buildWhen: (previous, current) => previous.darkMode != current.darkMode,
        builder: (context, state) => MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: state.darkMode ? ThemeMode.dark : ThemeMode.light,
          debugShowCheckedModeBanner: false,
          home: const NewUserTypeScreen(),
        ),
      ),
    ),
  );
}
// run this to connect to server

//& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" reverse tcp:5197 tcp:5197
//& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" reverse tcp:5197 tcp:5197