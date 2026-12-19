import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_event.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_state.dart';
import 'package:appointments_projects_app/Appointment/Data/appointment_service.dart';
import 'package:appointments_projects_app/models/dto_appointment.dart';
import 'package:appointments_projects_app/models/user_type.dart';

class AppointmentBloc extends Bloc<AppointmentEvent, AppointmentState> {
  AppointmentBloc({
    Future<List<DtoAppointment>> Function()? fetchAppointments,
    Future<DtoAppointment> Function(CancelAppointment)? cancelAppointment,
  }) : super(const AppointmentState()) {
    final load = fetchAppointments ?? AppointmentService.getAppointments;

    final cancel =
        cancelAppointment ??
        (CancelAppointment event) {
          if (event.userType == enUserType.professor) {
            return AppointmentService.cancelProfessorAppointment(
              appointmentId: event.appointmentId,
              userId: event.userId,
              userType: event.userType,
              cancellationReason: event.cancellationReason ?? "",
            );
          }

          return AppointmentService.cancelAppointment(
            appointmentId: event.appointmentId,
            userId: event.userId,
            userType: event.userType,
          );
        };

    on<LoadAppointments>((event, emit) async {
      if (state.isLoading || state.isCancelling) {
        return;
      }

      emit(
        state.copyWith(
          isLoading: true,
          isSuccess: false,
          errorMessage: () => null,
          cancellationSuccess: false,
          cancellationErrorMessage: () => null,
          attendanceSuccess: false,
          attendanceErrorMessage: () => null,
        ),
      );

      try {
        final appointments = await load();

        emit(
          state.copyWith(
            appointments: appointments,
            isLoading: false,
            isSuccess: true,
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            isLoading: false,
            isSuccess: false,
            errorMessage: () => "Failed to load appointments",
          ),
        );
      }
    });

    on<CancelAppointment>((event, emit) async {
      if (state.isLoading || state.isBusy) {
        return;
      }

      emit(
        state.copyWith(
          cancellingAppointmentId: () => event.appointmentId,
          cancellationSuccess: false,
          cancellationErrorMessage: () => null,
          attendanceSuccess: false,
          attendanceErrorMessage: () => null,
        ),
      );

      try {
        final cancelledAppointment = await cancel(event);

        final updatedAppointments = state.appointments.map((appointment) {
          return appointment.id == cancelledAppointment.id
              ? cancelledAppointment
              : appointment;
        }).toList();

        emit(
          state.copyWith(
            appointments: updatedAppointments,
            cancellingAppointmentId: () => null,
            cancellationSuccess: true,
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            cancellingAppointmentId: () => null,
            cancellationSuccess: false,
            cancellationErrorMessage: () => e is StateError
                ? e.message.toString()
                : "Failed to cancel appointment",
          ),
        );
      }
    });
    on<MarkAppointmentAttendance>((event, emit) async {
      if (state.isLoading || state.isBusy) return;

      emit(
        state.copyWith(
          markingAppointmentId: () => event.appointmentId,
          attendanceSuccess: false,
          attendanceErrorMessage: () => null,
          cancellationSuccess: false,
          cancellationErrorMessage: () => null,
        ),
      );

      try {
        final updated = await AppointmentService.markAttendance(
          appointmentId: event.appointmentId,
          userId: event.userId,
          userType: event.userType,
          status: event.status,
        );

        final updatedAppointments = state.appointments.map((appointment) {
          return appointment.id == updated.id ? updated : appointment;
        }).toList();

        emit(
          state.copyWith(
            appointments: updatedAppointments,
            markingAppointmentId: () => null,
            attendanceSuccess: true,
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            markingAppointmentId: () => null,
            attendanceSuccess: false,
            attendanceErrorMessage: () => e is StateError
                ? e.message.toString()
                : "Failed to mark attendance",
          ),
        );
      }
    });
  }
}
