import 'package:appointments_projects_app/models/dto_office_hour.dart';
import 'package:flutter/material.dart';

class AddOfficeHourDialog extends StatefulWidget {
  final DtoOfficeHour? initialOfficeHour;

  const AddOfficeHourDialog({super.key, this.initialOfficeHour});

  @override
  State<AddOfficeHourDialog> createState() => _AddOfficeHourDialogState();
}

class _AddOfficeHourDialogState extends State<AddOfficeHourDialog> {
  int? day;
  TimeOfDay? startTime;
  TimeOfDay? endTime;
  String? error;
  static const days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];

  @override
  void initState() {
    super.initState();
    final officeHour = widget.initialOfficeHour;
    if (officeHour != null) {
      day = officeHour.day;
      startTime = _parseTime(officeHour.startTime);
      endTime = _parseTime(officeHour.endTime);
    }
  }

  TimeOfDay? _parseTime(String value) {
    final parts = value.split(':');
    if (parts.length < 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null ||
        minute == null ||
        hour < 0 ||
        hour > 23 ||
        minute < 0 ||
        minute > 59) {
      return null;
    }
    return TimeOfDay(hour: hour, minute: minute);
  }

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
        id: widget.initialOfficeHour?.id ?? 0,
        day: day!,
        startTime: _toApi(startTime!),
        endTime: _toApi(endTime!),
      ),
    );
  }

  Widget _dayPicker(BuildContext context) {
    final color = Theme.of(context).colorScheme;

    return Row(
      children: List.generate(days.length, (index) {
        final selected = day == index;
        final shape = RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: selected ? color.primary : color.outlineVariant,
          ),
        );

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(left: index == 0 ? 0 : 4),
            child: SizedBox(
              height: 48,
              child: Semantics(
                selected: selected,
                button: true,
                child: Material(
                  shape: shape,
                  color: selected ? color.primary : color.surfaceContainer,
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    customBorder: shape,
                    onTap: () => setState(() {
                      day = index;
                      error = null;
                    }),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            days[index],
                            style: TextStyle(
                              color: selected
                                  ? color.onPrimary
                                  : color.onSurface,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _timeField({
    required String label,
    required TimeOfDay? value,
    required TimeOfDay initialTime,
    required ValueChanged<TimeOfDay> onChanged,
  }) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;
    final formatted = value == null
        ? "Select time"
        : value.format(context).toLowerCase();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: color.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: color.onSurface,
            minimumSize: const Size.fromHeight(48),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            side: BorderSide(color: color.primary),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () async {
            final picked = await _pickTime(value ?? initialTime);
            if (!mounted || picked == null) return;
            setState(() {
              onChanged(picked);
              error = null;
            });
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.schedule, color: color.primary, size: 18),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  formatted,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: value == null
                        ? color.onSurfaceVariant
                        : color.onSurface,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;

    return AlertDialog(
      backgroundColor: color.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      actionsPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      scrollable: true,
      title: Text(
        widget.initialOfficeHour == null
            ? "Add office hour"
            : "Edit office hour",
        style: theme.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      content: SizedBox(
        width: 340,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              "Day",
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            _dayPicker(context),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _timeField(
                    label: "Start time",
                    value: startTime,
                    initialTime: const TimeOfDay(hour: 8, minute: 0),
                    onChanged: (value) => startTime = value,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _timeField(
                    label: "End time",
                    value: endTime,
                    initialTime: const TimeOfDay(hour: 9, minute: 0),
                    onChanged: (value) => endTime = value,
                  ),
                ),
              ],
            ),
            if (error != null) ...[
              const SizedBox(height: 12),
              Text(
                error!,
                style: theme.textTheme.bodySmall?.copyWith(color: color.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(100, 48),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: _submit,
          child: Text(widget.initialOfficeHour == null ? "Add" : "Save"),
        ),
      ],
    );
  }
}
