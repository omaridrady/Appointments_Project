import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:appointments_projects_app/Helpers/app_snack_bar.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Team/Bloc/received_invitations_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/received_invitations_event.dart';
import 'package:appointments_projects_app/Team/Bloc/received_invitations_state.dart';
import 'package:appointments_projects_app/Team/View/Widgets/invitation_card.dart';
import 'package:appointments_projects_app/models/dto_team.dart';

class ReceivedInvitationsScreen extends StatelessWidget {
  const ReceivedInvitationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ReceivedInvitationsBloc, ReceivedInvitationsState>(
      listenWhen: (previous, current) =>
          previous.actionStatus != current.actionStatus,

      listener: (context, state) {
        if (state.actionStatus == enStatus.failure) {
          AppSnackBar.error(
            context,
            state.actionErrorMessage ?? "Something went wrong",
          );
        }

        if (state.actionStatus == enStatus.success) {
          final team = state.acceptedTeam;

          if (team != null) {
            Navigator.of(context).pop<DtoTeam>(team);
          } else {
            AppSnackBar.success(context, "Invitation declined");
          }
        }
      },

      builder: (context, state) {
        final busy = state.actionStatus == enStatus.loading;

        return PopScope(
          canPop: !busy,
          child: Scaffold(
            appBar: AppBar(
              title: const Text("Team invitations"),
              actions: [
                IconButton(
                  tooltip: "Refresh",
                  onPressed: busy || state.status == enStatus.loading
                      ? null
                      : () {
                          context.read<ReceivedInvitationsBloc>().add(
                            LoadReceivedInvitations(),
                          );
                        },
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),

            body: SafeArea(top: false, child: _buildBody(context, state)),
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, ReceivedInvitationsState state) {
    if (state.status == enStatus.initial || state.status == enStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.status == enStatus.failure) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              state.errorMessage ?? "Failed to load invitations",
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                context.read<ReceivedInvitationsBloc>().add(
                  LoadReceivedInvitations(),
                );
              },
              child: const Text("Retry"),
            ),
          ],
        ),
      );
    }

    if (state.invitations.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.mail_outline,
              size: 36,
              color: Theme.of(
                context,
              ).colorScheme.onSurfaceVariant.withValues(alpha: 0.65),
            ),
            const SizedBox(height: 12),
            Text(
              "No pending invitations",
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 14,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    final busy = state.actionStatus == enStatus.loading;

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: state.invitations.length,

      itemBuilder: (context, index) {
        final invitation = state.invitations[index];

        return InvitationCard(
          invitation: invitation,

          isProcessing: state.processingInvitationId == invitation.id,

          onAccept: busy
              ? null
              : () {
                  context.read<ReceivedInvitationsBloc>().add(
                    AcceptReceivedInvitation(id: invitation.id),
                  );
                },

          onDecline: busy
              ? null
              : () {
                  context.read<ReceivedInvitationsBloc>().add(
                    DeclineReceivedInvitation(id: invitation.id),
                  );
                },
        );
      },
    );
  }
}
