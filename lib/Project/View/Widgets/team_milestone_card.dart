import 'package:appointments_projects_app/Helpers/date_label.dart';
import 'package:appointments_projects_app/Profile/Bloc/Settings/settings_bloc.dart';
import 'package:appointments_projects_app/Project/Bloc/submission_bloc.dart';
import 'package:appointments_projects_app/Project/Bloc/submission_event.dart';
import 'package:appointments_projects_app/Project/Bloc/submission_state.dart';
import 'package:appointments_projects_app/Project/View/Widgets/professor_comment_dialog.dart';
import 'package:appointments_projects_app/Project/View/Widgets/submission_dialog.dart';
import 'package:appointments_projects_app/models/dto_submission.dart';
import 'package:appointments_projects_app/models/dto_team_milestone.dart';
import 'package:appointments_projects_app/models/user_type.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// One phase of a team: the leader submits the work, and the professor
/// comments on it.
class TeamMilestoneCard extends StatelessWidget {
  final DtoTeamMilestone milestone;
  final bool isLeader;

  const TeamMilestoneCard({
    super.key,
    required this.milestone,
    required this.isLeader,
  });

  Future<void> _submit(BuildContext context) async {
    final bloc = context.read<SubmissionBloc>(); // read it before the await
    final submission = await showSubmissionDialog(
      context,
      phaseName: milestone.name,
    );
    if (submission == null) return;

    bloc.add(AddSubmission(milestoneId: milestone.id, submission: submission));
  }

  Future<void> _comment(BuildContext context, DtoSubmission submission) async {
    final bloc = context.read<SubmissionBloc>(); // read it before the await
    final comment = await showProfessorCommentDialog(
      context,
      existingComment: submission.profComment,
    );
    if (comment == null) return;

    bloc.add(AddComment(submissionId: submission.id, comment: comment));
  }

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
    final isProfessor =
        context.read<SettingsBloc>().state.userType == enUserType.professor;
    final submission = milestone.submission;
    // The same rules as the API: the leader, once, and before the deadline.
    final canSubmit =
        isLeader &&
        submission == null &&
        milestone.deadLine.isAfter(DateTime.now());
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

            Text("Submission", style: theme.textTheme.titleSmall),

            if (submission == null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  "No submission yet",
                  style: theme.textTheme.bodySmall,
                ),
              )
            else
              BlocBuilder<SubmissionBloc, SubmissionState>(
                builder: (context, state) => Container(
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

                      if (submission.description?.trim().isNotEmpty ??
                          false) ...[
                        const SizedBox(height: 8),
                        Text(submission.description!),
                      ],

                      for (final file in submission.files)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.description_outlined),
                          title: Text(file.fileName),
                          trailing: const Icon(Icons.download_outlined),
                          enabled: !state.isBusy,
                          onTap: () => context.read<SubmissionBloc>().add(
                            DownloadFile(file: file),
                          ),
                        ),

                      if (submission.profComment?.trim().isNotEmpty ??
                          false) ...[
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
                          onPressed: state.isBusy
                              ? null
                              : () => _comment(context, submission),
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
              ),

            if (canSubmit) ...[
              const SizedBox(height: 12),
              BlocBuilder<SubmissionBloc, SubmissionState>(
                builder: (context, state) => FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: state.isBusy ? null : () => _submit(context),
                  icon: const Icon(Icons.upload_file),
                  label: const Text("Submit phase"),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
