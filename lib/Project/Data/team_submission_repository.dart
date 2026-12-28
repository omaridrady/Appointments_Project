import 'dart:typed_data';

import 'package:appointments_projects_app/models/dto_team_milestone.dart';
import 'package:appointments_projects_app/models/dto_submission.dart';
import 'package:appointments_projects_app/models/dto_create_submission.dart';

abstract class TeamSubmissionRepository {
  Future<List<DtoTeamMilestone>> getTeamMilestones({
    required int teamId,
    required String userId,
  });

  Future<DtoSubmission> submit({
    required int teamId,
    required int milestoneId,
    required String studentId,
    required DtoCreateSubmission submission,
  });

  Future<DtoSubmission> comment({
    required int submissionId,
    required String profId,
    required String comment,
  });

  Future<Uint8List> downloadFile({required int fileId, required String userId});
}
