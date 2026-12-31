import 'package:appointments_projects_app/Team/Data/team_redistribution_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Project/Data/course_service.dart';
import 'package:appointments_projects_app/Project/Data/project_service.dart';
import 'package:appointments_projects_app/Team/Data/team_service.dart';
import 'package:appointments_projects_app/Team/Bloc/professor_team_event.dart';
import 'package:appointments_projects_app/Team/Bloc/professor_team_state.dart';
import 'package:appointments_projects_app/models/dto_prof_team.dart';

class ProfessorTeamBloc extends Bloc<ProfessorTeamEvent, ProfessorTeamState> {
  ProfessorTeamBloc({
    required String uid,
    TeamRedistributionRepository? redistributionRepository,
  }) : super(const ProfessorTeamState()) {
    on<LoadProfessorCourses>((event, emit) async {
      if (state.isBusy) return;

      emit(const ProfessorTeamState(coursesStatus: enStatus.loading));

      try {
        final courses = await CourseService.getProfCourses(uid);

        emit(state.copyWith(coursesStatus: enStatus.success, courses: courses));
      } catch (e) {
        emit(
          state.copyWith(
            coursesStatus: enStatus.failure,
            coursesError: () => _errorMessage(e),
          ),
        );
      }
    });

    on<SelectProfessorCourse>((event, emit) async {
      if (state.isBusy || state.coursesStatus != enStatus.success) {
        return;
      }

      final matching = state.courses.where(
        (course) => course.courseId == event.courseId,
      );

      if (matching.isEmpty) return;

      final course = matching.first;

      emit(
        state.copyWith(
          selectedCourse: () => course,
          project: () => null,
          teams: const [],
          courseStatus: enStatus.loading,
          assignmentStatus: enStatus.initial,
          courseError: () => null,
          assignmentError: () => null,
        ),
      );

      try {
        final project = await ProjectService.getProjectForCourse(
          course.courseId,
        );

        if (project == null) {
          emit(
            state.copyWith(project: () => null, courseStatus: enStatus.success),
          );
          return;
        }

        final teams = await TeamService.getTeamsForProf(course.courseId, uid);

        emit(
          state.copyWith(
            project: () => project,
            teams: _sortTeams(teams),
            courseStatus: enStatus.success,
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            courseStatus: enStatus.failure,
            courseError: () => _errorMessage(e),
          ),
        );
      }
    });

    on<TeamAssignmentEvent>((event, emit) async {
      final project = state.project;

      if (!state.canAssign ||
          project == null ||
          state.selectedCourse?.courseId != event.courseId) {
        return;
      }

      if (event.teamSize < project.minStudentNumber ||
          event.teamSize > project.maxStudentNumber) {
        emit(
          state.copyWith(
            assignmentStatus: enStatus.failure,
            assignmentError: () =>
                "Team size must be between "
                "${project.minStudentNumber} and "
                "${project.maxStudentNumber}",
          ),
        );
        return;
      }

      emit(
        state.copyWith(
          assignmentStatus: enStatus.loading,
          assignmentError: () => null,
        ),
      );

      try {
        final List<DtoProfTeam> teams;

        if (event is RedistributeAllStudents) {
          if (redistributionRepository == null) {
            throw Exception("Redistribution is not available yet");
          }

          teams = await redistributionRepository.redistributeAll(
            courseId: event.courseId,
            profId: uid,
            teamSize: event.teamSize,
          );
        } else {
          teams = await TeamService.assignRandomTeams(
            event.courseId,
            uid,
            event.teamSize,
          );
        }

        emit(
          state.copyWith(
            teams: _sortTeams(teams),
            assignmentStatus: enStatus.success,
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            assignmentStatus: enStatus.failure,
            assignmentError: () => _errorMessage(e),
          ),
        );
      }
    });
  }

  static String _errorMessage(Object error) {
    return error.toString().replaceFirst("Exception: ", "");
  }

  static List<DtoProfTeam> _sortTeams(List<DtoProfTeam> teams) {
    final result = List<DtoProfTeam>.of(teams);

    result.sort((a, b) {
      if (a.hasProblems != b.hasProblems) {
        return a.hasProblems ? -1 : 1;
      }

      final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());

      if (byName != 0) return byName;

      return a.id.compareTo(b.id);
    });

    return List<DtoProfTeam>.unmodifiable(result);
  }
}
