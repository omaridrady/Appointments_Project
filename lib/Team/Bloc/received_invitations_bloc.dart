import 'package:appointments_projects_app/Helpers/api_error.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Team/Bloc/received_invitations_event.dart';
import 'package:appointments_projects_app/Team/Bloc/received_invitations_state.dart';
import 'package:appointments_projects_app/Team/Data/team_invitation_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ReceivedInvitationsBloc
    extends Bloc<ReceivedInvitationsEvent, ReceivedInvitationsState> {
  ReceivedInvitationsBloc({required String uid})
    : super(const ReceivedInvitationsState()) {
    on<LoadInvitations>((event, emit) async {
      emit(state.copyWith(status: enStatus.loading));
      try {
        final invitations =
            await TeamInvitationService.getInvitationsForStudent(uid);
        emit(
          state.copyWith(status: enStatus.success, invitations: invitations),
        );
      } catch (e) {
        emit(
          state.copyWith(
            status: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });

    on<AcceptInvitation>((event, emit) async {
      emit(
        state.copyWith(
          acceptStatus: enStatus.loading,
          processingId: () => event.id,
        ),
      );
      try {
        final accepted = state.invitations.firstWhere((i) => i.id == event.id);
        final team = await TeamInvitationService.acceptInvitation(
          event.id,
          uid,
        );
        // The API declines the other invitations of the same course.
        final list = state.invitations
            .where((i) => i.courseId != accepted.courseId)
            .toList();
        emit(
          state.copyWith(
            acceptStatus: enStatus.success,
            processingId: () => null,
            acceptedTeam: () => team,
            invitations: list,
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            acceptStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
            processingId: () => null,
          ),
        );
      }
    });

    on<DeclineInvitation>((event, emit) async {
      emit(
        state.copyWith(
          declineStatus: enStatus.loading,
          processingId: () => event.id,
        ),
      );
      try {
        await TeamInvitationService.declineInvitation(event.id, uid);
        final list = state.invitations.where((i) => i.id != event.id).toList();
        emit(
          state.copyWith(
            declineStatus: enStatus.success,
            processingId: () => null,
            invitations: list,
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            declineStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
            processingId: () => null,
          ),
        );
      }
    });
  }
}
