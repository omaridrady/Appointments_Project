import 'package:appointments_projects_app/models/user_type.dart';
import 'package:appointments_projects_app/models/dto_appointment.dart';

abstract class AppointmentEvent {}

class LoadAppointments extends AppointmentEvent {}

class CancelAppointment extends AppointmentEvent {
  final int appointmentId;
  final String userId;
  final enUserType userType;
  final String? cancellationReason;

  CancelAppointment({
    required this.appointmentId,
    required this.userId,
    required this.userType,
    this.cancellationReason,
  });
}

class MarkAppointmentAttendance extends AppointmentEvent {
  final int appointmentId;
  final String userId;
  final enUserType userType;
  final AppointmentStatus status;

  MarkAppointmentAttendance({
    required this.appointmentId,
    required this.userId,
    required this.userType,
    required this.status,
  });
}
