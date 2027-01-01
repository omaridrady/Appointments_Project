import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/dto_office_hour.dart';

class OfficeHoursState {
  final List<DtoOfficeHour> officeHours;
  // LoadOfficeHours
  final enStatus status;
  // AddOfficeHour
  final enStatus addStatus;
  // EditOfficeHour
  final enStatus editStatus;
  // DeleteOfficeHour
  final enStatus deleteStatus;
  final String? errorMessage;

  const OfficeHoursState({
    this.officeHours = const [],
    this.status = enStatus.initial,
    this.addStatus = enStatus.initial,
    this.editStatus = enStatus.initial,
    this.deleteStatus = enStatus.initial,
    this.errorMessage,
  });

  /// While a request is running, the buttons are disabled.
  bool get isBusy =>
      [status, addStatus, editStatus, deleteStatus].contains(enStatus.loading);

  OfficeHoursState copyWith({
    List<DtoOfficeHour>? officeHours,
    enStatus? status,
    enStatus? addStatus,
    enStatus? editStatus,
    enStatus? deleteStatus,
    String? Function()? errorMessage,
  }) {
    return OfficeHoursState(
      officeHours: officeHours ?? this.officeHours,
      status: status ?? this.status,
      addStatus: addStatus ?? this.addStatus,
      editStatus: editStatus ?? this.editStatus,
      deleteStatus: deleteStatus ?? this.deleteStatus,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }
}
