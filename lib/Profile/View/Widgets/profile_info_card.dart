import 'package:appointments_projects_app/models/user_type.dart';
import 'package:flutter/material.dart';
import 'package:appointments_projects_app/Profile/View/Widgets/profile_panel.dart';

class ProfileInfoCard extends StatelessWidget {
  final enUserType userType;

  const ProfileInfoCard({super.key, required this.userType});

  @override
  Widget build(BuildContext context) {
    final role = switch (userType) {
      enUserType.professor => "Professor",
      enUserType.student => "Student",
      enUserType.guest => "Guest",
    };

    return ProfilePanel(child: ProfileIdentityHeader(role: role));
  }
}

class ProfileIdentityHeader extends StatelessWidget {
  final String? name;
  final String role;

  const ProfileIdentityHeader({super.key, this.name, required this.role});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final displayName = name?.trim() ?? "";
    final initials = displayName
        .replaceFirst(RegExp(r'^Dr\.?\s+', caseSensitive: false), '')
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();

    return Row(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: colors.primaryContainer,
          foregroundColor: colors.onPrimaryContainer,
          child: initials.isEmpty
              ? const Icon(Icons.person_outline, size: 28)
              : Text(
                  initials,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.onPrimaryContainer,
                  ),
                ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                displayName.isEmpty ? role : displayName,
                style: theme.textTheme.titleMedium,
              ),
              if (displayName.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(role, style: theme.textTheme.bodySmall),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
