import 'package:flutter/material.dart';
import 'package:appointments_projects_app/Helpers/date_label.dart';
import 'package:appointments_projects_app/models/dto_appointment.dart';

class AppointmentCard extends StatelessWidget {
  final DtoAppointment appointment;
  final bool showCancel;
  final VoidCallback? onCancel;
  final bool showAttendee;
  final bool showAttendanceActions;
  final VoidCallback? onAttended;
  final VoidCallback? onNoShow;
  const AppointmentCard({
    super.key,
    required this.appointment,
    this.showCancel = false,
    this.onCancel,
    this.showAttendee = false,
    this.showAttendanceActions = false,
    this.onAttended,
    this.onNoShow,
  });
  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final start = appointment.startTime.toLocal();
    final end = appointment.endTime.toLocal();

    String time(DateTime date) =>
        TimeOfDay.fromDateTime(date).format(context).toLowerCase();

    // The professor sees who booked; the student or guest sees the professor.
    final student = appointment.student;
    final guest = appointment.guest;
    final visitorName = student?.name ?? guest?.name ?? "Unknown visitor";
    final name = (showAttendee ? visitorName : appointment.profName).trim();
    final prefix = RegExp(r'^Dr\.?\s+', caseSensitive: false);
    final displayName = showAttendee || prefix.hasMatch(name) || name.isEmpty
        ? name
        : "Dr. $name";

    final initials = name
        .replaceFirst(prefix, "")
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: color.surfaceContainer,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: color.primaryContainer,
                  foregroundColor: color.onPrimaryContainer,
                  child: Text(initials.isEmpty ? "?" : initials),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(displayName, style: text.bodyMedium),
                      if (showAttendee && student != null)
                        Text(
                          "${student.educationLevel.name} student, GPA ${student.gpa}",
                          style: text.bodySmall,
                        ),
                      if (showAttendee && guest != null)
                        Text("Guest, ${guest.phone}", style: text.bodySmall),
                      Text(appointment.reason, style: text.bodySmall),
                      if (appointment.note?.trim().isNotEmpty ?? false) ...[
                        const SizedBox(height: 4),
                        Text(
                          appointment.note!,
                          style: text.bodySmall?.copyWith(
                            color: color.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(dateLabel(start, short: true), style: text.bodySmall),
            const SizedBox(height: 4),
            Text("${time(start)} – ${time(end)}", style: text.titleMedium),
            if (appointment.officeLocation.isNotEmpty) ...[
              const SizedBox(height: 5),
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 18,
                    color: color.onSurfaceVariant,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      appointment.officeLocation,
                      style: text.bodySmall,
                    ),
                  ),
                ],
              ),
            ],
            if (appointment.status == enAppointmentStatus.cancelled &&
                (appointment.cancellationReason?.isNotEmpty ?? false)) ...[
              const SizedBox(height: 8),
              Text(
                "Cancellation reason: ${appointment.cancellationReason!}",
                style: text.bodySmall?.copyWith(color: color.onSurfaceVariant),
              ),
            ],
            if (appointment.status == enAppointmentStatus.attended ||
                appointment.status == enAppointmentStatus.noShow) ...[
              const SizedBox(height: 8),
              Text(
                appointment.status == enAppointmentStatus.attended
                    ? "Attended"
                    : "No-show",
                style: text.bodyMedium?.copyWith(
                  color: appointment.status == enAppointmentStatus.attended
                      ? color.primary
                      : color.error,
                ),
              ),
            ],

            if (showAttendanceActions) ...[
              const SizedBox(height: 12),

              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: onAttended,
                    icon: const Icon(Icons.check),
                    label: const Text("Attended"),
                  ),
                  OutlinedButton.icon(
                    onPressed: onNoShow,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: color.error,
                    ),
                    icon: const Icon(Icons.block),
                    label: const Text("No-show"),
                  ),
                ],
              ),
            ],
            if (showCancel) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton(
                  onPressed: onCancel,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: color.primary,
                    side: BorderSide(color: color.outline),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text("Cancel appointment"),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
