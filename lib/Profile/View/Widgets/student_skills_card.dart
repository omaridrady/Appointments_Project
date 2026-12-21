import 'package:flutter/material.dart';

// Design only for now: the skills aren't connected to the API yet.
class StudentSkillsCard extends StatelessWidget {
  const StudentSkillsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;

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
                Expanded(
                  child: Text(
                    "Skills",
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    backgroundColor: color.surface,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    shape: const StadiumBorder(),
                  ),
                  onPressed: null,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text("Add skill"),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text("Skills unavailable", style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
