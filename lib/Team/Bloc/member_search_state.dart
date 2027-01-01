import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/dto_student_search.dart';
import 'package:appointments_projects_app/models/dto_team_request.dart';

class MemberSearchState {
  final List<DtoTeamRequest> requests;
  final List<DtoStudentSearch> students;
  // the students invited from this screen
  final Set<String> invitedIds;
  // the student whose invitation is being sent
  final String? invitingId;
  // LoadMemberRequests
  final enStatus requestsStatus;
  // SearchMembers
  final enStatus searchStatus;
  // InviteStudent
  final enStatus inviteStatus;
  final String? errorMessage;

  const MemberSearchState({
    this.requests = const [],
    this.students = const [],
    this.invitedIds = const {},
    this.invitingId,
    this.requestsStatus = enStatus.initial,
    this.searchStatus = enStatus.initial,
    this.inviteStatus = enStatus.initial,
    this.errorMessage,
  });

  MemberSearchState copyWith({
    List<DtoTeamRequest>? requests,
    List<DtoStudentSearch>? students,
    Set<String>? invitedIds,
    String? Function()? invitingId,
    enStatus? requestsStatus,
    enStatus? searchStatus,
    enStatus? inviteStatus,
    String? Function()? errorMessage,
  }) {
    return MemberSearchState(
      requests: requests ?? this.requests,
      students: students ?? this.students,
      invitedIds: invitedIds ?? this.invitedIds,
      invitingId: invitingId != null ? invitingId() : this.invitingId,
      requestsStatus: requestsStatus ?? this.requestsStatus,
      searchStatus: searchStatus ?? this.searchStatus,
      inviteStatus: inviteStatus ?? this.inviteStatus,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }
}
