import 'package:appointments_projects_app/models/dto_team_member.dart';

class DtoTeam {
  final int id;
  final String name;
  final int projectId;
  final String courseName;
  final String profName;
  final String leaderId;
  final int minStudentNumber;
  final int maxStudentNumber;
  final List<DtoTeamMember> members;

  const DtoTeam({
    required this.id,
    required this.name,
    required this.projectId,
    required this.courseName,
    required this.profName,
    required this.leaderId,
    required this.minStudentNumber,
    required this.maxStudentNumber,
    required this.members,
  });

  /// The same team with a new leader or without a removed member.
  DtoTeam copyWith({String? leaderId, List<DtoTeamMember>? members}) => DtoTeam(
    id: id,
    name: name,
    projectId: projectId,
    courseName: courseName,
    profName: profName,
    leaderId: leaderId ?? this.leaderId,
    minStudentNumber: minStudentNumber,
    maxStudentNumber: maxStudentNumber,
    members: members ?? this.members,
  );

  factory DtoTeam.fromJson(Map<String, dynamic> json) => DtoTeam(
    id: json["id"],
    name: json["name"],
    projectId: json["projectId"],
    courseName: json["courseName"],
    profName: json["profName"],
    leaderId: json["leaderId"],
    minStudentNumber: json["minStudentNumber"],
    maxStudentNumber: json["maxStudentNumber"],
    members: (json["members"] as List<dynamic>)
        .map((item) => DtoTeamMember.fromJson(item))
        .toList(),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "projectId": projectId,
    "courseName": courseName,
    "profName": profName,
    "leaderId": leaderId,
    "minStudentNumber": minStudentNumber,
    "maxStudentNumber": maxStudentNumber,
    "members": members.map((member) => member.toJson()).toList(),
  };
}
