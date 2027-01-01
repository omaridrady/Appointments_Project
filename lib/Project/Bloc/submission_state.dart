import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/models/dto_team_milestone.dart';

class SubmissionState {
  // the team whose milestones are shown
  final int? teamId;
  final List<DtoTeamMilestone> milestones;
  // LoadTeamMilestones
  final enStatus status;
  // AddSubmission
  final enStatus submitStatus;
  // AddComment
  final enStatus commentStatus;
  // DownloadFile
  final enStatus downloadStatus;
  final String? errorMessage;

  const SubmissionState({
    this.teamId,
    this.milestones = const [],
    this.status = enStatus.initial,
    this.submitStatus = enStatus.initial,
    this.commentStatus = enStatus.initial,
    this.downloadStatus = enStatus.initial,
    this.errorMessage,
  });

  /// While a request is running, the buttons are disabled.
  bool get isBusy => [
    status,
    submitStatus,
    commentStatus,
    downloadStatus,
  ].contains(enStatus.loading);

  SubmissionState copyWith({
    int? Function()? teamId,
    List<DtoTeamMilestone>? milestones,
    enStatus? status,
    enStatus? submitStatus,
    enStatus? commentStatus,
    enStatus? downloadStatus,
    String? Function()? errorMessage,
  }) {
    return SubmissionState(
      teamId: teamId != null ? teamId() : this.teamId,
      milestones: milestones ?? this.milestones,
      status: status ?? this.status,
      submitStatus: submitStatus ?? this.submitStatus,
      commentStatus: commentStatus ?? this.commentStatus,
      downloadStatus: downloadStatus ?? this.downloadStatus,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }
}
