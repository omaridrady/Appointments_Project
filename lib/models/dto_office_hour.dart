class DtoOfficeHour {
  final int id;
  final int day;
  final String startTime;
  final String endTime;

  DtoOfficeHour({
    required this.id,
    required this.day,
    required this.startTime,
    required this.endTime,
  });

  static const _dayNames = [
    "sunday",
    "monday",
    "tuesday",
    "wednesday",
    "thursday",
    "friday",
    "saturday",
  ];

  factory DtoOfficeHour.fromJson(Map<String, dynamic> json) => DtoOfficeHour(
    id: json["id"],
    day: json["day"] is int ? json["day"] : _dayNames.indexOf(json["day"]),
    startTime: json["startTime"],
    endTime: json["endTime"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "day": day,
    "startTime": startTime,
    "endTime": endTime,
  };
}
