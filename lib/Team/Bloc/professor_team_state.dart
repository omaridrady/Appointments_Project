import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/dto_prof_course.dart';
import 'package:appointments_projects_app/models/dto_prof_team.dart';
import 'package:appointments_projects_app/models/dto_project.dart';

class ProfessorTeamState {
  final List<DtoProfCourse> courses;
  final DtoProfCourse? selectedCourse;
  final DtoProject? project;
  final List<DtoProfTeam> teams;

  final enStatus coursesStatus;
  final enStatus courseStatus;
  final enStatus assignmentStatus;

  final String? coursesError;
  final String? courseError;
  final String? assignmentError;

  const ProfessorTeamState({
    this.courses = const [],
    this.selectedCourse,
    this.project,
    this.teams = const [],
    this.coursesStatus = enStatus.initial,
    this.courseStatus = enStatus.initial,
    this.assignmentStatus = enStatus.initial,
    this.coursesError,
    this.courseError,
    this.assignmentError,
  });

  bool get isBusy =>
      coursesStatus == enStatus.loading ||
      courseStatus == enStatus.loading ||
      assignmentStatus == enStatus.loading;

  bool get canAssign =>
      !isBusy &&
      courseStatus == enStatus.success &&
      selectedCourse != null &&
      project != null;

  ProfessorTeamState copyWith({
    List<DtoProfCourse>? courses,
    DtoProfCourse? Function()? selectedCourse,
    DtoProject? Function()? project,
    List<DtoProfTeam>? teams,
    enStatus? coursesStatus,
    enStatus? courseStatus,
    enStatus? assignmentStatus,
    String? Function()? coursesError,
    String? Function()? courseError,
    String? Function()? assignmentError,
  }) {
    return ProfessorTeamState(
      courses: courses ?? this.courses,
      selectedCourse: selectedCourse != null
          ? selectedCourse()
          : this.selectedCourse,
      project: project != null ? project() : this.project,
      teams: teams ?? this.teams,
      coursesStatus: coursesStatus ?? this.coursesStatus,
      courseStatus: courseStatus ?? this.courseStatus,
      assignmentStatus: assignmentStatus ?? this.assignmentStatus,
      coursesError: coursesError != null ? coursesError() : this.coursesError,
      courseError: courseError != null ? courseError() : this.courseError,
      assignmentError: assignmentError != null
          ? assignmentError()
          : this.assignmentError,
    );
  }
}
