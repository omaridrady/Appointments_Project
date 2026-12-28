import 'package:appointments_projects_app/Team/View/Widgets/course_tile.dart';
import 'package:appointments_projects_app/models/dto_student_project.dart';
import 'package:flutter/material.dart';

class CourseCard extends StatelessWidget {
  final List<DtoStudentProject> courses;
  final int? selectedProjectId;
  final ValueChanged<DtoStudentProject>? onCourseSelected;

  const CourseCard({
    super.key,
    required this.courses,
    this.selectedProjectId,
    required this.onCourseSelected,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final onSelected = onCourseSelected;

    return Card(
      color: color.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  foregroundColor: Colors.white,
                  backgroundColor: color.onPrimaryContainer,
                  child: const Text("1"),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Choose your course", style: text.bodyMedium),
                      Text(
                        "Each course sets how many students a team needs.",
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...courses.map(
              (course) => CourseTile(
                profName: course.profName,
                courseName: course.courseName,
                minTeamSize: course.minStudentNumber,
                maxTeamSize: course.maxStudentNumber,
                isSelected: selectedProjectId == course.projectId,
                onTap: onSelected == null ? null : () => onSelected(course),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
