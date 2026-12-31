import 'package:flutter/material.dart';
import 'package:appointments_projects_app/models/dto_prof_course.dart';

class ProfessorCourseCard extends StatelessWidget {
  final List<DtoProfCourse> courses;
  final int? selectedCourseId;
  final ValueChanged<int>? onCourseSelected;
  final bool collapseSelected;
  final String? selectedSubtitle;

  const ProfessorCourseCard({
    super.key,
    required this.courses,
    this.selectedCourseId,
    this.onCourseSelected,
    this.collapseSelected = false,
    this.selectedSubtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme;

    Widget tile(DtoProfCourse course) {
      final selected = course.courseId == selectedCourseId;
      return Card(
        color: color.surfaceContainer,
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 8),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: selected
                ? color.primary
                : color.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
        child: ListTile(
          enabled: onCourseSelected != null,
          title: Text(course.courseName, style: theme.textTheme.titleMedium),
          subtitle: selected && selectedSubtitle != null
              ? Text(selectedSubtitle!)
              : null,
          trailing: Icon(
            selected
                ? Icons.check_circle_outline
                : Icons.radio_button_unchecked,
            color: selected ? color.primary : color.outline,
          ),
          onTap: onCourseSelected == null
              ? null
              : () => onCourseSelected!(course.courseId),
        ),
      );
    }

    final selected = courses.where(
      (course) => course.courseId == selectedCourseId,
    );

    if (collapseSelected && selected.isNotEmpty && courses.length > 1) {
      final course = selected.first;

      return Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        color: color.surfaceContainer,
        child: ExpansionTile(
          key: ValueKey(course.courseId),
          enabled: onCourseSelected != null,
          shape: const Border(),
          collapsedShape: const Border(),
          title: Text(course.courseName, style: theme.textTheme.titleMedium),
          subtitle: selectedSubtitle == null ? null : Text(selectedSubtitle!),
          childrenPadding: const EdgeInsets.symmetric(horizontal: 8),
          children: courses
              .where((item) => item.courseId != course.courseId)
              .map(tile)
              .toList(),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text("Courses", style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        ...courses.map(tile),
      ],
    );
  }
}
