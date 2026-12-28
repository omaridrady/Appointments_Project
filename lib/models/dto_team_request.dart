import 'package:appointments_projects_app/models/dto_student_search.dart';

class DtoTeamRequest {
  final int id;
  final String message;
  final DateTime createdAt;
  final DtoStudentSearch student;

  DtoTeamRequest({
    required this.id,
    required this.message,
    required this.createdAt,
    required this.student,
  });

  factory DtoTeamRequest.fromJson(Map<String, dynamic> json) => DtoTeamRequest(
    id: json["id"],
    message: json["message"],
    createdAt: DateTime.parse(json["createdAt"]),
    student: DtoStudentSearch.fromJson(json["student"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "message": message,
    "createdAt": createdAt.toIso8601String(),
    "student": student.toJson(),
  };
}
