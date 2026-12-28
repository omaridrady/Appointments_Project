import 'package:flutter/material.dart';

Future<String?> showCreateTeamDialog(
  BuildContext context, {
  required String courseName,
  required bool hasPostedRequest,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _CreateTeamForm(
      courseName: courseName,
      hasPostedRequest: hasPostedRequest,
    ),
  );
}

class _CreateTeamForm extends StatefulWidget {
  final String courseName;
  final bool hasPostedRequest;

  const _CreateTeamForm({
    required this.courseName,
    required this.hasPostedRequest,
  });

  @override
  State<_CreateTeamForm> createState() => _CreateTeamFormState();
}

class _CreateTeamFormState extends State<_CreateTeamForm> {
  String name = "";

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      title: Text("Create a team", style: theme.textTheme.titleLarge),
      content: SizedBox(
        width: 390,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.courseName, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              "You will become the team leader.",
              style: theme.textTheme.bodySmall,
            ),
            if (widget.hasPostedRequest) ...[
              const SizedBox(height: 12),
              Text(
                "Your posted request will be removed when you create a team.",
                style: theme.textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 16),
            Text("Team name *", style: theme.textTheme.titleSmall),
            const SizedBox(height: 6),
            TextField(
              maxLength: 100,
              decoration: const InputDecoration(
                hintText: "Enter team name",
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() => name = value);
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
          onPressed: name.trim().isEmpty || name.trim().length > 100
              ? null
              : () => Navigator.of(context).pop(name.trim()),
          child: const Text("Create"),
        ),
      ],
    );
  }
}
