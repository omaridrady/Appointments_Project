import 'package:appointments_projects_app/Helpers/confirm_dialog.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Helpers/retry_view.dart';
import 'package:appointments_projects_app/Profile/Bloc/Settings/settings_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/team_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/team_event.dart';
import 'package:appointments_projects_app/Team/Bloc/team_state.dart';
import 'package:appointments_projects_app/Team/View/Screens/member_search_screen.dart';
import 'package:appointments_projects_app/models/dto_student_project.dart';
import 'package:appointments_projects_app/models/dto_team.dart';
import 'package:appointments_projects_app/models/dto_team_member.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum _MemberAction { changeLeader, removeMember }

/// The team of the selected course. It is hidden when the student has no team.
class MyTeamCard extends StatelessWidget {
  const MyTeamCard({super.key});

  Future<void> _handleMemberAction(
    BuildContext context,
    DtoTeam team,
    DtoTeamMember member,
    _MemberAction action,
  ) async {
    final bloc = context.read<TeamBloc>(); // read it before the await

    switch (action) {
      case _MemberAction.changeLeader:
        final confirmed = await showConfirmDialog(
          context,
          title: "Change team leader?",
          message:
              "Transfer leadership to ${member.name}? You will become a regular member.",
          actionLabel: "Transfer",
          destructive: false,
        );
        if (!confirmed) return;

        bloc.add(
          ChangeTeamLeader(teamId: team.id, newLeaderId: member.studentId),
        );

      case _MemberAction.removeMember:
        final confirmed = await showConfirmDialog(
          context,
          title: "Remove member?",
          message:
              "Are you sure you want to remove ${member.name} from the team?",
          actionLabel: "Remove",
        );
        if (!confirmed) return;

        bloc.add(
          RemoveTeamMember(teamId: team.id, studentId: member.studentId),
        );
    }
  }

  Future<void> _leaveTeam(BuildContext context, DtoTeam team) async {
    final bloc = context.read<TeamBloc>(); // read it before the await
    final confirmed = await showConfirmDialog(
      context,
      title: "Leave team?",
      message: team.members.length == 1
          ? "You are the only member. Leaving will delete this team if permitted."
          : "Are you sure you want to leave ${team.name}?",
      actionLabel: "Leave",
    );
    if (!confirmed) return;

    bloc.add(LeaveTeam(teamId: team.id));
  }

  void _findMembers(
    BuildContext context,
    DtoStudentProject project,
    DtoTeam team,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MemberSearchScreen(
          courseId: project.courseId,
          profId: project.profId,
          team: team,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.read<SettingsBloc>().state.userId!;

    return BlocBuilder<TeamBloc, TeamState>(
      builder: (context, state) {
        final project = state.selectedProject;
        final team = state.team;

        if (project == null || project.teamId == null) {
          return const SizedBox.shrink();
        }
        if (team == null) {
          return state.selectStatus == enStatus.failure
              ? RetryView(
                  message: state.errorMessage ?? "Failed to load team",
                  onRetry: () => context.read<TeamBloc>().add(
                    SelectProject(project: project),
                  ),
                )
              : const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                );
        }

        return _teamCard(context, project, team, userId, state.isBusy);
      },
    );
  }

  Widget _teamCard(
    BuildContext context,
    DtoStudentProject project,
    DtoTeam team,
    String userId,
    bool isBusy,
  ) {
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

              final canManageMember = isTeamLeader && !isCurrentUser;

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
                            _handleMemberAction(context, team, member, action);
                          },

                          itemBuilder: (_) => [
                            const PopupMenuItem(
                              value: _MemberAction.changeLeader,
                              child: Text("Make team leader"),
                            ),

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
                  onPressed: isBusy
                      ? null
                      : () => _findMembers(context, project, team),
                  icon: const Icon(Icons.person_search_outlined),
                  label: const Text("Find members"),
                ),
              ),
            ],

            const SizedBox(height: 8),

            Center(
              child: TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: color.error),
                onPressed: isBusy || mustTransferLeadership
                    ? null
                    : () => _leaveTeam(context, team),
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
