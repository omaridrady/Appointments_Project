import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/dto_prof_course.dart';
import 'package:appointments_projects_app/models/dto_project.dart';

class ProfessorProjectState {
  final List<DtoProfCourse> courses;
  final DtoProfCourse? selectedCourse;
  final DtoProject? project;

  final enStatus coursesStatus;
  final enStatus projectStatus;
  final enStatus actionStatus;

  final String? coursesError;
  final String? projectError;
  final String? actionError;
  final String? actionMessage;

  const ProfessorProjectState({
    this.courses = const [],
    this.selectedCourse,
    this.project,
    this.coursesStatus = enStatus.initial,
    this.projectStatus = enStatus.initial,
    this.actionStatus = enStatus.initial,
    this.coursesError,
    this.projectError,
    this.actionError,
    this.actionMessage,
  });

  bool get isBusy =>
      coursesStatus == enStatus.loading ||
      projectStatus == enStatus.loading ||
      actionStatus == enStatus.loading;

  bool get canManage =>
      !isBusy && selectedCourse != null && projectStatus == enStatus.success;

  ProfessorProjectState copyWith({
    List<DtoProfCourse>? courses,
    DtoProfCourse? Function()? selectedCourse,
    DtoProject? Function()? project,
    enStatus? coursesStatus,
    enStatus? projectStatus,
    enStatus? actionStatus,
    String? Function()? coursesError,
    String? Function()? projectError,
    String? Function()? actionError,
    String? Function()? actionMessage,
  }) {
    return ProfessorProjectState(
      courses: courses ?? this.courses,
      selectedCourse: selectedCourse != null
          ? selectedCourse()
          : this.selectedCourse,
      project: project != null ? project() : this.project,
      coursesStatus: coursesStatus ?? this.coursesStatus,
      projectStatus: projectStatus ?? this.projectStatus,
      actionStatus: actionStatus ?? this.actionStatus,
      coursesError: coursesError != null ? coursesError() : this.coursesError,
      projectError: projectError != null ? projectError() : this.projectError,
      actionError: actionError != null ? actionError() : this.actionError,
      actionMessage: actionMessage != null
          ? actionMessage()
          : this.actionMessage,
    );
  }
}
