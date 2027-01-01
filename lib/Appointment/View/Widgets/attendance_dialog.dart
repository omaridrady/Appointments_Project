import 'package:flutter/material.dart';

/// Asks before marking an appointment as attended or no-show.
Future<bool> showAttendanceDialog(
  BuildContext context, {
  required bool isAttended,
}) async {
  final color = Theme.of(context).colorScheme;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: color.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(isAttended ? "Mark as attended?" : "Mark as no-show?"),
      content: const Text("This can't be changed later."),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: isAttended ? color.primary : color.error,
            foregroundColor: isAttended ? color.onPrimary : color.onError,
          ),
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(isAttended ? "Attended" : "No-show"),
        ),
      ],
    ),
  );

  return confirmed ?? false;
}
