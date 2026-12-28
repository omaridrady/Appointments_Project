import 'package:appointments_projects_app/models/dto_team_member.dart';

class DtoProfTeam {
  final int id;
  final String name;
  final List<DtoTeamMember> members;
  final DateTime? lastSubmission;
  final bool hasLateMilestone;
  final bool hasSizeProblem;

  const DtoProfTeam({
    required this.id,
    required this.name,
    required this.members,
    this.lastSubmission,
    required this.hasLateMilestone,
    required this.hasSizeProblem,
  });

  bool get hasProblems => hasLateMilestone || hasSizeProblem;

  factory DtoProfTeam.fromJson(Map<String, dynamic> json) {
    return DtoProfTeam(
      id: json["id"],
      name: json["name"],
      members: (json["members"] as List<dynamic>)
          .map((item) => DtoTeamMember.fromJson(item as Map<String, dynamic>))
          .toList(),
      lastSubmission: json["lastSubmission"] == null
          ? null
          : DateTime.parse(json["lastSubmission"]),
      hasLateMilestone: json["hasLateMilestone"],
      hasSizeProblem: json["hasSizeProblem"],
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "members": members
        .map((member) => {"studentId": member.studentId, "name": member.name})
        .toList(),
    "lastSubmission": lastSubmission?.toIso8601String(),
    "hasLateMilestone": hasLateMilestone,
    "hasSizeProblem": hasSizeProblem,
  };
}
