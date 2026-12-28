abstract class MemberSearchEvent {}

class LoadMemberRequests extends MemberSearchEvent {}

class SearchMembers extends MemberSearchEvent {
  final String name;

  SearchMembers({required this.name});
}
