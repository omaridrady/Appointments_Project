abstract class TeamNotificationsEvent {
  const TeamNotificationsEvent();
}

class LoadTeamNotifications extends TeamNotificationsEvent {
  const LoadTeamNotifications();
}

class MarkTeamNotificationsRead extends TeamNotificationsEvent {
  const MarkTeamNotificationsRead();
}
