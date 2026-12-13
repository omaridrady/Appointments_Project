// To parse this JSON data, do
//
//     final dtoOfficeHour = dtoOfficeHourFromJson(jsonString);

import 'dart:convert';

DtoOfficeHour dtoOfficeHourFromJson(String str) => DtoOfficeHour.fromJson(json.decode(str));

String dtoOfficeHourToJson(DtoOfficeHour data) => json.encode(data.toJson());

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

  factory DtoOfficeHour.fromJson(Map<String, dynamic> json) => DtoOfficeHour(
    id: json["id"],
    day: json["day"],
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
