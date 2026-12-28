import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/dto_student_search.dart';
import 'package:appointments_projects_app/models/dto_team_request.dart';

class MemberSearchState {
  final List<DtoTeamRequest> requests;
  final List<DtoStudentSearch> students;

  final enStatus requestsStatus;
  final enStatus searchStatus;

  final String? requestsErrorMessage;
  final String? searchErrorMessage;

  const MemberSearchState({
    this.requests = const [],
    this.students = const [],
    this.requestsStatus = enStatus.initial,
    this.searchStatus = enStatus.initial,
    this.requestsErrorMessage,
    this.searchErrorMessage,
  });

  MemberSearchState copyWith({
    List<DtoTeamRequest>? requests,
    List<DtoStudentSearch>? students,
    enStatus? requestsStatus,
    enStatus? searchStatus,
    String? Function()? requestsErrorMessage,
    String? Function()? searchErrorMessage,
  }) {
    return MemberSearchState(
      requests: requests ?? this.requests,
      students: students ?? this.students,
      requestsStatus: requestsStatus ?? this.requestsStatus,
      searchStatus: searchStatus ?? this.searchStatus,
      requestsErrorMessage: requestsErrorMessage != null
          ? requestsErrorMessage()
          : this.requestsErrorMessage,
      searchErrorMessage: searchErrorMessage != null
          ? searchErrorMessage()
          : this.searchErrorMessage,
    );
  }
}
