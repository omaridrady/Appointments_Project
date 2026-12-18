import 'package:appointments_projects_app/models/user_type.dart';

enum AppointmentStatus { confirmed, cancelled, attended, noShow }

enum MeetingType { general, project }

class DtoAppointment {
  final int id;
  final String professorId;
  final String professorName;
  final String reason;
  final String? note;
  final DateTime startTime;
  final String location;
  final AppointmentStatus status;
  final String? userId;
  final DateTime? endTime;
  final MeetingType meetingType;
  final String? teamId;
  final String? cancellationReason;
  final enUserType attendeeType;

  DtoAppointment({
    this.cancellationReason,
    required this.id,
    required this.professorId,
    required this.professorName,
    required this.reason,
    this.note,
    required this.startTime,
    required this.location,
    required this.status,
    this.userId,
    this.endTime,
    this.meetingType = MeetingType.general,
    this.teamId,
    this.attendeeType = enUserType.student,
  });
  DtoAppointment withStatus(
    AppointmentStatus newStatus, {
    String? cancellationReason,
  }) {
    return DtoAppointment(
      id: id,
      professorId: professorId,
      professorName: professorName,
      reason: reason,
      note: note,
      startTime: startTime,
      location: location,
      status: newStatus,
      userId: userId,
      attendeeType: attendeeType,
      endTime: endTime,
      meetingType: meetingType,
      teamId: teamId,
      cancellationReason: cancellationReason ?? this.cancellationReason,
    );
  }

  factory DtoAppointment.fromJson(Map<String, dynamic> json) => DtoAppointment(
    cancellationReason: json["cancellationReason"] as String?,
    id: json["id"],
    professorId: json["professorId"],
    professorName: json["professorName"],
    reason: json["reason"] ?? "",
    note: json["note"] as String?,
    startTime: DateTime.parse(json["startTime"]),
    location: json["location"],
    status: AppointmentStatus.values.byName(json["status"]),
    userId: json["userId"],
    endTime: json["endTime"] == null ? null : DateTime.parse(json["endTime"]),
    meetingType: MeetingType.values.byName(json["meetingType"] ?? "general"),
    teamId: json["teamId"],
    attendeeType: enUserType.values.byName(json["attendeeType"] ?? "student"),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "professorId": professorId,
    "professorName": professorName,
    "reason": reason,
    if (note != null) "note": note,
    "startTime": startTime.toIso8601String(),
    "location": location,
    "status": status.name,
    "userId": userId,
    "endTime": endTime?.toIso8601String(),
    "meetingType": meetingType.name,
    "teamId": teamId,
    if (cancellationReason != null) "cancellationReason": cancellationReason,
    "attendeeType": attendeeType.name,
  };
}
