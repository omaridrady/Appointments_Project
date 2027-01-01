import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Helpers/retry_view.dart';
import 'package:appointments_projects_app/Profile/Bloc/Skills/skills_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/Skills/skills_event.dart';
import 'package:appointments_projects_app/Profile/Bloc/Skills/skills_state.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/add_skill_dialog.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/profile_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class StudentSkillsCard extends StatelessWidget {
  const StudentSkillsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;

    return BlocBuilder<SkillsBloc, SkillsState>(
      builder: (context, state) {
        final Widget content;
        if (state.status == enStatus.failure) {
          content = RetryView(
            message: state.errorMessage ?? "Failed to load your skills",
            onRetry: () => context.read<SkillsBloc>().add(LoadSkills()),
          );
        } else if (state.status != enStatus.success) {
          content = const Center(child: CircularProgressIndicator());
        } else if (state.skills.isEmpty) {
          content = Text(
            "No skills added yet",
            style: theme.textTheme.bodySmall,
          );
        } else {
          content = Wrap(
            spacing: 8,
            runSpacing: 8,
            children: state.skills.map((skill) {
              return InputChip(
                label: Text(skill.name),
                backgroundColor: color.primaryContainer,
                labelStyle: TextStyle(color: color.onPrimaryContainer),
                side: BorderSide.none,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                deleteIconColor: color.onPrimaryContainer,
                deleteButtonTooltipMessage: "Remove skill",
                onDeleted: state.isBusy
                    ? null
                    : () => context.read<SkillsBloc>().add(
                        RemoveSkill(id: skill.id),
                      ),
              );
            }).toList(),
          );
        }

        return ProfilePanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text("Skills", style: theme.textTheme.titleMedium),
                  ),
                  TextButton.icon(
                    onPressed: state.isBusy || state.status != enStatus.success
                        ? null
                        : () => showAddSkillDialog(context),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text("Add skill"),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              content,
            ],
          ),
        );
      },
    );
  }
}
