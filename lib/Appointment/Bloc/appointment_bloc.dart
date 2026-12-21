import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/dto_slots.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_event.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_state.dart';
import 'package:appointments_projects_app/Appointment/Data/appointment_service.dart';
import 'package:appointments_projects_app/models/dto_appointment.dart';
import 'package:appointments_projects_app/models/user_type.dart';

class AppointmentBloc extends Bloc<AppointmentEvent, AppointmentState> {
  AppointmentBloc({required String uid, required enUserType userType})
    : super(const AppointmentState()) {
    on<LoadAppointments>((event, emit) async {
      emit(state.copyWith(appointmentStatus: enStatus.loading));
      try {
        final List<DtoAppointment> fetchedAppointments =
            userType == enUserType.professor
            ? await AppointmentService.getProfAppointments(uid)
            : await AppointmentService.getAppointments(uid);
        emit(
          state.copyWith(
            appointments: fetchedAppointments,
            appointmentStatus: enStatus.success,
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            appointmentStatus: enStatus.failure,
            errorMessage: () => e.toString().replaceFirst("Exception: ", ""),
          ),
        );
      }
    });
    on<AddAppointment>((event, emit) async {
      emit(state.copyWith(appointmentStatus: enStatus.loading));
      try {
        final DtoAppointment added = await AppointmentService.addAppointment(
          event.appointment,
          event.visitorId,
          event.profId,
        );
        final list = [...state.appointments, added]
          ..sort((a, b) => a.startTime.compareTo(b.startTime));
        emit(
          state.copyWith(
            appointments: list,
            appointmentStatus: enStatus.success,
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            appointmentStatus: enStatus.failure,
            errorMessage: () => e.toString().replaceFirst("Exception: ", ""),
          ),
        );
      }
    });

    on<CancelAppointment>((event, emit) async {
      emit(state.copyWith(appointmentStatus: enStatus.loading));
      try {
        final DtoAppointment cancelled =
            await AppointmentService.cancelAppointment(
              event.id,
              event.cancellationReason,
            );
        // withStatus keeps the student/guest, which this response doesn't have.
        final list = state.appointments
            .map(
              (a) => a.id == cancelled.id
                  ? a.withStatus(
                      cancelled.status,
                      cancellationReason: cancelled.cancellationReason,
                    )
                  : a,
            )
            .toList();
        emit(
          state.copyWith(
            appointments: list,
            appointmentStatus: enStatus.success,
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            appointmentStatus: enStatus.failure,
            errorMessage: () => e.toString().replaceFirst("Exception: ", ""),
          ),
        );
      }
    });

    on<AttendedAppointment>((event, emit) async {
      emit(state.copyWith(appointmentStatus: enStatus.loading));
      try {
        final DtoAppointment attended =
            await AppointmentService.attendedAppointment(event.id);
        final list = state.appointments
            .map((a) => a.id == attended.id ? a.withStatus(attended.status) : a)
            .toList();
        emit(
          state.copyWith(
            appointments: list,
            appointmentStatus: enStatus.success,
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            appointmentStatus: enStatus.failure,
            errorMessage: () => e.toString().replaceFirst("Exception: ", ""),
          ),
        );
      }
    });

    on<NoShowAppointment>((event, emit) async {
      emit(state.copyWith(appointmentStatus: enStatus.loading));
      try {
        final DtoAppointment noShow =
            await AppointmentService.noShowAppointment(event.id);
        final list = state.appointments
            .map((a) => a.id == noShow.id ? a.withStatus(noShow.status) : a)
            .toList();
        emit(
          state.copyWith(
            appointments: list,
            appointmentStatus: enStatus.success,
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            appointmentStatus: enStatus.failure,
            errorMessage: () => e.toString().replaceFirst("Exception: ", ""),
          ),
        );
      }
    });

    on<LoadAppointmentSlots>((event, emit) async {
      emit(state.copyWith(slotStatus: enStatus.loading, slots: const []));
      try {
        List<DtoSlots> slots = await AppointmentService.getAppointmentSlots(
          event.profId,
          event.date,
        );
        emit(state.copyWith(slotStatus: enStatus.success, slots: slots));
      } catch (e) {
        emit(
          state.copyWith(
            slotStatus: enStatus.failure,
            errorMessage: () => e.toString().replaceFirst("Exception: ", ""),
          ),
        );
      }
    });
  }
}
