import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:appointments_projects_app/Helpers/app_snack_bar.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Project/Bloc/professor_project_bloc.dart';
import 'package:appointments_projects_app/Project/Bloc/professor_project_event.dart';
import 'package:appointments_projects_app/Project/Bloc/professor_project_state.dart';
import 'package:appointments_projects_app/Project/View/Widgets/project_settings_dialog.dart';
import 'package:appointments_projects_app/Project/View/Widgets/milestone_dialog.dart';
import 'package:appointments_projects_app/Project/View/Widgets/project_milestone_card.dart';
import 'package:appointments_projects_app/Team/View/Widgets/professor_course_card.dart';
import 'package:appointments_projects_app/models/dto_milestone.dart';

class ProfessorProjectScreen extends StatelessWidget {
  final String userId;

  const ProfessorProjectScreen({super.key, required this.userId});

  Future<void> _showSettings(
    BuildContext context,
    ProfessorProjectState state,
  ) async {
    final course = state.selectedCourse;
    final project = state.project;

    if (!state.canManage || course == null) return;

    final bloc = context.read<ProfessorProjectBloc>();

    final result = await showProjectSettingsDialog(context, project: project);

    if (result == null || !context.mounted) return;

    bloc.add(
      SaveProjectSettings(
        courseId: course.courseId,
        projectId: project?.id,
        minSize: result.minSize,
        maxSize: result.maxSize,
      ),
    );
  }

  Future<void> _showPhase(
    BuildContext context,
    ProfessorProjectState state, {
    DtoMilestone? milestone,
  }) async {
    final project = state.project;

    if (!state.canManage || project == null) return;

    final bloc = context.read<ProfessorProjectBloc>();

    final result = await showMilestoneDialog(context, milestone: milestone);

    if (result == null || !context.mounted) return;

    bloc.add(
      SaveProjectMilestone(
        projectId: project.id,
        milestoneId: milestone?.id,
        name: result.name,
        description: result.description,
        deadLine: result.deadLine,
      ),
    );
  }

  Future<void> _deletePhase(
    BuildContext context,
    ProfessorProjectState state,
    DtoMilestone milestone,
  ) async {
    final project = state.project;

    if (!state.canManage || project == null) return;

    final bloc = context.read<ProfessorProjectBloc>();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        backgroundColor: colors.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        title: Text(
          "Delete phase?",
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '“${milestone.name}” will be deleted.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Text(
              "Phases with submissions cannot be deleted.",
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text("Cancel"),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    bloc.add(
      DeleteProjectMilestone(projectId: project.id, milestoneId: milestone.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ProfessorProjectBloc(uid: userId)..add(LoadProfessorProjectCourses()),

      child: BlocConsumer<ProfessorProjectBloc, ProfessorProjectState>(
        listenWhen: (previous, current) =>
            previous.actionStatus != current.actionStatus ||
            previous.actionError != current.actionError,

        listener: (context, state) {
          if (state.actionStatus == enStatus.failure) {
            AppSnackBar.error(
              context,
              state.actionError ?? "Something went wrong",
            );
          }

          if (state.actionStatus == enStatus.success) {
            AppSnackBar.success(
              context,
              state.actionMessage ?? "Project updated",
            );
          }
        },

        builder: (context, state) {
          final bloc = context.read<ProfessorProjectBloc>();

          return Scaffold(
            appBar: AppBar(
              title: const Text("Project"),
              actions: [
                IconButton(
                  tooltip: "Refresh",
                  onPressed: state.isBusy
                      ? null
                      : () {
                          final selected = state.selectedCourse;

                          if (selected == null) {
                            bloc.add(LoadProfessorProjectCourses());
                          } else {
                            bloc.add(
                              SelectProjectCourse(courseId: selected.courseId),
                            );
                          }
                        },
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

  Widget _buildBody(BuildContext context, ProfessorProjectState state) {
    final bloc = context.read<ProfessorProjectBloc>();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (state.coursesStatus == enStatus.initial ||
        state.coursesStatus == enStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.coursesStatus == enStatus.failure) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(state.coursesError ?? "Failed to load courses"),
            TextButton(
              onPressed: () {
                bloc.add(LoadProfessorProjectCourses());
              },
              child: const Text("Retry"),
            ),
          ],
        ),
      );
    }

    if (state.courses.isEmpty) {
      return const Center(child: Text("No courses found"));
    }

    final course = state.selectedCourse;
    final project = state.project;

    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        ProfessorCourseCard(
          courses: state.courses,
          selectedCourseId: course?.courseId,
          collapseSelected: true,
          onCourseSelected: state.isBusy
              ? null
              : (id) {
                  bloc.add(SelectProjectCourse(courseId: id));
                },
        ),

        if (course != null) ...[
          const SizedBox(height: 12),

          if (state.projectStatus == enStatus.loading)
            const Center(child: CircularProgressIndicator())
          else if (state.projectStatus == enStatus.failure)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(state.projectError ?? "Failed to load project"),
                    TextButton(
                      onPressed: () {
                        bloc.add(
                          SelectProjectCourse(courseId: course.courseId),
                        );
                      },
                      child: const Text("Retry"),
                    ),
                  ],
                ),
              ),
            )
          else if (project == null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _empty(context, Icons.folder_open_outlined, "No project yet"),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: state.canManage
                      ? () => _showSettings(context, state)
                      : null,
                  icon: const Icon(Icons.add),
                  label: const Text("Create project"),
                ),
                if (state.actionStatus == enStatus.loading)
                  const LinearProgressIndicator(),
              ],
            )
          else ...[
            Card(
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
                          onPressed: state.canManage
                              ? () => _showSettings(context, state)
                              : null,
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
                            VerticalDivider(
                              width: 1,
                              color: colors.outlineVariant,
                            ),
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

                    if (state.actionStatus == enStatus.loading) ...[
                      const SizedBox(height: 12),
                      const LinearProgressIndicator(),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: Text(
                    "Project phases",
                    style: theme.textTheme.titleMedium,
                  ),
                ),

                TextButton.icon(
                  onPressed: state.canManage
                      ? () => _showPhase(context, state)
                      : null,
                  icon: const Icon(Icons.add),
                  label: const Text("Add phase"),
                ),
              ],
            ),

            if (project.milestones.isEmpty)
              _empty(context, Icons.flag_outlined, "No phases added yet"),

            for (final milestone in project.milestones)
              ProjectMilestoneCard(
                milestone: milestone,
                onEdit: state.canManage
                    ? () => _showPhase(context, state, milestone: milestone)
                    : null,

                onDelete: state.canManage
                    ? () => _deletePhase(context, state, milestone)
                    : null,
              ),
          ],
        ],
      ],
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

  Widget _empty(BuildContext context, IconData icon, String message) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36),
      child: Column(
        children: [
          Icon(icon, size: 36, color: muted.withValues(alpha: 0.65)),
          const SizedBox(height: 8),
          Text(
            message,
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
        ],
      ),
    );
  }
}
