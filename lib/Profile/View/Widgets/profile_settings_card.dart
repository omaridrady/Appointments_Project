import 'package:appointments_projects_app/Auth/presentation/screens/new_user_type_screen.dart';
import 'package:appointments_projects_app/Helpers/app_snack_bar.dart';
import 'package:appointments_projects_app/Helpers/en_status.dart';
import 'package:appointments_projects_app/Profile/Bloc/Settings/settings_bloc.dart';
import 'package:appointments_projects_app/Profile/Bloc/Settings/settings_event.dart';
import 'package:appointments_projects_app/Profile/Bloc/Settings/settings_state.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/profile_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileSettingsCard extends StatelessWidget {
  const ProfileSettingsCard({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final bloc = context.read<SettingsBloc>(); // read it before the await
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final color = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          backgroundColor: color.surfaceContainer,
          surfaceTintColor: Colors.transparent,
          scrollable: true,
          title: Text(
            'Log out?',
            style: Theme.of(
              dialogContext,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
          content: const Text('Are you sure you want to log out?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: color.error,
                foregroundColor: color.onError,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Log out'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) bloc.add(LogOut());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;

    return MultiBlocListener(
      listeners: [
        BlocListener<SettingsBloc, SettingsState>(
          listenWhen: (previous, current) => previous.status != current.status,
          listener: (context, state) {
            if (state.status == enStatus.failure) {
              AppSnackBar.error(
                context,
                state.errorMessage ?? "Something went wrong",
              );
            }
          },
        ),
        BlocListener<SettingsBloc, SettingsState>(
          listenWhen: (previous, current) =>
              previous.logoutStatus != current.logoutStatus,
          listener: (context, state) {
            if (state.logoutStatus == enStatus.failure) {
              AppSnackBar.error(
                context,
                state.errorMessage ?? "Something went wrong",
              );
            }
            if (state.logoutStatus == enStatus.success) {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const NewUserTypeScreen()),
                (route) => false,
              );
            }
          },
        ),
      ],
      child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          final saving = state.status == enStatus.loading;
          final loggingOut = state.logoutStatus == enStatus.loading;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ProfilePanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text("Settings", style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: Icon(
                        Icons.notifications_none_rounded,
                        color: color.onSurfaceVariant,
                      ),
                      title: Text(
                        "Notifications",
                        style: theme.textTheme.bodyMedium,
                      ),
                      value: state.notificationsEnabled,
                      onChanged: saving
                          ? null
                          : (value) => context.read<SettingsBloc>().add(
                              ChangeNotifications(value: value),
                            ),
                    ),
                    Divider(
                      height: 1,
                      color: color.outlineVariant.withValues(alpha: 0.6),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: Icon(
                        Icons.dark_mode_outlined,
                        color: color.onSurfaceVariant,
                      ),
                      title: Text(
                        "Dark mode",
                        style: theme.textTheme.bodyMedium,
                      ),
                      value: state.darkMode,
                      onChanged: saving
                          ? null
                          : (value) => context.read<SettingsBloc>().add(
                              ChangeDarkMode(value: value),
                            ),
                    ),
                  ],
                ),
              ),
              Center(
                child: TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: color.error),
                  onPressed: loggingOut ? null : () => _confirmLogout(context),
                  icon: loggingOut
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.logout_rounded),
                  label: const Text("Log out"),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
