import 'package:appointments_projects_app/models/team_notification.dart';

abstract class TeamNotificationRepository {
  Future<List<TeamNotification>> getTeamNotifications({required String userId});

  Future<void> markTeamNotificationsRead({
    required String userId,
    required List<String> notificationIds,
  });
}
