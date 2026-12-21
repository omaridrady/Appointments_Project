import 'package:appointments_projects_app/models/user_type.dart';
import 'package:flutter/material.dart';

// Design only for now: the profile details and the edit buttons
// aren't connected to the API yet.
class ProfileInfoCard extends StatelessWidget {
  final enUserType userType;

  const ProfileInfoCard({super.key, required this.userType});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;
    final role = switch (userType) {
      enUserType.professor => "Professor",
      enUserType.student => "Student",
      enUserType.guest => "Guest",
    };

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      color: color.surfaceContainer,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: color.primaryContainer,
                      foregroundColor: color.onPrimaryContainer,
                      child: const Icon(Icons.person_outline, size: 28),
                    ),
                    Positioned(
                      right: -3,
                      bottom: -2,
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: color.surfaceContainerHighest,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: color.surfaceContainer,
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          Icons.camera_alt_outlined,
                          size: 13,
                          color: color.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Profile details unavailable",
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: color.onSurface,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(role, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                const IconButton(
                  tooltip: "Edit bio",
                  onPressed: null,
                  icon: Icon(Icons.edit_outlined, size: 21),
                ),
              ],
            ),
            if (userType == enUserType.professor) ...[
              const SizedBox(height: 10),
              Divider(color: color.primaryContainer),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    color: color.onPrimaryContainer,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Not available",
                      style: theme.textTheme.bodyMedium?.copyWith(fontSize: 14),
                    ),
                  ),
                  const IconButton(
                    tooltip: "Edit office location",
                    onPressed: null,
                    icon: Icon(Icons.edit_outlined, size: 21),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
