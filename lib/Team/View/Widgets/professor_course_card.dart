import 'package:flutter/material.dart';
import 'package:appointments_projects_app/models/dto_prof_course.dart';

class ProfessorCourseCard extends StatelessWidget {
  final List<DtoProfCourse> courses;
  final int? selectedCourseId;
  final ValueChanged<int>? onCourseSelected;

  const ProfessorCourseCard({
    super.key,
    required this.courses,
    this.selectedCourseId,
    this.onCourseSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;

    return Card(
      color: color.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Choose your course", style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            for (final course in courses)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  enabled: onCourseSelected != null,
                  tileColor: color.primaryContainer,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  title: Text(course.courseName),
                  trailing: Icon(
                    course.courseId == selectedCourseId
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: color.onPrimaryContainer,
                  ),
                  onTap: onCourseSelected == null
                      ? null
                      : () => onCourseSelected!(course.courseId),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
