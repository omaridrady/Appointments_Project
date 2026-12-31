import 'package:flutter/material.dart';
import 'package:appointments_projects_app/Helpers/date_label.dart';

import 'package:appointments_projects_app/models/dto_team_milestone.dart';
import 'package:appointments_projects_app/models/dto_submission.dart';
import 'package:appointments_projects_app/models/dto_related_file.dart';

class TeamMilestoneCard extends StatelessWidget {
  final DtoTeamMilestone milestone;
  final bool isProfessor;

  final VoidCallback? onSubmit;
  final ValueChanged<DtoSubmission>? onComment;
  final ValueChanged<DtoRelatedFile>? onDownload;

  const TeamMilestoneCard({
    super.key,
    required this.milestone,
    required this.isProfessor,
    this.onSubmit,
    this.onComment,
    this.onDownload,
  });

  String get statusLabel => switch (milestone.status) {
    MilestoneStatus.done => "Done",
    MilestoneStatus.current => "Current",
    MilestoneStatus.upcoming => "Upcoming",
    MilestoneStatus.late => "Late",
  };

  String _formatDate(BuildContext context, DateTime date) {
    final local = date.toLocal();

    return "${dateLabel(local, short: true)} · "
        "${TimeOfDay.fromDateTime(local).format(context).toLowerCase()}";
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;

    final (background, foreground) = switch (milestone.status) {
      MilestoneStatus.done =>
        dark
            ? (const Color(0xFF214B35), const Color(0xFFABE7BF))
            : (const Color(0xFFE2F5EA), const Color(0xFF17683F)),
      MilestoneStatus.current => (
        colors.primaryContainer,
        colors.onPrimaryContainer,
      ),
      MilestoneStatus.upcoming => (
        colors.surfaceContainerHighest,
        colors.onSurfaceVariant,
      ),
      MilestoneStatus.late => (colors.errorContainer, colors.onErrorContainer),
    };

    return Card(
      color: colors.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    milestone.name,
                    style: theme.textTheme.titleMedium,
                  ),
                ),

                Chip(
                  label: Text(statusLabel),
                  backgroundColor: background,
                  side: BorderSide.none,
                  labelStyle: TextStyle(color: foreground),
                ),
              ],
            ),

            if (milestone.description.trim().isNotEmpty)
              Text(
                milestone.description,
                style: isProfessor
                    ? theme.textTheme.bodyMedium
                    : theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
              ),

            const SizedBox(height: 8),

            Row(
              children: [
                Icon(Icons.event_outlined, color: colors.primary, size: 20),

                const SizedBox(width: 8),

                Expanded(
                  child: Text(
                    "Due ${_formatDate(context, milestone.deadLine)}",
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),

            const Divider(),

            Text("Submissions", style: theme.textTheme.titleSmall),

            if (milestone.submissions.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  "No submissions yet",
                  style: theme.textTheme.bodySmall,
                ),
              ),

            for (final submission in milestone.submissions)
              Container(
                margin: const EdgeInsets.only(top: 10),
                padding: const EdgeInsets.all(12),

                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(12),
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      "Submitted ${_formatDate(context, submission.createdAt)}",
                      style: theme.textTheme.bodySmall,
                    ),

                    if (submission.description?.trim().isNotEmpty ?? false) ...[
                      const SizedBox(height: 8),
                      Text(submission.description!),
                    ],

                    for (final file in submission.files)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.description_outlined),
                        title: Text(file.fileName),
                        trailing: const Icon(Icons.download_outlined),
                        enabled: onDownload != null,
                        onTap: onDownload == null
                            ? null
                            : () => onDownload!(file),
                      ),

                    if (submission.profComment?.trim().isNotEmpty ?? false) ...[
                      const Divider(),

                      Text(
                        "Professor comment",
                        style: theme.textTheme.titleSmall,
                      ),

                      const SizedBox(height: 4),

                      Text(submission.profComment!),
                    ],

                    if (isProfessor)
                      TextButton.icon(
                        onPressed: onComment == null
                            ? null
                            : () => onComment!(submission),
                        icon: const Icon(Icons.chat_bubble_outline),
                        label: Text(
                          submission.profComment == null ||
                                  submission.profComment!.trim().isEmpty
                              ? "Add comment"
                              : "Edit comment",
                        ),
                      ),
                  ],
                ),
              ),

            if (!isProfessor) ...[
              const SizedBox(height: 12),

              FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: onSubmit,
                icon: const Icon(Icons.upload_file),
                label: const Text("Submit phase"),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
