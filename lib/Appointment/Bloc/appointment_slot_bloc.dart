import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_slot_event.dart';
import 'package:appointments_projects_app/Appointment/Bloc/appointment_slot_state.dart';
import 'package:appointments_projects_app/Appointment/Data/appointment_slot_service.dart';
import 'package:appointments_projects_app/Appointment/Data/appointment_service.dart';
import 'package:appointments_projects_app/models/dto_appointment_slot.dart';
import 'package:appointments_projects_app/models/dto_appointment.dart';

class AppointmentSlotBloc
    extends Bloc<AppointmentSlotEvent, AppointmentSlotState> {
  AppointmentSlotBloc({
    required String professorId,
    required int slotDuration,
    Future<List<DtoAppointmentSlot>> Function()? fetchSlots,
  }) : super(const AppointmentSlotState()) {
    final load =
        fetchSlots ??
        () => AppointmentSlotService.getUpcomingSlots(
          professorId: professorId,
          slotDuration: slotDuration,
        );

    on<LoadAppointmentSlots>((event, emit) async {
      if (state.isLoading || state.isBooking) return;

      emit(
        state.copyWith(
          isLoading: true,
          isSuccess: false,
          errorMessage: () => null,
          bookingSuccess: false,
          bookingErrorMessage: () => null,
        ),
      );

      try {
        final slots = await load();

        emit(state.copyWith(slots: slots, isLoading: false, isSuccess: true));
      } catch (e) {
        emit(
          state.copyWith(
            isLoading: false,
            isSuccess: false,
            errorMessage: () => "Failed to load office hours",
          ),
        );
      }
    });

    on<BookAppointment>((event, emit) async {
      if (state.isBooking || state.bookingSuccess || state.isLoading) {
        return;
      }

      emit(
        state.copyWith(
          isBooking: true,
          bookingSuccess: false,
          bookingErrorMessage: () => null,
        ),
      );

      try {
        if (event.meetingType == MeetingType.project) {
          await AppointmentService.bookProjectAppointment(
            userId: event.userId,
            userType: event.userType,
            professor: event.professor,
            slot: event.slot,
            teamId: event.teamId ?? "",
            reason: event.reason,
            note: event.note,
          );
        } else {
          await AppointmentService.bookGeneralAppointment(
            userId: event.userId,
            userType: event.userType,
            professor: event.professor,
            slot: event.slot,
            reason: event.reason,
            note: event.note,
          );
        }

        emit(
          state.copyWith(
            isBooking: false,
            bookingSuccess: true,
            bookingErrorMessage: () => null,
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            isBooking: false,
            bookingSuccess: false,
            bookingErrorMessage: () => e is StateError
                ? e.message.toString()
                : "Failed to book appointment",
          ),
        );
      }
      try {
        if (event.meetingType == MeetingType.project) {
          await AppointmentService.bookProjectAppointment(
            userId: event.userId,
            userType: event.userType,
            professor: event.professor,
            slot: event.slot,
            teamId: event.teamId ?? "",
            reason: event.reason,
            note: event.note,
          );
        } else {
          await AppointmentService.bookGeneralAppointment(
            userId: event.userId,
            userType: event.userType,
            professor: event.professor,
            slot: event.slot,
            reason: event.reason,
            note: event.note,
          );
        }
      } catch (e) {
        emit(
          state.copyWith(
            isBooking: false,
            bookingSuccess: false,
            bookingErrorMessage: () => e is StateError
                ? e.message.toString()
                : "Failed to book appointment",
          ),
        );
      }
    });
  }
}
