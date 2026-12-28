import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Project/Data/project_service.dart';
import 'package:appointments_projects_app/Team/Bloc/team_event.dart';
import 'package:appointments_projects_app/Team/Bloc/team_state.dart';
import 'package:appointments_projects_app/Team/Data/team_invitation_service.dart';
import 'package:appointments_projects_app/models/dto_create_team_request.dart';
import 'package:appointments_projects_app/models/dto_student_project.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TeamBloc extends Bloc<TeamEvent, TeamState> {
  TeamBloc({required String uid}) : super(const TeamState()) {
    on<LoadProjects>((event, emit) async {
      emit(state.copyWith(status: enStatus.loading, errorMessage: () => null));

      try {
        List<DtoStudentProject> projects =
            await ProjectService.getStudentProjects(uid);

        emit(state.copyWith(status: enStatus.success, projects: projects));
      } catch (e) {
        emit(
          state.copyWith(
            status: enStatus.failure,
            errorMessage: () => e.toString().replaceFirst("Exception: ", ""),
          ),
        );
      }
    });

    on<SelectProject>((event, emit) async {
      if (state.status != enStatus.success ||
          state.requestStatus == enStatus.loading ||
          state.requestActionStatus == enStatus.loading) {
        return;
      }

      emit(
        state.copyWith(
          selectedProject: () => event.project,
          teamRequest: () => null,
          requestStatus: event.project.teamId == null
              ? enStatus.loading
              : enStatus.success,
          requestActionStatus: enStatus.initial,
          requestErrorMessage: () => null,
        ),
      );

      if (event.project.teamId != null) return;

      try {
        final request = await TeamInvitationService.getRequestForStudent(
          event.project.courseId,
          uid,
        );

        emit(
          state.copyWith(
            requestStatus: enStatus.success,
            teamRequest: () => request,
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            requestStatus: enStatus.failure,
            requestErrorMessage: () =>
                e.toString().replaceFirst("Exception: ", ""),
          ),
        );
      }
    });

    on<AddTeamRequest>((event, emit) async {
      final project = state.selectedProject;

      if (project == null ||
          project.courseId != event.courseId ||
          project.teamId != null ||
          state.teamRequest != null ||
          state.requestStatus != enStatus.success ||
          state.requestActionStatus == enStatus.loading) {
        return;
      }

      final message = event.message.trim();

      if (message.isEmpty || message.length > 500) {
        emit(
          state.copyWith(
            requestActionStatus: enStatus.failure,
            requestErrorMessage: () =>
                "The message must be between 1 and 500 characters",
          ),
        );
        return;
      }

      emit(
        state.copyWith(
          requestActionStatus: enStatus.loading,
          requestErrorMessage: () => null,
        ),
      );

      try {
        final request = await TeamInvitationService.addRequest(
          DtoCreateTeamRequest(message: message),
          event.courseId,
          uid,
        );

        emit(
          state.copyWith(
            requestActionStatus: enStatus.success,
            teamRequest: () => request,
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            requestActionStatus: enStatus.failure,
            requestErrorMessage: () =>
                e.toString().replaceFirst("Exception: ", ""),
          ),
        );
      }
    });

    on<DeleteTeamRequest>((event, emit) async {
      if (state.teamRequest?.id != event.id ||
          state.requestActionStatus == enStatus.loading) {
        return;
      }

      emit(
        state.copyWith(
          requestActionStatus: enStatus.loading,
          requestErrorMessage: () => null,
        ),
      );

      try {
        await TeamInvitationService.deleteRequest(event.id, uid);

        emit(
          state.copyWith(
            requestActionStatus: enStatus.success,
            teamRequest: () => null,
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            requestActionStatus: enStatus.failure,
            requestErrorMessage: () =>
                e.toString().replaceFirst("Exception: ", ""),
          ),
        );
      }
    });
  }
}
