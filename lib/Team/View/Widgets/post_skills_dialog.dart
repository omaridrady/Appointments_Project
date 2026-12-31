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
      backgroundColor: colors.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      title: Text(
        "Post team request",
        style: theme.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: colors.onSurface,
        ),
      ),
      contentPadding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      content: SizedBox(
        width: 390,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.courseName, style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            Text(
              "Includes your profile skills.",
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            TextField(
              minLines: 2,
              maxLines: 4,
              maxLength: 500,
              decoration: const InputDecoration(
                labelText: "Message",
                alignLabelWithHint: true,
                counterText: "",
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
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text("Cancel"),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: message.trim().isEmpty || message.trim().length > 500
              ? null
              : () {
                  Navigator.of(context).pop(message.trim());
                },
          child: const Text("Post request"),
        ),
      ],
    );
  }
}
