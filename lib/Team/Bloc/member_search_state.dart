import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/dto_student_search.dart';
import 'package:appointments_projects_app/models/dto_team_request.dart';

class MemberSearchState {
  final List<DtoTeamRequest> requests;
  final List<DtoStudentSearch> students;

  final Set<String> sentStudentIds;
  final String? invitingStudentId;

  final enStatus requestsStatus;
  final enStatus searchStatus;
  final enStatus invitationStatus;

  final String? requestsErrorMessage;
  final String? searchErrorMessage;
  final String? invitationErrorMessage;

  const MemberSearchState({
    this.requests = const [],
    this.students = const [],
    this.sentStudentIds = const {},
    this.invitingStudentId,
    this.requestsStatus = enStatus.initial,
    this.searchStatus = enStatus.initial,
    this.invitationStatus = enStatus.initial,
    this.requestsErrorMessage,
    this.searchErrorMessage,
    this.invitationErrorMessage,
  });

  MemberSearchState copyWith({
    List<DtoTeamRequest>? requests,
    List<DtoStudentSearch>? students,
    Set<String>? sentStudentIds,
    String? Function()? invitingStudentId,
    enStatus? requestsStatus,
    enStatus? searchStatus,
    enStatus? invitationStatus,
    String? Function()? requestsErrorMessage,
    String? Function()? searchErrorMessage,
    String? Function()? invitationErrorMessage,
  }) {
    return MemberSearchState(
      requests: requests ?? this.requests,
      students: students ?? this.students,
      sentStudentIds: sentStudentIds ?? this.sentStudentIds,
      invitingStudentId: invitingStudentId != null
          ? invitingStudentId()
          : this.invitingStudentId,
      requestsStatus: requestsStatus ?? this.requestsStatus,
      searchStatus: searchStatus ?? this.searchStatus,
      invitationStatus: invitationStatus ?? this.invitationStatus,
      requestsErrorMessage: requestsErrorMessage != null
          ? requestsErrorMessage()
          : this.requestsErrorMessage,
      searchErrorMessage: searchErrorMessage != null
          ? searchErrorMessage()
          : this.searchErrorMessage,
      invitationErrorMessage: invitationErrorMessage != null
          ? invitationErrorMessage()
          : this.invitationErrorMessage,
    );
  }
}
