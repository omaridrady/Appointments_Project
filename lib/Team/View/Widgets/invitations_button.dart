import 'package:appointments_projects_app/Profile/Bloc/Settings/settings_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/received_invitations_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/received_invitations_event.dart';
import 'package:appointments_projects_app/Team/Bloc/received_invitations_state.dart';
import 'package:appointments_projects_app/Team/View/Screens/received_invitations_screen.dart';
import 'package:appointments_projects_app/Team/View/Widgets/team_notification_dot.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class InvitationsButton extends StatelessWidget {
  const InvitationsButton({super.key});

  void _openInvitations(BuildContext context) {
    final bloc = context.read<ReceivedInvitationsBloc>()
      ..add(LoadInvitations());

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: bloc,
          child: const ReceivedInvitationsScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notificationsEnabled = context
        .watch<SettingsBloc>()
        .state
        .notificationsEnabled;

    return BlocBuilder<ReceivedInvitationsBloc, ReceivedInvitationsState>(
      builder: (context, state) {
        return TextButton.icon(
          onPressed: () => _openInvitations(context),
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.mail_outline),
              if (state.invitations.isNotEmpty && notificationsEnabled)
                const Positioned(
                  top: -3,
                  right: -3,
                  child: TeamNotificationDot(),
                ),
            ],
          ),
          label: const Text("Invitations"),
        );
      },
    );
  }
}
