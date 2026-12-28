import 'package:flutter/material.dart';

import 'package:appointments_projects_app/models/dto_project.dart';
import 'package:appointments_projects_app/Project/View/Widgets/project_milestone_card.dart';

class TeamProjectOverview extends StatelessWidget {
  final String heading;
  final String teamName;
  final String? profName;
  final int memberCount;
  final DtoProject project;

  const TeamProjectOverview({
    super.key,
    required this.heading,
    required this.teamName,
    this.profName,
    required this.memberCount,
    required this.project,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final professor = profName ?? project.profName;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: theme.colorScheme.surfaceContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(heading, style: theme.textTheme.titleMedium),

                const SizedBox(height: 8),

                Text(teamName, style: theme.textTheme.headlineSmall),

                Text(project.courseName),

                if (professor != null && professor.isNotEmpty)
                  Text(professor, style: theme.textTheme.bodySmall),

                const Divider(),

                Row(
                  children: [
                    const Icon(Icons.group_outlined),
                    const SizedBox(width: 8),
                    Text(
                      "$memberCount "
                      "${memberCount == 1 ? 'member' : 'members'}",
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        Text("Project phases", style: theme.textTheme.titleMedium),

        const SizedBox(height: 8),

        if (project.milestones.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text("No phases added yet"),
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
    );
  }
}
