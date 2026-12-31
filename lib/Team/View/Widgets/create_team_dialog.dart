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
      backgroundColor: colors.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      title: Text(
        "Create team",
        style: theme.textTheme.headlineSmall?.copyWith(
          color: colors.onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
      content: SizedBox(
        width: 390,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.courseName,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            if (widget.hasPostedRequest) ...[
              const SizedBox(height: 12),
              Text(
                "Your posted request will be removed.",
                style: theme.textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 16),
            TextField(
              maxLength: 100,
              decoration: const InputDecoration(
                labelText: "Team name",
                counterText: "",
              ),
              onChanged: (value) {
                setState(() => name = value);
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
          onPressed: name.trim().isEmpty || name.trim().length > 100
              ? null
              : () => Navigator.of(context).pop(name.trim()),
          child: const Text("Create team"),
        ),
      ],
    );
  }
}
