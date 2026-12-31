import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:appointments_projects_app/Helpers/app_settings.dart';
import 'package:appointments_projects_app/Team/Data/team_notification_repository.dart';
import 'package:appointments_projects_app/Team/Bloc/team_notifications_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/team_notifications_event.dart';
import 'package:appointments_projects_app/Team/Bloc/team_notifications_state.dart';
import 'package:appointments_projects_app/Team/View/Screens/team_notifications_screen.dart';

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
          return ListenableBuilder(
            listenable: AppSettings.instance,
            builder: (context, _) {
              return IconButton(
                tooltip: "Notifications",
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(Icons.notifications_outlined),
                    if (AppSettings.instance.notificationsEnabled &&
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
          );
        },
      ),
    );
  }
}

class TeamNotificationDot extends StatefulWidget {
  const TeamNotificationDot({super.key});

  @override
  State<TeamNotificationDot> createState() => _TeamNotificationDotState();
}

class _TeamNotificationDotState extends State<TeamNotificationDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
      value: 1,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (MediaQuery.of(context).disableAnimations) {
      _controller.stop();
      _controller.value = 1;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: Container(
        width: 9,
        height: 9,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.error,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
