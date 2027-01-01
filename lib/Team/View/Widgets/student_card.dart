import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Team/Bloc/member_search_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/member_search_event.dart';
import 'package:appointments_projects_app/Team/Bloc/member_search_state.dart';
import 'package:appointments_projects_app/models/dto_student_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class StudentCard extends StatelessWidget {
  final DtoStudentSearch student;
  final String? message; // only for the students who posted a request

  const StudentCard({super.key, required this.student, this.message});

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

            const SizedBox(height: 12),

            BlocBuilder<MemberSearchBloc, MemberSearchState>(
              builder: (context, state) {
                final isInvited = state.invitedIds.contains(student.id);
                final isInviting = state.invitingId == student.id;
                final isBusy = state.inviteStatus == enStatus.loading;

                return SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: isInvited || isBusy
                        ? null
                        : () => context.read<MemberSearchBloc>().add(
                            InviteStudent(studentId: student.id),
                          ),
                    icon: isInviting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            isInvited
                                ? Icons.check_circle_outline
                                : Icons.person_add_outlined,
                          ),
                    label: Text(isInvited ? "Invitation sent" : "Invite"),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
