import 'package:appointments_projects_app/Profile/Bloc/Prof/profile_event.dart';
import 'package:appointments_projects_app/Profile/Bloc/Prof/profile_state.dart';
import 'package:appointments_projects_app/Profile/Data/profile_Service.dart';
import 'package:appointments_projects_app/models/dto_office_hour.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc({required String uId}) : super(ProfileState(uId: uId)) {
    on<LoadOfficeHours>((event, emit) async {
      emit(state.copyWith(isOfficeHourLoading: true, errorMessage: () => null));
      try {
        List<DtoOfficeHour> officeHours = await ProfileService.getOfficeHours(
          uId,
        );
        emit(
          state.copyWith(
            isOfficeHourLoading: false,
            isOfficeHourSuccess: true,
            officeHours: officeHours,
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            isOfficeHourLoading: false,
            isOfficeHourSuccess: false,
            errorMessage: () => e.toString(),
          ),
        );
        // } finally {
        //   emit(ProfileState(uId: uId));
        // }
      }
    });
    on<AddOfficeHour>((event, emit) async {
      emit(state.copyWith(isAddLoading: true, errorMessage: () => null));
      try {
        final added = await ProfileService.addOfficeHour(event.officeHour, uId);
        final list = [...state.officeHours, added]
          ..sort(
            (a, b) => a.day != b.day
                ? a.day.compareTo(b.day)
                : a.startTime.compareTo(b.startTime),
          );
          
        emit(
          state.copyWith(
            isAddSuccess: true,
            isAddLoading: false,
            officeHours: list,
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            isAddLoading: false,
            isAddSuccess: false,
            errorMessage: () => e.toString().replaceFirst("Exception: ", ""),
          ),
        );
        // } finally {
        //   emit(ProfileState(uId: uId));
        // }
      }
    });
  }
}
