import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Team/Bloc/team_notifications_bloc.dart';
import 'package:appointments_projects_app/Team/Bloc/team_notifications_event.dart';
import 'package:appointments_projects_app/Team/Bloc/team_notifications_state.dart';
import 'package:appointments_projects_app/models/team_notification.dart';

class TeamNotificationsScreen extends StatefulWidget {
  const TeamNotificationsScreen({super.key});

  @override
  State<TeamNotificationsScreen> createState() =>
      _TeamNotificationsScreenState();
}

class _TeamNotificationsScreenState extends State<TeamNotificationsScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<TeamNotificationsBloc>().add(const LoadTeamNotifications());
    });
  }

  IconData _icon(TeamNotificationType type) {
    return switch (type) {
      TeamNotificationType.invitation => Icons.mail_outline,
      TeamNotificationType.invitationAccepted => Icons.person_add_outlined,
      TeamNotificationType.invitationDeclined => Icons.person_remove_outlined,
      TeamNotificationType.professorComment => Icons.chat_bubble_outline,
      TeamNotificationType.deadline => Icons.event_outlined,
    };
  }

  String _date(BuildContext context, DateTime date) {
    final local = date.toLocal();
    final format = MaterialLocalizations.of(context);

    return "${format.formatMediumDate(local)} · "
        "${format.formatTimeOfDay(TimeOfDay.fromDateTime(local))}";
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocConsumer<TeamNotificationsBloc, TeamNotificationsState>(
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.status == enStatus.success &&
          current.unreadCount > 0,
      listener: (context, state) {
        if (ModalRoute.of(context)?.isCurrent ?? true) {
          context.read<TeamNotificationsBloc>().add(
            const MarkTeamNotificationsRead(),
          );
        }
      },
      builder: (context, state) {
        final bloc = context.read<TeamNotificationsBloc>();

        return Scaffold(
          appBar: AppBar(
            title: const Text("Notifications"),
            actions: [
              IconButton(
                tooltip: "Refresh",
                icon: const Icon(Icons.refresh),
                onPressed: state.isBusy
                    ? null
                    : () => bloc.add(const LoadTeamNotifications()),
              ),
            ],
          ),
          body: SafeArea(
            child:
                state.status == enStatus.initial ||
                    (state.status == enStatus.loading &&
                        state.notifications.isEmpty)
                ? const Center(child: CircularProgressIndicator())
                : state.status == enStatus.success &&
                      state.notifications.isEmpty &&
                      state.errorMessage == null
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.notifications_outlined,
                          size: 36,
                          color: theme.colorScheme.onSurfaceVariant.withValues(
                            alpha: 0.65,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          "No notifications yet",
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 14,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.all(12),
                    children: [
                      if (state.isBusy) const LinearProgressIndicator(),

                      if (state.errorMessage != null)
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            state.errorMessage!,
                            style: TextStyle(color: theme.colorScheme.error),
                          ),
                        ),

                      for (final item in state.notifications)
                        Card(
                          color: item.isRead
                              ? theme.colorScheme.surfaceContainer
                              : theme.colorScheme.primaryContainer,
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  _icon(item.type),
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        style: theme.textTheme.titleMedium,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(item.message),
                                      const SizedBox(height: 8),
                                      Text(
                                        _date(context, item.createdAt),
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                if (!item.isRead)
                                  Icon(
                                    Icons.circle,
                                    size: 9,
                                    color: theme.colorScheme.primary,
                                  ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        );
      },
    );
  }
}
