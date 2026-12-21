class DtoGuest {
  String id;
  final String name;
  final String phone;

  DtoGuest({this.id = "", required this.name, required this.phone});

  factory DtoGuest.fromJson(Map<String, dynamic> json) =>
      DtoGuest(id: json["id"], name: json["name"], phone: json["phone"]);

  Map<String, dynamic> toJson() => {"id": id, "name": name, "phone": phone};
}
