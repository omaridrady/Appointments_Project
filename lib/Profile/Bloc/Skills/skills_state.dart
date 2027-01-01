import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/dto_skill.dart';

class SkillsState {
  // the student's skills
  final List<DtoSkill> skills;
  final List<DtoSkill> searchResults;
  // LoadSkills
  final enStatus status;
  // SearchSkills
  final enStatus searchStatus;
  // AddSkill
  final enStatus addStatus;
  // RemoveSkill
  final enStatus removeStatus;
  final String? errorMessage;

  const SkillsState({
    this.skills = const [],
    this.searchResults = const [],
    this.status = enStatus.initial,
    this.searchStatus = enStatus.initial,
    this.addStatus = enStatus.initial,
    this.removeStatus = enStatus.initial,
    this.errorMessage,
  });

  /// While a request is running, the buttons are disabled.
  bool get isBusy =>
      [status, addStatus, removeStatus].contains(enStatus.loading);

  SkillsState copyWith({
    List<DtoSkill>? skills,
    List<DtoSkill>? searchResults,
    enStatus? status,
    enStatus? searchStatus,
    enStatus? addStatus,
    enStatus? removeStatus,
    String? Function()? errorMessage,
  }) {
    return SkillsState(
      skills: skills ?? this.skills,
      searchResults: searchResults ?? this.searchResults,
      status: status ?? this.status,
      searchStatus: searchStatus ?? this.searchStatus,
      addStatus: addStatus ?? this.addStatus,
      removeStatus: removeStatus ?? this.removeStatus,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }
}
