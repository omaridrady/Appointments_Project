import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/dto_prof.dart';

class ProfessorState {
  final List<DtoProf> professors;
  final enStatus status;
  final String? errorMessage;

  const ProfessorState({
    this.professors = const [],
    this.status = enStatus.initial,
    this.errorMessage,
  });

  ProfessorState copyWith({
    List<DtoProf>? professors,
    enStatus? status,
    String? Function()? errorMessage,
  }) {
    return ProfessorState(
      professors: professors ?? this.professors,
      status: status ?? this.status,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }
}
