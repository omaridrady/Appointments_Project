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

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final project = selectedProject;
    final request = teamRequest;

    if (project == null || project.teamId != null) {
      return const SizedBox.shrink();
    }

    final busy =
        requestStatus == enStatus.loading ||
        requestActionStatus == enStatus.loading ||
        teamActionStatus == enStatus.loading;

    final canCreate = !busy && onCreateTeam != null;
    final canPost =
        request == null &&
        requestStatus == enStatus.success &&
        !busy &&
        onPostSkills != null;

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );

    Future<void> createTeam() async {
      final name = await showCreateTeamDialog(
        context,
        courseName: project.courseName,
        hasPostedRequest: request != null,
      );

      if (name != null && context.mounted) {
        onCreateTeam?.call(name);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (request == null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              children: [
                Icon(
                  Icons.group_outlined,
                  size: 36,
                  color: color.onSurfaceVariant.withValues(alpha: 0.65),
                ),
                const SizedBox(height: 12),
                Text(
                  "No team yet",
                  style: text.bodySmall?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: color.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),

        if (request != null) ...[
          Card(
            color: color.surfaceContainer,
            margin: EdgeInsets.zero,
            elevation: 2,
            shadowColor: color.shadow.withValues(alpha: 0.16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: color.outlineVariant.withValues(alpha: 0.65),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Request posted", style: text.titleMedium),
                  const SizedBox(height: 8),
                  Text(request.message),
                  if (request.student.skills.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: request.student.skills
                          .map((skill) => Chip(label: Text(skill.name)))
                          .toList(),
                    ),
                  ],
                  TextButton.icon(
                    style: TextButton.styleFrom(foregroundColor: color.error),
                    onPressed: busy ? null : onDeleteRequest,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text("Delete request"),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],

        if (request == null)
          FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 48),
              shape: shape,
            ),
            icon: const Icon(Icons.group_add_outlined),
            label: const Text("Create team"),
            onPressed: canCreate ? createTeam : null,
          )
        else
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 48),
              shape: shape,
              foregroundColor: color.primary,
              side: BorderSide(color: color.primary),
            ),
            icon: const Icon(Icons.group_add_outlined),
            label: const Text("Create team"),
            onPressed: canCreate ? createTeam : null,
          ),

        if (request == null) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 48),
              shape: shape,
              foregroundColor: color.primary,
              side: BorderSide(color: color.primary),
            ),
            icon: const Icon(Icons.campaign_outlined),
            label: const Text("Post team request"),
            onPressed: canPost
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
        ],

        if (busy) ...[
          const SizedBox(height: 12),
          const LinearProgressIndicator(),
        ],

        if (requestStatus == enStatus.failure) ...[
          const SizedBox(height: 12),
          Text(
            errorMessage ?? "Failed to load request",
            style: text.bodySmall,
            textAlign: TextAlign.center,
          ),
          TextButton(onPressed: onRetry, child: const Text("Retry")),
        ],
      ],
    );
  }
}
