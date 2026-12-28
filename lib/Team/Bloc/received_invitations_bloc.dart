import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Team/Bloc/received_invitations_event.dart';
import 'package:appointments_projects_app/Team/Bloc/received_invitations_state.dart';
import 'package:appointments_projects_app/Team/Data/team_invitation_service.dart';

class ReceivedInvitationsBloc
    extends Bloc<ReceivedInvitationsEvent, ReceivedInvitationsState> {
  ReceivedInvitationsBloc({required String uid})
    : super(const ReceivedInvitationsState()) {
    on<LoadReceivedInvitations>((event, emit) async {
      if (state.status == enStatus.loading ||
          state.actionStatus == enStatus.loading) {
        return;
      }

      emit(
        state.copyWith(
          status: enStatus.loading,
          actionStatus: enStatus.initial,
          acceptedTeam: () => null,
          errorMessage: () => null,
          actionErrorMessage: () => null,
        ),
      );

      try {
        final invitations =
            await TeamInvitationService.getInvitationsForStudent(uid);

        if (emit.isDone) return;

        emit(
          state.copyWith(status: enStatus.success, invitations: invitations),
        );
      } catch (e) {
        if (emit.isDone) return;

        emit(
          state.copyWith(
            status: enStatus.failure,
            errorMessage: () => e.toString().replaceFirst("Exception: ", ""),
          ),
        );
      }
    });

    on<AcceptReceivedInvitation>((event, emit) async {
      if (state.status != enStatus.success ||
          state.actionStatus == enStatus.loading) {
        return;
      }

      final matchingInvitations = state.invitations.where(
        (invitation) => invitation.id == event.id,
      );

      if (matchingInvitations.isEmpty) return;

      final invitation = matchingInvitations.first;

      emit(
        state.copyWith(
          actionStatus: enStatus.loading,
          processingInvitationId: () => event.id,
          acceptedTeam: () => null,
          actionErrorMessage: () => null,
        ),
      );

      try {
        final team = await TeamInvitationService.acceptInvitation(
          event.id,
          uid,
        );

        if (emit.isDone) return;

        emit(
          state.copyWith(
            actionStatus: enStatus.success,
            processingInvitationId: () => null,
            acceptedTeam: () => team,

            invitations: state.invitations
                .where((item) => item.courseId != invitation.courseId)
                .toList(),
          ),
        );
      } catch (e) {
        if (emit.isDone) return;

        emit(
          state.copyWith(
            actionStatus: enStatus.failure,
            processingInvitationId: () => null,
            actionErrorMessage: () =>
                e.toString().replaceFirst("Exception: ", ""),
          ),
        );
      }
    });

    on<DeclineReceivedInvitation>((event, emit) async {
      if (state.status != enStatus.success ||
          state.actionStatus == enStatus.loading ||
          !state.invitations.any((invitation) => invitation.id == event.id)) {
        return;
      }

      emit(
        state.copyWith(
          actionStatus: enStatus.loading,
          processingInvitationId: () => event.id,
          acceptedTeam: () => null,
          actionErrorMessage: () => null,
        ),
      );

      try {
        await TeamInvitationService.declineInvitation(event.id, uid);

        if (emit.isDone) return;

        emit(
          state.copyWith(
            actionStatus: enStatus.success,
            processingInvitationId: () => null,
            invitations: state.invitations
                .where((invitation) => invitation.id != event.id)
                .toList(),
          ),
        );
      } catch (e) {
        if (emit.isDone) return;

        emit(
          state.copyWith(
            actionStatus: enStatus.failure,
            processingInvitationId: () => null,
            actionErrorMessage: () =>
                e.toString().replaceFirst("Exception: ", ""),
          ),
        );
      }
    });
  }
}
