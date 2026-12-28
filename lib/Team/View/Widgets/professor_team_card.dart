import 'package:flutter/material.dart';
import 'package:appointments_projects_app/models/dto_prof_team.dart';

class ProfessorTeamCard extends StatelessWidget {
  final DtoProfTeam team;
  final VoidCallback? onOpen;

  const ProfessorTeamCard({super.key, required this.team, this.onOpen});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;
    final submission = team.lastSubmission;

    return Card(
      color: color.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(team.name, style: theme.textTheme.titleLarge),

            const SizedBox(height: 6),

            Text(
              "${team.members.length} "
              "${team.members.length == 1 ? 'member' : 'members'}",
              style: theme.textTheme.bodySmall,
            ),

            if (team.hasProblems) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  if (team.hasLateMilestone)
                    Chip(
                      avatar: Icon(
                        Icons.schedule,
                        color: color.onErrorContainer,
                      ),
                      backgroundColor: color.errorContainer,
                      labelStyle: TextStyle(color: color.onErrorContainer),
                      label: const Text("Late phase"),
                    ),
                  if (team.hasSizeProblem)
                    Chip(
                      avatar: Icon(
                        Icons.warning_amber_rounded,
                        color: color.onTertiaryContainer,
                      ),
                      backgroundColor: color.tertiaryContainer,
                      labelStyle: TextStyle(color: color.onTertiaryContainer),
                      label: const Text("Size problem"),
                    ),
                ],
              ),
            ],

            const Divider(),

            for (final member in team.members)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: color.primaryContainer,
                  foregroundColor: color.onPrimaryContainer,
                  child: const Icon(Icons.person_outline),
                ),
                title: Text(member.name),
              ),

            const Divider(),

            Text(
              submission == null
                  ? "No submissions yet"
                  : "Last submission: "
                        "${MaterialLocalizations.of(context).formatMediumDate(submission.toLocal())}",
              style: theme.textTheme.bodySmall,
            ),
            if (onOpen != null) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onOpen,
                  icon: const Icon(Icons.flag_outlined),
                  label: const Text("View project phases"),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
