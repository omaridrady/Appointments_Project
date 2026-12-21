import 'package:appointments_projects_app/models/user_type.dart';

class DtoProf {
  String id;
  final String name;
  final int slotDuration;
  final String officeLocation;
  final enEducationalLevel educationLevel;

  DtoProf({
    this.id = "",
    required this.name,
    required this.slotDuration,
    required this.officeLocation,
    this.educationLevel = enEducationalLevel.Professor,
  });

  factory DtoProf.fromJson(Map<String, dynamic> json) => DtoProf(
    id: json["id"],
    name: json["name"],
    slotDuration: json["slotDuration"],
    officeLocation: json["officeLocation"],
    educationLevel: enEducationalLevel.values.byName(
      json["educationLevel"] ?? enEducationalLevel.Professor.name,
    ),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "slotDuration": slotDuration,
    "officeLocation": officeLocation,
    "educationLevel": educationLevel.name,
  };
}
