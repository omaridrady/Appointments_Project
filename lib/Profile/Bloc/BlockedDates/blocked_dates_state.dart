import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/dto_blocked_date.dart';

class BlockedDatesState {
  final String uId;
  final enStatus status;
  final List<DtoBlockedDate> blockedDates;
  final String? errorMessage;

  const BlockedDatesState({
    required this.uId,
    this.status = enStatus.initial,
    this.blockedDates = const [],
    this.errorMessage,
  });

  BlockedDatesState copyWith({
    enStatus? status,
    List<DtoBlockedDate>? blockedDates,
    String? Function()? errorMessage,
  }) {
    return BlockedDatesState(
      uId: uId,
      status: status ?? this.status,
      blockedDates: blockedDates ?? this.blockedDates,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }
}
