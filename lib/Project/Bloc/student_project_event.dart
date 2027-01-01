import 'package:appointments_projects_app/models/dto_student_project.dart';

abstract class StudentProjectEvent {}

class LoadStudentProjects extends StudentProjectEvent {}

class SelectStudentProject extends StudentProjectEvent {
  final DtoStudentProject project;
  SelectStudentProject({required this.project});
}
