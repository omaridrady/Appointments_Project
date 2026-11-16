import 'package:appointments_projects_app/Team/View/Widgets/course_card.dart';
import 'package:flutter/material.dart';

class TeamScreen extends StatelessWidget {
   TeamScreen({super.key});
  final List<Map<String, dynamic>> courses = [
    {'courseName': 'Graduation Project', 'profName': 'Dr. Ahmad Saleh','minSize': 2 ,'maxSize':4},
    {'courseName': 'Mobile Development', 'profName': 'Dr. Mona Khoury', 'minSize': 3 ,'maxSize':4},
    {'courseName': 'Database Systems',   'profName': 'Dr. Samir Haddad','minSize': 1 ,'maxSize':2},
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Teams")),
      body: Column(
        children: [
          Text(
            "You don`t have a team yet. Choose the course first, then build your team for it. ",
            style: Theme.of(context).textTheme.bodySmall,
          ),
          CourseCard(courses: courses),
        ],
      ),
    );
  }
}
