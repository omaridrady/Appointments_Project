import 'package:appointments_projects_app/models/user_type.dart';

abstract class SettingsEvent {}

// Sent after login, before opening the pages
class SetUser extends SettingsEvent {
  final String userId;
  final enUserType userType;
  SetUser({required this.userId, required this.userType});
}

class LogOut extends SettingsEvent {}

class ChangeDarkMode extends SettingsEvent {
  final bool value;
  ChangeDarkMode({required this.value});
}

class ChangeNotifications extends SettingsEvent {
  final bool value;
  ChangeNotifications({required this.value});
}
