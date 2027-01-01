import 'package:appointments_projects_app/Helpers/empty_view.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Helpers/retry_view.dart';
import 'package:appointments_projects_app/Team/Bloc/received_invitations_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/received_invitations_event.dart';
import 'package:appointments_projects_app/Team/Bloc/received_invitations_state.dart';
import 'package:appointments_projects_app/Team/View/Widgets/invitation_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class InvitationsList extends StatelessWidget {
  const InvitationsList({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReceivedInvitationsBloc, ReceivedInvitationsState>(
      builder: (context, state) {
        if (state.status == enStatus.failure) {
          return RetryView(
            message: state.errorMessage ?? "Failed to load invitations",
            onRetry: () =>
                context.read<ReceivedInvitationsBloc>().add(LoadInvitations()),
          );
        }
        if (state.status != enStatus.success) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.invitations.isEmpty) {
          return const Center(
            child: EmptyView(
              icon: Icons.mail_outline,
              message: "No pending invitations",
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(12),
          children: state.invitations
              .map((invitation) => InvitationCard(invitation: invitation))
              .toList(),
        );
      },
    );
  }
}
