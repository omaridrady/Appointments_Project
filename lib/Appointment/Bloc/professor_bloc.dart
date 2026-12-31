import 'package:appointments_projects_app/Helpers/api_error.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/professor_event.dart';
import 'package:appointments_projects_app/Appointment/Bloc/professor_state.dart';
import 'package:appointments_projects_app/Appointment/Data/professor_service.dart';
import 'package:appointments_projects_app/models/dto_prof.dart';

class ProfessorBloc extends Bloc<ProfessorEvent, ProfessorState> {
  ProfessorBloc() : super(const ProfessorState()) {
    on<GetProfessorByName>((event, emit) async {
      emit(state.copyWith(status: enStatus.loading));
      try {
        List<DtoProf> profs = await ProfessorService.getProfessorByName(
          event.name,
        );
        emit(state.copyWith(status: enStatus.success, professors: profs));
      } catch (e) {
        emit(
          state.copyWith(
            status: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });
  }
}
