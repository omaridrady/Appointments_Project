import 'package:flutter/material.dart';

/// Asks the user before an important action. Returns true if they confirm.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String actionLabel,
  bool destructive = true, // a red button
}) async {
  final theme = Theme.of(context);
  final color = theme.colorScheme;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      scrollable: true,
      backgroundColor: color.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      title: Text(
        title,
        style: theme.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text("Cancel"),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: destructive ? color.error : color.primary,
            foregroundColor: destructive ? color.onError : color.onPrimary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(actionLabel),
        ),
      ],
    ),
  );

  return confirmed ?? false;
}
