import 'package:appointments_projects_app/Project/View/Widgets/team_submission_panel.dart';
import 'package:appointments_projects_app/Project/Data/team_submission_repository.dart';
import 'package:flutter/material.dart';

import 'package:appointments_projects_app/models/dto_project.dart';
import 'package:appointments_projects_app/Project/View/Widgets/project_milestone_card.dart';

class TeamProjectOverview extends StatelessWidget {
  final String heading;
  final String teamName;
  final String? profName;
  final int memberCount;
  final DtoProject project;
  final int? teamId;
  final String? userId;
  final bool isProfessor;
  final bool compactHeader;
  final TeamSubmissionRepository? submissionRepository;

  const TeamProjectOverview({
    super.key,
    required this.heading,
    required this.teamName,
    this.profName,
    required this.memberCount,
    required this.project,
    this.teamId,
    this.userId,
    this.isProfessor = false,
    this.compactHeader = false,
    this.submissionRepository,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final professor = profName ?? project.profName;
    final repository = submissionRepository;
    final selectedTeamId = teamId;
    final viewerId = userId;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: theme.colorScheme.surfaceContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: compactHeader
                ? Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          teamName,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Icon(
                              Icons.people_outline,
                              size: 18,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                "$memberCount ${memberCount == 1 ? 'member' : 'members'}",
                                style: theme.textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!isProfessor) ...[
                        Text(heading, style: theme.textTheme.bodySmall),
                        const SizedBox(height: 4),
                      ],
                      Text(
                        teamName,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "${project.courseName} · $memberCount ${memberCount == 1 ? 'member' : 'members'}",
                        style: theme.textTheme.bodySmall,
                      ),
                      if (!isProfessor &&
                          professor != null &&
                          professor.isNotEmpty)
                        Text(professor, style: theme.textTheme.bodySmall),
                    ],
                  ),
          ),
        ),

        const SizedBox(height: 16),

        if (repository != null && selectedTeamId != null && viewerId != null)
          TeamSubmissionPanel(
            repository: repository,
            teamId: selectedTeamId,
            userId: viewerId,
            isProfessor: isProfessor,
          )
        else ...[
          Text("Project phases", style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          if (project.milestones.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.flag_outlined,
                      size: 36,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurfaceVariant.withValues(alpha: 0.65),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "No phases added yet",
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),

          for (final milestone in project.milestones)
            ProjectMilestoneCard(milestone: milestone),

          if (project.milestones.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                "Submission details are not available yet.",
                style: theme.textTheme.bodySmall,
              ),
            ),
        ],
      ],
    );
  }
}
