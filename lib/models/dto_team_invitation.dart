enum InvitationStatus { pending, accepted, declined }

class DtoTeamInvitation {
  final int id;
  final int teamId;
  final int courseId;
  final String teamName;
  final String courseName;
  final String leaderName;
  final InvitationStatus status;
  final DateTime createdAt;

  const DtoTeamInvitation({
    required this.id,
    required this.teamId,
    required this.courseId,
    required this.teamName,
    required this.courseName,
    required this.leaderName,
    required this.status,
    required this.createdAt,
  });

  factory DtoTeamInvitation.fromJson(Map<String, dynamic> json) =>
      DtoTeamInvitation(
        id: json["id"],
        teamId: json["teamId"],
        courseId: json["courseId"],
        teamName: json["teamName"],
        courseName: json["courseName"],
        leaderName: json["leaderName"],
        status: InvitationStatus.values.byName(json["status"]),
        createdAt: DateTime.parse(json["createdAt"]),
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "teamId": teamId,
    "courseId": courseId,
    "teamName": teamName,
    "courseName": courseName,
    "leaderName": leaderName,
    "status": status.name,
    "createdAt": createdAt.toIso8601String(),
  };
}
