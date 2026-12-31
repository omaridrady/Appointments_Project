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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        backgroundColor: colors.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        title: Text(
          title,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text("Cancel"),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: destructive ? colors.error : colors.primary,
              foregroundColor: destructive ? colors.onError : colors.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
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
    final theme = Theme.of(context);
    final color = theme.colorScheme;
    final text = theme.textTheme;

    final memberCount = team.members.length;
    final isTeamLeader = team.leaderId == userId;
    final remaining = team.maxStudentNumber - memberCount;
    final needed = team.minStudentNumber - memberCount;
    final mustTransferLeadership = isTeamLeader && memberCount > 1;

    final warningColor = theme.brightness == Brightness.dark
        ? const Color(0xFFFAD77E)
        : const Color(0xFF9A6418);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 2,
      shadowColor: color.shadow.withValues(alpha: 0.16),
      color: color.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: color.outlineVariant.withValues(alpha: 0.65)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              team.name,
              style: text.titleMedium?.copyWith(
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(child: Text("Members", style: text.titleMedium)),
                Text(
                  remaining > 0 ? "$remaining more can join" : "Team full",
                  style: text.bodySmall?.copyWith(
                    color: color.onSurfaceVariant,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 4),

            ...team.members.map((member) {
              final isLeader = member.studentId == team.leaderId;
              final isCurrentUser = member.studentId == userId;

              final canManageMember =
                  isTeamLeader &&
                  !isCurrentUser &&
                  (onRemoveMember != null || onChangeLeader != null);

              final initials = member.name
                  .trim()
                  .split(RegExp(r'\s+'))
                  .where((part) => part.isNotEmpty)
                  .take(2)
                  .map((part) => part[0].toUpperCase())
                  .join();

              return Card(
                margin: const EdgeInsets.only(top: 8),
                elevation: 0,
                color: color.surface,
                shadowColor: color.shadow.withValues(alpha: 0.15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),

                  leading: CircleAvatar(
                    backgroundColor: color.primaryContainer,
                    foregroundColor: color.onPrimaryContainer,
                    child: Text(initials.isEmpty ? "?" : initials),
                  ),

                  title: Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(member.name, style: text.bodyMedium),
                      if (isCurrentUser)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: color.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            "You",
                            style: text.bodySmall?.copyWith(
                              color: color.onSurfaceVariant,
                              fontSize: 11,
                            ),
                          ),
                        ),
                    ],
                  ),

                  subtitle: Text(
                    isLeader ? "Team leader" : "Member",
                    style: text.bodySmall?.copyWith(
                      color: color.onSurfaceVariant,
                    ),
                  ),

                  trailing: canManageMember
                      ? PopupMenuButton<_MemberAction>(
                          enabled: !isBusy,
                          tooltip: "Manage member",
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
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
                ),
              );
            }),

            if (needed > 0 || remaining < 0) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.error_outline, color: warningColor, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      needed > 0
                          ? needed == 1
                                ? "1 more member needed"
                                : "$needed more members needed"
                          : "Team exceeds the maximum size",
                      style: text.bodySmall?.copyWith(color: warningColor),
                    ),
                  ),
                ],
              ),
            ],

            if (isTeamLeader && remaining > 0) ...[
              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: isBusy ? null : onFindMember,
                  icon: const Icon(Icons.person_search_outlined),
                  label: const Text("Find members"),
                ),
              ),

              if (onFindMember == null)
                Text(
                  "Member search is currently unavailable.",
                  style: text.bodySmall,
                ),
            ],

            if (onLeaveTeam != null) ...[
              const SizedBox(height: 8),

              Center(
                child: TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: color.error),
                  onPressed: isBusy || mustTransferLeadership
                      ? null
                      : () => _leaveTeam(context),
                  icon: const Icon(Icons.logout),
                  label: const Text("Leave team"),
                ),
              ),

              if (mustTransferLeadership)
                Center(
                  child: Text(
                    "Transfer leadership before leaving the team.",
                    style: text.bodySmall,
                    textAlign: TextAlign.center,
                  ),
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
