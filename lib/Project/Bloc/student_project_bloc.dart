import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Project/Data/project_service.dart';
import 'package:appointments_projects_app/Project/Bloc/student_project_event.dart';
import 'package:appointments_projects_app/Project/Bloc/student_project_state.dart';
import 'package:appointments_projects_app/Team/Data/team_service.dart';

class StudentProjectBloc
    extends Bloc<StudentProjectEvent, StudentProjectState> {
  StudentProjectBloc({required String uid})
    : super(const StudentProjectState()) {
    on<LoadStudentProjects>((event, emit) async {
      if (state.isBusy) return;

      emit(const StudentProjectState(status: enStatus.loading));

      try {
        final projects = await ProjectService.getStudentProjects(uid);

        emit(state.copyWith(projects: projects, status: enStatus.success));
      } catch (e) {
        emit(
          state.copyWith(
            status: enStatus.failure,
            errorMessage: () => _errorMessage(e),
          ),
        );
      }
    });

    on<SelectStudentProject>((event, emit) async {
      if (state.isBusy || state.status != enStatus.success) {
        return;
      }

      final matching = state.projects.where(
        (project) => project.projectId == event.projectId,
      );

      if (matching.isEmpty) return;

      final selected = matching.first;
      final teamId = selected.teamId;

      emit(
        state.copyWith(
          selectedProject: () => selected,
          project: () => null,
          team: () => null,
          projectStatus: teamId == null ? enStatus.success : enStatus.loading,
          projectErrorMessage: () => null,
        ),
      );

      if (teamId == null) return;

      try {
        final team = await TeamService.getTeam(teamId);

        if (team.projectId != selected.projectId ||
            !team.members.any((member) => member.studentId == uid)) {
          throw Exception(
            "Your team membership has changed. Refresh your courses.",
          );
        }

        final project = await ProjectService.getProjectForCourse(
          selected.courseId,
        );

        if (project == null || project.id != selected.projectId) {
          throw Exception("Project details are no longer available");
        }

        emit(
          state.copyWith(
            team: () => team,
            project: () => project,
            projectStatus: enStatus.success,
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            projectStatus: enStatus.failure,
            projectErrorMessage: () => _errorMessage(e),
          ),
        );
      }
    });
  }

  static String _errorMessage(Object error) {
    return error.toString().replaceFirst("Exception: ", "");
  }
}
