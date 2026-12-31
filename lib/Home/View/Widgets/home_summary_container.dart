import 'package:flutter/material.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Home/Bloc/home_summary_cubit.dart';
import 'package:appointments_projects_app/Home/View/Widgets/home_section.dart';

class HomeSummaryContainer extends StatelessWidget {
  final HomeSummaryState state;
  final VoidCallback? onViewTeams;
  final VoidCallback? onViewProjects;
  final VoidCallback onRetry;

  const HomeSummaryContainer({
    super.key,
    required this.state,
    this.onViewTeams,
    this.onViewProjects,
    required this.onRetry,
  });

  String _deadline(BuildContext context, HomeProjectSummary entry) {
    if (entry.course.teamId == null) return "No team joined yet";
    if (entry.projectUnavailable) return "Project details unavailable";

    final milestones = entry.project!.milestones;
    if (milestones.isEmpty) return "No phases added yet";
    final now = DateTime.now();
    final future =
        milestones.where((phase) => phase.deadLine.isAfter(now)).toList()
          ..sort((a, b) => a.deadLine.compareTo(b.deadLine));
    if (future.isEmpty) return "No upcoming deadlines";

    final phase = future.first;
    final due = phase.deadLine.toLocal();
    final format = MaterialLocalizations.of(context);
    final time = format.formatTimeOfDay(TimeOfDay.fromDateTime(due));
    return "${phase.name} · Due ${format.formatMediumDate(due)}, $time";
  }

  Widget _unavailable(IconData icon, String label, {required bool loading}) {
    return HomeSummaryCard(
      icon: icon,
      title: loading ? "Loading $label…" : "Unable to load $label",
      error: !loading,
      loading: loading,
      actionLabel: loading ? null : "Retry",
      onAction: loading ? null : onRetry,
    );
  }

  @override
  Widget build(BuildContext context) {
    final loading =
        state.status == enStatus.initial || state.status == enStatus.loading;
    final failed = state.status == enStatus.failure;

    final entries = state.entries;
    final joined = entries
        .where((entry) => entry.course.teamId != null)
        .toList();

    final teamCards = <Widget>[
      if (loading || failed)
        _unavailable(Icons.groups_outlined, "teams", loading: loading)
      else if (joined.isEmpty)
        HomeSummaryCard(
          icon: Icons.groups_outlined,
          title: "You haven't joined a team yet.",
          actionLabel: "View teams",
          onAction: onViewTeams,
        )
      else
        for (final entry in joined)
          if (entry.teamUnavailable)
            HomeSummaryCard(
              icon: Icons.groups_outlined,
              title: entry.course.courseName,
              subtitle: "Team details unavailable",
              error: true,
              actionLabel: "Retry",
              onAction: onRetry,
            )
          else
            HomeSummaryCard(
              icon: Icons.groups_outlined,
              title: entry.team!.name,
              subtitle: entry.team!.courseName,
              detail:
                  "${entry.team!.members.length} "
                  "${entry.team!.members.length == 1 ? 'member' : 'members'}",
            ),
    ];

    final projectCards = <Widget>[
      if (loading || failed)
        _unavailable(Icons.folder_outlined, "projects", loading: loading)
      else if (entries.isEmpty)
        HomeSummaryCard(
          icon: Icons.folder_outlined,
          title: "No course projects yet.",
          actionLabel: "Browse projects",
          onAction: onViewProjects,
        )
      else
        for (final entry in entries)
          HomeSummaryCard(
            icon: Icons.folder_outlined,
            title: entry.course.courseName,
            subtitle: _deadline(context, entry),
            error: entry.projectUnavailable,
            actionLabel: entry.projectUnavailable ? "Retry" : null,
            onAction: entry.projectUnavailable ? onRetry : null,
          ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeSection(
          title: "Your teams",
          onViewAll: joined.isNotEmpty ? onViewTeams : null,
          children: teamCards,
        ),
        const SizedBox(height: 20),
        HomeSection(
          title: "Your projects",
          onViewAll: entries.isNotEmpty ? onViewProjects : null,
          children: projectCards,
        ),
      ],
    );
  }
}
