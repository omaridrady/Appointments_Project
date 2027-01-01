import 'package:appointments_projects_app/Helpers/api_error.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Project/Data/project_service.dart';
import 'package:appointments_projects_app/Team/Bloc/team_event.dart';
import 'package:appointments_projects_app/Team/Bloc/team_state.dart';
import 'package:appointments_projects_app/Team/Data/team_invitation_service.dart';
import 'package:appointments_projects_app/Team/Data/team_service.dart';
import 'package:appointments_projects_app/models/dto_create_team.dart';
import 'package:appointments_projects_app/models/dto_create_team_request.dart';
import 'package:appointments_projects_app/models/dto_team.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TeamBloc extends Bloc<TeamEvent, TeamState> {
  TeamBloc({required String uid}) : super(const TeamState()) {
    on<LoadProjects>((event, emit) async {
      emit(state.copyWith(projectsStatus: enStatus.loading));
      try {
        final projects = await ProjectService.getStudentProjects(uid);
        emit(
          state.copyWith(projectsStatus: enStatus.success, projects: projects),
        );

        // After joining a team, open its project.
        for (final project in projects) {
          if (project.projectId == event.selectProjectId) {
            add(SelectProject(project: project));
          }
        }
      } catch (e) {
        emit(
          state.copyWith(
            projectsStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });

    on<SelectProject>((event, emit) async {
      emit(
        state.copyWith(
          selectStatus: enStatus.loading,
          selectedProject: () => event.project,
          team: () => null,
          teamRequest: () => null,
        ),
      );
      try {
        // A student with a team sees the team, without a team sees the request.
        final teamId = event.project.teamId;
        final team = teamId == null ? null : await TeamService.getTeam(teamId);
        final request = teamId == null
            ? await TeamInvitationService.getRequestForStudent(
                event.project.courseId,
                uid,
              )
            : null;
        emit(
          state.copyWith(
            selectStatus: enStatus.success,
            team: () => team,
            teamRequest: () => request,
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            selectStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });

    on<AddTeamRequest>((event, emit) async {
      emit(state.copyWith(addRequestStatus: enStatus.loading));
      try {
        final request = await TeamInvitationService.addRequest(
          DtoCreateTeamRequest(message: event.message),
          event.courseId,
          uid,
        );
        emit(
          state.copyWith(
            addRequestStatus: enStatus.success,
            teamRequest: () => request,
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            addRequestStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });

    on<DeleteTeamRequest>((event, emit) async {
      emit(state.copyWith(deleteRequestStatus: enStatus.loading));
      try {
        await TeamInvitationService.deleteRequest(event.id, uid);
        emit(
          state.copyWith(
            deleteRequestStatus: enStatus.success,
            teamRequest: () => null,
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            deleteRequestStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });

    on<AddTeam>((event, emit) async {
      emit(state.copyWith(addTeamStatus: enStatus.loading));
      try {
        final team = await TeamService.addTeam(
          DtoCreateTeam(name: event.name),
          event.projectId,
          uid,
        );
        emit(_withTeam(team).copyWith(addTeamStatus: enStatus.success));
      } catch (e) {
        emit(
          state.copyWith(
            addTeamStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });

    on<LeaveTeam>((event, emit) async {
      emit(state.copyWith(leaveTeamStatus: enStatus.loading));
      try {
        await TeamService.leaveTeam(event.teamId, uid);
        emit(_withTeam(null).copyWith(leaveTeamStatus: enStatus.success));
      } catch (e) {
        emit(
          state.copyWith(
            leaveTeamStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });

    on<RemoveTeamMember>((event, emit) async {
      emit(state.copyWith(removeMemberStatus: enStatus.loading));
      try {
        await TeamService.removeMember(event.teamId, uid, event.studentId);
        final members = state.team!.members
            .where((m) => m.studentId != event.studentId)
            .toList();
        emit(
          state.copyWith(
            removeMemberStatus: enStatus.success,
            team: () => state.team!.copyWith(members: members),
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            removeMemberStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });

    on<ChangeTeamLeader>((event, emit) async {
      emit(state.copyWith(changeLeaderStatus: enStatus.loading));
      try {
        await TeamService.changeLeader(event.teamId, uid, event.newLeaderId);
        emit(
          state.copyWith(
            changeLeaderStatus: enStatus.success,
            team: () => state.team!.copyWith(leaderId: event.newLeaderId),
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            changeLeaderStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });
  }

  /// The state after the student created a team, or left it (null).
  /// The API also deletes the student's request, so it is removed here.
  TeamState _withTeam(DtoTeam? team) {
    final project = state.selectedProject!.withTeam(team?.id);

    return state.copyWith(
      selectedProject: () => project,
      projects: state.projects
          .map((p) => p.projectId == project.projectId ? project : p)
          .toList(),
      team: () => team,
      teamRequest: () => null,
    );
  }
}
