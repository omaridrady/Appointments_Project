import 'package:appointments_projects_app/models/dto_submission.dart';

enum MilestoneStatus { done, current, upcoming, late }

class DtoTeamMilestone {
  final int id;
  final String name;
  final String description;
  final DateTime deadLine;
  final MilestoneStatus status;
  final DtoSubmission? submission; // null until the team submits

  const DtoTeamMilestone({
    required this.id,
    required this.name,
    required this.description,
    required this.deadLine,
    required this.status,
    this.submission,
  });

  /// The same milestone after the team submitted, or the professor commented.
  DtoTeamMilestone withSubmission(DtoSubmission submission) => DtoTeamMilestone(
    id: id,
    name: name,
    description: description,
    deadLine: deadLine,
    status: MilestoneStatus.done,
    submission: submission,
  );

  factory DtoTeamMilestone.fromJson(Map<String, dynamic> json) =>
      DtoTeamMilestone(
        id: json["id"],
        name: json["name"],
        description: json["description"] ?? "",
        deadLine: DateTime.parse(json["deadLine"]),
        status: MilestoneStatus.values.byName(json["status"]),
        submission: json["submission"] == null
            ? null
            : DtoSubmission.fromJson(json["submission"]),
      );
}
