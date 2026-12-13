import 'package:appointments_projects_app/models/dto_office_hour.dart';
import 'package:flutter/material.dart';

class AddOfficeHourDialog extends StatefulWidget {
  const AddOfficeHourDialog({super.key});

  @override
  State<AddOfficeHourDialog> createState() => _AddOfficeHourDialogState();
}

class _AddOfficeHourDialogState extends State<AddOfficeHourDialog> {
  int? day;
  TimeOfDay? startTime;
  TimeOfDay? endTime;
  String? error;
  List<String> days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];

  Future<TimeOfDay?> _pickTime(TimeOfDay initialTime) {
    return showTimePicker(context: context, initialTime: initialTime);
  }

  String _toApi(TimeOfDay time) {
    return "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}:00";
  }

  int _toMin(TimeOfDay time) => time.hour * 60 + time.minute;

  void _submit() {
    if (day == null || startTime == null || endTime == null) {
      setState(() {
        error = "Choose a day, start time and end time";
      });
      return;
    }
    if (_toMin(startTime!) >= _toMin(endTime!)) {
      setState(() {
        error = "Start time must be before end time";
      });

      return;
    }
    Navigator.pop(
      context,
      DtoOfficeHour(
        id: 0,
        day: day!,
        startTime: _toApi(startTime!),
        endTime: _toApi(endTime!),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;

    return AlertDialog(
      backgroundColor: color.surface,
      title: Text(error == null ? "Add office hour" : error!),
      content: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<int>(
              initialValue: day,
              hint: Text("Day"),
              items: List.generate(
                7,
                (i) => DropdownMenuItem(value: i, child: Text(days[i])),
              ),
              onChanged: (value) => setState(() {
                day = value;
              }),
            ),
            SizedBox(width: 5),
            OutlinedButton.icon(
              icon: Icon(Icons.schedule),
              label: Text(
                startTime == null ? "Start Time" : startTime!.format(context),
              ),
              onPressed: () async {
                final picked = await _pickTime(
                  startTime ?? TimeOfDay(hour: 8, minute: 0),
                );
                if (picked != null) setState(() => startTime = picked);
              },
            ),
            SizedBox(width: 5),
            OutlinedButton.icon(
              icon: Icon(Icons.schedule),
              label: Text(
                endTime == null ? "End Time" : endTime!.format(context),
              ),
              onPressed: () async {
                final picked = await _pickTime(
                  endTime ?? TimeOfDay(hour: 9, minute: 0),
                );
                if (picked != null) setState(() => endTime = picked);
              },
            ),
          ],
        ),
      ),

      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text("Cancel"),
        ),
        ElevatedButton(onPressed: _submit, child: Text("Add")),
      ],
    );
  }
}
