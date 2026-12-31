import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/team_notification.dart';

class TeamNotificationsState {
  final enStatus status;
  final bool marking;
  final List<TeamNotification> notifications;
  final String? errorMessage;

  const TeamNotificationsState({
    this.status = enStatus.initial,
    this.marking = false,
    this.notifications = const [],
    this.errorMessage,
  });

  bool get isBusy => status == enStatus.loading || marking;

  int get unreadCount => notifications.where((item) => !item.isRead).length;

  TeamNotificationsState copyWith({
    enStatus? status,
    bool? marking,
    List<TeamNotification>? notifications,
    String? errorMessage,
  }) {
    return TeamNotificationsState(
      status: status ?? this.status,
      marking: marking ?? this.marking,
      notifications: notifications ?? this.notifications,
      errorMessage: errorMessage,
    );
  }
}
