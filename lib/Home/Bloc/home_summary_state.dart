import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/dto_project.dart';
import 'package:appointments_projects_app/models/dto_student_project.dart';
import 'package:appointments_projects_app/models/dto_team.dart';

class HomeSummaryState {
  final List<HomeProjectSummary> entries;
  final enStatus status;

  const HomeSummaryState({
    this.entries = const [],
    this.status = enStatus.initial,
  });

  HomeSummaryState copyWith({
    List<HomeProjectSummary>? entries,
    enStatus? status,
  }) {
    return HomeSummaryState(
      entries: entries ?? this.entries,
      status: status ?? this.status,
    );
  }
}

/// One course of the student, with the team and the project if they joined a team.
class HomeProjectSummary {
  final DtoStudentProject course;
  final DtoTeam? team;
  final DtoProject? project;

  const HomeProjectSummary({required this.course, this.team, this.project});
}
