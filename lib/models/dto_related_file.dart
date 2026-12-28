class DtoRelatedFile {
  final int id;
  final String fileName;

  const DtoRelatedFile({required this.id, required this.fileName});

  factory DtoRelatedFile.fromJson(Map<String, dynamic> json) {
    return DtoRelatedFile(id: json["id"], fileName: json["fileName"]);
  }

  Map<String, dynamic> toJson() => {"id": id, "fileName": fileName};
}
