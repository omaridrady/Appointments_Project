import 'package:appointments_projects_app/models/dto_office_hour.dart';

class ProfileState {
  final String uId;
  bool isOfficeHourLoading;
  bool isOfficeHourSuccess;
  bool isAddLoading;
  bool isAddSuccess;
  List<DtoOfficeHour> officeHours;
  String? errorMessage;
  ProfileState({
    required this.uId,
    this.isOfficeHourLoading = false,
    this.isOfficeHourSuccess = false,
    this.officeHours = const [],
    this.errorMessage ,
    this.isAddLoading = false,
    this.isAddSuccess = false,
  });

  ProfileState copyWith({
    String? uId,
    bool? isOfficeHourLoading,
    bool? isOfficeHourSuccess,
    List<DtoOfficeHour>? officeHours,
    String? Function()? errorMessage,
    bool? isAddLoading,
    bool? isAddSuccess,
  }) {
    return ProfileState(
      uId: uId ?? this.uId,
      isOfficeHourLoading: isOfficeHourLoading ?? this.isOfficeHourLoading,
      isOfficeHourSuccess: isOfficeHourSuccess ?? this.isOfficeHourSuccess,
      officeHours: officeHours ?? this.officeHours,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      isAddLoading: isAddLoading ?? this.isAddLoading,
      isAddSuccess: isAddSuccess ?? this.isAddSuccess,
    );
  }
}
