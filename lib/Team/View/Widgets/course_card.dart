import 'package:appointments_projects_app/Team/View/Widgets/course_tile.dart';
import 'package:appointments_projects_app/models/dto_student_project.dart';
import 'package:flutter/material.dart';

class CourseCard extends StatelessWidget {
  final List<DtoStudentProject> courses;
  final int? selectedProjectId;
  final ValueChanged<DtoStudentProject>? onCourseSelected;
  final bool collapseSelected;
  final bool showTeamSizeInSelected;

  const CourseCard({
    super.key,
    required this.courses,
    this.selectedProjectId,
    required this.onCourseSelected,
    this.collapseSelected = false,
    this.showTeamSizeInSelected = true,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final onSelected = onCourseSelected;

    Widget tile(DtoStudentProject course) => CourseTile(
      profName: course.profName,
      courseName: course.courseName,
      minTeamSize: course.minStudentNumber,
      maxTeamSize: course.maxStudentNumber,
      isSelected: selectedProjectId == course.projectId,
      onTap: onSelected == null ? null : () => onSelected(course),
    );

    final selected = courses.where(
      (course) => course.projectId == selectedProjectId,
    );

    if (collapseSelected && selected.isNotEmpty) {
      final course = selected.first;

      return Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        color: color.surfaceContainer,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: ExpansionTile(
          key: ValueKey(course.projectId),
          enabled: onSelected != null,
          shape: const Border(),
          collapsedShape: const Border(),
          title: Text(course.courseName, style: text.titleMedium),
          subtitle: Text(
            showTeamSizeInSelected
                ? "${course.profName} · ${course.minStudentNumber}–${course.maxStudentNumber} members"
                : course.profName,
            style: text.bodySmall?.copyWith(color: color.onSurfaceVariant),
          ),
          childrenPadding: const EdgeInsets.symmetric(horizontal: 8),
          children: courses.map(tile).toList(),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text("Courses", style: text.titleMedium),
        const SizedBox(height: 8),
        ...courses.map(tile),
      ],
    );
  }
}
