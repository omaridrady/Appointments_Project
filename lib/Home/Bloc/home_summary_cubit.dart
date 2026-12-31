import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appointments_projects_app/Helpers/api_config.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Project/Data/project_service.dart';
import 'package:appointments_projects_app/Team/Data/team_service.dart';
import 'package:appointments_projects_app/models/dto_project.dart';
import 'package:appointments_projects_app/models/dto_student_project.dart';
import 'package:appointments_projects_app/models/dto_team.dart';

/// Read-only data for the student home. Existing team and project actions
/// remain owned by their respective screens and blocs.
class HomeProjectSummary {
  final DtoStudentProject course;
  final DtoTeam? team;
  final DtoProject? project;

  const HomeProjectSummary({required this.course, this.team, this.project});

  bool get teamUnavailable => course.teamId != null && team == null;
  bool get projectUnavailable => course.teamId != null && project == null;
}

class HomeSummaryState {
  final enStatus status;
  final List<HomeProjectSummary> entries;

  const HomeSummaryState({
    this.status = enStatus.initial,
    this.entries = const [],
  });
}

class HomeSummaryCubit extends Cubit<HomeSummaryState> {
  final String userId;

  HomeSummaryCubit({required this.userId}) : super(const HomeSummaryState());

  Future<void> load() async {
    if (isClosed || state.status == enStatus.loading) return;

    emit(const HomeSummaryState(status: enStatus.loading));

    try {
      final courses = await ProjectService.getStudentProjects(
        userId,
      ).timeout(ApiConfig.requestTimeout);

      // No detail calls for courses where the student has not joined a team.
      // Keep independent results so one failed course does not hide the others.
      final entries = <HomeProjectSummary>[];
      for (final course in courses) {
        if (isClosed) return;
        entries.add(await _loadCourse(course));
      }

      if (!isClosed) {
        emit(
          HomeSummaryState(
            status: enStatus.success,
            entries: List.unmodifiable(entries),
          ),
        );
      }
    } catch (_) {
      if (!isClosed) {
        emit(const HomeSummaryState(status: enStatus.failure));
      }
    }
  }

  Future<HomeProjectSummary> _loadCourse(DtoStudentProject course) async {
    final teamId = course.teamId;
    if (teamId == null) return HomeProjectSummary(course: course);

    DtoTeam team;
    try {
      team = await TeamService.getTeam(
        teamId,
      ).timeout(ApiConfig.requestTimeout);
      // Retain the same membership check as StudentProjectBloc.
      if (team.id != teamId ||
          team.projectId != course.projectId ||
          !team.members.any((member) => member.studentId == userId)) {
        return HomeProjectSummary(course: course);
      }
    } catch (_) {
      return HomeProjectSummary(course: course);
    }

    if (isClosed) return HomeProjectSummary(course: course, team: team);
    try {
      final project = await ProjectService.getProjectForCourse(
        course.courseId,
      ).timeout(ApiConfig.requestTimeout);
      return HomeProjectSummary(
        course: course,
        team: team,
        project: project?.id == course.projectId ? project : null,
      );
    } catch (_) {
      return HomeProjectSummary(course: course, team: team);
    }
  }
}
