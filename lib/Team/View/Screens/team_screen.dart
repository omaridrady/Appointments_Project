import 'package:appointments_projects_app/Team/View/Widgets/course_card.dart';
import 'package:flutter/material.dart';

class TeamScreen extends StatelessWidget {
   TeamScreen({super.key});
  final List<Map<String, dynamic>> courses = [
    {'courseName': 'Graduation Project', 'profName': 'Dr. Tamam Alsarhan','minSize': 2 ,'maxSize':4},
    {'courseName': 'Mobile Development', 'profName': 'Dr. Eman Alduweib', 'minSize': 3 ,'maxSize':4},
    {'courseName': 'Database Systems',   'profName': 'Dr. Bassam Hammo','minSize': 1 ,'maxSize':2},
  ];
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text("Teams")),
      body: Column(
        children: [
          Text(
            "You don`t have a team yet. Choose the course first, then build your team for it. ",
            style: text.bodySmall,
          ),
          CourseCard(courses: courses),
        ],
      ),
    );
  }
}
