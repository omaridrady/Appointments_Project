import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Home/Bloc/home_summary_bloc.dart';
import 'package:appointments_projects_app/Home/Bloc/home_summary_event.dart';
import 'package:appointments_projects_app/Home/Bloc/home_summary_state.dart';
import 'package:appointments_projects_app/Home/View/Widgets/home_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The student's teams, and the next deadline of each project.
/// A section without any items is not shown at all, not even its title.
class HomeSummaryContainer extends StatelessWidget {
  const HomeSummaryContainer({super.key});

  String _deadline(BuildContext context, HomeProjectSummary entry) {
    if (entry.course.teamId == null) return "No team joined yet";

    final milestones = entry.project?.milestones;
    if (milestones == null) return "Project details unavailable";
    if (milestones.isEmpty) return "No phases added yet";

    final now = DateTime.now();
    final next = milestones.where((m) => m.deadLine.isAfter(now)).toList()
      ..sort((a, b) => a.deadLine.compareTo(b.deadLine));
    if (next.isEmpty) return "No upcoming deadlines";

    final due = next.first.deadLine;
    final date = MaterialLocalizations.of(context).formatMediumDate(due);
    final time = TimeOfDay.fromDateTime(due).format(context);
    return "${next.first.name} · Due $date, $time";
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeSummaryBloc, HomeSummaryState>(
      builder: (context, state) {
        void retry() => context.read<HomeSummaryBloc>().add(LoadHomeSummary());

        if (state.status == enStatus.failure) {
          return Padding(
            padding: const EdgeInsets.only(top: 20),
            child: HomeSection(
              title: "Your teams and projects",
              children: [
                HomeSummaryCard(
                  icon: Icons.groups_outlined,
                  title: "Unable to load your projects",
                  error: true,
                  actionLabel: "Retry",
                  onAction: retry,
                ),
              ],
            ),
          );
        }

        final joined = state.entries
            .where((entry) => entry.course.teamId != null)
            .toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (joined.isNotEmpty) ...[
              const SizedBox(height: 20),
              HomeSection(
                title: "Your teams",
                children: [
                  for (final entry in joined)
                    if (entry.team == null)
                      HomeSummaryCard(
                        icon: Icons.groups_outlined,
                        title: entry.course.courseName,
                        subtitle: "Team details unavailable",
                        error: true,
                        actionLabel: "Retry",
                        onAction: retry,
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
                ],
              ),
            ],
            if (state.entries.isNotEmpty) ...[
              const SizedBox(height: 20),
              HomeSection(
                title: "Your projects",
                children: [
                  for (final entry in state.entries)
                    HomeSummaryCard(
                      icon: Icons.folder_outlined,
                      title: entry.course.courseName,
                      subtitle: _deadline(context, entry),
                    ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}
