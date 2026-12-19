import 'package:appointments_projects_app/Helpers/app_snack_bar.dart';
import 'package:flutter/material.dart';

class StudentSkillsCard extends StatefulWidget {
  final List<String>? skills;
  final Future<void> Function(String)? onSkillAdded;
  final Future<void> Function(String)? onSkillRemoved;

  const StudentSkillsCard({
    super.key,
    this.skills,
    this.onSkillAdded,
    this.onSkillRemoved,
  });

  @override
  State<StudentSkillsCard> createState() => _StudentSkillsCardState();
}

class _StudentSkillsCardState extends State<StudentSkillsCard> {
  bool _busy = false;

  String _normalize(String value) =>
      value.trim().replaceAll(RegExp(r'\s+'), ' ');

  bool _exists(String value) => (widget.skills ?? []).any(
    (skill) => _normalize(skill).toLowerCase() ==
        _normalize(value).toLowerCase(),
  );

  Future<void> _manage(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (_) {
      if (mounted) {
        AppSnackBar.error(context, "Could not update skills. Try again.");
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _addSkill() async {
    final callback = widget.onSkillAdded;
    if (callback == null || widget.skills == null) return;

    await _manage(() async {
      final formKey = GlobalKey<FormState>();
      String value = "";

      final skill = await showDialog<String>(
        context: context,
        builder: (dialogContext) {
          final theme = Theme.of(dialogContext);
          final color = theme.colorScheme;

          void submit() {
            if (formKey.currentState?.validate() == true) {
              Navigator.pop(dialogContext, _normalize(value));
            }
          }

          return AlertDialog(
            backgroundColor: color.surfaceContainer,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            scrollable: true,
            title: Text(
              "Add skill",
              style: theme.textTheme.titleMedium?.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            content: Form(
              key: formKey,
              child: TextFormField(
                autofocus: true,
                maxLength: 40,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  hintText: "e.g. Flutter",
                ),
                onChanged: (text) => value = text,
                onFieldSubmitted: (_) => submit(),
                validator: (text) {
                  final skill = _normalize(text ?? "");
                  if (skill.isEmpty) return "Enter a skill";
                  if (_exists(skill)) return "Skill already added";
                  return null;
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(100, 48),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
                onPressed: submit,
                child: const Text("Add"),
              ),
            ],
          );
        },
      );

      if (!mounted || skill == null) return;
      if (_exists(skill)) {
        AppSnackBar.warning(context, "Skill already added.");
        return;
      }
      await callback(skill);
      if (mounted) AppSnackBar.success(context, "Skill added.");
    });
  }

  Future<void> _removeSkill(String skill) async {
    final callback = widget.onSkillRemoved;
    if (callback == null) return;

    await _manage(() async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          final color = Theme.of(dialogContext).colorScheme;
          return AlertDialog(
            backgroundColor: color.surfaceContainer,
            title: const Text("Remove skill?"),
            content: Text('Remove "$skill" from your profile?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text("Cancel"),
              ),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: color.error),
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text("Remove"),
              ),
            ],
          );
        },
      );

      if (!mounted || confirmed != true) return;
      await callback(skill);
      if (mounted) AppSnackBar.success(context, "Skill removed.");
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;
    final skills = widget.skills;
    final canAdd = !_busy && skills != null && widget.onSkillAdded != null;
    final canRemove = widget.onSkillRemoved != null;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      color: color.surfaceContainer,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    "Skills",
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    backgroundColor: canAdd
                        ? color.primaryContainer
                        : color.surface,
                    foregroundColor: color.onPrimaryContainer,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    shape: const StadiumBorder(),
                  ),
                  onPressed: canAdd ? _addSkill : null,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text("Add skill"),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (skills == null || skills.isEmpty)
              Text(
                skills == null ? "Skills unavailable" : "No skills added yet",
                style: theme.textTheme.bodySmall,
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final skill in skills)
                    Chip(
                      label: Text(
                        skill,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      labelStyle: theme.textTheme.bodyMedium?.copyWith(
                        color: color.onPrimaryContainer,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      backgroundColor: color.primaryContainer,
                      shape: const StadiumBorder(),
                      side: BorderSide.none,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      deleteIcon: const Icon(Icons.close_rounded, size: 16),
                      deleteIconColor: color.onPrimaryContainer,
                      deleteButtonTooltipMessage: "Remove $skill",
                      onDeleted: canRemove ? () => _removeSkill(skill) : null,
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
