import 'package:flutter/material.dart';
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
    final locale = MaterialLocalizations.of(context);

    final deadline = milestone.deadLine.toLocal();
    final deadlinePassed = deadline.isBefore(DateTime.now());

    final date = locale.formatMediumDate(deadline);

    final time = locale.formatTimeOfDay(
      TimeOfDay.fromDateTime(deadline),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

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
                          child: Text("Edit phase"),
                        ),
                      if (onDelete != null)
                        PopupMenuItem(
                          value: _MilestoneAction.delete,
                          child: Text(
                            "Delete phase",
                            style: TextStyle(color: color.error),
                          ),
                        ),
                    ],
                  ),
              ],
            ),

            Text(milestone.description, style: theme.textTheme.bodyMedium),

            const SizedBox(height: 12),

            Row(
              children: [
                Icon(Icons.event_outlined, color: color.primary, size: 20),

                const SizedBox(width: 8),

                Expanded(
                  child: Text(
                    "$date · $time",
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),

            if (deadlinePassed) ...[
              const SizedBox(height: 8),
              Chip(
                label: const Text("Deadline passed"),
                backgroundColor: color.tertiaryContainer,
                labelStyle: TextStyle(color: color.onTertiaryContainer),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
