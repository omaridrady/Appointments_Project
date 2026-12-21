import 'package:appointments_projects_app/models/dto_appointment.dart';

abstract class AppointmentEvent {}

class LoadAppointments extends AppointmentEvent {}

class CancelAppointment extends AppointmentEvent {
  final int id;
  final String? cancellationReason;
  CancelAppointment({required this.id, this.cancellationReason});
}

class AttendedAppointment extends AppointmentEvent {
  final int id;
  AttendedAppointment({required this.id});
}

class NoShowAppointment extends AppointmentEvent {
  final int id;
  NoShowAppointment({required this.id});
}

class AddAppointment extends AppointmentEvent {
  final DtoAppointment appointment;
  final String visitorId;
  final String profId;
  AddAppointment({
    required this.appointment,
    required this.visitorId,
    required this.profId,
  });
}

class LoadAppointmentSlots extends AppointmentEvent {
  final String profId;
  final DateTime date;
  LoadAppointmentSlots({required this.profId, required this.date});
}
