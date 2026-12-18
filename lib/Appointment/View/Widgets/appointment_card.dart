import 'package:flutter/material.dart';
import 'package:appointments_projects_app/models/dto_appointment.dart';
import 'package:appointments_projects_app/Appointment/Data/project_team_mock_data.dart';

class AppointmentCard extends StatelessWidget {
  final DtoAppointment appointment;
  final bool showCancel;
  final bool isCancelling;
  final VoidCallback? onCancel;
  final bool showAttendee;
  final int? noShowCount;
  final bool showAttendanceActions;
  final bool isMarkingAttendance;
  final VoidCallback? onAttended;
  final VoidCallback? onNoShow;
  const AppointmentCard({
    super.key,
    required this.appointment,
    this.showCancel = false,
    this.isCancelling = false,
    this.onCancel,
    this.showAttendee = false,
    this.noShowCount,
    this.showAttendanceActions = false,
    this.isMarkingAttendance = false,
    this.onAttended,
    this.onNoShow,
  });
  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final projectTeam = ProjectTeamMockData.getTeamById(appointment.teamId);

    final localizations = MaterialLocalizations.of(context);

    final date = localizations.formatMediumDate(appointment.startTime);

    final time = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(appointment.startTime),
    );
    final displayName = showAttendee
        ? (appointment.userId ?? "Unknown user")
        : appointment.professorName;

    final initials = displayName
        .replaceFirst('Dr. ', '')
        .split(' ')
        .where((name) => name.isNotEmpty)
        .take(2)
        .map((name) => name[0].toUpperCase())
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
                  child: Text(initials),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(displayName, style: text.bodyMedium),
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
            Text("$date · $time", style: text.titleMedium),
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
                  child: Text(appointment.location, style: text.bodySmall),
                ),
              ],
            ),
            if (appointment.status == AppointmentStatus.cancelled &&
                (appointment.cancellationReason?.isNotEmpty ?? false)) ...[
              const SizedBox(height: 8),
              Text(
                "Cancellation reason: ${appointment.cancellationReason!}",
                style: text.bodySmall?.copyWith(color: color.onSurfaceVariant),
              ),
            ],
            if (appointment.status == AppointmentStatus.attended ||
                appointment.status == AppointmentStatus.noShow) ...[
              const SizedBox(height: 8),
              Text(
                appointment.status == AppointmentStatus.attended
                    ? "Attended"
                    : "No-show",
                style: text.bodyMedium?.copyWith(
                  color: appointment.status == AppointmentStatus.attended
                      ? color.primary
                      : color.error,
                ),
              ),
            ],

            if (noShowCount != null) ...[
              const SizedBox(height: 8),
              Text("Student no-shows: $noShowCount", style: text.bodySmall),
            ],

            if (showAttendanceActions) ...[
              const SizedBox(height: 12),

              if (isMarkingAttendance)
                const Center(child: Text("Saving attendance..."))
              else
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
                  onPressed: isCancelling ? null : onCancel,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: color.primary,
                    side: BorderSide(color: color.outline),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    isCancelling ? "Cancelling..." : "Cancel appointment",
                  ),
                ),
              ),
            ],
            if (appointment.meetingType == MeetingType.project) ...[
              const SizedBox(height: 8),
              Text(
                projectTeam == null
                    ? "Project meeting"
                    : "Project meeting · ${projectTeam.name}",
                style: text.bodySmall?.copyWith(color: color.primary),
              ),

              if (projectTeam != null)
                Text(projectTeam.courseName, style: text.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}
