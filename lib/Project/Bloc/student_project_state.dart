import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/dto_student_project.dart';
import 'package:appointments_projects_app/models/dto_project.dart';
import 'package:appointments_projects_app/models/dto_team.dart';

class StudentProjectState {
  final List<DtoStudentProject> projects;
  final DtoStudentProject? selectedProject;
  final DtoProject? project;
  final DtoTeam? team;

  final enStatus status;
  final enStatus projectStatus;

  final String? errorMessage;
  final String? projectErrorMessage;

  const StudentProjectState({
    this.projects = const [],
    this.selectedProject,
    this.project,
    this.team,
    this.status = enStatus.initial,
    this.projectStatus = enStatus.initial,
    this.errorMessage,
    this.projectErrorMessage,
  });

  bool get isBusy =>
      status == enStatus.loading || projectStatus == enStatus.loading;

  StudentProjectState copyWith({
    List<DtoStudentProject>? projects,
    DtoStudentProject? Function()? selectedProject,
    DtoProject? Function()? project,
    DtoTeam? Function()? team,
    enStatus? status,
    enStatus? projectStatus,
    String? Function()? errorMessage,
    String? Function()? projectErrorMessage,
  }) {
    return StudentProjectState(
      projects: projects ?? this.projects,

      selectedProject: selectedProject != null
          ? selectedProject()
          : this.selectedProject,

      project: project != null ? project() : this.project,

      team: team != null ? team() : this.team,

      status: status ?? this.status,
      projectStatus: projectStatus ?? this.projectStatus,

      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,

      projectErrorMessage: projectErrorMessage != null
          ? projectErrorMessage()
          : this.projectErrorMessage,
    );
  }
}
