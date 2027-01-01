import 'package:appointments_projects_app/Helpers/empty_view.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Project/Bloc/professor_project_bloc.dart';
import 'package:appointments_projects_app/Project/Bloc/professor_project_event.dart';
import 'package:appointments_projects_app/Project/Bloc/professor_project_state.dart';
import 'package:appointments_projects_app/Project/View/Widgets/milestone_dialog.dart';
import 'package:appointments_projects_app/Project/View/Widgets/project_milestone_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The phases of the selected project, and the button to add a new one.
class ProjectMilestonesContainer extends StatelessWidget {
  const ProjectMilestonesContainer({super.key});

  Future<void> _addMilestone(BuildContext context, int projectId) async {
    final bloc = context.read<ProfessorProjectBloc>(); // before the await
    final milestone = await showMilestoneDialog(context);
    if (milestone == null) return;

    bloc.add(AddMilestone(milestone: milestone, projectId: projectId));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return BlocBuilder<ProfessorProjectBloc, ProfessorProjectState>(
      builder: (context, state) {
        final project = state.project;
        if (project == null) return const SizedBox.shrink();

        final isAdding = state.addMilestoneStatus == enStatus.loading;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text("Project phases", style: text.titleMedium),
                ),
                TextButton.icon(
                  onPressed: state.isBusy
                      ? null
                      : () => _addMilestone(context, project.id),
                  icon: isAdding
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.add),
                  label: const Text("Add phase"),
                ),
              ],
            ),
            if (project.milestones.isEmpty)
              const EmptyView(
                icon: Icons.flag_outlined,
                message: "No phases added yet",
              ),
            for (final milestone in project.milestones)
              ProjectMilestoneCard(milestone: milestone),
          ],
        );
      },
    );
  }
}
