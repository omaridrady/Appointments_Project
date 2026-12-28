import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Team/Bloc/member_search_event.dart';
import 'package:appointments_projects_app/Team/Bloc/member_search_state.dart';
import 'package:appointments_projects_app/Team/Data/team_invitation_service.dart';

class MemberSearchBloc extends Bloc<MemberSearchEvent, MemberSearchState> {
  int _searchId = 0;

  MemberSearchBloc({
    required int courseId,
    required String profId,
    required int teamId,
    required String leaderId,
    required Set<String> existingMemberIds,
  }) : super(const MemberSearchState()) {
    on<LoadMemberRequests>((event, emit) async {
      if (state.requestsStatus == enStatus.loading) return;

      emit(
        state.copyWith(
          requestsStatus: enStatus.loading,
          requestsErrorMessage: () => null,
        ),
      );

      try {
        final requests = await TeamInvitationService.getRequestsForCourse(
          courseId,
          profId,
        );

        emit(
          state.copyWith(
            requestsStatus: enStatus.success,
            requests: requests
                .where(
                  (request) => !existingMemberIds.contains(request.student.id),
                )
                .toList(),
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            requestsStatus: enStatus.failure,
            requestsErrorMessage: () =>
                e.toString().replaceFirst("Exception: ", ""),
          ),
        );
      }
    });

    on<SearchMembers>((event, emit) async {
      final searchId = ++_searchId;

      emit(
        state.copyWith(
          searchStatus: enStatus.loading,
          students: const [],
          searchErrorMessage: () => null,
        ),
      );

      try {
        final students = await TeamInvitationService.searchStudents(
          courseId,
          profId,
          event.name.trim(),
        );

        if (emit.isDone || searchId != _searchId) return;

        emit(
          state.copyWith(
            searchStatus: enStatus.success,
            students: students
                .where((student) => !existingMemberIds.contains(student.id))
                .toList(),
          ),
        );
      } catch (e) {
        if (emit.isDone || searchId != _searchId) return;

        emit(
          state.copyWith(
            searchStatus: enStatus.failure,
            searchErrorMessage: () =>
                e.toString().replaceFirst("Exception: ", ""),
          ),
        );
      }
    });
    on<SendInvitationToStudent>((event, emit) async {
      if (event.studentId.trim().isEmpty ||
          existingMemberIds.contains(event.studentId) ||
          state.sentStudentIds.contains(event.studentId) ||
          state.invitationStatus == enStatus.loading) {
        return;
      }

      final isCandidate =
          state.students.any((student) => student.id == event.studentId) ||
          state.requests.any(
            (request) => request.student.id == event.studentId,
          );

      if (!isCandidate) return;

      emit(
        state.copyWith(
          invitationStatus: enStatus.loading,
          invitingStudentId: () => event.studentId,
          invitationErrorMessage: () => null,
        ),
      );

      try {
        await TeamInvitationService.sendInvitation(
          teamId,
          leaderId,
          event.studentId,
        );

        if (emit.isDone) return;

        emit(
          state.copyWith(
            invitationStatus: enStatus.success,
            invitingStudentId: () => null,
            sentStudentIds: {...state.sentStudentIds, event.studentId},
          ),
        );
      } catch (e) {
        if (emit.isDone) return;

        emit(
          state.copyWith(
            invitationStatus: enStatus.failure,
            invitingStudentId: () => null,
            invitationErrorMessage: () =>
                e.toString().replaceFirst("Exception: ", ""),
          ),
        );
      }
    });
  }
}
