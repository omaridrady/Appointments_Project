import 'package:appointments_projects_app/Helpers/empty_view.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Helpers/retry_view.dart';
import 'package:appointments_projects_app/Project/Bloc/student_project_bloc.dart';
import 'package:appointments_projects_app/Project/Bloc/student_project_event.dart';
import 'package:appointments_projects_app/Project/Bloc/student_project_state.dart';
import 'package:appointments_projects_app/Project/View/Widgets/team_header_card.dart';
import 'package:appointments_projects_app/Project/View/Widgets/team_milestones_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The student's team in the selected course, and its phases.
class StudentTeamProject extends StatelessWidget {
  const StudentTeamProject({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StudentProjectBloc, StudentProjectState>(
      builder: (context, state) {
        final project = state.selectedProject;
        final team = state.team;

        if (project == null) return const SizedBox.shrink();

        if (project.teamId == null) {
          return const EmptyView(
            icon: Icons.groups_outlined,
            message: "No team yet",
            hint: "Join or create a team in the Team tab.",
          );
        }
        if (state.teamStatus == enStatus.failure) {
          return RetryView(
            message: state.errorMessage ?? "Failed to load your team",
            onRetry: () => context.read<StudentProjectBloc>().add(
              SelectStudentProject(project: project),
            ),
          );
        }
        if (team == null) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TeamHeaderCard(
              teamName: team.name,
              courseName: team.courseName,
              memberCount: team.members.length,
            ),
            const SizedBox(height: 16),
            TeamMilestonesContainer(leaderId: team.leaderId),
          ],
        );
      },
    );
  }
}
