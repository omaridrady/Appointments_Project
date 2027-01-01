import 'package:appointments_projects_app/Helpers/api_error.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Project/Data/course_service.dart';
import 'package:appointments_projects_app/Project/Data/project_service.dart';
import 'package:appointments_projects_app/Team/Bloc/professor_team_event.dart';
import 'package:appointments_projects_app/Team/Bloc/professor_team_state.dart';
import 'package:appointments_projects_app/Team/Data/team_service.dart';
import 'package:appointments_projects_app/models/dto_prof_team.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfessorTeamBloc extends Bloc<ProfessorTeamEvent, ProfessorTeamState> {
  ProfessorTeamBloc({required String uid}) : super(const ProfessorTeamState()) {
    on<LoadProfessorCourses>((event, emit) async {
      emit(state.copyWith(coursesStatus: enStatus.loading));
      try {
        final courses = await CourseService.getProfCourses(uid);
        emit(state.copyWith(coursesStatus: enStatus.success, courses: courses));
      } catch (e) {
        emit(
          state.copyWith(
            coursesStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });

    on<SelectProfessorCourse>((event, emit) async {
      emit(
        state.copyWith(
          teamsStatus: enStatus.loading,
          selectedCourse: () => event.course,
          project: () => null,
          teams: const [],
        ),
      );
      try {
        final courseId = event.course.courseId;
        final project = await ProjectService.getProjectForCourse(courseId);
        // Without a project there are no teams.
        final teams = project == null
            ? <DtoProfTeam>[]
            : await TeamService.getTeamsForProf(courseId, uid);
        emit(
          state.copyWith(
            teamsStatus: enStatus.success,
            project: () => project,
            teams: _problemsFirst(teams),
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            teamsStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });

    on<AssignRandomTeams>((event, emit) async {
      emit(state.copyWith(assignStatus: enStatus.loading));
      try {
        final teams = await TeamService.assignRandomTeams(
          event.courseId,
          uid,
          event.teamSize,
        );
        emit(
          state.copyWith(
            assignStatus: enStatus.success,
            teams: _problemsFirst(teams),
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            assignStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });
  }

  /// The teams that need the professor's attention first, then by name.
  List<DtoProfTeam> _problemsFirst(List<DtoProfTeam> teams) =>
      [...teams]..sort((a, b) {
        if (a.hasProblems != b.hasProblems) return a.hasProblems ? -1 : 1;
        // The shorter name first, so "Team 2" comes before "Team 10"
        return a.name.length != b.name.length
            ? a.name.length.compareTo(b.name.length)
            : a.name.compareTo(b.name);
      });
}
