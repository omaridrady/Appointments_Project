import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/dto_team.dart';
import 'package:appointments_projects_app/models/dto_team_invitation.dart';

class ReceivedInvitationsState {
  final List<DtoTeamInvitation> invitations;
  final DtoTeam? acceptedTeam;
  final int? processingInvitationId;

  final enStatus status;
  final enStatus actionStatus;

  final String? errorMessage;
  final String? actionErrorMessage;

  const ReceivedInvitationsState({
    this.invitations = const [],
    this.acceptedTeam,
    this.processingInvitationId,
    this.status = enStatus.initial,
    this.actionStatus = enStatus.initial,
    this.errorMessage,
    this.actionErrorMessage,
  });

  ReceivedInvitationsState copyWith({
    List<DtoTeamInvitation>? invitations,
    DtoTeam? Function()? acceptedTeam,
    int? Function()? processingInvitationId,
    enStatus? status,
    enStatus? actionStatus,
    String? Function()? errorMessage,
    String? Function()? actionErrorMessage,
  }) {
    return ReceivedInvitationsState(
      invitations: invitations ?? this.invitations,

      acceptedTeam: acceptedTeam != null ? acceptedTeam() : this.acceptedTeam,

      processingInvitationId: processingInvitationId != null
          ? processingInvitationId()
          : this.processingInvitationId,

      status: status ?? this.status,
      actionStatus: actionStatus ?? this.actionStatus,

      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,

      actionErrorMessage: actionErrorMessage != null
          ? actionErrorMessage()
          : this.actionErrorMessage,
    );
  }
}
