import 'dart:convert';

import 'package:appointments_projects_app/models/user_type.dart';

DtoProf dtoProfFromJson(String str) => DtoProf.fromJson(json.decode(str));

String dtoProfToJson(DtoProf data) => json.encode(data.toJson());

class DtoProf {
  String id;
  final String name;
  final int slotDuration;
  final String officeLocation;
  final enEducationalLevel educationLevel;
  final String department;
  final List<String> courses;
  final bool isMySupervisor;
  final DateTime? nextFreeSlot;

  DtoProf({
    this.id = "",
    required this.name,
    required this.slotDuration,
    required this.officeLocation,
    this.educationLevel = enEducationalLevel.Professor,
    this.department = "",
    this.courses = const [],
    this.isMySupervisor = false,
    this.nextFreeSlot,
  });

  factory DtoProf.fromJson(Map<String, dynamic> json) => DtoProf(
    id: json["id"],
    name: json["name"],
    slotDuration: json["slotDuration"],
    officeLocation: json["officeLocation"],
    educationLevel: enEducationalLevel.values.byName(
      json["educationLevel"] ?? enEducationalLevel.Professor.name,
    ),
    department: json["department"] ?? "",
    courses: List<String>.from(json["courses"] ?? []),
    isMySupervisor: json["isMySupervisor"] ?? false,
    nextFreeSlot: json["nextFreeSlot"] == null
        ? null
        : DateTime.parse(json["nextFreeSlot"]),
  );

  Map<String, dynamic> toJson({bool includeSearchFields = false}) => {
    "id": id,
    "name": name,
    "slotDuration": slotDuration,
    "officeLocation": officeLocation,
    "educationLevel": educationLevel.name,

    if (includeSearchFields) ...{
      "department": department,
      "courses": courses,
      "isMySupervisor": isMySupervisor,
      "nextFreeSlot": nextFreeSlot?.toIso8601String(),
    },
  };

  DtoProf withNextFreeSlot(DateTime? nextSlot) {
    return DtoProf(
      id: id,
      name: name,
      slotDuration: slotDuration,
      officeLocation: officeLocation,
      educationLevel: educationLevel,
      department: department,
      courses: courses,
      isMySupervisor: isMySupervisor,
      nextFreeSlot: nextSlot,
    );
  }
}
