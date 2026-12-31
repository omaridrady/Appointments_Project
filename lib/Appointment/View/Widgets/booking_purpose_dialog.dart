import 'package:flutter/material.dart';
import 'package:appointments_projects_app/Helpers/date_label.dart';
import 'package:appointments_projects_app/models/dto_prof.dart';
import 'package:appointments_projects_app/models/dto_slots.dart';

enum BookingPurpose {
  course('Course inquiry'),
  assignment('Assignment discussion'),
  exam('Exam review'),
  advising('Academic advising'),
  project('Project discussion'),
  other('Other');

  const BookingPurpose(this.label);

  final String label;
}

typedef BookingDetails = ({BookingPurpose purpose, String? note});

Future<BookingDetails?> showBookingPurposeDialog(
  BuildContext context, {
  required DtoProf professor,
  required DtoSlots slot,
}) {
  return showDialog<BookingDetails>(
    context: context,
    builder: (_) => _BookingForm(professor: professor, slot: slot),
  );
}

class _BookingForm extends StatefulWidget {
  final DtoProf professor;
  final DtoSlots slot;

  const _BookingForm({required this.professor, required this.slot});

  @override
  State<_BookingForm> createState() => _BookingFormState();
}

class _BookingFormState extends State<_BookingForm> {
  BookingPurpose? purpose;
  String note = "";

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final locale = MaterialLocalizations.of(context);

    final professor = widget.professor;
    final slot = widget.slot;

    final minutes = slot.endTime.difference(slot.startTime).inMinutes;

    final initials = professor.name
        .replaceFirst('Dr. ', '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((name) => name.isNotEmpty)
        .take(2)
        .map((name) => name[0].toUpperCase())
        .join();

    String time(DateTime date) => locale
        .formatTimeOfDay(TimeOfDay.fromDateTime(date.toLocal()))
        .toLowerCase();

    Widget detail(IconData icon, String value) {
      return Row(
        children: [
          Icon(icon, color: colors.primary, size: 19),
          const SizedBox(width: 8),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
        ],
      );
    }

    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      title: const Text("Confirm appointment"),
      contentPadding: const EdgeInsets.fromLTRB(20, 16, 20, 8),

      content: SizedBox(
        width: 390,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: colors.primaryContainer,
                  foregroundColor: colors.onPrimaryContainer,
                  child: Text(initials),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    professor.name,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.07),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  detail(
                    Icons.calendar_today_outlined,
                    dateLabel(slot.startTime.toLocal(), short: true),
                  ),
                  const SizedBox(height: 10),
                  detail(
                    Icons.schedule,
                    '${time(slot.startTime)} – ${time(slot.endTime)} · $minutes min',
                  ),
                  const SizedBox(height: 10),
                  detail(Icons.location_on_outlined, professor.officeLocation),
                ],
              ),
            ),

            const SizedBox(height: 16),

            Text("Meeting purpose *", style: theme.textTheme.titleSmall),

            const SizedBox(height: 6),

            DropdownButtonFormField<BookingPurpose>(
              isExpanded: true,
              initialValue: purpose,
              hint: const Text("Select meeting purpose"),
              items: BookingPurpose.values
                  .map(
                    (item) =>
                        DropdownMenuItem(value: item, child: Text(item.label)),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() => purpose = value);
              },
            ),

            const SizedBox(height: 14),

            Text(
              purpose == BookingPurpose.other
                  ? "Meeting reason *"
                  : "Notes (optional)",
              style: theme.textTheme.titleSmall,
            ),

            const SizedBox(height: 6),

            TextField(
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: "Add details...",
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => setState(() => note = value),
            ),
          ],
        ),
      ),

      actionsOverflowButtonSpacing: 6,
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text("Cancel"),
        ),

        FilledButton(
          onPressed:
              purpose == null ||
                  (purpose == BookingPurpose.other && note.trim().isEmpty)
              ? null
              : () {
                  final trimmed = note.trim();

                  Navigator.of(context).pop<BookingDetails>((
                    purpose: purpose!,
                    note: trimmed.isEmpty ? null : trimmed,
                  ));
                },
          child: const Text("Confirm booking"),
        ),
      ],
    );
  }
}
