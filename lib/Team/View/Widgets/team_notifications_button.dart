import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:appointments_projects_app/Profile/Bloc/Settings/settings_bloc.dart';
import 'package:appointments_projects_app/Team/View/Widgets/team_notification_dot.dart';
import 'package:appointments_projects_app/Team/Data/team_notification_repository.dart';
import 'package:appointments_projects_app/Team/Bloc/team_notifications_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/team_notifications_event.dart';
import 'package:appointments_projects_app/Team/Bloc/team_notifications_state.dart';
import 'package:appointments_projects_app/Team/View/Screens/team_notifications_screen.dart';

// Not shown anywhere yet: the API has no notifications.
class TeamNotificationsButton extends StatelessWidget {
  final TeamNotificationRepository repository;
  final String userId;

  const TeamNotificationsButton({
    super.key,
    required this.repository,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      key: ValueKey((repository, userId)),
      create: (_) =>
          TeamNotificationsBloc(repository: repository, userId: userId)
            ..add(const LoadTeamNotifications()),
      child: BlocBuilder<TeamNotificationsBloc, TeamNotificationsState>(
        builder: (context, state) {
          return IconButton(
            tooltip: "Notifications",
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.notifications_outlined),
                if (context.watch<SettingsBloc>().state.notificationsEnabled &&
                    state.unreadCount > 0)
                  const Positioned(
                    top: -3,
                    right: -3,
                    child: TeamNotificationDot(),
                  ),
              ],
            ),
            onPressed: () async {
              final bloc = context.read<TeamNotificationsBloc>();

              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => BlocProvider.value(
                    value: bloc,
                    child: const TeamNotificationsScreen(),
                  ),
                ),
              );

              if (!bloc.isClosed) {
                bloc.add(const LoadTeamNotifications());
              }
            },
          );
        },
      ),
    );
  }
}
