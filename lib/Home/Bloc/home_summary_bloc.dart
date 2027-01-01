import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Home/Bloc/home_summary_event.dart';
import 'package:appointments_projects_app/Home/Bloc/home_summary_state.dart';
import 'package:appointments_projects_app/Project/Data/project_service.dart';
import 'package:appointments_projects_app/Team/Data/team_service.dart';
import 'package:appointments_projects_app/models/dto_student_project.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeSummaryBloc extends Bloc<HomeSummaryEvent, HomeSummaryState> {
  HomeSummaryBloc({required String uid}) : super(const HomeSummaryState()) {
    on<LoadHomeSummary>((event, emit) async {
      emit(state.copyWith(status: enStatus.loading));
      try {
        final courses = await ProjectService.getStudentProjects(uid);
        final entries = await Future.wait(courses.map(_loadCourse));
        emit(state.copyWith(status: enStatus.success, entries: entries));
      } catch (_) {
        emit(state.copyWith(status: enStatus.failure));
      }
    });
  }

  // If one course fails, its card shows "unavailable" and the others still work.
  Future<HomeProjectSummary> _loadCourse(DtoStudentProject course) async {
    if (course.teamId == null) return HomeProjectSummary(course: course);

    try {
      return HomeProjectSummary(
        course: course,
        team: await TeamService.getTeam(course.teamId!),
        project: await ProjectService.getProjectForCourse(course.courseId),
      );
    } catch (_) {
      return HomeProjectSummary(course: course);
    }
  }
}
