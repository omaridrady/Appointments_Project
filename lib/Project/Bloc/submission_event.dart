import 'package:appointments_projects_app/models/dto_create_submission.dart';
import 'package:appointments_projects_app/models/dto_related_file.dart';

abstract class SubmissionEvent {}

class LoadTeamMilestones extends SubmissionEvent {
  final int teamId;
  LoadTeamMilestones({required this.teamId});
}

// For the team leader
class AddSubmission extends SubmissionEvent {
  final int milestoneId;
  final DtoCreateSubmission submission;
  AddSubmission({required this.milestoneId, required this.submission});
}

// For the professor
class AddComment extends SubmissionEvent {
  final int submissionId;
  final String comment;
  AddComment({required this.submissionId, required this.comment});
}

class DownloadFile extends SubmissionEvent {
  final DtoRelatedFile file;
  DownloadFile({required this.file});
}
