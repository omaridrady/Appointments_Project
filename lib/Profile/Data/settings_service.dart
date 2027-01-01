import 'package:appointments_projects_app/Profile/Bloc/Settings/settings_state.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// The settings are saved on the phone, not in the API
class SettingsService {
  static const _darkModeKey = 'settings_dark_mode';
  static const _notificationsKey = 'settings_notifications_enabled';

  static Future<SettingsState> getSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return SettingsState(
        darkMode: prefs.getBool(_darkModeKey) ?? false,
        notificationsEnabled: prefs.getBool(_notificationsKey) ?? true,
      );
    } catch (_) {
      debugPrint('Could not load app settings. Using defaults.');
      return const SettingsState();
    }
  }

  static Future<void> saveDarkMode(bool value) => _save(_darkModeKey, value);

  static Future<void> saveNotifications(bool value) =>
      _save(_notificationsKey, value);

  static Future<void> _save(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setBool(key, value)) {
      throw Exception('Could not save settings.');
    }
  }
}
