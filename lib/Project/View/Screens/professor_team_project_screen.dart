import 'package:appointments_projects_app/Project/Data/team_submission_repository.dart';
import 'package:flutter/material.dart';

import 'package:appointments_projects_app/models/dto_prof_team.dart';
import 'package:appointments_projects_app/models/dto_project.dart';
import 'package:appointments_projects_app/Project/View/Widgets/team_project_overview.dart';

class ProfessorTeamProjectScreen extends StatelessWidget {
  final DtoProfTeam team;
  final DtoProject project;
  final String? userId;
  final TeamSubmissionRepository? submissionRepository;

  const ProfessorTeamProjectScreen({
    super.key,
    required this.team,
    required this.project,
    this.userId,
    this.submissionRepository,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Team project")),

      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
          children: [
            TeamProjectOverview(
              heading: "Team",
              teamName: team.name,
              memberCount: team.members.length,
              project: project,
              teamId: team.id,
              userId: userId,
              isProfessor: true,
              submissionRepository: submissionRepository,
            ),
          ],
        ),
      ),
    );
  }
}
