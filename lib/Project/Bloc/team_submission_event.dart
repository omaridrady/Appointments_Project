import 'package:appointments_projects_app/models/dto_create_submission.dart';

abstract class TeamSubmissionEvent {
  const TeamSubmissionEvent();
}

class LoadTeamMilestones extends TeamSubmissionEvent {
  const LoadTeamMilestones();
}

class SubmitTeamMilestone extends TeamSubmissionEvent {
  final int milestoneId;
  final DtoCreateSubmission submission;

  const SubmitTeamMilestone({
    required this.milestoneId,
    required this.submission,
  });
}

class SendProfessorComment extends TeamSubmissionEvent {
  final int submissionId;
  final String comment;

  const SendProfessorComment({
    required this.submissionId,
    required this.comment,
  });
}
