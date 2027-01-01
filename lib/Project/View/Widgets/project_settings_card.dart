import 'package:appointments_projects_app/Helpers/empty_view.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Helpers/retry_view.dart';
import 'package:appointments_projects_app/Project/Bloc/professor_project_bloc.dart';
import 'package:appointments_projects_app/Project/Bloc/professor_project_event.dart';
import 'package:appointments_projects_app/Project/Bloc/professor_project_state.dart';
import 'package:appointments_projects_app/Project/View/Widgets/project_settings_dialog.dart';
import 'package:appointments_projects_app/models/dto_project.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The team size of the course's project, or a button to create the project.
class ProjectSettingsCard extends StatelessWidget {
  const ProjectSettingsCard({super.key});

  Future<void> _addProject(BuildContext context, int courseId) async {
    final bloc = context.read<ProfessorProjectBloc>(); // before the await
    final project = await showProjectSettingsDialog(context);
    if (project == null) return;

    bloc.add(AddProject(project: project, courseId: courseId));
  }

  Future<void> _editProject(BuildContext context, DtoProject project) async {
    final bloc = context.read<ProfessorProjectBloc>(); // before the await
    final edited = await showProjectSettingsDialog(context, project: project);
    if (edited == null) return;

    bloc.add(EditProject(id: project.id, project: edited));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return BlocBuilder<ProfessorProjectBloc, ProfessorProjectState>(
      builder: (context, state) {
        final course = state.selectedCourse;
        final project = state.project;

        if (course == null) return const SizedBox.shrink();

        if (state.projectStatus == enStatus.failure) {
          return RetryView(
            message: state.errorMessage ?? "Failed to load the project",
            onRetry: () => context.read<ProfessorProjectBloc>().add(
              SelectProjectCourse(course: course),
            ),
          );
        }
        if (state.projectStatus != enStatus.success) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (project == null) {
          final isAdding = state.addProjectStatus == enStatus.loading;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const EmptyView(
                icon: Icons.folder_open_outlined,
                message: "No project yet",
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: isAdding
                    ? null
                    : () => _addProject(context, course.courseId),
                icon: isAdding
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.add),
                label: const Text("Create project"),
              ),
            ],
          );
        }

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
                        "Team size",
                        style: theme.textTheme.titleMedium,
                      ),
                    ),

                    IconButton(
                      tooltip: "Edit project settings",
                      onPressed: state.isBusy
                          ? null
                          : () => _editProject(context, project),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                  ],
                ),

                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IntrinsicHeight(
                    child: Row(
                      children: [
                        Expanded(
                          child: _sizeBox(
                            context,
                            "Minimum",
                            project.minStudentNumber,
                          ),
                        ),
                        VerticalDivider(width: 1, color: colors.outlineVariant),
                        Expanded(
                          child: _sizeBox(
                            context,
                            "Maximum",
                            project.maxStudentNumber,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                if (state.editProjectStatus == enStatus.loading) ...[
                  const SizedBox(height: 12),
                  const LinearProgressIndicator(),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _sizeBox(BuildContext context, String label, int value) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: theme.textTheme.bodySmall),
        const SizedBox(height: 4),
        Text(
          "$value",
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
