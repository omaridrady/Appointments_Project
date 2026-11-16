import 'package:flutter/material.dart';

class CourseTile extends StatelessWidget {

  final String profName;
  final String courseName;
  final int minTeamSize;
  final int maxTeamSize;
  bool isSelected ;
  final VoidCallback onTap;
  CourseTile({
    super.key,
    required this.profName,
    required this.courseName,
    required this.minTeamSize,
    required this.maxTeamSize,
    required this.onTap,
    this.isSelected = false

  });


  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ,
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Theme.of(context).colorScheme.primaryContainer,
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(courseName, style: Theme.of(context).textTheme.bodyMedium),
                    Text(
                      "${profName}. ${minTeamSize} - ${maxTeamSize} students",
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                Icon(
                  isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ],
            ),
          ),
        ),
      ),

    );
  }
}
