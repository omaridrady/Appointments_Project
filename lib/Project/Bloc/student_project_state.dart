import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/dto_student_project.dart';
import 'package:appointments_projects_app/models/dto_team.dart';

class StudentProjectState {
  final List<DtoStudentProject> projects;
  final DtoStudentProject? selectedProject;
  // the team of the selected project, or null
  final DtoTeam? team;
  // LoadStudentProjects
  final enStatus projectsStatus;
  // SelectStudentProject
  final enStatus teamStatus;
  final String? errorMessage;

  const StudentProjectState({
    this.projects = const [],
    this.selectedProject,
    this.team,
    this.projectsStatus = enStatus.initial,
    this.teamStatus = enStatus.initial,
    this.errorMessage,
  });

  StudentProjectState copyWith({
    List<DtoStudentProject>? projects,
    DtoStudentProject? Function()? selectedProject,
    DtoTeam? Function()? team,
    enStatus? projectsStatus,
    enStatus? teamStatus,
    String? Function()? errorMessage,
  }) {
    return StudentProjectState(
      projects: projects ?? this.projects,
      selectedProject: selectedProject != null
          ? selectedProject()
          : this.selectedProject,
      team: team != null ? team() : this.team,
      projectsStatus: projectsStatus ?? this.projectsStatus,
      teamStatus: teamStatus ?? this.teamStatus,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }
}
