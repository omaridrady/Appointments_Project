import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings extends ChangeNotifier {
  AppSettings._();

  static final instance = AppSettings._();
  static const _darkModeKey = 'settings_dark_mode';
  static const _notificationsKey = 'settings_notifications_enabled';

  bool _darkMode = false;
  bool _notificationsEnabled = true;

  bool get darkMode => _darkMode;
  bool get notificationsEnabled => _notificationsEnabled;
  ThemeMode get themeMode => _darkMode ? ThemeMode.dark : ThemeMode.light;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _darkMode = prefs.getBool(_darkModeKey) ?? false;
      _notificationsEnabled = prefs.getBool(_notificationsKey) ?? true;
    } catch (_) {
      debugPrint('Could not load app settings. Using defaults.');
    }
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setBool(_darkModeKey, value)) {
      throw StateError('Could not save theme preference.');
    }
    _darkMode = value;
    notifyListeners();
  }

  // Stores the user's preference locally. Notification delivery can use
  // this value when the notification service is connected.
  Future<void> setNotificationsEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setBool(_notificationsKey, value)) {
      throw StateError('Could not save notification preference.');
    }
    _notificationsEnabled = value;
    notifyListeners();
  }
}
