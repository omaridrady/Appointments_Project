abstract class MemberSearchEvent {}

class LoadMemberRequests extends MemberSearchEvent {}

class SearchMembers extends MemberSearchEvent {
  final String name;

  SearchMembers({required this.name});
}

class SendInvitationToStudent extends MemberSearchEvent {
  final String studentId;

  SendInvitationToStudent({required this.studentId});
}
