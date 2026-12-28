import 'package:flutter/material.dart';

Future<String?> showPostSkillsDialog(
  BuildContext context, {
  required String courseName,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _PostSkillsForm(courseName: courseName),
  );
}

class _PostSkillsForm extends StatefulWidget {
  final String courseName;

  const _PostSkillsForm({required this.courseName});

  @override
  State<_PostSkillsForm> createState() => _PostSkillsFormState();
}

class _PostSkillsFormState extends State<_PostSkillsForm> {
  String message = "";

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      title: Text("Post your skills", style: theme.textTheme.titleLarge),
      contentPadding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      content: SizedBox(
        width: 390,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.courseName, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              "Your profile skills will be included with your request.",
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            Text("Message *", style: theme.textTheme.titleSmall),
            const SizedBox(height: 6),
            TextField(
              minLines: 2,
              maxLines: 4,
              maxLength: 500,
              decoration: const InputDecoration(
                hintText: "Write a short message...",
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() => message = value);
              },
            ),
          ],
        ),
      ),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text("Cancel"),
        ),
        FilledButton(
          onPressed: message.trim().isEmpty || message.trim().length > 500
              ? null
              : () {
                  Navigator.of(context).pop(message.trim());
                },
          child: const Text("Post"),
        ),
      ],
    );
  }
}
