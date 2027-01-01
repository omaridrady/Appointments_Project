import 'package:appointments_projects_app/Auth/data/user_service.dart';
import 'package:appointments_projects_app/Helpers/api_error.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Profile/Bloc/UserInfo/user_info_event.dart';
import 'package:appointments_projects_app/Profile/Bloc/UserInfo/user_info_state.dart';
import 'package:appointments_projects_app/models/user_type.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class UserInfoBloc extends Bloc<UserInfoEvent, UserInfoState> {
  UserInfoBloc({required String uid, required enUserType userType})
    : super(const UserInfoState()) {
    on<LoadUserInfo>((event, emit) async {
      emit(state.copyWith(status: enStatus.loading));
      try {
        final info = switch (userType) {
          enUserType.student => state.copyWith(
            student: await UserService.getStudent(uid),
          ),
          enUserType.professor => state.copyWith(
            prof: await UserService.getProf(uid),
          ),
          enUserType.guest => state.copyWith(
            guest: await UserService.getGuest(uid),
          ),
        };
        emit(info.copyWith(status: enStatus.success));
      } catch (e) {
        emit(
          state.copyWith(
            status: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });
  }
}
