import 'package:appointments_projects_app/models/dto_prof.dart';

class ProfessorState {
  final List<DtoProf> professors;
  final bool isLoading;
  final bool isSuccess;
  final String? errorMessage;

  const ProfessorState({
    this.professors = const [],
    this.isLoading = false,
    this.isSuccess = false,
    this.errorMessage,
  });

  ProfessorState copyWith({
    List<DtoProf>? professors,
    bool? isLoading,
    bool? isSuccess,
    String? Function()? errorMessage,
  }) {
    return ProfessorState(
      professors: professors ?? this.professors,
      isLoading: isLoading ?? this.isLoading,
      isSuccess: isSuccess ?? this.isSuccess,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }
}
