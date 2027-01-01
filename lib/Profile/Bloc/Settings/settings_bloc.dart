import 'package:appointments_projects_app/Auth/data/user_service.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Profile/Bloc/Settings/settings_event.dart';
import 'package:appointments_projects_app/Profile/Bloc/Settings/settings_state.dart';
import 'package:appointments_projects_app/Profile/Data/settings_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  // main loads the saved settings first, so the app opens in the right theme
  SettingsBloc({required SettingsState savedSettings}) : super(savedSettings) {
    on<SetUser>((event, emit) {
      emit(state.copyWith(userId: event.userId, userType: event.userType));
    });

    // The user stays in the state until the next login replaces it, because
    // the old pages are still on screen for a moment and read it.
    on<LogOut>((event, emit) async {
      emit(state.copyWith(logoutStatus: enStatus.loading));
      try {
        await UserService.logOut();
        emit(state.copyWith(logoutStatus: enStatus.success));
      } catch (_) {
        emit(
          state.copyWith(
            logoutStatus: enStatus.failure,
            errorMessage: () => 'Could not log out. Try again.',
          ),
        );
      }
    });

    on<ChangeDarkMode>((event, emit) async {
      emit(state.copyWith(status: enStatus.loading, errorMessage: () => null));
      try {
        await SettingsService.saveDarkMode(event.value);
        emit(state.copyWith(status: enStatus.success, darkMode: event.value));
      } catch (_) {
        emit(_failure());
      }
    });

    on<ChangeNotifications>((event, emit) async {
      emit(state.copyWith(status: enStatus.loading, errorMessage: () => null));
      try {
        await SettingsService.saveNotifications(event.value);
        emit(
          state.copyWith(
            status: enStatus.success,
            notificationsEnabled: event.value,
          ),
        );
      } catch (_) {
        emit(_failure());
      }
    });
  }

  SettingsState _failure() => state.copyWith(
    status: enStatus.failure,
    errorMessage: () => 'Could not save settings. Try again.',
  );
}
