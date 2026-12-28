import 'package:flutter/material.dart';
import 'package:appointments_projects_app/models/dto_student_search.dart';

class StudentCard extends StatelessWidget {
  final DtoStudentSearch student;
  final String? message;

  final VoidCallback? onInvite;
  final bool invitationSent;
  final bool isInviting;
  final bool invitationBusy;

  const StudentCard({
    super.key,
    required this.student,
    this.message,
    this.onInvite,
    this.invitationSent = false,
    this.isInviting = false,
    this.invitationBusy = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Card(
      color: color.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: color.primaryContainer,
                  foregroundColor: color.onPrimaryContainer,
                  child: const Icon(Icons.person_outline),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(student.name, style: text.titleMedium)),
              ],
            ),

            if (message != null && message!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(message!, style: text.bodyMedium),
            ],

            const SizedBox(height: 12),

            if (student.skills.isEmpty)
              Text("No skills added", style: text.bodySmall)
            else
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: student.skills
                    .map((skill) => Chip(label: Text(skill.name)))
                    .toList(),
              ),

            if (onInvite != null) ...[
              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: invitationSent || invitationBusy || isInviting
                      ? null
                      : onInvite,

                  icon: isInviting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          invitationSent
                              ? Icons.check_circle_outline
                              : Icons.person_add_outlined,
                        ),

                  label: Text(
                    invitationSent
                        ? "Invitation sent"
                        : isInviting
                        ? "Sending..."
                        : "Invite",
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
