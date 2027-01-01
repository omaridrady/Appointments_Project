import 'package:flutter/material.dart';

typedef CancellationDetails = ({String? reason});

/// Asks before cancelling. Returns null if the user keeps the appointment.
/// The professor must write a reason; the student or guest doesn't.
Future<CancellationDetails?> showCancelAppointmentDialog(
  BuildContext context, {
  required bool isProfessor,
}) {
  final color = Theme.of(context).colorScheme;
  String reason = "";

  return showDialog<CancellationDetails>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        scrollable: true,
        backgroundColor: color.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text("Cancel appointment?"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isProfessor
                  ? "Enter the reason for cancelling this appointment."
                  : "Are you sure you want to cancel this appointment?",
            ),
            if (isProfessor) ...[
              const SizedBox(height: 16),
              TextField(
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: "Cancellation reason *",
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  setDialogState(() => reason = value.trim());
                },
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("Keep appointment"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: color.error,
              foregroundColor: color.onError,
            ),
            onPressed: isProfessor && reason.isEmpty
                ? null
                : () => Navigator.pop<CancellationDetails>(dialogContext, (
                    reason: isProfessor ? reason : null,
                  )),
            child: const Text("Cancel appointment"),
          ),
        ],
      ),
    ),
  );
}
