import 'package:flutter/material.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Team/View/Widgets/post_skills_dialog.dart';
import 'package:appointments_projects_app/models/dto_student_project.dart';
import 'package:appointments_projects_app/models/dto_team_request.dart';
import 'package:appointments_projects_app/Team/View/Widgets/create_team_dialog.dart';

class BuildTeamCard extends StatelessWidget {
  final DtoStudentProject? selectedProject;
  final DtoTeamRequest? teamRequest;
  final enStatus requestStatus;
  final enStatus requestActionStatus;
  final String? errorMessage;
  final enStatus teamActionStatus;
  final ValueChanged<String>? onCreateTeam;
  final ValueChanged<String>? onPostSkills;
  final VoidCallback? onDeleteRequest;
  final VoidCallback? onRetry;

  const BuildTeamCard({
    super.key,
    this.selectedProject,
    this.teamRequest,
    this.requestStatus = enStatus.initial,
    this.requestActionStatus = enStatus.initial,
    this.errorMessage,
    this.onPostSkills,
    this.onDeleteRequest,
    this.onRetry,
    this.teamActionStatus = enStatus.initial,
    this.onCreateTeam,
  });

  Widget _actionTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    final color = Theme.of(context).colorScheme;
    final enabled = onTap != null;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      enabled: enabled,
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: enabled
            ? color.primaryContainer
            : color.surfaceContainerHighest,
        foregroundColor: enabled
            ? color.onPrimaryContainer
            : color.onSurface.withValues(alpha: 0.38),
        child: Icon(icon),
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final project = selectedProject;

    final busy =
        requestStatus == enStatus.loading ||
        requestActionStatus == enStatus.loading ||
        teamActionStatus == enStatus.loading;

    final canCreate =
        project != null &&
        project.teamId == null &&
        !busy &&
        onCreateTeam != null;

    final canPost =
        project != null &&
        project.teamId == null &&
        teamRequest == null &&
        requestStatus == enStatus.success &&
        !busy &&
        onPostSkills != null;

    return Card(
      color: color.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: project == null
                      ? color.surfaceContainerHighest
                      : color.onPrimaryContainer,
                  foregroundColor: project == null
                      ? color.onSurfaceVariant
                      : Colors.white,
                  child: const Text("2"),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Build your team", style: text.bodyMedium),
                      Text(
                        project == null
                            ? "Choose a course first to unlock these."
                            : project.teamId != null
                            ? "You already have a team for this course."
                            : "Choose how to build your team.",
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            _actionTile(
              context,
              icon: Icons.group_add_outlined,
              title: "Create a team",
              subtitle: "Name your team and become its leader.",
              onTap: canCreate
                  ? () async {
                      final name = await showCreateTeamDialog(
                        context,
                        courseName: project.courseName,
                        hasPostedRequest: teamRequest != null,
                      );

                      if (name != null && context.mounted) {
                        onCreateTeam?.call(name);
                      }
                    }
                  : null,
            ),

            const Divider(),

            _actionTile(
              context,
              icon: Icons.person_search_outlined,
              title: "Find a new member",
              subtitle: "Invite students who posted their skills.",
            ),

            const Divider(),

            _actionTile(
              context,
              icon: Icons.campaign_outlined,
              title: "Post your skills",
              subtitle: "Teams in this course can send you an invite.",
              onTap: canPost
                  ? () async {
                      final message = await showPostSkillsDialog(
                        context,
                        courseName: project.courseName,
                      );

                      if (message != null && context.mounted) {
                        onPostSkills?.call(message);
                      }
                    }
                  : null,
            ),

            if (busy) const LinearProgressIndicator(),

            if (requestStatus == enStatus.failure) ...[
              Text(errorMessage ?? "Failed to load request"),
              TextButton(onPressed: onRetry, child: const Text("Retry")),
            ],

            if (teamRequest != null) ...[
              const Divider(),
              Text("Your posted request", style: text.titleMedium),
              const SizedBox(height: 8),
              Text(teamRequest!.message),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: teamRequest!.student.skills
                    .map((skill) => Chip(label: Text(skill.name)))
                    .toList(),
              ),
              TextButton.icon(
                onPressed: busy ? null : onDeleteRequest,
                icon: Icon(Icons.delete_outline, color: color.error),
                label: Text(
                  "Delete request",
                  style: TextStyle(color: color.error),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
