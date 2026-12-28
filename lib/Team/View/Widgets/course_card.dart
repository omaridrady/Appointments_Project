import 'package:appointments_projects_app/Team/View/Widgets/course_tile.dart';
import 'package:appointments_projects_app/models/dto_student_project.dart';
import 'package:flutter/material.dart';

class CourseCard extends StatefulWidget {
  final List<DtoStudentProject> courses;

  const CourseCard({super.key, required this.courses});

  @override
  State<CourseCard> createState() => _CourseCardState();
}

class _CourseCardState extends State<CourseCard> {
  int? selectedProjectId;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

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
                const SizedBox(width: 5),
                Text("Choose your course", style: text.bodyMedium),
              ],
            ),
            const SizedBox(height: 10),
            ...widget.courses.map(
              (course) => CourseTile(
                profName: course.profName,
                courseName: course.courseName,
                minTeamSize: course.minStudentNumber,
                maxTeamSize: course.maxStudentNumber,
                isSelected: selectedProjectId == course.projectId,
                onTap: () {
                  setState(() {
                    selectedProjectId = course.projectId;
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
