import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Project/Data/project_service.dart';
import 'package:appointments_projects_app/Team/Bloc/team_event.dart';
import 'package:appointments_projects_app/Team/Bloc/team_state.dart';
import 'package:appointments_projects_app/models/dto_student_project.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TeamBloc extends Bloc<TeamEvent, TeamState> {
  TeamBloc({required String uid}) : super(const TeamState()) {
    on<LoadProjects>((event, emit) async {
      emit(state.copyWith(status: enStatus.loading, errorMessage: () => null));

      try {
        List<DtoStudentProject> projects =
            await ProjectService.getStudentProjects(uid);

        emit(state.copyWith(status: enStatus.success, projects: projects));
      } catch (e) {
        emit(
          state.copyWith(
            status: enStatus.failure,
            errorMessage: () => e.toString().replaceFirst("Exception: ", ""),
          ),
        );
      }
    });
  }
}
