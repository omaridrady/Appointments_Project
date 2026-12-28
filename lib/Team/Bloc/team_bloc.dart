import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Project/Data/project_service.dart';
import 'package:appointments_projects_app/Team/Bloc/team_event.dart';
import 'package:appointments_projects_app/Team/Bloc/team_state.dart';
import 'package:appointments_projects_app/Team/Data/team_invitation_service.dart';
import 'package:appointments_projects_app/Team/Data/team_service.dart';
import 'package:appointments_projects_app/models/dto_create_team.dart';
import 'package:appointments_projects_app/models/dto_create_team_request.dart';
import 'package:appointments_projects_app/models/dto_student_project.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TeamBloc extends Bloc<TeamEvent, TeamState> {
  TeamBloc({required String uid}) : super(const TeamState()) {
    on<LoadProjects>((event, emit) async {
      if (state.status == enStatus.loading || state.isBusy) {
        return;
      }

      emit(const TeamState(status: enStatus.loading));

      try {
        List<DtoStudentProject> projects =
            await ProjectService.getStudentProjects(uid);

        emit(state.copyWith(status: enStatus.success, projects: projects));

        final selectedId = event.selectProjectId;

        if (selectedId != null) {
          final matchingProjects = projects.where(
            (project) => project.projectId == selectedId,
          );

          if (matchingProjects.isNotEmpty) {
            add(SelectProject(project: matchingProjects.first));
          }
        }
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
      if (state.status != enStatus.success || state.isBusy) {
        return;
      }

      final matchingProjects = state.projects.where(
        (project) => project.projectId == event.project.projectId,
      );

      if (matchingProjects.isEmpty) return;

      final project = matchingProjects.first;
      final hasTeam = project.teamId != null;

      emit(
        state.copyWith(
          selectedProject: () => project,
          teamRequest: () => null,
          team: () => null,
          requestStatus: hasTeam ? enStatus.success : enStatus.loading,
          teamStatus: hasTeam ? enStatus.loading : enStatus.initial,
          requestActionStatus: enStatus.initial,
          teamActionStatus: enStatus.initial,
          requestErrorMessage: () => null,
          teamErrorMessage: () => null,
        ),
      );

      if (hasTeam) {
        try {
          final team = await TeamService.getTeam(project.teamId!);

          emit(state.copyWith(teamStatus: enStatus.success, team: () => team));
        } catch (e) {
          emit(
            state.copyWith(
              teamStatus: enStatus.failure,
              teamErrorMessage: () =>
                  e.toString().replaceFirst("Exception: ", ""),
            ),
          );
        }

        return;
      }

      try {
        final request = await TeamInvitationService.getRequestForStudent(
          project.courseId,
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
          state.isBusy) {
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
      if (state.teamRequest?.id != event.id || state.isBusy) {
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

    on<AddTeam>((event, emit) async {
      final project = state.selectedProject;

      if (state.status != enStatus.success ||
          project == null ||
          project.projectId != event.projectId ||
          project.teamId != null ||
          state.isBusy) {
        return;
      }

      final name = event.name.trim();

      if (name.isEmpty || name.length > 100) {
        emit(
          state.copyWith(
            teamActionStatus: enStatus.failure,
            teamErrorMessage: () =>
                "The team name must be between 1 and 100 characters",
          ),
        );
        return;
      }

      emit(
        state.copyWith(
          teamActionStatus: enStatus.loading,
          teamErrorMessage: () => null,
        ),
      );

      try {
        final team = await TeamService.addTeam(
          DtoCreateTeam(name: name),
          event.projectId,
          uid,
        );

        final updatedProject = DtoStudentProject(
          projectId: project.projectId,
          courseId: project.courseId,
          courseName: project.courseName,
          profName: project.profName,
          minStudentNumber: project.minStudentNumber,
          maxStudentNumber: project.maxStudentNumber,
          teamId: team.id,
          profId: project.profId,
        );

        final updatedProjects = state.projects.map((item) {
          return item.projectId == updatedProject.projectId
              ? updatedProject
              : item;
        }).toList();

        emit(
          state.copyWith(
            projects: updatedProjects,
            selectedProject: () => updatedProject,
            team: () => team,
            teamRequest: () => null,
            requestStatus: enStatus.success,
            requestActionStatus: enStatus.initial,
            requestErrorMessage: () => null,
            teamStatus: enStatus.success,
            teamActionStatus: enStatus.success,
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            teamActionStatus: enStatus.failure,
            teamErrorMessage: () =>
                e.toString().replaceFirst("Exception: ", ""),
          ),
        );
      }
    });

    on<LeaveTeam>((event, emit) async {
      final team = state.team;
      final project = state.selectedProject;

      if (state.status != enStatus.success ||
          state.isBusy ||
          team == null ||
          project == null ||
          team.id != event.teamId ||
          !team.members.any((member) => member.studentId == uid)) {
        return;
      }

      if (team.leaderId == uid && team.members.length > 1) {
        emit(
          state.copyWith(
            teamActionStatus: enStatus.failure,
            teamErrorMessage: () =>
                "Transfer leadership before leaving the team",
          ),
        );
        return;
      }

      await _runTeamAction(
        emit,
        projectId: project.projectId,
        action: () => TeamService.leaveTeam(team.id, uid),
        successMessage: "You left the team",
      );
    });

    on<RemoveTeamMember>((event, emit) async {
      final team = state.team;
      final project = state.selectedProject;

      if (state.status != enStatus.success ||
          state.isBusy ||
          team == null ||
          project == null ||
          team.id != event.teamId ||
          team.leaderId != uid ||
          event.studentId == uid ||
          !team.members.any((member) => member.studentId == event.studentId)) {
        return;
      }

      await _runTeamAction(
        emit,
        projectId: project.projectId,
        action: () => TeamService.removeMember(team.id, uid, event.studentId),
        successMessage: "Member removed",
      );
    });

    on<ChangeTeamLeader>((event, emit) async {
      final team = state.team;
      final project = state.selectedProject;

      if (state.status != enStatus.success ||
          state.isBusy ||
          team == null ||
          project == null ||
          team.id != event.teamId ||
          team.leaderId != uid ||
          event.newLeaderId == uid ||
          !team.members.any(
            (member) => member.studentId == event.newLeaderId,
          )) {
        return;
      }

      await _runTeamAction(
        emit,
        projectId: project.projectId,
        action: () => TeamService.changeLeader(team.id, uid, event.newLeaderId),
        successMessage: "Team leader changed",
      );
    });
  }

  Future<void> _runTeamAction(
    Emitter<TeamState> emit, {
    required int projectId,
    required Future<void> Function() action,
    required String successMessage,
  }) async {
    emit(
      state.copyWith(
        teamActionStatus: enStatus.loading,
        teamErrorMessage: () => null,
        teamActionMessage: () => null,
      ),
    );

    try {
      await action();

      if (emit.isDone) return;

      emit(
        state.copyWith(
          teamActionStatus: enStatus.success,
          teamActionMessage: () => successMessage,
        ),
      );

      add(LoadProjects(selectProjectId: projectId));
    } catch (e) {
      if (emit.isDone) return;

      emit(
        state.copyWith(
          teamActionStatus: enStatus.failure,
          teamErrorMessage: () => e.toString().replaceFirst("Exception: ", ""),
        ),
      );
    }
  }
}
