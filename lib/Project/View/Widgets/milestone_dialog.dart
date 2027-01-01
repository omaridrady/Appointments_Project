import 'package:flutter/material.dart';
import 'package:appointments_projects_app/Helpers/date_label.dart';
import 'package:appointments_projects_app/models/dto_create_milestone.dart';
import 'package:appointments_projects_app/models/dto_milestone.dart';

Future<DtoCreateMilestone?> showMilestoneDialog(
  BuildContext context, {
  DtoMilestone? milestone,
}) {
  return showDialog<DtoCreateMilestone>(
    context: context,
    builder: (_) => _MilestoneForm(milestone: milestone),
  );
}

class _MilestoneForm extends StatefulWidget {
  final DtoMilestone? milestone;

  const _MilestoneForm({this.milestone});

  @override
  State<_MilestoneForm> createState() => _MilestoneFormState();
}

class _MilestoneFormState extends State<_MilestoneForm> {
  late String name;
  late String description;

  DateTime? deadLine;

  @override
  void initState() {
    super.initState();

    name = widget.milestone?.name ?? "";
    description = widget.milestone?.description ?? "";
    deadLine = widget.milestone?.deadLine.toLocal();
  }

  bool get validDeadline {
    final deadline = deadLine;

    if (deadline == null) return false;

    final original = widget.milestone?.deadLine;

    return deadline.isAfter(DateTime.now()) ||
        (original != null && original.isAtSameMomentAs(deadline));
  }

  bool get isValid =>
      name.trim().isNotEmpty && description.trim().isNotEmpty && validDeadline;

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final today = DateUtils.dateOnly(now);
    final lastDate = DateTime(now.year + 10, 12, 31);
    final date = deadLine == null ? today : DateUtils.dateOnly(deadLine!);

    final initialDate = date.isBefore(today) || date.isAfter(lastDate)
        ? today
        : date;

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: today,
      lastDate: lastDate,
    );

    if (selectedDate == null || !mounted) return;

    final selectedTime = await showTimePicker(
      context: context,
      initialTime: deadLine == null
          ? const TimeOfDay(hour: 23, minute: 59)
          : TimeOfDay.fromDateTime(deadLine!),
    );

    if (selectedTime == null || !mounted) return;

    setState(() {
      deadLine = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        selectedTime.hour,
        selectedTime.minute,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final editing = widget.milestone != null;
    final deadline = deadLine;

    final deadlineLabel = deadline == null
        ? "Select date and time"
        : "${dateLabel(deadline, short: true)} · "
              "${TimeOfDay.fromDateTime(deadline).format(context).toLowerCase()}";

    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      backgroundColor: colors.surfaceContainer,
      surfaceTintColor: Colors.transparent,

      title: Text(
        editing ? "Edit phase" : "Add phase",
        style: theme.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),

      content: SizedBox(
        width: 390,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text("Phase title", style: theme.textTheme.titleSmall),

            const SizedBox(height: 6),

            TextFormField(
              initialValue: name,
              decoration: const InputDecoration(
                hintText: "Enter phase title",
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() => name = value);
              },
            ),

            const SizedBox(height: 14),

            Text("Description", style: theme.textTheme.titleSmall),

            const SizedBox(height: 6),

            TextFormField(
              initialValue: description,
              minLines: 2,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: "Describe the required work",
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() => description = value);
              },
            ),

            const SizedBox(height: 14),

            Text("Deadline", style: theme.textTheme.titleSmall),

            const SizedBox(height: 6),

            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                side: BorderSide(color: colors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _pickDeadline,
              icon: const Icon(Icons.calendar_month_outlined),
              label: Text(deadlineLabel),
            ),

            if (deadline != null && !validDeadline)
              Text(
                "The deadline must be in the future",
                style: theme.textTheme.bodySmall?.copyWith(color: colors.error),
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
          onPressed: isValid
              ? () {
                  Navigator.of(context).pop(
                    DtoCreateMilestone(
                      name: name.trim(),
                      description: description.trim(),
                      deadLine: deadLine!,
                    ),
                  );
                }
              : null,
          child: Text(editing ? "Save" : "Add phase"),
        ),
      ],
    );
  }
}
