import 'package:appointments_projects_app/Project/Data/team_submission_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Project/Bloc/student_project_bloc.dart';
import 'package:appointments_projects_app/Project/Bloc/student_project_event.dart';
import 'package:appointments_projects_app/Project/Bloc/student_project_state.dart';
import 'package:appointments_projects_app/Project/View/Widgets/team_project_overview.dart';
import 'package:appointments_projects_app/Team/View/Widgets/course_card.dart';

class StudentProjectScreen extends StatelessWidget {
  final String userId;
  final TeamSubmissionRepository? submissionRepository;

  const StudentProjectScreen({
    super.key,
    required this.userId,
    this.submissionRepository,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          StudentProjectBloc(uid: userId)..add(LoadStudentProjects()),

      child: BlocBuilder<StudentProjectBloc, StudentProjectState>(
        builder: (context, state) {
          final bloc = context.read<StudentProjectBloc>();

          return Scaffold(
            appBar: AppBar(
              title: const Text("Project"),
              actions: [
                IconButton(
                  tooltip: "Refresh",
                  onPressed: state.isBusy
                      ? null
                      : () => bloc.add(LoadStudentProjects()),
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),

            body: SafeArea(top: false, child: _buildBody(context, state)),
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, StudentProjectState state) {
    final bloc = context.read<StudentProjectBloc>();
    final theme = Theme.of(context);

    if (state.status == enStatus.initial || state.status == enStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.status == enStatus.failure) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              state.errorMessage ?? "Failed to load projects",
              textAlign: TextAlign.center,
            ),
            TextButton(
              onPressed: () => bloc.add(LoadStudentProjects()),
              child: const Text("Retry"),
            ),
          ],
        ),
      );
    }

    if (state.projects.isEmpty) {
      return const Center(child: Text("No course projects found"));
    }

    final selected = state.selectedProject;
    final team = state.team;
    final project = state.project;

    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        CourseCard(
          courses: state.projects,
          selectedProjectId: selected?.projectId,
          teamLayout: true,
          collapseSelected: true,
          showTeamSizeInSelected: false,
          onCourseSelected: state.isBusy
              ? null
              : (item) {
                  bloc.add(SelectStudentProject(projectId: item.projectId));
                },
        ),

        if (selected != null) ...[
          const SizedBox(height: 12),

          if (selected.teamId == null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 12),
              child: Column(
                children: [
                  Icon(
                    Icons.groups_outlined,
                    size: 36,
                    color: theme.colorScheme.onSurfaceVariant.withValues(
                      alpha: 0.65,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text("No team yet", style: theme.textTheme.bodySmall),
                  const SizedBox(height: 6),
                  Text(
                    "Join or create a team in the Team tab.",
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            )
          else if (state.projectStatus == enStatus.loading)
            const Center(child: CircularProgressIndicator())
          else if (state.projectStatus == enStatus.failure)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      state.projectErrorMessage ??
                          "Failed to load project details",
                    ),
                    TextButton(
                      onPressed: () {
                        bloc.add(LoadStudentProjects());
                      },
                      child: const Text("Refresh courses"),
                    ),
                  ],
                ),
              ),
            )
          else if (team != null && project != null)
            TeamProjectOverview(
              heading: "My team",
              compactHeader: true,
              teamName: team.name,
              profName: team.profName,
              memberCount: team.members.length,
              project: project,
              teamId: team.id,
              userId: userId,
              submissionRepository: submissionRepository,
            ),
        ],
      ],
    );
  }
}
