import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/dto_student_project.dart';

class TeamState {
  final List<DtoStudentProject> projects;
  final enStatus status;
  final String? errorMessage;

  const TeamState({
    this.projects = const [],
    this.status = enStatus.initial,
    this.errorMessage,
  });

  TeamState copyWith({
    List<DtoStudentProject>? projects,
    enStatus? status,
    String? Function()? errorMessage,
  }) {
    return TeamState(
      projects: projects ?? this.projects,
      status: status ?? this.status,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }
}
