abstract class MemberSearchEvent {}

class LoadMemberRequests extends MemberSearchEvent {}

class SearchMembers extends MemberSearchEvent {
  final String name;
  SearchMembers({required this.name});
}

class InviteStudent extends MemberSearchEvent {
  final String studentId;
  InviteStudent({required this.studentId});
}
