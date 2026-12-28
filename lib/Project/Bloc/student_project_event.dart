abstract class StudentProjectEvent {}

class LoadStudentProjects extends StudentProjectEvent {}

class SelectStudentProject extends StudentProjectEvent {
  final int projectId;

  SelectStudentProject({required this.projectId});
}
