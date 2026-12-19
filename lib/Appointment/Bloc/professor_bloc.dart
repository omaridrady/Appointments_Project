import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appointments_projects_app/Appointment/Bloc/professor_event.dart';
import 'package:appointments_projects_app/Appointment/Bloc/professor_state.dart';
import 'package:appointments_projects_app/Appointment/Data/professor_service.dart';
import 'package:appointments_projects_app/models/dto_prof.dart';

class ProfessorBloc extends Bloc<ProfessorEvent, ProfessorState> {
  ProfessorBloc({Future<List<DtoProf>> Function()? fetchProfessors})
    : super(const ProfessorState()) {
    final load = fetchProfessors ?? ProfessorService.getProfessors;

    on<LoadProfessors>((event, emit) async {
      emit(
        state.copyWith(
          isLoading: true,
          isSuccess: false,
          errorMessage: () => null,
        ),
      );

      try {
        final professors = await load();

        emit(
          state.copyWith(
            professors: professors,
            isLoading: false,
            isSuccess: true,
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(
            isLoading: false,
            isSuccess: false,
            errorMessage: () => "Failed to load professors",
          ),
        );
      }
    });
  }
}
