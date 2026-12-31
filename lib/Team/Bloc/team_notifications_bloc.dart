import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Team/Data/team_notification_repository.dart';
import 'package:appointments_projects_app/Team/Bloc/team_notifications_event.dart';
import 'package:appointments_projects_app/Team/Bloc/team_notifications_state.dart';
import 'package:appointments_projects_app/models/team_notification.dart';

class TeamNotificationsBloc
    extends Bloc<TeamNotificationsEvent, TeamNotificationsState> {
  TeamNotificationsBloc({
    required TeamNotificationRepository repository,
    required String userId,
  }) : super(const TeamNotificationsState()) {
    on<LoadTeamNotifications>((event, emit) async {
      if (state.isBusy) return;

      emit(state.copyWith(status: enStatus.loading));

      try {
        final notifications = List<TeamNotification>.of(
          await repository.getTeamNotifications(userId: userId),
        );

        notifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));

        emit(
          state.copyWith(
            status: enStatus.success,
            notifications: List.unmodifiable(notifications),
          ),
        );
      } catch (error) {
        emit(
          state.copyWith(
            status: enStatus.failure,
            errorMessage: error.toString().replaceFirst("Exception: ", ""),
          ),
        );
      }
    });

    on<MarkTeamNotificationsRead>((event, emit) async {
      if (state.isBusy || state.unreadCount == 0) return;

      final ids = state.notifications
          .where((item) => !item.isRead)
          .map((item) => item.id)
          .toList();

      emit(state.copyWith(marking: true));

      try {
        await repository.markTeamNotificationsRead(
          userId: userId,
          notificationIds: ids,
        );

        emit(
          state.copyWith(
            marking: false,
            notifications: List.unmodifiable(
              state.notifications.map(
                (item) => ids.contains(item.id) ? item.markRead() : item,
              ),
            ),
          ),
        );
      } catch (error) {
        emit(
          state.copyWith(
            marking: false,
            errorMessage: error.toString().replaceFirst("Exception: ", ""),
          ),
        );
      }
    });
  }
}
