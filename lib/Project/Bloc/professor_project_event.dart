import 'package:appointments_projects_app/models/dto_create_milestone.dart';
import 'package:appointments_projects_app/models/dto_create_project.dart';
import 'package:appointments_projects_app/models/dto_prof_course.dart';

abstract class ProfessorProjectEvent {}

class LoadProjectCourses extends ProfessorProjectEvent {}

class SelectProjectCourse extends ProfessorProjectEvent {
  final DtoProfCourse course;
  SelectProjectCourse({required this.course});
}

class AddProject extends ProfessorProjectEvent {
  final DtoCreateProject project;
  final int courseId;
  AddProject({required this.project, required this.courseId});
}

class EditProject extends ProfessorProjectEvent {
  final int id;
  final DtoCreateProject project;
  EditProject({required this.id, required this.project});
}

class AddMilestone extends ProfessorProjectEvent {
  final DtoCreateMilestone milestone;
  final int projectId;
  AddMilestone({required this.milestone, required this.projectId});
}

class EditMilestone extends ProfessorProjectEvent {
  final int id;
  final DtoCreateMilestone milestone;
  EditMilestone({required this.id, required this.milestone});
}

class DeleteMilestone extends ProfessorProjectEvent {
  final int id;
  DeleteMilestone({required this.id});
}
