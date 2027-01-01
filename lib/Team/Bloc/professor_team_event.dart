import 'package:appointments_projects_app/models/dto_prof_course.dart';

abstract class ProfessorTeamEvent {}

class LoadProfessorCourses extends ProfessorTeamEvent {}

class SelectProfessorCourse extends ProfessorTeamEvent {
  final DtoProfCourse course;
  SelectProfessorCourse({required this.course});
}

class AssignRandomTeams extends ProfessorTeamEvent {
  final int courseId;
  final int teamSize;
  AssignRandomTeams({required this.courseId, required this.teamSize});
}
