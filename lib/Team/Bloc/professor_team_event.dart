abstract class ProfessorTeamEvent {}

class LoadProfessorCourses extends ProfessorTeamEvent {}

class SelectProfessorCourse extends ProfessorTeamEvent {
  final int courseId;

  SelectProfessorCourse({required this.courseId});
}

class AssignRemainingStudents extends ProfessorTeamEvent {
  final int courseId;
  final int teamSize;

  AssignRemainingStudents({required this.courseId, required this.teamSize});
}
