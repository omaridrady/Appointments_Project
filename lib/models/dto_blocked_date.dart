class DtoBlockedDate {
  final int id;
  final DateTime date;

  DtoBlockedDate({required this.id, required this.date});

  factory DtoBlockedDate.fromJson(Map<String, dynamic> json) =>
      DtoBlockedDate(id: json["id"], date: DateTime.parse(json["date"]));

  Map<String, dynamic> toJson() => {
    "id": id,
    "date":
        "${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}",
  };
}
