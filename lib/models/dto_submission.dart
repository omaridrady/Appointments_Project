import 'package:appointments_projects_app/models/dto_related_file.dart';

class DtoSubmission {
  final int id;
  final String? description;
  final String? profComment;
  final DateTime createdAt;
  final List<DtoRelatedFile> files;

  const DtoSubmission({
    required this.id,
    this.description,
    this.profComment,
    required this.createdAt,
    this.files = const [],
  });

  factory DtoSubmission.fromJson(Map<String, dynamic> json) {
    return DtoSubmission(
      id: json["id"],
      description: json["description"],
      profComment: json["profComment"],
      createdAt: DateTime.parse(json["createdAt"]),
      files: (json["files"] as List<dynamic>)
          .map((item) => DtoRelatedFile.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "description": description,
    "profComment": profComment,
    "createdAt": createdAt.toIso8601String(),
    "files": files.map((file) => file.toJson()).toList(),
  };
}
