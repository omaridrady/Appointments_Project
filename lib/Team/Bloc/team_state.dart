import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/dto_student_project.dart';
import 'package:appointments_projects_app/models/dto_team.dart';
import 'package:appointments_projects_app/models/dto_team_request.dart';

class TeamState {
  final List<DtoStudentProject> projects;
  final DtoStudentProject? selectedProject;
  // the team of the selected project, or null
  final DtoTeam? team;
  // the post of a student without a team, or null
  final DtoTeamRequest? teamRequest;
  // LoadProjects
  final enStatus projectsStatus;
  // SelectProject
  final enStatus selectStatus;
  // AddTeamRequest
  final enStatus addRequestStatus;
  // DeleteTeamRequest
  final enStatus deleteRequestStatus;
  // AddTeam
  final enStatus addTeamStatus;
  // LeaveTeam
  final enStatus leaveTeamStatus;
  // RemoveTeamMember
  final enStatus removeMemberStatus;
  // ChangeTeamLeader
  final enStatus changeLeaderStatus;
  final String? errorMessage;

  const TeamState({
    this.projects = const [],
    this.selectedProject,
    this.team,
    this.teamRequest,
    this.projectsStatus = enStatus.initial,
    this.selectStatus = enStatus.initial,
    this.addRequestStatus = enStatus.initial,
    this.deleteRequestStatus = enStatus.initial,
    this.addTeamStatus = enStatus.initial,
    this.leaveTeamStatus = enStatus.initial,
    this.removeMemberStatus = enStatus.initial,
    this.changeLeaderStatus = enStatus.initial,
    this.errorMessage,
  });

  /// While a request is running, the buttons of all the cards are disabled.
  bool get isBusy => [
    projectsStatus,
    selectStatus,
    addRequestStatus,
    deleteRequestStatus,
    addTeamStatus,
    leaveTeamStatus,
    removeMemberStatus,
    changeLeaderStatus,
  ].contains(enStatus.loading);

  TeamState copyWith({
    List<DtoStudentProject>? projects,
    DtoStudentProject? Function()? selectedProject,
    DtoTeam? Function()? team,
    DtoTeamRequest? Function()? teamRequest,
    enStatus? projectsStatus,
    enStatus? selectStatus,
    enStatus? addRequestStatus,
    enStatus? deleteRequestStatus,
    enStatus? addTeamStatus,
    enStatus? leaveTeamStatus,
    enStatus? removeMemberStatus,
    enStatus? changeLeaderStatus,
    String? Function()? errorMessage,
  }) {
    return TeamState(
      projects: projects ?? this.projects,
      selectedProject: selectedProject != null
          ? selectedProject()
          : this.selectedProject,
      team: team != null ? team() : this.team,
      teamRequest: teamRequest != null ? teamRequest() : this.teamRequest,
      projectsStatus: projectsStatus ?? this.projectsStatus,
      selectStatus: selectStatus ?? this.selectStatus,
      addRequestStatus: addRequestStatus ?? this.addRequestStatus,
      deleteRequestStatus: deleteRequestStatus ?? this.deleteRequestStatus,
      addTeamStatus: addTeamStatus ?? this.addTeamStatus,
      leaveTeamStatus: leaveTeamStatus ?? this.leaveTeamStatus,
      removeMemberStatus: removeMemberStatus ?? this.removeMemberStatus,
      changeLeaderStatus: changeLeaderStatus ?? this.changeLeaderStatus,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }
}
