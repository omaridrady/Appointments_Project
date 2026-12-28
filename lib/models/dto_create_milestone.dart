class DtoCreateMilestone {
  final String name;
  final String description;
  final DateTime deadLine;

  const DtoCreateMilestone({
    required this.name,
    required this.description,
    required this.deadLine,
  });

  Map<String, dynamic> toJson() => {
    "name": name,
    "description": description,
    "deadLine": deadLine.toIso8601String(),
  };
}
