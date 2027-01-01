import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:appointments_projects_app/models/dto_create_project.dart';
import 'package:appointments_projects_app/models/dto_project.dart';

Future<DtoCreateProject?> showProjectSettingsDialog(
  BuildContext context, {
  DtoProject? project,
}) {
  return showDialog<DtoCreateProject>(
    context: context,
    builder: (_) => _ProjectSettingsForm(project: project),
  );
}

class _ProjectSettingsForm extends StatefulWidget {
  final DtoProject? project;

  const _ProjectSettingsForm({this.project});

  @override
  State<_ProjectSettingsForm> createState() => _ProjectSettingsFormState();
}

class _ProjectSettingsFormState extends State<_ProjectSettingsForm> {
  int? minSize;
  int? maxSize;

  @override
  void initState() {
    super.initState();

    minSize = widget.project?.minStudentNumber ?? 2;
    maxSize = widget.project?.maxStudentNumber ?? 4;
  }

  bool get validMin => minSize != null && minSize! >= 1 && minSize! <= 32767;

  bool get validMax =>
      validMin && maxSize != null && maxSize! >= minSize! && maxSize! <= 32767;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final editing = widget.project != null;

    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      backgroundColor: colors.surfaceContainer,
      surfaceTintColor: Colors.transparent,

      title: Text(
        editing ? "Edit team size" : "Create project",
        style: theme.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),

      content: SizedBox(
        width: 390,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text("Minimum students", style: theme.textTheme.titleSmall),

            const SizedBox(height: 6),

            TextFormField(
              initialValue: minSize.toString(),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                errorText: validMin ? null : "Enter a valid minimum",
              ),
              onChanged: (value) {
                setState(() => minSize = int.tryParse(value));
              },
            ),

            const SizedBox(height: 14),

            Text("Maximum students", style: theme.textTheme.titleSmall),

            const SizedBox(height: 6),

            TextFormField(
              initialValue: maxSize.toString(),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                errorText: validMax
                    ? null
                    : "Maximum must be at least the minimum",
              ),
              onChanged: (value) {
                setState(() => maxSize = int.tryParse(value));
              },
            ),
          ],
        ),
      ),

      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text("Cancel"),
        ),

        FilledButton(
          style: FilledButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: validMax
              ? () {
                  Navigator.of(context).pop(
                    DtoCreateProject(
                      minStudentNumber: minSize!,
                      maxStudentNumber: maxSize!,
                    ),
                  );
                }
              : null,
          child: Text(editing ? "Save" : "Create project"),
        ),
      ],
    );
  }
}
