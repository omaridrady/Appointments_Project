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

    final initials = student.name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: color.surfaceContainer,
      elevation: 2,
      shadowColor: color.shadow.withValues(alpha: 0.16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: color.outlineVariant.withValues(alpha: 0.65)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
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
                const SizedBox(width: 12),
                Expanded(child: Text(student.name, style: text.titleMedium)),
              ],
            ),

            if (message != null && message!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                message!,
                style: text.bodySmall?.copyWith(color: color.onSurfaceVariant),
              ),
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
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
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
