import 'package:flutter/material.dart';
import 'package:appointments_projects_app/Project/View/Screens/professor_team_project_screen.dart';
import 'package:appointments_projects_app/models/dto_project.dart';
import 'package:appointments_projects_app/Helpers/date_label.dart';
import 'package:appointments_projects_app/models/dto_prof_team.dart';

class ProfessorTeamCard extends StatelessWidget {
  final DtoProfTeam team;
  final DtoProject project;

  const ProfessorTeamCard({
    super.key,
    required this.team,
    required this.project,
  });

  void _openProject(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProfessorTeamProjectScreen(
          team: team,
          courseName: project.courseName,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;
    final count = team.members.length;
    final missing = project.minStudentNumber - count;
    final extra = count - project.maxStudentNumber;
    final submission = team.lastSubmission?.toLocal();
    final amber = theme.brightness == Brightness.dark
        ? const Color(0xFFFAD77E)
        : const Color(0xFF9A6418);

    Widget warning(String label, IconData icon, Color tint) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: tint),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(color: tint),
            ),
          ),
        ],
      ),
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shadowColor: color.shadow.withValues(alpha: 0.16),
      color: color.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: color.outlineVariant.withValues(alpha: 0.65)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    team.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  "$count ${count == 1 ? 'member' : 'members'}",
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 4),
            for (final member in team.members)
              Card(
                margin: const EdgeInsets.only(top: 8),
                elevation: 0,
                color: color.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  dense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  leading: CircleAvatar(
                    backgroundColor: color.primaryContainer,
                    foregroundColor: color.onPrimaryContainer,
                    child: Text(
                      member.name.trim().isEmpty
                          ? "?"
                          : member.name
                                .trim()
                                .split(RegExp(r'\s+'))
                                .take(2)
                                .map((part) => part[0].toUpperCase())
                                .join(),
                    ),
                  ),
                  title: Text(member.name),
                ),
              ),
            if (team.hasSizeProblem)
              warning(
                missing > 0
                    ? "$missing more ${missing == 1 ? 'member' : 'members'} needed"
                    : extra > 0
                    ? "Team exceeds the maximum size"
                    : "Team size issue",
                Icons.error_outline,
                amber,
              ),
            if (team.hasLateMilestone)
              warning("Late phase", Icons.schedule, color.error),
            const SizedBox(height: 12),
            Text(
              submission == null
                  ? "No submissions yet"
                  : "Last submission · ${dateLabel(submission, short: true)} · ${TimeOfDay.fromDateTime(submission).format(context).toLowerCase()}",
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: color.primary,
                side: BorderSide(color: color.primary),
                minimumSize: const Size(0, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => _openProject(context),
              icon: const Icon(Icons.flag_outlined),
              label: const Text("View project"),
            ),
          ],
        ),
      ),
    );
  }
}
