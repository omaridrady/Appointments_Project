import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Helpers/retry_view.dart';
import 'package:appointments_projects_app/Team/Bloc/team_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/team_event.dart';
import 'package:appointments_projects_app/Team/Bloc/team_state.dart';
import 'package:appointments_projects_app/Team/View/Widgets/create_team_dialog.dart';
import 'package:appointments_projects_app/Team/View/Widgets/post_skills_dialog.dart';
import 'package:appointments_projects_app/models/dto_student_project.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// For a student without a team in the selected course: create a team, or post
/// a request so the leaders can find them.
class BuildTeamCard extends StatelessWidget {
  const BuildTeamCard({super.key});

  Future<void> _createTeam(
    BuildContext context,
    DtoStudentProject project,
    bool hasPostedRequest,
  ) async {
    final bloc = context.read<TeamBloc>(); // read it before the await
    final name = await showCreateTeamDialog(
      context,
      courseName: project.courseName,
      hasPostedRequest: hasPostedRequest,
    );
    if (name == null) return;

    bloc.add(AddTeam(projectId: project.projectId, name: name));
  }

  Future<void> _postRequest(
    BuildContext context,
    DtoStudentProject project,
  ) async {
    final bloc = context.read<TeamBloc>(); // read it before the await
    final message = await showPostSkillsDialog(
      context,
      courseName: project.courseName,
    );
    if (message == null) return;

    bloc.add(AddTeamRequest(courseId: project.courseId, message: message));
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return BlocBuilder<TeamBloc, TeamState>(
      builder: (context, state) {
        final project = state.selectedProject;
        final request = state.teamRequest;

        if (project == null || project.teamId != null) {
          return const SizedBox.shrink();
        }

        final busy = state.isBusy;
        final canPost = !busy && state.selectStatus == enStatus.success;

        final shape = RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        );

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
                        style: TextButton.styleFrom(
                          foregroundColor: color.error,
                        ),
                        onPressed: busy
                            ? null
                            : () => context.read<TeamBloc>().add(
                                DeleteTeamRequest(id: request.id),
                              ),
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
                onPressed: busy
                    ? null
                    : () => _createTeam(context, project, false),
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
                onPressed: busy
                    ? null
                    : () => _createTeam(context, project, true),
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
                    ? () => _postRequest(context, project)
                    : null,
              ),
            ],

            if (busy) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(),
            ],

            if (state.selectStatus == enStatus.failure)
              RetryView(
                message: state.errorMessage ?? "Failed to load your request",
                onRetry: () => context.read<TeamBloc>().add(
                  SelectProject(project: project),
                ),
              ),
          ],
        );
      },
    );
  }
}
