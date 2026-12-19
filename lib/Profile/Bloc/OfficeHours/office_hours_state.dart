import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/dto_office_hour.dart';

class OfficeHoursState {
  final String uId;
  final enStatus status;
  final List<DtoOfficeHour> officeHours;
  final String? errorMessage;

  const OfficeHoursState({
    required this.uId,
    this.status = enStatus.initial,
    this.officeHours = const [],
    this.errorMessage,
  });

  OfficeHoursState copyWith({
    enStatus? status,
    List<DtoOfficeHour>? officeHours,
    String? Function()? errorMessage,
  }) {
    return OfficeHoursState(
      uId: uId,
      status: status ?? this.status,
      officeHours: officeHours ?? this.officeHours,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }
}
