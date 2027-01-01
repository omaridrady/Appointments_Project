import 'package:appointments_projects_app/Helpers/api_error.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Project/Bloc/student_project_event.dart';
import 'package:appointments_projects_app/Project/Bloc/student_project_state.dart';
import 'package:appointments_projects_app/Project/Data/project_service.dart';
import 'package:appointments_projects_app/Team/Data/team_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class StudentProjectBloc
    extends Bloc<StudentProjectEvent, StudentProjectState> {
  StudentProjectBloc({required String uid})
    : super(const StudentProjectState()) {
    on<LoadStudentProjects>((event, emit) async {
      emit(state.copyWith(projectsStatus: enStatus.loading));
      try {
        final projects = await ProjectService.getStudentProjects(uid);
        emit(
          state.copyWith(projectsStatus: enStatus.success, projects: projects),
        );
      } catch (e) {
        emit(
          state.copyWith(
            projectsStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });

    on<SelectStudentProject>((event, emit) async {
      emit(
        state.copyWith(
          teamStatus: enStatus.loading,
          selectedProject: () => event.project,
          team: () => null,
        ),
      );
      try {
        final teamId = event.project.teamId;
        final team = teamId == null ? null : await TeamService.getTeam(teamId);
        emit(state.copyWith(teamStatus: enStatus.success, team: () => team));
      } catch (e) {
        emit(
          state.copyWith(
            teamStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });
  }
}
