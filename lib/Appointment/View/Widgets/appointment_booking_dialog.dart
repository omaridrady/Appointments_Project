import 'package:flutter/material.dart';
import 'package:appointments_projects_app/models/dto_prof.dart';
import 'package:appointments_projects_app/models/dto_appointment_slot.dart';

Future<String?> showGeneralAppointmentDialog(
  BuildContext context, {
  required DtoProf professor,
  required DtoAppointmentSlot slot,
}) {
  String reason = "";

  final localizations = MaterialLocalizations.of(context);

  final date = localizations.formatMediumDate(slot.startTime);

  final start = localizations.formatTimeOfDay(
    TimeOfDay.fromDateTime(slot.startTime),
  );

  final end = localizations.formatTimeOfDay(
    TimeOfDay.fromDateTime(slot.endTime),
  );

  return showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      scrollable: true,
      title: const Text("Confirm appointment"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(professor.name, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(date),
          Text("$start – $end"),
          Text(professor.officeLocation),
          const SizedBox(height: 16),
          const Text("General meeting"),
          const SizedBox(height: 12),
          TextField(
            maxLines: 3,
            onChanged: (value) => reason = value,
            decoration: const InputDecoration(
              labelText: "Note (optional)",
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text("Cancel"),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, reason.trim()),
          child: const Text("Confirm booking"),
        ),
      ],
    ),
  );
}
