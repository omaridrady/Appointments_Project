import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/dto_student_project.dart';
import 'package:appointments_projects_app/models/dto_team_request.dart';

class TeamState {
  final List<DtoStudentProject> projects;
  final DtoStudentProject? selectedProject;
  final DtoTeamRequest? teamRequest;

  final enStatus status;
  final enStatus requestStatus;
  final enStatus requestActionStatus;

  final String? errorMessage;
  final String? requestErrorMessage;

  const TeamState({
    this.projects = const [],
    this.selectedProject,
    this.teamRequest,
    this.status = enStatus.initial,
    this.requestStatus = enStatus.initial,
    this.requestActionStatus = enStatus.initial,
    this.errorMessage,
    this.requestErrorMessage,
  });

  TeamState copyWith({
    List<DtoStudentProject>? projects,
    DtoStudentProject? Function()? selectedProject,
    DtoTeamRequest? Function()? teamRequest,
    enStatus? status,
    enStatus? requestStatus,
    enStatus? requestActionStatus,
    String? Function()? errorMessage,
    String? Function()? requestErrorMessage,
  }) {
    return TeamState(
      projects: projects ?? this.projects,
      selectedProject: selectedProject != null
          ? selectedProject()
          : this.selectedProject,
      teamRequest: teamRequest != null ? teamRequest() : this.teamRequest,
      status: status ?? this.status,
      requestStatus: requestStatus ?? this.requestStatus,
      requestActionStatus: requestActionStatus ?? this.requestActionStatus,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      requestErrorMessage: requestErrorMessage != null
          ? requestErrorMessage()
          : this.requestErrorMessage,
    );
  }
}
