import 'package:flutter/material.dart';

class TeamHeaderCard extends StatelessWidget {
  final String teamName;
  final String courseName;
  final int memberCount;

  const TeamHeaderCard({
    super.key,
    required this.teamName,
    required this.courseName,
    required this.memberCount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              teamName,
              style: theme.textTheme.titleMedium?.copyWith(
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "$courseName · $memberCount ${memberCount == 1 ? 'member' : 'members'}",
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
