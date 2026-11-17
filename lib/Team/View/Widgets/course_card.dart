import 'package:appointments_projects_app/Team/View/Widgets/course_tile.dart';
import 'package:flutter/material.dart';

class CourseCard extends StatefulWidget {
  CourseCard({super.key, required this.courses});
  List<Map<String, dynamic>> courses;

  @override
  State<CourseCard> createState() => _CourseCardState();
}

class _CourseCardState extends State<CourseCard> {
  int? selectedIndex;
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
                  child: Text("1"),
                ),
                SizedBox(width: 5),
                Text(
                  "Choose your course",
                  style: text.bodyMedium,
                ),
              ],
            ),
            SizedBox(height: 10,),
            ...List.generate(
              widget.courses.length,
              (index) => CourseTile(
                profName: widget.courses[index]['profName'],
                courseName: widget.courses[index]['courseName'],
                minTeamSize: widget.courses[index]['minSize'],
                maxTeamSize: widget.courses[index]['maxSize'],
                isSelected: selectedIndex == index,
                onTap: (){
                  setState(() {
                    selectedIndex = index;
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
