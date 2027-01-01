import 'package:appointments_projects_app/Helpers/status_listener.dart';
import 'package:appointments_projects_app/Team/Bloc/received_invitations_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/received_invitations_event.dart';
import 'package:appointments_projects_app/Team/Bloc/received_invitations_state.dart';
import 'package:appointments_projects_app/Team/View/Widgets/invitations_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ReceivedInvitationsScreen extends StatelessWidget {
  const ReceivedInvitationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        // The team screen shows the message and loads the new team.
        statusListener<ReceivedInvitationsBloc, ReceivedInvitationsState>(
          status: (state) => state.acceptStatus,
          errorMessage: (state) => state.errorMessage,
          onSuccess: (context, _) => Navigator.pop(context),
        ),
        statusListener<ReceivedInvitationsBloc, ReceivedInvitationsState>(
          status: (state) => state.declineStatus,
          errorMessage: (state) => state.errorMessage,
          successMessage: "Invitation declined",
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Team invitations"),
          actions: [
            IconButton(
              tooltip: "Refresh",
              onPressed: () => context.read<ReceivedInvitationsBloc>().add(
                LoadInvitations(),
              ),
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: const SafeArea(top: false, child: InvitationsList()),
      ),
    );
  }
}
