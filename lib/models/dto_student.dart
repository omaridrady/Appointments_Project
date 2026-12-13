// To parse this JSON data, do
//
//     final dtoStudent = dtoStudentFromJson(jsonString);

import 'dart:convert';

import 'package:appointments_projects_app/models/user_type.dart';

DtoStudent dtoStudentFromJson(String str) => DtoStudent.fromJson(json.decode(str));

String dtoStudentToJson(DtoStudent data) => json.encode(data.toJson());

class DtoStudent {
  String id;
  final String name;
  final enEducationalLevel educationLevel;
  final double gpa;

  DtoStudent({
    this.id ="",
    required this.name,
    required this.educationLevel,
    required this.gpa,
  });

  factory DtoStudent.fromJson(Map<String, dynamic> json) => DtoStudent(
    id: json["id"],
    name: json["name"],
    educationLevel: enEducationalLevel.values.byName( json["educationLevel"]) ,
    gpa: json["gpa"]?.toDouble(),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "educationLevel": educationLevel.name,
    "gpa": gpa,
  };
}
