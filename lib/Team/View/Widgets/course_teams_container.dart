import 'package:appointments_projects_app/Helpers/empty_view.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Helpers/retry_view.dart';
import 'package:appointments_projects_app/Team/Bloc/professor_team_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/professor_team_event.dart';
import 'package:appointments_projects_app/Team/Bloc/professor_team_state.dart';
import 'package:appointments_projects_app/Team/View/Widgets/professor_team_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The teams of the course the professor selected.
class CourseTeamsContainer extends StatelessWidget {
  const CourseTeamsContainer({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return BlocBuilder<ProfessorTeamBloc, ProfessorTeamState>(
      builder: (context, state) {
        final course = state.selectedCourse;
        final project = state.project;
        final teams = state.teams;

        if (course == null) return const SizedBox.shrink();

        if (state.teamsStatus == enStatus.failure) {
          return RetryView(
            message: state.errorMessage ?? "Failed to load the teams",
            onRetry: () => context.read<ProfessorTeamBloc>().add(
              SelectProfessorCourse(course: course),
            ),
          );
        }
        if (state.teamsStatus != enStatus.success) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (project == null) {
          return const EmptyView(
            icon: Icons.folder_open_outlined,
            message: "No project yet",
            hint: "Create the project in the Project tab.",
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: Text("Course teams", style: text.titleMedium)),
                if (teams.isNotEmpty)
                  Text(
                    "${teams.length} ${teams.length == 1 ? 'team' : 'teams'}",
                    style: text.bodySmall,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (teams.isEmpty)
              const EmptyView(
                icon: Icons.groups_outlined,
                message: "No teams yet",
              ),
            for (final team in teams)
              ProfessorTeamCard(team: team, project: project),
          ],
        );
      },
    );
  }
}
