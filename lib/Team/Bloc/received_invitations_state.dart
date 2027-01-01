import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/dto_team.dart';
import 'package:appointments_projects_app/models/dto_team_invitation.dart';

class ReceivedInvitationsState {
  final List<DtoTeamInvitation> invitations;
  // the team the student just joined
  final DtoTeam? acceptedTeam;
  // the invitation being accepted or declined
  final int? processingId;
  // LoadInvitations
  final enStatus status;
  // AcceptInvitation
  final enStatus acceptStatus;
  // DeclineInvitation
  final enStatus declineStatus;
  final String? errorMessage;

  const ReceivedInvitationsState({
    this.invitations = const [],
    this.acceptedTeam,
    this.processingId,
    this.status = enStatus.initial,
    this.acceptStatus = enStatus.initial,
    this.declineStatus = enStatus.initial,
    this.errorMessage,
  });

  ReceivedInvitationsState copyWith({
    List<DtoTeamInvitation>? invitations,
    DtoTeam? Function()? acceptedTeam,
    int? Function()? processingId,
    enStatus? status,
    enStatus? acceptStatus,
    enStatus? declineStatus,
    String? Function()? errorMessage,
  }) {
    return ReceivedInvitationsState(
      invitations: invitations ?? this.invitations,
      acceptedTeam: acceptedTeam != null ? acceptedTeam() : this.acceptedTeam,
      processingId: processingId != null ? processingId() : this.processingId,
      status: status ?? this.status,
      acceptStatus: acceptStatus ?? this.acceptStatus,
      declineStatus: declineStatus ?? this.declineStatus,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }
}
