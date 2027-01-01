abstract class ReceivedInvitationsEvent {}

class LoadInvitations extends ReceivedInvitationsEvent {}

class AcceptInvitation extends ReceivedInvitationsEvent {
  final int id;
  AcceptInvitation({required this.id});
}

class DeclineInvitation extends ReceivedInvitationsEvent {
  final int id;
  DeclineInvitation({required this.id});
}
