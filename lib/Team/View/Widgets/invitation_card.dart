import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Team/Bloc/received_invitations_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/received_invitations_event.dart';
import 'package:appointments_projects_app/Team/Bloc/received_invitations_state.dart';
import 'package:appointments_projects_app/models/dto_team_invitation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class InvitationCard extends StatelessWidget {
  final DtoTeamInvitation invitation;

  const InvitationCard({super.key, required this.invitation});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return BlocBuilder<ReceivedInvitationsBloc, ReceivedInvitationsState>(
      builder: (context, state) {
        final isBusy =
            state.acceptStatus == enStatus.loading ||
            state.declineStatus == enStatus.loading;

        return Card(
          color: color.surfaceContainer,
          elevation: 2,
          shadowColor: color.shadow.withValues(alpha: 0.16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: color.outlineVariant.withValues(alpha: 0.65),
            ),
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
                      child: const Icon(Icons.groups_outlined),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(invitation.teamName, style: text.titleMedium),
                          Text(invitation.courseName, style: text.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Text(
                  "Invited by ${invitation.leaderName}",
                  style: text.bodyMedium,
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 48),
                          foregroundColor: color.primary,
                          side: BorderSide(
                            color: isBusy
                                ? color.outlineVariant
                                : color.primary,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: isBusy
                            ? null
                            : () => context.read<ReceivedInvitationsBloc>().add(
                                DeclineInvitation(id: invitation.id),
                              ),
                        child: const Text("Decline"),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: isBusy
                            ? null
                            : () => context.read<ReceivedInvitationsBloc>().add(
                                AcceptInvitation(id: invitation.id),
                              ),
                        child: const Text("Accept"),
                      ),
                    ),
                  ],
                ),

                if (state.processingId == invitation.id) ...[
                  const SizedBox(height: 12),
                  const LinearProgressIndicator(),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
