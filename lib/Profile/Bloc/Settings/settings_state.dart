import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/user_type.dart';

class SettingsState {
  // ChangeDarkMode and ChangeNotifications
  final enStatus status;
  // LogOut
  final enStatus logoutStatus;
  final bool darkMode;
  final bool notificationsEnabled;
  final String? errorMessage;
  final String? userId;
  final enUserType? userType;

  const SettingsState({
    this.status = enStatus.initial,
    this.logoutStatus = enStatus.initial,
    this.darkMode = false,
    this.notificationsEnabled = true,
    this.errorMessage,
    this.userId,
    this.userType,
  });

  SettingsState copyWith({
    enStatus? status,
    enStatus? logoutStatus,
    bool? darkMode,
    bool? notificationsEnabled,
    String? Function()? errorMessage,
    String? userId,
    enUserType? userType,
  }) {
    return SettingsState(
      status: status ?? this.status,
      logoutStatus: logoutStatus ?? this.logoutStatus,
      darkMode: darkMode ?? this.darkMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      userId: userId ?? this.userId,
      userType: userType ?? this.userType,
    );
  }
}
