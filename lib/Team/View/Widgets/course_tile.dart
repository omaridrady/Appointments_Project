import 'package:flutter/material.dart';

class CourseTile extends StatelessWidget {
  final String profName;
  final String courseName;
  final int minTeamSize;
  final int maxTeamSize;
  final bool isSelected;
  final VoidCallback? onTap;
  const CourseTile({
    super.key,
    required this.profName,
    required this.courseName,
    required this.minTeamSize,
    required this.maxTeamSize,
    required this.onTap,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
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
