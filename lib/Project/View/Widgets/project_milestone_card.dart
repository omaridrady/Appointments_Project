import 'package:appointments_projects_app/Helpers/confirm_dialog.dart';
import 'package:appointments_projects_app/Helpers/date_label.dart';
import 'package:appointments_projects_app/Project/Bloc/professor_project_bloc.dart';
import 'package:appointments_projects_app/Project/Bloc/professor_project_event.dart';
import 'package:appointments_projects_app/Project/Bloc/professor_project_state.dart';
import 'package:appointments_projects_app/Project/View/Widgets/milestone_dialog.dart';
import 'package:appointments_projects_app/models/dto_milestone.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum _MilestoneAction { edit, delete }

class ProjectMilestoneCard extends StatelessWidget {
  final DtoMilestone milestone;

  const ProjectMilestoneCard({super.key, required this.milestone});

  Future<void> _editMilestone(BuildContext context) async {
    final bloc = context.read<ProfessorProjectBloc>(); // before the await
    final edited = await showMilestoneDialog(context, milestone: milestone);
    if (edited == null) return;

    bloc.add(EditMilestone(id: milestone.id, milestone: edited));
  }

  Future<void> _deleteMilestone(BuildContext context) async {
    final bloc = context.read<ProfessorProjectBloc>(); // before the await
    final confirmed = await showConfirmDialog(
      context,
      title: "Delete phase?",
      message:
          "“${milestone.name}” will be deleted.\n\n"
          "Phases with submissions cannot be deleted.",
      actionLabel: "Delete",
    );
    if (!confirmed) return;

    bloc.add(DeleteMilestone(id: milestone.id));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;

    final deadline = milestone.deadLine.toLocal();
    final deadlinePassed = deadline.isBefore(DateTime.now());

    final date = dateLabel(deadline, short: true);
    final time = TimeOfDay.fromDateTime(deadline).format(context).toLowerCase();

    return Card(
      color: color.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    milestone.name,
                    style: theme.textTheme.titleMedium,
                  ),
                ),

                BlocBuilder<ProfessorProjectBloc, ProfessorProjectState>(
                  builder: (context, state) =>
                      PopupMenuButton<_MilestoneAction>(
                        enabled: !state.isBusy,
                        tooltip: "Phase actions",
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        onSelected: (action) => switch (action) {
                          _MilestoneAction.edit => _editMilestone(context),
                          _MilestoneAction.delete => _deleteMilestone(context),
                        },
                        itemBuilder: (_) => [
                          const PopupMenuItem(
                            value: _MilestoneAction.edit,
                            child: Row(
                              children: [
                                Icon(Icons.edit_outlined, size: 20),
                                SizedBox(width: 10),
                                Text("Edit phase"),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: _MilestoneAction.delete,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.delete_outline,
                                  color: color.error,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  "Delete phase",
                                  style: TextStyle(color: color.error),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                ),
              ],
            ),

            if (milestone.description.trim().isNotEmpty)
              Text(
                milestone.description,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: color.onSurfaceVariant,
                ),
              ),

            const SizedBox(height: 12),

            Row(
              children: [
                Icon(Icons.event_outlined, color: color.primary, size: 20),

                const SizedBox(width: 8),

                Expanded(
                  child: Text(
                    "Due $date · $time",
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),

            if (deadlinePassed) ...[
              const SizedBox(height: 8),
              Chip(
                label: const Text("Deadline passed"),
                backgroundColor: color.errorContainer,
                side: BorderSide.none,
                labelStyle: TextStyle(color: color.onErrorContainer),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
