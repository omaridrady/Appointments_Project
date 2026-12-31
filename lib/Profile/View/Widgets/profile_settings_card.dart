import 'package:appointments_projects_app/Helpers/app_settings.dart';
import 'package:appointments_projects_app/Helpers/app_snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/profile_panel.dart';

class ProfileSettingsCard extends StatefulWidget {
  final Future<void> Function()? onLogout;

  const ProfileSettingsCard({super.key, this.onLogout});

  @override
  State<ProfileSettingsCard> createState() => _ProfileSettingsCardState();
}

class _ProfileSettingsCardState extends State<ProfileSettingsCard> {
  final _settings = AppSettings.instance;
  bool _saving = false;
  bool _loggingOut = false;

  Future<void> _save(Future<void> Function(bool) save, bool value) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await save(value);
    } catch (_) {
      if (mounted) {
        AppSnackBar.error(context, 'Could not save settings. Try again.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _confirmLogout() async {
    final logout = widget.onLogout;
    if (logout == null || _loggingOut) return;

    setState(() => _loggingOut = true);
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          final color = Theme.of(dialogContext).colorScheme;
          return AlertDialog(
            backgroundColor: color.surfaceContainer,
            scrollable: true,
            surfaceTintColor: Colors.transparent,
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
      if (!mounted || confirmed != true) return;
      await logout();
    } catch (_) {
      if (mounted) {
        AppSnackBar.error(context, 'Could not log out. Try again.');
      }
    } finally {
      if (mounted) setState(() => _loggingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;

    return AnimatedBuilder(
      animation: _settings,
      builder: (context, _) {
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
                    value: _settings.notificationsEnabled,
                    onChanged: _saving
                        ? null
                        : (value) =>
                              _save(_settings.setNotificationsEnabled, value),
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
                    title: Text("Dark mode", style: theme.textTheme.bodyMedium),
                    value: _settings.darkMode,
                    onChanged: _saving
                        ? null
                        : (value) => _save(_settings.setDarkMode, value),
                  ),
                ],
              ),
            ),
            Center(
              child: TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: color.error),
                onPressed: widget.onLogout == null || _loggingOut
                    ? null
                    : _confirmLogout,
                icon: _loggingOut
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
    );
  }
}
