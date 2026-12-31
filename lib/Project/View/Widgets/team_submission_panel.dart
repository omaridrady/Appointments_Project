import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_picker/file_picker.dart';

import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Helpers/app_snack_bar.dart';
import 'package:appointments_projects_app/Project/Bloc/team_submission_bloc.dart';
import 'package:appointments_projects_app/Project/Bloc/team_submission_event.dart';
import 'package:appointments_projects_app/Project/Bloc/team_submission_state.dart';
import 'package:appointments_projects_app/Project/Data/team_submission_repository.dart';
import 'package:appointments_projects_app/Project/View/Widgets/submission_dialog.dart';
import 'package:appointments_projects_app/Project/View/Widgets/professor_comment_dialog.dart';
import 'package:appointments_projects_app/Project/View/Widgets/team_milestone_card.dart';
import 'package:appointments_projects_app/models/dto_related_file.dart';
import 'package:appointments_projects_app/models/dto_submission.dart';
import 'package:appointments_projects_app/models/dto_team_milestone.dart';

class TeamSubmissionPanel extends StatelessWidget {
  final TeamSubmissionRepository repository;
  final int teamId;
  final String userId;
  final bool isProfessor;

  const TeamSubmissionPanel({
    super.key,
    required this.repository,
    required this.teamId,
    required this.userId,
    required this.isProfessor,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      key: ValueKey((teamId, userId, isProfessor, repository)),
      create: (_) => TeamSubmissionBloc(
        repository: repository,
        teamId: teamId,
        userId: userId,
        isProfessor: isProfessor,
      )..add(const LoadTeamMilestones()),
      child: _SubmissionBody(
        repository: repository,
        userId: userId,
        isProfessor: isProfessor,
      ),
    );
  }
}

class _SubmissionBody extends StatefulWidget {
  final TeamSubmissionRepository repository;
  final String userId;
  final bool isProfessor;

  const _SubmissionBody({
    required this.repository,
    required this.userId,
    required this.isProfessor,
  });

  @override
  State<_SubmissionBody> createState() => _SubmissionBodyState();
}

class _SubmissionBodyState extends State<_SubmissionBody> {
  bool _downloading = false;

  Future<void> _submit(DtoTeamMilestone milestone) async {
    final bloc = context.read<TeamSubmissionBloc>();

    final submission = await showSubmissionDialog(
      context,
      phaseName: milestone.name,
    );

    if (!mounted || bloc.isClosed || submission == null) return;

    bloc.add(
      SubmitTeamMilestone(milestoneId: milestone.id, submission: submission),
    );
  }

  Future<void> _comment(DtoSubmission submission) async {
    final bloc = context.read<TeamSubmissionBloc>();

    final comment = await showProfessorCommentDialog(
      context,
      existingComment: submission.profComment,
    );

    if (!mounted || bloc.isClosed || comment == null) return;

    bloc.add(
      SendProfessorComment(submissionId: submission.id, comment: comment),
    );
  }

  Future<void> _download(DtoRelatedFile file) async {
    if (_downloading) return;

    setState(() => _downloading = true);

    try {
      final bytes = await widget.repository.downloadFile(
        fileId: file.id,
        userId: widget.userId,
      );

      if (!mounted) return;

      final name = file.fileName.split(RegExp(r'[/\\]')).last;

      final saved = await FilePicker.saveFile(
        fileName: name.isEmpty || name == "." || name == ".."
            ? "attachment"
            : name,
        bytes: bytes,
      );

      if (!mounted) return;

      if (saved != null) {
        AppSnackBar.success(context, "File saved successfully");
      }
    } catch (error) {
      if (!mounted) return;

      AppSnackBar.error(
        context,
        error.toString().replaceFirst("Exception: ", ""),
      );
    } finally {
      if (mounted) {
        setState(() => _downloading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TeamSubmissionBloc, TeamSubmissionState>(
      listenWhen: (_, current) =>
          current.actionStatus == enStatus.success ||
          current.actionStatus == enStatus.failure,
      listener: (context, state) {
        if (state.actionStatus == enStatus.failure) {
          AppSnackBar.error(
            context,
            state.actionErrorMessage ?? "Something went wrong",
          );
        } else {
          AppSnackBar.success(context, state.actionMessage ?? "Changes saved");
        }
      },
      builder: (context, state) {
        final busy = state.isBusy || _downloading;

        final enabled = !busy && state.status == enStatus.success;

        void refresh() {
          context.read<TeamSubmissionBloc>().add(const LoadTeamMilestones());
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    "Project phases",
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: "Refresh phases",
                  onPressed: busy ? null : refresh,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),

            if (busy || state.status == enStatus.initial)
              const LinearProgressIndicator(),

            if (state.status == enStatus.failure)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        state.errorMessage ?? "Failed to load phases",
                        textAlign: TextAlign.center,
                      ),
                      TextButton(
                        onPressed: busy ? null : refresh,
                        child: const Text("Retry"),
                      ),
                    ],
                  ),
                ),
              ),

            if (state.status == enStatus.success && state.milestones.isEmpty)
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

            for (final milestone in state.milestones)
              TeamMilestoneCard(
                milestone: milestone,
                isProfessor: widget.isProfessor,
                onSubmit: enabled && !widget.isProfessor
                    ? () => _submit(milestone)
                    : null,
                onComment: enabled && widget.isProfessor ? _comment : null,
                onDownload: enabled ? _download : null,
              ),
          ],
        );
      },
    );
  }
}
