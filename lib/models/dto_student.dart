import 'package:appointments_projects_app/models/user_type.dart';

class DtoStudent {
  String id;
  final String name;
  final enEducationalLevel educationLevel;
  final double gpa;

  DtoStudent({
    this.id = "",
    required this.name,
    required this.educationLevel,
    required this.gpa,
  });

  factory DtoStudent.fromJson(Map<String, dynamic> json) => DtoStudent(
    id: json["id"],
    name: json["name"],
    educationLevel: enEducationalLevel.values.byName(json["educationLevel"]),
    gpa: json["gpa"]?.toDouble(),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "educationLevel": educationLevel.name,
    "gpa": gpa,
  };
}
