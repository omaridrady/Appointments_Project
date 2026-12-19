import 'package:flutter/material.dart';

class OfficeHourCard extends StatelessWidget {
  final int day;
  final String startTime;
  final String endTime;
  final int? slotDuration;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  const OfficeHourCard({
    super.key,
    required this.day,
    required this.startTime,
    required this.endTime,
    required this.slotDuration,
    this.onEdit,
    this.onDelete,
  });

  String _formatTime(BuildContext context, String value) {
    final parts = value.split(':');
    if (parts.length < 2) return value;

    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null ||
        minute == null ||
        hour < 0 ||
        hour > 23 ||
        minute < 0 ||
        minute > 59) {
      return value;
    }

    return MaterialLocalizations.of(context)
        .formatTimeOfDay(
          TimeOfDay(hour: hour, minute: minute),
          alwaysUse24HourFormat: false,
        )
        .toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: color.surface,
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              SizedBox(
                width: 44,
                height: 44,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.primaryContainer,
                  ),
                  child: Center(
                    child: Text(
                      _getDayString(day),
                      style: text.bodySmall?.copyWith(
                        color: color.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${_formatTime(context, startTime)} – ${_formatTime(context, endTime)}",
                      style: text.bodyMedium?.copyWith(fontSize: 14),
                    ),
                    if (slotDuration != null) ...[
                      const SizedBox(height: 3),
                      Text("$slotDuration min slots", style: text.bodySmall),
                    ],
                  ],
                ),
              ),
              IconButton(
                onPressed: onEdit,
                tooltip: "Edit office hour",
                icon: Icon(
                  Icons.edit_outlined,
                  size: 21,
                  color: onEdit == null
                      ? color.onSurfaceVariant.withValues(alpha: 0.4)
                      : color.onPrimaryContainer,
                ),
              ),
              IconButton(
                onPressed: onDelete,
                tooltip: "Delete office hour",
                icon: Icon(
                  Icons.delete_outline_rounded,
                  size: 21,
                  color: onDelete == null
                      ? color.onSurfaceVariant.withValues(alpha: 0.4)
                      : color.error,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getDayString(int day) {
    List<String> days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
    return days[day];
  }
}
