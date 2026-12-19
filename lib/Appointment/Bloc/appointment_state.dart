import 'package:appointments_projects_app/models/dto_appointment.dart';

class AppointmentState {
  final List<DtoAppointment> appointments;
  final bool isLoading;
  final bool isSuccess;
  final String? errorMessage;

  final int? cancellingAppointmentId;
  final bool cancellationSuccess;
  final String? cancellationErrorMessage;

  final int? markingAppointmentId;
  final bool attendanceSuccess;
  final String? attendanceErrorMessage;

  const AppointmentState({
    this.appointments = const [],
    this.isLoading = false,
    this.isSuccess = false,
    this.errorMessage,
    this.cancellingAppointmentId,
    this.cancellationSuccess = false,
    this.cancellationErrorMessage,
    this.markingAppointmentId,
    this.attendanceSuccess = false,
    this.attendanceErrorMessage,
  });

  bool get isCancelling => cancellingAppointmentId != null;

  bool get isMarkingAttendance => markingAppointmentId != null;

  bool get isBusy => isCancelling || isMarkingAttendance;

  AppointmentState copyWith({
    List<DtoAppointment>? appointments,
    bool? isLoading,
    bool? isSuccess,
    String? Function()? errorMessage,
    int? Function()? cancellingAppointmentId,
    bool? cancellationSuccess,
    String? Function()? cancellationErrorMessage,
    int? Function()? markingAppointmentId,
    bool? attendanceSuccess,
    String? Function()? attendanceErrorMessage,
  }) {
    return AppointmentState(
      appointments: appointments ?? this.appointments,
      isLoading: isLoading ?? this.isLoading,
      isSuccess: isSuccess ?? this.isSuccess,

      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,

      cancellingAppointmentId: cancellingAppointmentId != null
          ? cancellingAppointmentId()
          : this.cancellingAppointmentId,

      cancellationSuccess: cancellationSuccess ?? this.cancellationSuccess,

      cancellationErrorMessage: cancellationErrorMessage != null
          ? cancellationErrorMessage()
          : this.cancellationErrorMessage,

      markingAppointmentId: markingAppointmentId != null
          ? markingAppointmentId()
          : this.markingAppointmentId,

      attendanceSuccess: attendanceSuccess ?? this.attendanceSuccess,

      attendanceErrorMessage: attendanceErrorMessage != null
          ? attendanceErrorMessage()
          : this.attendanceErrorMessage,
    );
  }
}
