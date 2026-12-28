import 'package:appointments_projects_app/models/dto_student_project.dart';

abstract class TeamEvent {}

class LoadProjects extends TeamEvent {
  final int? selectProjectId;

  LoadProjects({this.selectProjectId});
}

class SelectProject extends TeamEvent {
  final DtoStudentProject project;

  SelectProject({required this.project});
}

class AddTeamRequest extends TeamEvent {
  final int courseId;
  final String message;

  AddTeamRequest({required this.courseId, required this.message});
}

class DeleteTeamRequest extends TeamEvent {
  final int id;

  DeleteTeamRequest({required this.id});
}

class AddTeam extends TeamEvent {
  final int projectId;
  final String name;

  AddTeam({required this.projectId, required this.name});
}

class LeaveTeam extends TeamEvent {
  final int teamId;

  LeaveTeam({required this.teamId});
}

class RemoveTeamMember extends TeamEvent {
  final int teamId;
  final String studentId;

  RemoveTeamMember({required this.teamId, required this.studentId});
}

class ChangeTeamLeader extends TeamEvent {
  final int teamId;
  final String newLeaderId;

  ChangeTeamLeader({required this.teamId, required this.newLeaderId});
}
