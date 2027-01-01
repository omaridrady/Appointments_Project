import 'package:appointments_projects_app/Helpers/api_error.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Team/Bloc/member_search_event.dart';
import 'package:appointments_projects_app/Team/Bloc/member_search_state.dart';
import 'package:appointments_projects_app/Team/Data/team_invitation_service.dart';
import 'package:appointments_projects_app/models/dto_team.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MemberSearchBloc extends Bloc<MemberSearchEvent, MemberSearchState> {
  String _lastSearch = "";

  MemberSearchBloc({
    required String uid,
    required int courseId,
    required String profId,
    required DtoTeam team,
  }) : super(const MemberSearchState()) {
    bool isMember(String id) => team.members.any((m) => m.studentId == id);

    on<LoadMemberRequests>((event, emit) async {
      emit(state.copyWith(requestsStatus: enStatus.loading));
      try {
        final requests = await TeamInvitationService.getRequestsForCourse(
          courseId,
          profId,
        );
        emit(
          state.copyWith(
            requestsStatus: enStatus.success,
            requests: requests.where((r) => !isMember(r.student.id)).toList(),
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            requestsStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });

    on<SearchMembers>((event, emit) async {
      _lastSearch = event.name;
      emit(state.copyWith(searchStatus: enStatus.loading));
      try {
        final students = await TeamInvitationService.searchStudents(
          courseId,
          profId,
          event.name,
        );
        // The user typed something else while this search was running.
        if (event.name != _lastSearch) return;
        emit(
          state.copyWith(
            searchStatus: enStatus.success,
            students: students.where((s) => !isMember(s.id)).toList(),
          ),
        );
      } catch (e) {
        if (event.name != _lastSearch) return;
        emit(
          state.copyWith(
            searchStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });

    on<InviteStudent>((event, emit) async {
      emit(
        state.copyWith(
          inviteStatus: enStatus.loading,
          invitingId: () => event.studentId,
        ),
      );
      try {
        await TeamInvitationService.sendInvitation(
          team.id,
          uid,
          event.studentId,
        );
        emit(
          state.copyWith(
            inviteStatus: enStatus.success,
            invitingId: () => null,
            invitedIds: {...state.invitedIds, event.studentId},
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            inviteStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
            invitingId: () => null,
          ),
        );
      }
    });
  }
}
