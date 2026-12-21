import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Profile/Bloc/OfficeHours/office_hours_event.dart';
import 'package:appointments_projects_app/Profile/Bloc/OfficeHours/office_hours_state.dart';
import 'package:appointments_projects_app/Profile/Data/profile_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OfficeHoursBloc extends Bloc<OfficeHoursEvent, OfficeHoursState> {
  OfficeHoursBloc({required String uId}) : super(OfficeHoursState(uId: uId)) {
    on<LoadOfficeHours>((event, emit) async {
      emit(state.copyWith(status: enStatus.loading, errorMessage: () => null));
      try {
        final officeHours = await ProfileService.getOfficeHours(state.uId);
        emit(
          state.copyWith(status: enStatus.success, officeHours: officeHours),
        );
      } catch (e) {
        emit(
          state.copyWith(
            status: enStatus.failure,
            errorMessage: () => e.toString().replaceFirst("Exception: ", ""),
          ),
        );
      }
    });

    on<AddOfficeHour>((event, emit) async {
      emit(state.copyWith(status: enStatus.loading, errorMessage: () => null));
      try {
        final added = await ProfileService.addOfficeHour(
          event.officeHour,
          state.uId,
        );
        final list = [...state.officeHours, added]
          ..sort(
            (a, b) => a.day != b.day
                ? a.day.compareTo(b.day)
                : a.startTime.compareTo(b.startTime),
          );
        emit(state.copyWith(status: enStatus.success, officeHours: list));
      } catch (e) {
        emit(
          state.copyWith(
            status: enStatus.failure,
            errorMessage: () => e.toString().replaceFirst("Exception: ", ""),
          ),
        );
      }
    });

    on<EditOfficeHour>((event, emit) async {
      emit(state.copyWith(status: enStatus.loading, errorMessage: () => null));
      try {
        final edited = await ProfileService.editOfficeHour(
          event.officeHour,
          state.uId,
        );
        final list =
            state.officeHours
                .map((o) => o.id == edited.id ? edited : o)
                .toList()
              ..sort(
                (a, b) => a.day != b.day
                    ? a.day.compareTo(b.day)
                    : a.startTime.compareTo(b.startTime),
              );
        emit(state.copyWith(status: enStatus.success, officeHours: list));
      } catch (e) {
        emit(
          state.copyWith(
            status: enStatus.failure,
            errorMessage: () => e.toString().replaceFirst("Exception: ", ""),
          ),
        );
      }
    });

    on<DeleteOfficeHour>((event, emit) async {
      emit(state.copyWith(status: enStatus.loading, errorMessage: () => null));
      try {
        await ProfileService.deleteOfficeHour(event.id);
        final list = state.officeHours.where((o) => o.id != event.id).toList();
        emit(state.copyWith(status: enStatus.success, officeHours: list));
      } catch (e) {
        emit(
          state.copyWith(
            status: enStatus.failure,
            errorMessage: () => e.toString().replaceFirst("Exception: ", ""),
          ),
        );
      }
    });
  }
}
