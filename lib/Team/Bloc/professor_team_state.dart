import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/dto_prof_course.dart';
import 'package:appointments_projects_app/models/dto_prof_team.dart';
import 'package:appointments_projects_app/models/dto_project.dart';

class ProfessorTeamState {
  final List<DtoProfCourse> courses;
  final DtoProfCourse? selectedCourse;
  // null if the course has no project yet
  final DtoProject? project;
  final List<DtoProfTeam> teams;
  // LoadProfessorCourses
  final enStatus coursesStatus;
  // SelectProfessorCourse
  final enStatus teamsStatus;
  // AssignRandomTeams
  final enStatus assignStatus;
  final String? errorMessage;

  const ProfessorTeamState({
    this.courses = const [],
    this.selectedCourse,
    this.project,
    this.teams = const [],
    this.coursesStatus = enStatus.initial,
    this.teamsStatus = enStatus.initial,
    this.assignStatus = enStatus.initial,
    this.errorMessage,
  });

  ProfessorTeamState copyWith({
    List<DtoProfCourse>? courses,
    DtoProfCourse? Function()? selectedCourse,
    DtoProject? Function()? project,
    List<DtoProfTeam>? teams,
    enStatus? coursesStatus,
    enStatus? teamsStatus,
    enStatus? assignStatus,
    String? Function()? errorMessage,
  }) {
    return ProfessorTeamState(
      courses: courses ?? this.courses,
      selectedCourse: selectedCourse != null
          ? selectedCourse()
          : this.selectedCourse,
      project: project != null ? project() : this.project,
      teams: teams ?? this.teams,
      coursesStatus: coursesStatus ?? this.coursesStatus,
      teamsStatus: teamsStatus ?? this.teamsStatus,
      assignStatus: assignStatus ?? this.assignStatus,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }
}
