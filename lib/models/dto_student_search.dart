import 'package:appointments_projects_app/models/dto_skill.dart';

class DtoStudentSearch {
  final String id;
  final String name;
  final List<DtoSkill> skills;

  DtoStudentSearch({
    required this.id,
    required this.name,
    required this.skills,
  });

  factory DtoStudentSearch.fromJson(Map<String, dynamic> json) =>
      DtoStudentSearch(
        id: json["id"],
        name: json["name"],
        skills: (json["skills"] as List<dynamic>)
            .map((skill) => DtoSkill.fromJson(skill))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "skills": skills.map((skill) => skill.toJson()).toList(),
  };
}
