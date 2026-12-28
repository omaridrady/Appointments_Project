class DtoSkill {
  final int id;
  final String name;

  DtoSkill({required this.id, required this.name});

  factory DtoSkill.fromJson(Map<String, dynamic> json) =>
      DtoSkill(id: json["id"], name: json["name"]);

  Map<String, dynamic> toJson() => {"id": id, "name": name};
}
