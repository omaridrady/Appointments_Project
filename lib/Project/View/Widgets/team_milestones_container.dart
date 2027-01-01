import 'package:appointments_projects_app/Helpers/empty_view.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Helpers/retry_view.dart';
import 'package:appointments_projects_app/Profile/Bloc/Settings/settings_bloc.dart';
import 'package:appointments_projects_app/Project/Bloc/submission_bloc.dart';
import 'package:appointments_projects_app/Project/Bloc/submission_event.dart';
import 'package:appointments_projects_app/Project/Bloc/submission_state.dart';
import 'package:appointments_projects_app/Project/View/Widgets/team_milestone_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The phases of one team with its submissions.
class TeamMilestonesContainer extends StatelessWidget {
  final String? leaderId; // null for the professor

  const TeamMilestonesContainer({super.key, this.leaderId});

  @override
  Widget build(BuildContext context) {
    // Only the team leader can submit.
    final isLeader = context.read<SettingsBloc>().state.userId == leaderId;

    return BlocBuilder<SubmissionBloc, SubmissionState>(
      builder: (context, state) {
        void load() => context.read<SubmissionBloc>().add(
          LoadTeamMilestones(teamId: state.teamId!),
        );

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
                  onPressed: state.isBusy || state.teamId == null ? null : load,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            if (state.isBusy) const LinearProgressIndicator(),
            if (state.status == enStatus.failure)
              RetryView(
                message: state.errorMessage ?? "Failed to load the phases",
                onRetry: load,
              ),
            if (state.status == enStatus.success && state.milestones.isEmpty)
              const EmptyView(
                icon: Icons.flag_outlined,
                message: "No phases added yet",
              ),
            for (final milestone in state.milestones)
              TeamMilestoneCard(milestone: milestone, isLeader: isLeader),
          ],
        );
      },
    );
  }
}
