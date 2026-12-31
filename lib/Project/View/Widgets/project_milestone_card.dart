import 'package:flutter/material.dart';
import 'package:appointments_projects_app/Helpers/date_label.dart';
import 'package:appointments_projects_app/models/dto_milestone.dart';

enum _MilestoneAction { edit, delete }

class ProjectMilestoneCard extends StatelessWidget {
  final DtoMilestone milestone;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const ProjectMilestoneCard({
    super.key,
    required this.milestone,
    this.onEdit,
    this.onDelete,
  });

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

                if (onEdit != null || onDelete != null)
                  PopupMenuButton<_MilestoneAction>(
                    tooltip: "Phase actions",
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onSelected: (action) {
                      switch (action) {
                        case _MilestoneAction.edit:
                          onEdit?.call();
                          break;
                        case _MilestoneAction.delete:
                          onDelete?.call();
                          break;
                      }
                    },
                    itemBuilder: (_) => [
                      if (onEdit != null)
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
                      if (onDelete != null)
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
