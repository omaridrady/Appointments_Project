import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/dto_student_project.dart';
import 'package:appointments_projects_app/models/dto_team_request.dart';
import 'package:appointments_projects_app/models/dto_team.dart';

class TeamState {
  final List<DtoStudentProject> projects;
  final DtoStudentProject? selectedProject;
  final DtoTeamRequest? teamRequest;
  final DtoTeam? team;

  final enStatus status;
  final enStatus requestStatus;
  final enStatus requestActionStatus;
  final enStatus teamStatus;
  final enStatus teamActionStatus;

  final String? errorMessage;
  final String? requestErrorMessage;
  final String? teamErrorMessage;
  final String? teamActionMessage;

  const TeamState({
    this.projects = const [],
    this.selectedProject,
    this.teamRequest,
    this.team,
    this.status = enStatus.initial,
    this.requestStatus = enStatus.initial,
    this.requestActionStatus = enStatus.initial,
    this.teamStatus = enStatus.initial,
    this.teamActionStatus = enStatus.initial,
    this.errorMessage,
    this.requestErrorMessage,
    this.teamErrorMessage,
    this.teamActionMessage,
  });

  bool get isBusy =>
      requestStatus == enStatus.loading ||
      requestActionStatus == enStatus.loading ||
      teamStatus == enStatus.loading ||
      teamActionStatus == enStatus.loading;

  TeamState copyWith({
    List<DtoStudentProject>? projects,
    DtoStudentProject? Function()? selectedProject,
    DtoTeamRequest? Function()? teamRequest,
    DtoTeam? Function()? team,
    enStatus? status,
    enStatus? requestStatus,
    enStatus? requestActionStatus,
    enStatus? teamStatus,
    enStatus? teamActionStatus,
    String? Function()? errorMessage,
    String? Function()? requestErrorMessage,
    String? Function()? teamErrorMessage,
    String? Function()? teamActionMessage,
  }) {
    return TeamState(
      projects: projects ?? this.projects,
      selectedProject: selectedProject != null
          ? selectedProject()
          : this.selectedProject,
      teamRequest: teamRequest != null ? teamRequest() : this.teamRequest,
      team: team != null ? team() : this.team,
      status: status ?? this.status,
      requestStatus: requestStatus ?? this.requestStatus,
      requestActionStatus: requestActionStatus ?? this.requestActionStatus,
      teamStatus: teamStatus ?? this.teamStatus,
      teamActionStatus: teamActionStatus ?? this.teamActionStatus,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      requestErrorMessage: requestErrorMessage != null
          ? requestErrorMessage()
          : this.requestErrorMessage,
      teamErrorMessage: teamErrorMessage != null
          ? teamErrorMessage()
          : this.teamErrorMessage,
      teamActionMessage: teamActionMessage != null
          ? teamActionMessage()
          : this.teamActionMessage,
    );
  }
}
