import 'package:appointments_projects_app/Helpers/api_error.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Profile/Bloc/OfficeHours/office_hours_event.dart';
import 'package:appointments_projects_app/Profile/Bloc/OfficeHours/office_hours_state.dart';
import 'package:appointments_projects_app/Profile/Data/profile_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OfficeHoursBloc extends Bloc<OfficeHoursEvent, OfficeHoursState> {
  OfficeHoursBloc({required String uid}) : super(const OfficeHoursState()) {
    on<LoadOfficeHours>((event, emit) async {
      emit(state.copyWith(status: enStatus.loading));
      try {
        final officeHours = await ProfileService.getOfficeHours(uid);
        emit(
          state.copyWith(status: enStatus.success, officeHours: officeHours),
        );
      } catch (e) {
        emit(
          state.copyWith(
            status: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });

    on<AddOfficeHour>((event, emit) async {
      emit(state.copyWith(addStatus: enStatus.loading));
      try {
        final added = await ProfileService.addOfficeHour(event.officeHour, uid);
        final list = [...state.officeHours, added]
          ..sort(
            (a, b) => a.day != b.day
                ? a.day.compareTo(b.day)
                : a.startTime.compareTo(b.startTime),
          );
        emit(state.copyWith(addStatus: enStatus.success, officeHours: list));
      } catch (e) {
        emit(
          state.copyWith(
            addStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });

    on<EditOfficeHour>((event, emit) async {
      emit(state.copyWith(editStatus: enStatus.loading));
      try {
        final edited = await ProfileService.editOfficeHour(
          event.officeHour,
          uid,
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
        emit(state.copyWith(editStatus: enStatus.success, officeHours: list));
      } catch (e) {
        emit(
          state.copyWith(
            editStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });

    on<DeleteOfficeHour>((event, emit) async {
      emit(state.copyWith(deleteStatus: enStatus.loading));
      try {
        await ProfileService.deleteOfficeHour(event.id);
        final list = state.officeHours.where((o) => o.id != event.id).toList();
        emit(state.copyWith(deleteStatus: enStatus.success, officeHours: list));
      } catch (e) {
        emit(
          state.copyWith(
            deleteStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });
  }
}
