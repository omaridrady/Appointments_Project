import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/dto_appointment.dart';
import 'package:appointments_projects_app/models/dto_slots.dart';

class AppointmentState {
  final List<DtoAppointment> appointments;
  final List<DtoSlots> slots;

  // LoadAppointments and AddAppointment
  final enStatus appointmentStatus;
  // LoadAppointmentSlots
  final enStatus slotStatus;

  final String? errorMessage;

  const AppointmentState({
    this.appointments = const [],
    this.slots = const [],
    this.appointmentStatus = enStatus.initial,
    this.slotStatus = enStatus.initial,
    this.errorMessage,
  });

  AppointmentState copyWith({
    List<DtoAppointment>? appointments,
    List<DtoSlots>? slots,
    enStatus? appointmentStatus,
    enStatus? slotStatus,
    String? Function()? errorMessage,
  }) {
    return AppointmentState(
      appointments: appointments ?? this.appointments,
      slots: slots ?? this.slots,
      appointmentStatus: appointmentStatus ?? this.appointmentStatus,
      slotStatus: slotStatus ?? this.slotStatus,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }
}
