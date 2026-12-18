import 'package:flutter/material.dart';
import 'package:appointments_projects_app/models/dto_prof.dart';
import 'package:appointments_projects_app/models/dto_appointment_slot.dart';
import 'package:appointments_projects_app/models/dto_appointment.dart';
import 'package:appointments_projects_app/models/user_type.dart';
import 'package:appointments_projects_app/Appointment/Data/project_team_mock_data.dart';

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

typedef BookingDetails = ({
  MeetingType meetingType,
  String? teamId,
  BookingPurpose purpose,
  String? note,
});

Future<BookingDetails?> showBookingPurposeDialog(
  BuildContext context, {
  required DtoProf professor,
  required DtoAppointmentSlot slot,
  required enUserType userType,
  required String userId,
}) {
  return showDialog<BookingDetails>(
    context: context,
    builder: (_) => _BookingForm(
      professor: professor,
      slot: slot,
      userType: userType,
      userId: userId,
    ),
  );
}

class _BookingForm extends StatefulWidget {
  final DtoProf professor;
  final DtoAppointmentSlot slot;
  final enUserType userType;
  final String userId;

  const _BookingForm({
    required this.professor,
    required this.slot,
    required this.userType,
    required this.userId,
  });

  @override
  State<_BookingForm> createState() => _BookingFormState();
}

class _BookingFormState extends State<_BookingForm> {
  MeetingType? meetingType;
  BookingPurpose? purpose;
  String? teamId;
  String note = "";

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final locale = MaterialLocalizations.of(context);

    final professor = widget.professor;
    final slot = widget.slot;

    final isStudent = widget.userType == enUserType.student;

    final selectedType = isStudent ? meetingType : MeetingType.general;

    final isProject = selectedType == MeetingType.project;

    final selectedPurpose = isProject ? BookingPurpose.project : purpose;

    final teams = ProjectTeamMockData.getTeamsForStudent(
      userId: widget.userId,
      professorId: professor.id,
    );

    final minutes = slot.endTime.difference(slot.startTime).inMinutes;

    final initials = professor.name
        .replaceFirst('Dr. ', '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((name) => name.isNotEmpty)
        .take(2)
        .map((name) => name[0].toUpperCase())
        .join();

    String time(DateTime date) => locale.formatTimeOfDay(
      TimeOfDay.fromDateTime(date.toLocal()),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );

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
      title: Text("Confirm appointment", style: theme.textTheme.titleLarge),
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
                    locale.formatMediumDate(slot.startTime.toLocal()),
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

            Text("Meeting type", style: theme.textTheme.titleSmall),

            const SizedBox(height: 6),

            if (isStudent)
              DropdownButtonFormField<MeetingType>(
                isExpanded: true,
                initialValue: meetingType,
                hint: const Text("Select meeting type"),
                items: const [
                  DropdownMenuItem(
                    value: MeetingType.general,
                    child: Text("General meeting"),
                  ),
                  DropdownMenuItem(
                    value: MeetingType.project,
                    child: Text("Project meeting"),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    meetingType = value;
                    teamId = null;
                    purpose = null;
                  });
                },
              )
            else
              const Text("General meeting"),

            if (isProject) ...[
              const SizedBox(height: 16),

              Text("Project team *", style: theme.textTheme.titleSmall),

              const SizedBox(height: 6),

              if (teams.isEmpty)
                Text(
                  "You do not have a project team with this professor.",
                  style: TextStyle(color: colors.error),
                )
              else
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: teamId,
                  hint: const Text("Select project team"),
                  items: teams.map((team) {
                    return DropdownMenuItem(
                      value: team.id,
                      child: Text(
                        "${team.courseName} · ${team.name}",
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => teamId = value);
                  },
                ),
            ],

            if (selectedType == MeetingType.general) ...[
              const SizedBox(height: 16),

              Text("Meeting purpose *", style: theme.textTheme.titleSmall),

              const SizedBox(height: 6),

              DropdownButtonFormField<BookingPurpose>(
                isExpanded: true,
                initialValue: purpose,
                hint: const Text("Select meeting purpose"),
                items: BookingPurpose.values
                    .where((item) => item != BookingPurpose.project)
                    .map(
                      (item) => DropdownMenuItem(
                        value: item,
                        child: Text(item.label),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() => purpose = value);
                },
              ),
            ],

            const SizedBox(height: 14),

            Text("Notes (optional)", style: theme.textTheme.titleSmall),

            const SizedBox(height: 6),

            TextField(
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: "Add details...",
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => note = value,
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
              selectedType == null ||
                  selectedPurpose == null ||
                  (isProject && teamId == null)
              ? null
              : () {
                  final trimmed = note.trim();

                  Navigator.of(context).pop<BookingDetails>((
                    meetingType: selectedType,
                    teamId: isProject ? teamId : null,
                    purpose: selectedPurpose,
                    note: trimmed.isEmpty ? null : trimmed,
                  ));
                },
          child: const Text("Confirm booking"),
        ),
      ],
    );
  }
}
