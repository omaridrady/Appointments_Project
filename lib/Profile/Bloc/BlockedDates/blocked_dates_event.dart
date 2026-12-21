abstract class BlockedDatesEvent {}

class LoadBlockedDates extends BlockedDatesEvent {}

class AddBlockedDate extends BlockedDatesEvent {
  final DateTime date;
  AddBlockedDate({required this.date});
}

class DeleteBlockedDate extends BlockedDatesEvent {
  final int id;
  DeleteBlockedDate({required this.id});
}
