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
    final colors = Theme.of(context).colorScheme;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Delete phase?"),
        content: Text(
          'Delete "${milestone.name}"? '
          "A phase with submissions cannot be deleted.",
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text("Cancel"),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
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
        Text(
          "Choose your course to manage its project.",
          style: theme.textTheme.bodySmall,
        ),

        const SizedBox(height: 8),

        ProfessorCourseCard(
          courses: state.courses,
          selectedCourseId: course?.courseId,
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
            Card(
              color: colors.surfaceContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text("No project yet", style: theme.textTheme.titleMedium),

                    const SizedBox(height: 8),

                    const Text("Create a project and define its team size."),

                    const SizedBox(height: 12),

                    FilledButton.icon(
                      onPressed: state.canManage
                          ? () => _showSettings(context, state)
                          : null,
                      icon: const Icon(Icons.add),
                      label: const Text("Create project"),
                    ),

                    if (state.actionStatus == enStatus.loading)
                      const LinearProgressIndicator(),
                  ],
                ),
              ),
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

                    Row(
                      children: [
                        Expanded(
                          child: _sizeBox(
                            context,
                            "Minimum students",
                            project.minStudentNumber,
                          ),
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: _sizeBox(
                            context,
                            "Maximum students",
                            project.maxStudentNumber,
                          ),
                        ),
                      ],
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
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text("No phases added yet"),
                ),
              ),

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

    return Container(
      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.bodySmall),

          const SizedBox(height: 6),

          Text(value.toString(), style: theme.textTheme.headlineMedium),
        ],
      ),
    );
  }
}
