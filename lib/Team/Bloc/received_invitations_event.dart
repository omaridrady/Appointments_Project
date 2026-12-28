abstract class ReceivedInvitationsEvent {}

class LoadReceivedInvitations extends ReceivedInvitationsEvent {}

class AcceptReceivedInvitation extends ReceivedInvitationsEvent {
  final int id;

  AcceptReceivedInvitation({required this.id});
}

class DeclineReceivedInvitation extends ReceivedInvitationsEvent {
  final int id;

  DeclineReceivedInvitation({required this.id});
}
