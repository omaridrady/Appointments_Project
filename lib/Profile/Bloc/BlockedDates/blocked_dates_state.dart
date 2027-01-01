import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/dto_blocked_date.dart';

class BlockedDatesState {
  final List<DtoBlockedDate> blockedDates;
  // LoadBlockedDates
  final enStatus status;
  // AddBlockedDate
  final enStatus addStatus;
  // DeleteBlockedDate
  final enStatus deleteStatus;
  final String? errorMessage;

  const BlockedDatesState({
    this.blockedDates = const [],
    this.status = enStatus.initial,
    this.addStatus = enStatus.initial,
    this.deleteStatus = enStatus.initial,
    this.errorMessage,
  });

  /// While a request is running, the buttons are disabled.
  bool get isBusy =>
      [status, addStatus, deleteStatus].contains(enStatus.loading);

  BlockedDatesState copyWith({
    List<DtoBlockedDate>? blockedDates,
    enStatus? status,
    enStatus? addStatus,
    enStatus? deleteStatus,
    String? Function()? errorMessage,
  }) {
    return BlockedDatesState(
      blockedDates: blockedDates ?? this.blockedDates,
      status: status ?? this.status,
      addStatus: addStatus ?? this.addStatus,
      deleteStatus: deleteStatus ?? this.deleteStatus,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }
}
