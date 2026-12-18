import 'package:appointments_projects_app/models/dto_prof.dart';
import 'package:appointments_projects_app/models/dto_appointment_slot.dart';
import 'package:appointments_projects_app/models/user_type.dart';
import 'package:appointments_projects_app/models/dto_appointment.dart';

abstract class AppointmentSlotEvent {}

class LoadAppointmentSlots extends AppointmentSlotEvent {}

class BookAppointment extends AppointmentSlotEvent {
  final String userId;
  final enUserType userType;
  final DtoProf professor;
  final DtoAppointmentSlot slot;
  final MeetingType meetingType;
  final String? teamId;
  final String reason;
  final String? note;

  BookAppointment({
    required this.userId,
    required this.userType,
    required this.professor,
    required this.slot,
    required this.meetingType,
    this.teamId,
    this.reason = "",
    this.note,
  });
}
