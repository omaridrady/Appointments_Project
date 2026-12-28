import 'package:appointments_projects_app/models/dto_submission.dart';

enum MilestoneStatus { done, current, upcoming, late }

class DtoTeamMilestone {
  final int id;
  final String name;
  final String description;
  final DateTime deadLine;
  final MilestoneStatus status;
  final List<DtoSubmission> submissions;

  const DtoTeamMilestone({
    required this.id,
    required this.name,
    required this.description,
    required this.deadLine,
    required this.status,
    this.submissions = const [],
  });

  factory DtoTeamMilestone.fromJson(Map<String, dynamic> json) {
    return DtoTeamMilestone(
      id: json["id"],
      name: json["name"],
      description: json["description"],
      deadLine: DateTime.parse(json["deadLine"]),
      status: MilestoneStatus.values.byName(json["status"]),
      submissions: (json["submissions"] as List<dynamic>)
          .map((item) => DtoSubmission.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "description": description,
    "deadLine": deadLine.toIso8601String(),
    "status": status.name,
    "submissions": submissions
        .map((submission) => submission.toJson())
        .toList(),
  };
}
