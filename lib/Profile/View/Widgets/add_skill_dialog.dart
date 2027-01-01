import 'package:appointments_projects_app/Helpers/app_search_field.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Helpers/retry_view.dart';
import 'package:appointments_projects_app/Profile/Bloc/Skills/skills_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/Skills/skills_event.dart';
import 'package:appointments_projects_app/Profile/Bloc/Skills/skills_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The student searches the list of skills and taps one to add it.
Future<void> showAddSkillDialog(BuildContext context) {
  final bloc = context.read<SkillsBloc>()..add(SearchSkills(name: ""));

  return showDialog<void>(
    context: context,
    builder: (_) =>
        BlocProvider.value(value: bloc, child: const _AddSkillDialog()),
  );
}

class _AddSkillDialog extends StatefulWidget {
  const _AddSkillDialog();

  @override
  State<_AddSkillDialog> createState() => _AddSkillDialogState();
}

class _AddSkillDialogState extends State<_AddSkillDialog> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _search() => context.read<SkillsBloc>().add(
    SearchSkills(name: _searchController.text.trim()),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;

    return AlertDialog(
      backgroundColor: color.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      title: Text(
        "Add skill",
        style: theme.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      content: SizedBox(
        width: 390,
        height: 340,
        child: Column(
          children: [
            AppSearchField(
              controller: _searchController,
              hintText: "Search skills",
              onChanged: (_) => _search(),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: BlocBuilder<SkillsBloc, SkillsState>(
                builder: (context, state) {
                  if (state.searchStatus == enStatus.failure) {
                    return RetryView(
                      message: state.errorMessage ?? "Failed to load skills",
                      onRetry: _search,
                    );
                  }
                  if (state.searchStatus != enStatus.success) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  // Hide the skills the student already has.
                  final results = state.searchResults
                      .where(
                        (s) => !state.skills.any((mine) => mine.id == s.id),
                      )
                      .toList();
                  if (results.isEmpty) {
                    return const Center(child: Text("No skills found"));
                  }

                  return ListView(
                    children: results
                        .map(
                          (skill) => ListTile(
                            title: Text(skill.name),
                            trailing: Icon(Icons.add, color: color.primary),
                            onTap: () {
                              context.read<SkillsBloc>().add(
                                AddSkill(skill: skill),
                              );
                              Navigator.pop(context);
                            },
                          ),
                        )
                        .toList(),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Close"),
        ),
      ],
    );
  }
}
