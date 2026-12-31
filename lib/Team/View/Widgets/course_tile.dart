import 'package:flutter/material.dart';

class CourseTile extends StatelessWidget {
  final String profName;
  final String courseName;
  final int minTeamSize;
  final int maxTeamSize;
  final bool isSelected;
  final bool teamStyle;
  final VoidCallback? onTap;
  const CourseTile({
    super.key,
    required this.profName,
    required this.courseName,
    required this.minTeamSize,
    required this.maxTeamSize,
    required this.onTap,
    this.isSelected = false,
    this.teamStyle = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    if (teamStyle) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Material(
          color: color.surfaceContainer,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: isSelected
                  ? color.primary
                  : color.outlineVariant.withValues(alpha: 0.45),
            ),
          ),
          child: ListTile(
            onTap: onTap,
            enabled: onTap != null,
            selected: isSelected,
            selectedColor: color.onSurface,
            selectedTileColor: Colors.transparent,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 4,
            ),
            title: Text(courseName, style: text.titleMedium),
            subtitle: Text(
              "$profName · $minTeamSize–$maxTeamSize members",
              style: text.bodySmall?.copyWith(color: color.onSurfaceVariant),
            ),
            trailing: Icon(
              isSelected ? Icons.check_circle_outline : Icons.radio_button_off,
              color: isSelected ? color.primary : color.outline,
            ),
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: color.primaryContainer,
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(courseName, style: text.bodyMedium),
                    Text(
                      "$profName. $minTeamSize - $maxTeamSize students",
                      style: text.bodySmall,
                    ),
                  ],
                ),
                Icon(
                  isSelected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: color.onPrimaryContainer,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
