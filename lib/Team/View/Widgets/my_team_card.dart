import 'package:flutter/material.dart';
import 'package:appointments_projects_app/models/dto_team.dart';

class MyTeamCard extends StatelessWidget {
  final DtoTeam team;
  final String userId;
  final VoidCallback? onFindMember;
  const MyTeamCard({
    super.key,
    required this.team,
    required this.userId,
    this.onFindMember,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final memberCount = team.members.length;
    final validSize =
        memberCount >= team.minStudentNumber &&
        memberCount <= team.maxStudentNumber;

    return Card(
      color: color.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("My team", style: text.titleMedium),
            const SizedBox(height: 12),

            Text(team.name, style: text.titleLarge),
            const SizedBox(height: 4),
            Text(team.courseName, style: text.bodyMedium),
            Text(team.profName, style: text.bodySmall),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(child: Text("Team members", style: text.titleMedium)),
                Text(
                  "$memberCount / ${team.maxStudentNumber}",
                  style: text.bodyMedium,
                ),
              ],
            ),

            const SizedBox(height: 8),

            Text(
              "Required size: ${team.minStudentNumber}–${team.maxStudentNumber} students",
              style: text.bodySmall,
            ),

            const Divider(),

            ...team.members.map((member) {
              final isLeader = member.studentId == team.leaderId;
              final isCurrentUser = member.studentId == userId;

              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: color.primaryContainer,
                  foregroundColor: color.onPrimaryContainer,
                  child: const Icon(Icons.person_outline),
                ),
                title: Text(
                  isCurrentUser ? "${member.name} (You)" : member.name,
                ),
                subtitle: Text(isLeader ? "Leader" : "Member"),
              );
            }),

            const Divider(),

            Row(
              children: [
                Icon(
                  validSize ? Icons.check_circle_outline : Icons.info_outline,
                  color: color.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    validSize
                        ? "Team size requirement met."
                        : "The team requires ${team.minStudentNumber}–${team.maxStudentNumber} members.",
                    style: text.bodySmall,
                  ),
                ),
              ],
            ),
            if (team.leaderId == userId &&
                memberCount < team.maxStudentNumber) ...[
              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onFindMember,
                  icon: const Icon(Icons.person_search_outlined),
                  label: const Text("Find a new member"),
                ),
              ),

              if (onFindMember == null)
                Text(
                  "Member search requires the professor ID from the server.",
                  style: text.bodySmall,
                ),
            ],
          ],
        ),
      ),
    );
  }
}
