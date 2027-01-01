import 'package:appointments_projects_app/Helpers/api_error.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Profile/Bloc/Skills/skills_event.dart';
import 'package:appointments_projects_app/Profile/Bloc/Skills/skills_state.dart';
import 'package:appointments_projects_app/Profile/Data/skill_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SkillsBloc extends Bloc<SkillsEvent, SkillsState> {
  String _lastSearch = "";

  SkillsBloc({required String uid}) : super(const SkillsState()) {
    on<LoadSkills>((event, emit) async {
      emit(state.copyWith(status: enStatus.loading));
      try {
        final skills = await SkillService.getSkills(uid);
        emit(state.copyWith(status: enStatus.success, skills: skills));
      } catch (e) {
        emit(
          state.copyWith(
            status: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });

    on<SearchSkills>((event, emit) async {
      _lastSearch = event.name;
      emit(state.copyWith(searchStatus: enStatus.loading));
      try {
        final skills = await SkillService.searchSkills(event.name);
        // The user typed something else while this search was running.
        if (event.name != _lastSearch) return;
        emit(
          state.copyWith(searchStatus: enStatus.success, searchResults: skills),
        );
      } catch (e) {
        if (event.name != _lastSearch) return;
        emit(
          state.copyWith(
            searchStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });

    on<AddSkill>((event, emit) async {
      emit(state.copyWith(addStatus: enStatus.loading));
      try {
        final added = await SkillService.addSkill(uid, event.skill.id);
        final list = [...state.skills, added]
          ..sort((a, b) => a.name.compareTo(b.name));
        emit(state.copyWith(addStatus: enStatus.success, skills: list));
      } catch (e) {
        emit(
          state.copyWith(
            addStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });

    on<RemoveSkill>((event, emit) async {
      emit(state.copyWith(removeStatus: enStatus.loading));
      try {
        await SkillService.removeSkill(uid, event.id);
        final list = state.skills.where((s) => s.id != event.id).toList();
        emit(state.copyWith(removeStatus: enStatus.success, skills: list));
      } catch (e) {
        emit(
          state.copyWith(
            removeStatus: enStatus.failure,
            errorMessage: () => ApiError.messageFor(e),
          ),
        );
      }
    });
  }
}
