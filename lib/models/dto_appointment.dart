import 'package:appointments_projects_app/models/dtoGuest.dart';
import 'package:appointments_projects_app/models/dto_student.dart';

/// Same values as the API's enAppointmentStatus (sent in camelCase).
enum enAppointmentStatus { booked, cancelled, attended, noShow }

/// An appointment as the API returns it: dtoGetVisitorAppointment has the
/// professor fields, dtoGetProfAppointment has the student or the guest.
///
/// Field names match the API's JSON, so fromJson/toJson use them directly.
/// note is app-only for now (the API doesn't have it yet).
class DtoAppointment {
  final int id;
  final DateTime startTime;
  final DateTime endTime;
  final String reason;
  final String? cancellationReason;
  final enAppointmentStatus status;
  final String profId;
  final String profName;
  final String officeLocation;

  // Only in the professor's list, and only one of them is filled.
  final DtoStudent? student;
  final DtoGuest? guest;

  final String? note;

  DtoAppointment({
    required this.id,
    required this.startTime,
    required this.endTime,
    required this.reason,
    this.cancellationReason,
    required this.status,
    required this.profId,
    required this.profName,
    required this.officeLocation,
    this.student,
    this.guest,
    this.note,
  });

  DtoAppointment withStatus(
    enAppointmentStatus newStatus, {
    String? cancellationReason,
  }) {
    return DtoAppointment(
      id: id,
      startTime: startTime,
      endTime: endTime,
      reason: reason,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      status: newStatus,
      profId: profId,
      profName: profName,
      officeLocation: officeLocation,
      student: student,
      guest: guest,
      note: note,
    );
  }

  factory DtoAppointment.fromJson(Map<String, dynamic> json) => DtoAppointment(
    id: json["id"],
    startTime: DateTime.parse(json["startTime"]),
    endTime: DateTime.parse(json["endTime"]),
    reason: json["reason"] ?? "",
    cancellationReason: json["cancellationReason"],
    status: enAppointmentStatus.values.byName(json["status"]),
    profId: json["profId"] ?? "",
    profName: json["profName"] ?? "",
    officeLocation: json["officeLocation"] ?? "",
    student: json["student"] == null
        ? null
        : DtoStudent.fromJson(json["student"]),
    guest: json["guest"] == null ? null : DtoGuest.fromJson(json["guest"]),
    note: json["note"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "startTime": startTime.toIso8601String(),
    "endTime": endTime.toIso8601String(),
    "reason": reason,
    if (cancellationReason != null) "cancellationReason": cancellationReason,
    "status": status.name,
    "profId": profId,
    "profName": profName,
    "officeLocation": officeLocation,
    if (note != null) "note": note,
  };
}
