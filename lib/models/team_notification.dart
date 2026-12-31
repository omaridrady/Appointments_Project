enum TeamNotificationType {
  invitation,
  invitationAccepted,
  invitationDeclined,
  professorComment,
  deadline,
}

class TeamNotification {
  final String id;
  final TeamNotificationType type;
  final String title;
  final String message;
  final DateTime createdAt;
  final bool isRead;

  const TeamNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.createdAt,
    this.isRead = false,
  });

  TeamNotification markRead() {
    return TeamNotification(
      id: id,
      type: type,
      title: title,
      message: message,
      createdAt: createdAt,
      isRead: true,
    );
  }
}
