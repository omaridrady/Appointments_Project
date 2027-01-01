import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/dto_prof_course.dart';
import 'package:appointments_projects_app/models/dto_project.dart';

class ProfessorProjectState {
  final List<DtoProfCourse> courses;
  final DtoProfCourse? selectedCourse;
  // null if the course has no project yet
  final DtoProject? project;
  // LoadProjectCourses
  final enStatus coursesStatus;
  // SelectProjectCourse
  final enStatus projectStatus;
  // AddProject
  final enStatus addProjectStatus;
  // EditProject
  final enStatus editProjectStatus;
  // AddMilestone
  final enStatus addMilestoneStatus;
  // EditMilestone
  final enStatus editMilestoneStatus;
  // DeleteMilestone
  final enStatus deleteMilestoneStatus;
  final String? errorMessage;

  const ProfessorProjectState({
    this.courses = const [],
    this.selectedCourse,
    this.project,
    this.coursesStatus = enStatus.initial,
    this.projectStatus = enStatus.initial,
    this.addProjectStatus = enStatus.initial,
    this.editProjectStatus = enStatus.initial,
    this.addMilestoneStatus = enStatus.initial,
    this.editMilestoneStatus = enStatus.initial,
    this.deleteMilestoneStatus = enStatus.initial,
    this.errorMessage,
  });

  /// While a request is running, the buttons of all the cards are disabled.
  bool get isBusy => [
    coursesStatus,
    projectStatus,
    addProjectStatus,
    editProjectStatus,
    addMilestoneStatus,
    editMilestoneStatus,
    deleteMilestoneStatus,
  ].contains(enStatus.loading);

  ProfessorProjectState copyWith({
    List<DtoProfCourse>? courses,
    DtoProfCourse? Function()? selectedCourse,
    DtoProject? Function()? project,
    enStatus? coursesStatus,
    enStatus? projectStatus,
    enStatus? addProjectStatus,
    enStatus? editProjectStatus,
    enStatus? addMilestoneStatus,
    enStatus? editMilestoneStatus,
    enStatus? deleteMilestoneStatus,
    String? Function()? errorMessage,
  }) {
    return ProfessorProjectState(
      courses: courses ?? this.courses,
      selectedCourse: selectedCourse != null
          ? selectedCourse()
          : this.selectedCourse,
      project: project != null ? project() : this.project,
      coursesStatus: coursesStatus ?? this.coursesStatus,
      projectStatus: projectStatus ?? this.projectStatus,
      addProjectStatus: addProjectStatus ?? this.addProjectStatus,
      editProjectStatus: editProjectStatus ?? this.editProjectStatus,
      addMilestoneStatus: addMilestoneStatus ?? this.addMilestoneStatus,
      editMilestoneStatus: editMilestoneStatus ?? this.editMilestoneStatus,
      deleteMilestoneStatus:
          deleteMilestoneStatus ?? this.deleteMilestoneStatus,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }
}
