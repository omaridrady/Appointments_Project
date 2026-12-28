import 'package:appointments_projects_app/Project/View/Screens/student_project_screen.dart';
import 'package:flutter/material.dart';
import 'package:appointments_projects_app/models/user_type.dart';
import 'package:appointments_projects_app/Project/View/Screens/professor_project_screen.dart';

class ProjectScreen extends StatelessWidget {
  final String userId;
  final enUserType userType;

  const ProjectScreen({
    super.key,
    required this.userId,
    required this.userType,
  });

  @override
  Widget build(BuildContext context) {
    if (userType == enUserType.professor) {
      return ProfessorProjectScreen(userId: userId);
    }

    if (userType == enUserType.student) {
      return StudentProjectScreen(userId: userId);
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Project")),
      body: Center(
        child: Text(
          userType == enUserType.guest
              ? "Projects are not available for guests"
              : "Project details are not available yet",
        ),
      ),
    );
  }
}
