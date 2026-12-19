import 'package:appointments_projects_app/Helpers/app_settings.dart';
import 'package:appointments_projects_app/Helpers/app_snack_bar.dart';
import 'package:flutter/material.dart';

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
            title: const Text('Log out?'),
            content: const Text('Are you sure you want to log out?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Cancel'),
              ),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: color.error),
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
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.surfaceContainer,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Text(
                  'Settings',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                secondary: Icon(
                  Icons.notifications_none_rounded,
                  color: color.onSurfaceVariant,
                ),
                title: const Text('Notifications'),
                value: _settings.notificationsEnabled,
                onChanged: _saving
                    ? null
                    : (value) => _save(_settings.setNotificationsEnabled, value),
              ),
              Divider(height: 1, color: color.outlineVariant),
              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                secondary: Icon(
                  Icons.dark_mode_outlined,
                  color: color.onSurfaceVariant,
                ),
                title: const Text('Dark mode'),
                value: _settings.darkMode,
                onChanged: _saving
                    ? null
                    : (value) => _save(_settings.setDarkMode, value),
              ),
              Divider(height: 1, color: color.outlineVariant),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                leading: Icon(
                  Icons.logout_rounded,
                  color: color.error,
                ),
                title: Text(
                  'Log out',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: color.error,
                  ),
                ),
                trailing: _loggingOut
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(Icons.chevron_right, color: color.error),
                enabled: widget.onLogout != null && !_loggingOut,
                onTap: _confirmLogout,
              ),
            ],
          ),
        );
      },
    );
  }
}
