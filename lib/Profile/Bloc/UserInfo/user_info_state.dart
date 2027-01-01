import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/dtoGuest.dart';
import 'package:appointments_projects_app/models/dto_prof.dart';
import 'package:appointments_projects_app/models/dto_student.dart';

class UserInfoState {
  // Only one of them is filled, it depends on the user type.
  final DtoStudent? student;
  final DtoProf? prof;
  final DtoGuest? guest;
  final enStatus status; // LoadUserInfo
  final String? errorMessage;

  const UserInfoState({
    this.student,
    this.prof,
    this.guest,
    this.status = enStatus.initial,
    this.errorMessage,
  });

  String? get name => student?.name ?? prof?.name ?? guest?.name;

  UserInfoState copyWith({
    DtoStudent? student,
    DtoProf? prof,
    DtoGuest? guest,
    enStatus? status,
    String? Function()? errorMessage,
  }) {
    return UserInfoState(
      student: student ?? this.student,
      prof: prof ?? this.prof,
      guest: guest ?? this.guest,
      status: status ?? this.status,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }
}
