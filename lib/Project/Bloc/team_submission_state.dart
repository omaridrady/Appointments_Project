import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/dto_team_milestone.dart';

class TeamSubmissionState {
  final enStatus status;
  final enStatus actionStatus;
  final List<DtoTeamMilestone> milestones;

  final String? errorMessage;
  final String? actionErrorMessage;
  final String? actionMessage;

  const TeamSubmissionState({
    this.status = enStatus.initial,
    this.actionStatus = enStatus.initial,
    this.milestones = const [],
    this.errorMessage,
    this.actionErrorMessage,
    this.actionMessage,
  });

  bool get isBusy =>
      status == enStatus.loading || actionStatus == enStatus.loading;

  TeamSubmissionState copyWith({
    enStatus? status,
    enStatus? actionStatus,
    List<DtoTeamMilestone>? milestones,
    String? errorMessage,
    String? actionErrorMessage,
    String? actionMessage,
  }) {
    return TeamSubmissionState(
      status: status ?? this.status,
      actionStatus: actionStatus ?? this.actionStatus,
      milestones: milestones ?? this.milestones,
      errorMessage: errorMessage,
      actionErrorMessage: actionErrorMessage,
      actionMessage: actionMessage,
    );
  }
}
