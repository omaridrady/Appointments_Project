import 'package:flutter/material.dart';
import 'package:appointments_projects_app/models/dto_team.dart';
import 'package:appointments_projects_app/models/dto_team_member.dart';

enum _MemberAction { changeLeader, removeMember }

class MyTeamCard extends StatelessWidget {
  final DtoTeam team;
  final String userId;

  final VoidCallback? onFindMember;
  final VoidCallback? onLeaveTeam;
  final ValueChanged<DtoTeamMember>? onRemoveMember;
  final ValueChanged<DtoTeamMember>? onChangeLeader;

  final bool isBusy;

  const MyTeamCard({
    super.key,
    required this.team,
    required this.userId,
    this.onFindMember,
    this.onLeaveTeam,
    this.onRemoveMember,
    this.onChangeLeader,
    this.isBusy = false,
  });

  Future<bool> _confirmAction(
    BuildContext context, {
    required String title,
    required String message,
    required String actionLabel,
    bool destructive = false,
  }) async {
    final colors = Theme.of(context).colorScheme;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text("Cancel"),
          ),
          FilledButton(
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: colors.error,
                    foregroundColor: colors.onError,
                  )
                : null,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(actionLabel),
          ),
        ],
      ),
    );

    return confirmed ?? false;
  }

  Future<void> _handleMemberAction(
    BuildContext context,
    DtoTeamMember member,
    _MemberAction action,
  ) async {
    switch (action) {
      case _MemberAction.changeLeader:
        final confirmed = await _confirmAction(
          context,
          title: "Change team leader?",
          message:
              "Transfer leadership to ${member.name}? You will become a regular member.",
          actionLabel: "Transfer",
        );

        if (confirmed && context.mounted) {
          onChangeLeader?.call(member);
        }

        break;

      case _MemberAction.removeMember:
        final confirmed = await _confirmAction(
          context,
          title: "Remove member?",
          message:
              "Are you sure you want to remove ${member.name} from the team?",
          actionLabel: "Remove",
          destructive: true,
        );

        if (confirmed && context.mounted) {
          onRemoveMember?.call(member);
        }

        break;
    }
  }

  Future<void> _leaveTeam(BuildContext context) async {
    final confirmed = await _confirmAction(
      context,
      title: "Leave team?",
      message: team.members.length == 1
          ? "You are the only member. Leaving will delete this team if permitted."
          : "Are you sure you want to leave ${team.name}?",
      actionLabel: "Leave",
      destructive: true,
    );

    if (confirmed && context.mounted) {
      onLeaveTeam?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final memberCount = team.members.length;
    final isTeamLeader = team.leaderId == userId;

    final validSize =
        memberCount >= team.minStudentNumber &&
        memberCount <= team.maxStudentNumber;

    final mustTransferLeadership = isTeamLeader && memberCount > 1;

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

              final canManageMember =
                  isTeamLeader &&
                  !isCurrentUser &&
                  (onRemoveMember != null || onChangeLeader != null);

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

                trailing: canManageMember
                    ? PopupMenuButton<_MemberAction>(
                        enabled: !isBusy,
                        tooltip: "Manage member",
                        icon: const Icon(Icons.more_vert),

                        onSelected: (action) {
                          _handleMemberAction(context, member, action);
                        },

                        itemBuilder: (_) => [
                          if (onChangeLeader != null)
                            const PopupMenuItem(
                              value: _MemberAction.changeLeader,
                              child: Text("Make team leader"),
                            ),

                          if (onRemoveMember != null)
                            PopupMenuItem(
                              value: _MemberAction.removeMember,
                              child: Text(
                                "Remove member",
                                style: TextStyle(color: color.error),
                              ),
                            ),
                        ],
                      )
                    : null,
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

            if (isTeamLeader && memberCount < team.maxStudentNumber) ...[
              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: isBusy ? null : onFindMember,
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

            if (onLeaveTeam != null) ...[
              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(foregroundColor: color.error),

                  onPressed: isBusy || mustTransferLeadership
                      ? null
                      : () => _leaveTeam(context),

                  icon: const Icon(Icons.logout),
                  label: const Text("Leave team"),
                ),
              ),

              if (mustTransferLeadership)
                Text(
                  "Transfer leadership before leaving the team.",
                  style: text.bodySmall,
                ),
            ],

            if (isBusy) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(),
            ],
          ],
        ),
      ),
    );
  }
}
