import 'package:appointments_projects_app/models/dto_milestone.dart';

class DtoProject {
  final int id;
  final int courseId;
  final String courseName;
  final String? profName;
  final int minStudentNumber;
  final int maxStudentNumber;
  final List<DtoMilestone> milestones;

  const DtoProject({
    required this.id,
    required this.courseId,
    required this.courseName,
    this.profName,
    required this.minStudentNumber,
    required this.maxStudentNumber,
    this.milestones = const [],
  });

  /// The same project with the new list of milestones, the nearest first.
  DtoProject withMilestones(List<DtoMilestone> milestones) => DtoProject(
    id: id,
    courseId: courseId,
    courseName: courseName,
    profName: profName,
    minStudentNumber: minStudentNumber,
    maxStudentNumber: maxStudentNumber,
    milestones: [...milestones]
      ..sort((a, b) => a.deadLine.compareTo(b.deadLine)),
  );

  factory DtoProject.fromJson(Map<String, dynamic> json) {
    return DtoProject(
      id: json["id"],
      courseId: json["courseId"],
      courseName: json["courseName"],
      profName: json["profName"],
      minStudentNumber: json["minStudentNumber"],
      maxStudentNumber: json["maxStudentNumber"],
      milestones: (json["milestones"] as List<dynamic>)
          .map((item) => DtoMilestone.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "courseId": courseId,
    "courseName": courseName,
    "profName": profName,
    "minStudentNumber": minStudentNumber,
    "maxStudentNumber": maxStudentNumber,
    "milestones": milestones.map((item) => item.toJson()).toList(),
  };
}
