class DtoMilestone {
  final int id;
  final String name;
  final String description;
  final DateTime createdAt;
  final DateTime deadLine;

  const DtoMilestone({
    required this.id,
    required this.name,
    required this.description,
    required this.createdAt,
    required this.deadLine,
  });

  factory DtoMilestone.fromJson(Map<String, dynamic> json) {
    return DtoMilestone(
      id: json["id"],
      name: json["name"],
      description: json["description"],
      createdAt: DateTime.parse(json["createdAt"]),
      deadLine: DateTime.parse(json["deadLine"]),
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "description": description,
    "createdAt": createdAt.toIso8601String(),
    "deadLine": deadLine.toIso8601String(),
  };
}
