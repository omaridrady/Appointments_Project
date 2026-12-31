abstract class ProfessorTeamEvent {}

class LoadProfessorCourses extends ProfessorTeamEvent {}

class SelectProfessorCourse extends ProfessorTeamEvent {
  final int courseId;

  SelectProfessorCourse({required this.courseId});
}

abstract class TeamAssignmentEvent extends ProfessorTeamEvent {
  final int courseId;
  final int teamSize;

  TeamAssignmentEvent({required this.courseId, required this.teamSize});
}

class AssignRemainingStudents extends TeamAssignmentEvent {
  AssignRemainingStudents({required super.courseId, required super.teamSize});
}

class RedistributeAllStudents extends TeamAssignmentEvent {
  RedistributeAllStudents({required super.courseId, required super.teamSize});
}
